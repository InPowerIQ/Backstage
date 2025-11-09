'========================================================================================================================
''Purpose : To Print checks and EOB's

''  Who                     When            What
''--------------        ------------      ----------------------
'' Shahithya,Anandhi     01-Sep-15          Initial
'' Uma                   28-Jan-16          Reports implementation, implemented validations for hiding buttons & revisit 
'' Freeda                16-sep-2016        To add StyleSheet
'' Nandhinidevi          19-oct-2016        Added Ajax Loading Panel
''
'' Karthik               03-Jan-2017        Changes done to maintain transaction as in ECS and Shri's change in ECS.
''
'' Karthik               17-Mar-2017        Removed assignment of empty string to session connection object and corresponding changes.
''
'' Saranya. A            24-Mar-2017        Added Select All option for Check Grid and Changes Batch Status coloumn into editable when the Status is "NEW"
''
'' Saranya.A             30-Mar-2017        Added pager template for check  
''
'' Saranya.A             31-Mar-2017        Print Checks changed as Print All Checks when the status is "NEW" without select all
''
'' Saranya.A             03-Apr-2017        Batch Status coloumn into editable only for supervisor access
''
'' Karthik               07-Apr-2017        Fixed issue with BindBatch function.
''
'' Karthick R.M          05-Sep-2019        To show Mask SSN Checkbox to be checked as default.
''
'' Saranya. A            15-Dec-2019        To add member_id column added in rgChkBatDtls and rgEOB RagGrid for Member ID Changes.
''
'' Vijaya Vaishnavi J M  31-Mar-2020        Change the datatype of oracleparameter from 'varchar' into 'char'
''                                          To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                          Function Name - Update_chk_reg, insertChkBatchPrint, btnPrintChk_Click
''
'' Priyanka A            11-Jun-2020        Rdf to Trdx Conversion and TrdxReport calling via New Webservice call. 	
''
'' Priyanka A            07-Jul-2020        Changed to Visible False for EDI Breakup Tab.

'' Sathish kumar S R      05-sep-2020       Rdf to Trdx Conversion and TrdxReport calling via New Webservice call.
''
'' Kavitha N              28-Oct-2020       Rdf to Trdx Conversion and TrdxReport calling via New Webservice call (ChkReg Report)

''Sathish Kumar S R      06-Nov-2020        Added timeout Property for Increase time while downloading trdx report(Check Report).

'' Sathish Kumar S R    11-Nov-2020         Changed Split("|")(1) to show the error message in btnTrdxPrint_Click
''
'' Sruthi V             09-Nov-2020          Changed Report calling path via ReportsWS webservice.

''==============================================================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports ReportsWS


Partial Class MailRoom_PrintChecksAndEOBs
    Inherits System.Web.UI.Page
    Dim l_connString As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim Report As New wsBackStage
    Dim chkRegKey As String
    Dim l_count As Int32 = 0
    Dim ReportsWSObj As New ReportsWS.wsTelerikReport

    'Dim getSelAll As Boolean = False
    'Dim getEOBSelAll As Boolean = False

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_connString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If Not Page.IsPostBack Then
            If Request("Formvalue") IsNot Nothing And Request("Formvalue") <> "" Then
                hfChkBatchid.Value = Request("Formvalue")
                btnChkBatch_Click(sender, e)
            End If
            If hfChkBatchid.Value = 0 Then
                rgChkBatDtls.DataSourceID = ""
                rgChkBatDtls.DataSource = String.Empty
            End If
            hideReprint()
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        hfLogoPath.Value = ReportsWSObj.GetServerPath()

        '' Added by Saranya. A on 03-Apr-17 To do not allow other role users to edit the batch status.
        Dim UpdPrevilage As String = " SELECT COUNT(*) FROM user_role_privs WHERE username = USER " &
                                      " AND granted_role in ('ECS_CLAIM_SUPERVISOR','ECS_CLAIM_ADMIN') "

        Try
            con.ConnectionString = l_connString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(UpdPrevilage, con)
            l_count = cmd.ExecuteScalar()
        Catch ex As Exception
            ramPrintChkEOB.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try

    End Sub
    'Added By Priyanka A On 06-11-2020 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPrintChecksAndEOBs(ByVal paramlist As String, ByVal trdxReportName As String, ByVal trdxFormat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", trdxReportName, paramlist, trdxFormat)
        Return OutFileName
    End Function


    Protected Sub hideReprint()
        Dim l_sqlconnstr As New ConnString
        Dim result As String
        '''' To hide reprint Button based on User 
        Try
            Dim hideReprintQry As String = "SELECT chk_pkg.user_can_reprint('" & Session("userName") & "') FROM DUAL"

            con.Open()
            Dim cmd As New OracleCommand(hideReprintQry, con)
            result = cmd.ExecuteScalar.ToString()

            If result = "TRUE" Then
                rbRePrntChk.Visible = True
            Else
                rbRePrntChk.Visible = False
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    ''Changed by Saranya. A on 05-Dec-2019 for MemberID changes
    Protected Sub chkRegRebind()

        '''' Bind Check details Grid Based on View only combobox's selected value, By default the value is Null
        Dim where As String
        If rcbViewOnly.SelectedValue = "" Then
            where = ""
        Else
            where = "AND cr.chk_status_id= chk_pkg.get_chk_stat_id('" & rcbViewOnly.SelectedValue & "')"
        End If

        Dim ChkReg As String = " SELECT  " &
                                  "             chk_reg_id  " &
                                  "             , fid_ssn   " &
                                  "             , pty_id " &
                                  "             , member_id " &
                                  "             , RecipientName   " &
                                  "             , chk_number   " &
                                  "             , chk_date   " &
                                  "             , amount_chk   " &
                                  "             , CASE  " &
                                  "                         WHEN grp_num IS NULL THEN " &
                                  "                                     NULL " &
                                  "                         WHEN INSTR(grp_num, ', ') = 0 THEN " &
                                  "                                     grp_num " &
                                  "                         ELSE " &
                                  "                                     '**MULTIPLE**' " &
                                  "                         END                                               GroupNum " &
                                  "             , amount_dep   " &
                                  "             , amount_void   " &
                                  "             , chk_status   " &
                                  "             , memo   " &
                                  "             , TotalAmount   " &
                                  "             , ReprintCount  " &
                                  "   FROM  " &
                                  "       (SELECT " &
                                  "             cr.chk_reg_id   " &
                                  "             , p.fid_ssn   " &
                                  "             , p.pty_id   " &
                                  "             , p.member_id " &
                                  "             , pty_pkg.get_pty_name(p.pty_id)                              RecipientName   " &
                                  "             , chk_number   " &
                                  "             , chk_date   " &
                                  "             , amount_chk   " &
                                  "             , (SELECT LISTAGG (grp_num, ', ' ) WITHIN GROUP (ORDER BY grp_num) FROM (SELECT DISTINCT g.grp_num, crpd.chk_reg_id  FROM groups g JOIN  " &
                                  "               check_reg_payment_details crpd ON (crpd.grp_id = g.grp_id)) WHERE chk_reg_id = cr.chk_reg_id) grp_num " &
                                  "             , amount_dep   " &
                                  "             , amount_void   " &
                                  "             , chk_status   " &
                                  "             , memo   " &
                                  "             , SUM(amount_chk) over()                                      TotalAmount  " &
                                  "             , chk_pkg.get_reprint_count(cr.chk_reg_id)                    ReprintCount  " &
                                  " FROM " &
                                  "             check_register        cr       " &
                                  "             JOIN parties          p       ON (p.pty_id = cr.pty_id) " &
                                  "             JOIN check_status     cs      ON (cs.chk_status_id=cr.chk_status_id) " &
                                  " WHERE " &
                                  "             cr.chk_bat_id= " & hfChkBatchid.Value & "" &
                                  "             " & where & " " &
                                  " ) " &
                                  " ORDER BY " &
                                  "             RecipientName "

        sdsChkBatchDetails.SelectCommand = ChkReg
        rgChkBatDtls.DataSourceID = sdsChkBatchDetails.ID
        rgChkBatDtls.DataBind()

    End Sub

    Protected Sub Update_chk_reg(ByVal chk_reg_id As String, ByVal rtbMemo As String)
        Dim ErrMsg As New OracleParameter
        Try
            Dim UpdateChkRegQuery As String = " BEGIN " & _
                                                "   UPDATE" & _
                                                "        check_register cr" & _
                                                "   SET   " & _
                                                "        MEMO = :P_MEMO " & _
                                                "   WHERE" & _
                                                "        cr.chk_reg_id= :P_CHK_REG_ID; " & _
                                                "            :P_MESSAGE := 'SUCCESS' ;" & _
                                                "   EXCEPTION" & _
                                                "      WHEN OTHERS THEN" & _
                                                "            :P_MESSAGE := 'ERROR' || SQLERRM ;" & _
                                                "            ROLLBACK;" & _
                                              "END;"
            If Not Session("ConnCreatePaymentBatch") Is Nothing Then
                If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                        cmd = Session("ConnCreatePaymentBatch").CreateCommand
                        cmd.Transaction = Session("TransCreatePaymentBatch")
                    Else
                        con.Open()
                        cmd = con.CreateCommand
                    End If
                End If
            Else
                con.Open()
                cmd = con.CreateCommand
            End If

            cmd.CommandText = UpdateChkRegQuery
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            cmd.Parameters.Add("P_MEMO", OracleType.VarChar).Value = rtbMemo
            cmd.Parameters.Add("P_CHK_REG_ID", OracleType.VarChar).Value = chk_reg_id
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                chkRegKey = chk_reg_id
                rgChkBatDtls.AllowAutomaticUpdates = False
                chkRegRebind()
            Else
                ramPrintChkEOB.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            ramPrintChkEOB.Alert(ex.Message.Replace("""", "'"))
            If Not Session("ConnCreatePaymentBatch") Is Nothing Then
                If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        Session("TransCreatePaymentBatch").RollBack()
                    End If
                    Session("ConnCreatePaymentBatch").Close()
                End If
            End If
        Finally
            If con.State = ConnectionState.Open Then
                con.Close()
            End If
            cmd.Dispose()
        End Try
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function IsDepositChk(ByVal chk_bat_id As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim ChkQry As String
        Dim DepositChk As String = ""
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand

        Try
            ChkQry = "SELECT chk_pkg.is_deposit_chk(" & chk_bat_id & ")from dual"
            If Not HttpContext.Current.Session("ConnCreatePaymentBatch") Is Nothing Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                        cmd = New OracleCommand(ChkQry, HttpContext.Current.Session("ConnCreatePaymentBatch"))
                        cmd.Transaction = HttpContext.Current.Session("TransCreatePaymentBatch")
                    Else
                        con.Open()
                        cmd = New OracleCommand(ChkQry, con)
                    End If
                End If
            Else
                con.Open()
                cmd = New OracleCommand(ChkQry, con)
            End If
            DepositChk = cmd.ExecuteScalar.ToString

        Catch ex As Exception
            DepositChk = ex.Message.ToString.Replace("""", "'")
            If Not HttpContext.Current.Session("ConnCreatePaymentBatch") Is Nothing Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Not HttpContext.Current.Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        HttpContext.Current.Session("TransCreatePaymentBatch").RollBack()
                    End If
                    HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
                End If
            End If
        Finally
            If con.State = ConnectionState.Open Then
                con.Close()
            End If
            cmd.Dispose()
        End Try

        Return DepositChk
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetClaimGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim GetClaimGroupsQuery As String
        Dim matchStr As String = ""
        Dim l_sqlconnstr As New ConnString

        If context("matchStr") <> "" Then
            matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format("AND ( g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)
        End If


        If context("ChkBatId").ToString <> "" Then

            GetClaimGroupsQuery = " SELECT  " & _
                                            " g.grp_num || ' (' || g.name || ') '  grpName " & _
                                            " , g.grp_id " & _
                                            " , g.grp_num " & _
                                            " , g.name " & _
                                  " FROM    " & _
                                            " groups g " & _
                                  " WHERE   " & _
                                            " EXISTS ( SELECT 1 " & _
                                            "       FROM " & _
                                            "           check_reg_payment_details crpd,  check_register cr" & _
                                            "       WHERE " & _
                                            "           crpd.grp_id = g.grp_id " & _
                                            "           and  crpd.chk_reg_id = cr.chk_reg_id " & _
                                            "           and  cr.chk_bat_id = " & context("ChkBatId") & ")" & _
                                                        EnterKeyCond &
                                  " ORDER BY " & _
                                            "grp_num "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(GetClaimGroupsQuery, con)
            Dim daGroup As New OracleDataAdapter(cmd)
            Dim dtGroup As New DataTable()

            Try
                If Not HttpContext.Current.Session("ConnCreatePaymentBatch") Is Nothing Then
                    If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                        If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                            cmd = New OracleCommand(GetClaimGroupsQuery, HttpContext.Current.Session("ConnCreatePaymentBatch"))
                            cmd.Transaction = HttpContext.Current.Session("TransCreatePaymentBatch")
                        Else
                            con.Open()
                            cmd = New OracleCommand(GetClaimGroupsQuery, con)
                        End If
                    End If
                Else
                    con.Open()
                    cmd = New OracleCommand(GetClaimGroupsQuery, con)
                End If
                daGroup.Fill(dtGroup)
                For Each dtRow As DataRow In dtGroup.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
                If Not HttpContext.Current.Session("ConnCreatePaymentBatch") Is Nothing Then
                    If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                        If Not HttpContext.Current.Session("TransCreatePaymentBatch").Connection Is Nothing Then
                            HttpContext.Current.Session("TransCreatePaymentBatch").RollBack()
                        End If
                        HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
                    End If
                End If
            Finally
                dtGroup.Dispose()
                daGroup.Dispose()
                If con.State = ConnectionState.Open Then
                    con.Close()
                End If
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function insertChkBatchPrint(ByVal InsuredPtyId As String) As String
        Dim ErrMsg As OracleParameter
        Dim PrntBatId As OracleParameter
        Dim l_Sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim PrintBatchId As String = ""
        Dim insertChkBatchQuery As String = ""

        Try
            insertChkBatchQuery = " DECLARE " & _
                                        " l_prt_bat_id  	    NUMBER(10); " & _
                                " BEGIN " & _
                                        "  SELECT cla_prt_bat_seq.nextval into l_prt_bat_id from dual ;  " & _
                                        " FOR rec IN (  " & _
                                                " SELECT insured_pty_id  FROM batch_eob_list_view WHERE  insured_pty_id IN (" & InsuredPtyId & ") )  " & _
                                        " LOOP  " & _
                                                "insert into check_batch_print(prt_bat_id, chk_reg_id) values (l_prt_bat_id ,rec.insured_pty_id);" & _
                                        " END LOOP;" & _
                                        " :P_MESSAGE :='SUCCESS'; " & _
                                        " :P_PRNT_BAT_ID := l_prt_bat_id; " & _
                                " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                        " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " & _
                                        " :P_PRNT_BAT_ID := ''; " & _
                                " END; "
            If Not HttpContext.Current.Session("ConnCreatePaymentBatch") Is Nothing Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                        cmd = New OracleCommand(insertChkBatchQuery, HttpContext.Current.Session("ConnCreatePaymentBatch"))
                        cmd.Transaction = HttpContext.Current.Session("TransCreatePaymentBatch")
                    Else
                        con.Open()
                        cmd = New OracleCommand(insertChkBatchQuery, con)
                    End If
                End If
            Else
                con.Open()
                cmd = New OracleCommand(insertChkBatchQuery, con)
            End If

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            PrntBatId = New OracleParameter("P_PRNT_BAT_ID", OracleType.Number, 10)
            PrntBatId.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(PrntBatId)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                PrintBatchId = ErrMsg.Value
            Else
                If Not HttpContext.Current.Session("ConnCreatePaymentBatch") Is Nothing Then
                    If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                        If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                            HttpContext.Current.Session("TransCreatePaymentBatch").commit()
                            HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
                        End If
                    End If
                End If
                PrintBatchId = PrntBatId.Value
            End If
        Catch ex As Exception
            PrintBatchId = ex.Message.ToString.Replace("""", "'")
            If Not HttpContext.Current.Session("ConnCreatePaymentBatch") Is Nothing Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Not HttpContext.Current.Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        HttpContext.Current.Session("TransCreatePaymentBatch").RollBack()
                    End If
                    HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
                End If
            End If
        Finally
            If con.State = ConnectionState.Open Then
                con.Close()
            End If
            con.Dispose()
        End Try

        Return PrintBatchId

    End Function

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each GridCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf GridCol Is GridTemplateColumn Then
                Dim GridClmn As GridTemplateColumn = TryCast(GridCol, GridTemplateColumn)
                GridClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub OnLoad_focus(ByVal sender As Object, ByVal e As System.EventArgs)
        sender.focus()
        sender.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Protected Sub btnChkBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnChkBatch.Click
        BindBatch()
        rgEOB.Rebind()
        rgBatchEDIBrkUp.Rebind()
        chkRegRebind()
        rcbGroup.ClearSelection()
        rcbGroup.Text = ""

        '''' To enable/disable positivePay button 
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(Session("userName"), Session("login_pwd"), Session("login_db")))
        Dim Count As String = ""
        Dim cmd As New OracleCommand

        Try
            Dim PostivePayQry As String = "	SELECT  " & _
                                                    " COUNT(*) " & _
                                            " FROM  " & _
                                                    " check_batches cb" & _
                                                    " , check_register cr" & _
                                                    " , bank_accounts ba " & _
                                            " WHERE " & _
                                                    " cb.chk_bat_id =" & hfChkBatchid.Value & "" & _
                                                    " AND cr.chk_bat_id = cb.chk_bat_id " & _
                                                    " AND ba.bnk_acc_id = cr.bnk_acc_id " & _
                                                    " AND ba.bnk_acc_code = 'ISAS-1' "

            If Not Session("ConnCreatePaymentBatch") Is Nothing Then
                If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                        cmd = New OracleCommand(PostivePayQry, Session("ConnCreatePaymentBatch"))
                        cmd.Transaction = Session("TransCreatePaymentBatch")
                    Else
                        con.Open()
                        cmd = New OracleCommand(PostivePayQry, con)
                    End If
                End If
            Else
                con.Open()
                cmd = New OracleCommand(PostivePayQry, con)
            End If

            Count = cmd.ExecuteScalar.ToString

            If Count > 0 Then
                rbPostvePay.Enabled = True
            Else
                rbPostvePay.Enabled = False
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            If Not Session("ConnCreatePaymentBatch") Is Nothing Then
                If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        Session("TransCreatePaymentBatch").RollBack()
                    End If
                    Session("ConnCreatePaymentBatch").Close()
                End If
            End If
        Finally
            If con.State = ConnectionState.Open Then
                con.Close()
            End If
            cmd.Dispose()
        End Try
    End Sub

    Protected Sub rcbViewOnly_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbViewOnly.SelectedIndexChanged
        chkRegRebind()
    End Sub

    Protected Sub btnPrintChk_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnPrintChk.Click
        Dim Parm As String
        Dim repName As String

        If hfChkRegId.Value = "" Then
            hfChkRegId.Value = "NULL"
        End If


        Dim outputresult = PrintCheck()
        Dim chkBatTypCode As String = hfChkBatType.Value
        If chkBatTypCode = "CC_PAY" Then
            repName = "cc_prov_eob"
        ElseIf chkBatTypCode = "PITNEY" Then
            repName = "check"
        Else
            repName = "check"
        End If

        If outputresult.Split("|")(0) = "SUCCESS" Then

            Dim wsBackStage As New wsBackStage
            Dim retVal As String
            If hfAction.Value = "check" And outputresult.Split("|")(2) > 0 Then
                Parm = "+P_CHK_BAT_ID=" + hfChkBatchid.Value + "+P_REP_ACTION_TYPE=N" + "+P_REP_BATCH_ID=" + outputresult.Split("|")(1) + "+P_VIEW_ONLY=N" + "+P_SEL_CHK=" + outputresult.Split("|")(2) + "+P_PRINT_CHECK_STUBS=" + IIf(chkStub.Checked = True, "Y", "N") + "+P_PRINT_ZERO_DOLLAR_FLEX_CHECK=N"
                retVal = wsBackStage.GetReportFileName(repName, "PDF", Parm)
                If retVal.Split("|")(0) = "SUCCESS" Then
                    hfParam.Value = retVal.Split("|")(1)
                Else
                    RadAjaxManager.GetCurrent(Me).Alert(retVal.Split("|")(0))
                End If
                ScriptManager.RegisterStartupScript(Me, Page.GetType, "Script", "ShowGeneratedReport();", True)
                'TryCast(rdfCheckBatDtls.Items(0).FindControl("rtbChkStatus"), RadTextBox).Text = "PROCESSED"
                rcbPayBatType.Text = "PROCESSED"
            ElseIf hfAction.Value = "reprint" And outputresult.Split("|")(2) > 0 Then
                Parm = "+P_CHK_BAT_ID=" + hfChkBatchid.Value + "+P_REP_ACTION_TYPE=N" + "+P_REP_BATCH_ID=" + outputresult.Split("|")(1) + "+P_VIEW_ONLY=N" + "+P_SEL_CHK=" + outputresult.Split("|")(2) + "+P_PRINT_CHECK_STUBS=" + IIf(chkStub.Checked = True, "Y", "N") + "+P_PRINT_ZERO_DOLLAR_FLEX_CHECK=N"
                retVal = wsBackStage.GetReportFileName(repName, "PDF", Parm)
                If retVal.Split("|")(0) = "SUCCESS" Then
                    hfParam.Value = retVal.Split("|")(1)
                Else
                    RadAjaxManager.GetCurrent(Me).Alert(retVal.Split("|")(0))
                End If
                ScriptManager.RegisterStartupScript(Me, Page.GetType, "Script", "ShowGeneratedReport();", True)
                'TryCast(rdfCheckBatDtls.Items(0).FindControl("rtbChkStatus"), RadTextBox).Text = "PROCESSED"
                rcbPayBatType.Text = "PROCESSED"
            End If
            btnChkBatch_Click(sender, e)
        End If

    End Sub
    '' Added by Sathish kumar S R on 05-sep-2020 for Report calling using New technology
    Protected Sub btnTrdxPrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnTrdxPrint.Click
        Dim trdxparam As String = ""
        Dim repName As String

        If hfChkRegId.Value = "" Then
            hfChkRegId.Value = "NULL"
        End If

        Dim outputresult = PrintCheck()
        Dim chkBatTypCode As String = hfChkBatType.Value
        If chkBatTypCode = "CC_PAY" Then
            repName = "cc_prov_eob"
        ElseIf chkBatTypCode = "PITNEY" Then
            repName = "Check"
        Else
            repName = "Check"
        End If

        If outputresult.Split("|")(0) = "SUCCESS" Then
            Dim wsBackStage As New wsBackStage
            Dim retVal As String
            If hfAction.Value = "check" And outputresult.Split("|")(2) > 0 Then
                trdxparam = "+P_CHK_BAT_ID=" + hfChkBatchid.Value + "+P_REP_ACTION_TYPE=N" + "+P_REP_BATCH_ID=" + outputresult.Split("|")(1) + "+P_VIEW_ONLY=N" + "+P_SEL_CHK=" + outputresult.Split("|")(2) + "+P_PRINT_CHECK_STUBS=" + IIf(chkStub.Checked = True, "Y", "N") + "+P_PRINT_ZERO_DOLLAR_FLEX_CHECK=N" + "+P_LOGO_PATH=" & hfLogoPath.Value + "|" + outputresult.Split("|")(3)
                ReportsWSObj.Timeout = "600000"
                retVal = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", repName, trdxparam, "pdf")
                If retVal.Split("|")(0) = "SUCCESS" Then
                    hfParam.Value = retVal.Split("|")(1)
                    ScriptManager.RegisterStartupScript(Me, Page.GetType, "Script", "ShowGeneratedReport();", True)
                    rcbPayBatType.Text = "PROCESSED"
                Else
                    RadAjaxManager.GetCurrent(Me).Alert(retVal.Split("|")(1))
                End If
            ElseIf hfAction.Value = "reprint" And outputresult.Split("|")(2) > 0 Then
                trdxparam = "+P_CHK_BAT_ID=" + hfChkBatchid.Value + "+P_REP_ACTION_TYPE=N" + "+P_REP_BATCH_ID=" + outputresult.Split("|")(1) + "+P_VIEW_ONLY=N" + "+P_SEL_CHK=" + outputresult.Split("|")(2) + "+P_PRINT_CHECK_STUBS=" + IIf(chkStub.Checked = True, "Y", "N") + "+P_PRINT_ZERO_DOLLAR_FLEX_CHECK=N" + "+P_LOGO_PATH=" & hfLogoPath.Value + "|" + outputresult.Split("|")(3)
                ReportsWSObj.Timeout = "600000"
                retVal = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", repName, trdxparam, "pdf")
                If retVal.Split("|")(0) = "SUCCESS" Then
                    hfParam.Value = retVal.Split("|")(1)
                    ScriptManager.RegisterStartupScript(Me, Page.GetType, "Script", "ShowGeneratedReport();", True)
                    rcbPayBatType.Text = "PROCESSED"
                Else
                    RadAjaxManager.GetCurrent(Me).Alert(retVal.Split("|")(1))
                End If
            End If
            btnChkBatch_Click(sender, e)
        End If

    End Sub

    Protected Sub btnPrintCCBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnPrintCCBatch.Click

        Dim PrintMsg, l_PrintBatID As New OracleParameter
        Dim l_Sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd, cmdbatch As New OracleCommand
        Dim getbatch As String = ""
        Dim selchkreg As String = ""
        Dim repName As String
        Dim Parm As String

        If hfChkRegId.Value = "" Then
            hfChkRegId.Value = "NULL"
        End If

        Try
            Dim printccbatch As String = " DECLARE " & _
                                            " p_action       VARCHAR2(10) := '" & hfAction.Value & "'; " & _
                                            " l_view_only      VARCHAR2(1) :=  'N'; " & _
                                            " l_prt_bat_id     NUMBER := 0 ; " & _
                                            " l_chk_bat_id	    NUMBER := " & hfChkBatchid.Value & "; " & _
                                            " l_chk_bat_status    VARCHAR2(10) ; " & _
                                            " l_chk_bat_status_id  NUMBER ; " & _
                                            " l_is_selected      VARCHAR2(10)      :=  ecs_pkg.const_false ; " & _
                                            " l_true_false      VARCHAR2(10)      :=  ecs_pkg.const_false ; " & _
                                                " BEGIN " & _
                                                 " :p_prt_bat_id   :=  NULL ; " & _
                                            " FOR rec IN " & _
                                                " ( " & _
                                                        " SELECT " & _
                                                            " cr.chk_reg_id " & _
                                                            " , cr.bnk_acc_id " & _
                                                            " , cr.amount_chk " & _
                                                            " , cr.chk_status_id " & _
                                                            " , cr.chk_bat_id " & _
                                                            " , (SELECT fid_ssn FROM parties WHERE pty_id = cr.pty_id) fid_ssn " & _
                                                            " , cr.pty_id " & _
                                                            " , cb.chk_bat_status_id " & _
                                                            " , cbs.chk_bat_status " & _
                                                            " , cbt.chk_bat_typ_code " & _
                                                        " FROM " & _
                                                            " check_register cr " & _
                                                            " JOIN check_batches cb       ON (cb.chk_bat_id = cr.chk_bat_id ) " & _
                                                            " JOIN check_batch_status cbs ON (cbs.chk_bat_status_id = cb.chk_bat_status_id ) " & _
                                                            "  JOIN check_batch_types cbt  ON (cbt.chk_bat_typ_id=cb.chk_bat_typ_id )" & _
                                                            " JOIN check_status cs ON ( cr.chk_status_id = cs.chk_status_id ) " & _
                                                        " WHERE " & _
                                                            " ( " & _
                                                            "   ( " & _
                                                            "       p_action = 'check' " & _
                                                            "       AND cr.chk_bat_id = " & hfChkBatchid.Value & _
                                                            "       AND cs.chk_status = 'NEW' " & _
                                                            "   ) " & _
                                                            "   OR " & _
                                                            "   ( " & _
                                                            "       p_action = 'reprint' " & _
                                                            "       AND cr.chk_reg_id IN ( " & hfChkRegId.Value & " ) " & _
                                                            "   ) " & _
                                                            " ) " & _
                                                " ) " & _
                                            " LOOP " & _
                                                        " /* Verify whether if check has a valid payee address, bank address as well as not VOID. */ " & _
                                                        " /* If present, create record into check printing table. */ " & _
                                                        " BEGIN " & _
                                                            " l_true_false := backst_mailroom_pkg.validate_checks ( " & _
                                                                " p_action            => p_action " & _
                                                                " , p_chk_reg_id      => rec.chk_reg_id " & _
                                                                " , p_chk_bat_typ_code => rec.chk_bat_typ_code " & _
                                                                " , p_bnk_acc_id      => rec.bnk_acc_id " & _
                                                                " , p_amount_chk      => rec.amount_chk " & _
                                                                " , p_chk_status_id   => rec.chk_status_id " & _
                                                                " , p_pty_fid_ssn     => rec.fid_ssn " & _
                                                                " , p_pty_id          => rec.pty_id " & _
                                                                " ) ; " & _
                                                        " EXCEPTION " & _
                                                            " WHEN OTHERS THEN " & _
                                                                " :P_MESSAGE := SQLERRM ; " & _
                                                                " ROLLBACK ; " & _
                                                                " RETURN ; " & _
                                                        " END ; " & _
                                                    " IF l_true_false = ecs_pkg.const_true THEN " & _
                                                        " /* Get next check batch print sequence number in order to print the batch items  */ " & _
                                                        " IF l_prt_bat_id = 0 THEN " & _
                                                            " SELECT cla_prt_bat_seq.NEXTVAL INTO l_prt_bat_id FROM DUAL ; " & _
                                                        " END IF ; " & _
                                                    " INSERT INTO  " & _
                                                        " check_batch_print ( " & _
                                                        " prt_bat_id " & _
                                                        " , chk_reg_id " & _
                                                        " ) " & _
                                                    " VALUES ( " & _
                                                        " l_prt_bat_id " & _
                                                        " , rec.chk_reg_id " & _
                                                        " ) ; " & _
                                                  " END IF ; " & _
                                                    " l_is_selected := ecs_pkg.const_true ; " & _
                                                    " l_chk_bat_status := rec.chk_bat_status ; " & _
                                                    " l_chk_bat_status_id :=  rec.chk_bat_status_id ; " & _
                                                    " UPDATE " & _
                                                        " check_register " & _
                                                    " SET " & _
                                                        " chk_status_id = chk_pkg.get_chk_stat_id ('PRINTED') " & _
                                                    " WHERE " & _
                                                        " chk_reg_id = rec.chk_reg_id ; " & _
                                                 " END LOOP ; " & _
                                                " /* Check whether if selected item has VOID and PRINTED checks   */ " & _
                                                    " IF l_prt_bat_id <= 0 THEN " & _
                                                        " IF p_action = 'check' THEN " & _
                                                            " :P_MESSAGE := 'Print only PRINTED checks.' ; " & _
                                                             " RETURN ; " & _
                                                        " ELSIF p_action ='reprint' THEN " & _
                                                            " :P_MESSAGE := 'VOID and PRINTED checks will be re-printed.' ; " & _
                                                             " RETURN ; " & _
                                                        " END IF ; " & _
                                                    " END IF ; " & _
                                                " /* UPDATE the check batch status as PROCESSED IF it is a REISSUE batch.   */ " & _
                                                     " IF p_action = 'check' AND " & _
                                                        " l_chk_bat_status_id IN (chk_pkg.get_chk_bat_stat_id('REISSUE'), " & _
                                                            " chk_pkg.get_chk_bat_stat_id('NEW')) THEN " & _
                                                            " BEGIN " & _
                                                                " UPDATE " & _
                                                                    " check_batches " & _
                                                                " SET " & _
                                                                    " chk_bat_status_id = chk_pkg.get_chk_bat_stat_id('PROCESSED') " & _
                                                                " WHERE " & _
                                                                    " chk_bat_id = l_chk_bat_id " & _
                                                                    " AND chk_bat_status_id IN ( chk_pkg.get_chk_bat_stat_id('REISSUE'), chk_pkg.get_chk_bat_stat_id('NEW')) ; " & _
                                                        " EXCEPTION " & _
                                                                " WHEN OTHERS THEN " & _
                                                                " :P_MESSAGE :='Error while Updating Check Batch ' || SQLERRM ; " & _
                                                                " ROLLBACK ; " & _
                                                                " RETURN ; " & _
                                                                " END; " & _
                                                                    " l_chk_bat_status := 'PROCESSED'; " & _
                                                    " END IF ; " & _
                                                      " :P_MESSAGE := 'SUCCESS' ; " & _
                                                      " :P_PRT_BAT_ID := l_prt_bat_id ; " & _
                                                    " EXCEPTION " & _
                                                    " WHEN OTHERS THEN " & _
                                                    " :P_MESSAGE :=  SQLERRM ; " & _
                                                    " ROLLBACK ; " & _
                                                    " END ; "
            If Not Session("ConnCreatePaymentBatch") Is Nothing Then
                If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                        cmd = New OracleCommand(printccbatch, Session("ConnCreatePaymentBatch"))
                        cmd.Transaction = Session("TransCreatePaymentBatch")
                    Else
                        con.Open()
                        cmd = New OracleCommand(printccbatch, con)
                    End If
                End If
            Else
                con.Open()
                cmd = New OracleCommand(printccbatch, con)
            End If

            cmd.CommandType = Data.CommandType.Text

            l_PrintBatID = New OracleParameter("P_PRT_BAT_ID", OracleType.Char, 500)
            l_PrintBatID.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_PrintBatID)

            PrintMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            PrintMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(PrintMsg)
            cmd.ExecuteNonQuery()
            PrintMsg.Value = PrintMsg.Value.ToString().Trim()
            l_PrintBatID.Value = l_PrintBatID.Value.ToString().Trim()
            If PrintMsg.Value = "SUCCESS" Then
                If Not Session("ConnCreatePaymentBatch") Is Nothing Then
                    If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                        If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                            Session("TransCreatePaymentBatch").commit()
                            Session("ConnCreatePaymentBatch").Close()
                        End If
                    End If
                End If
            Else
                ramPrintChkEOB.Alert(PrintMsg.Value)
            End If

            Dim l_batch_id As String = "select cla_mail_sort_page_seq.nextval from dual"
            cmdbatch = New OracleCommand(l_batch_id, con)
            getbatch = cmdbatch.ExecuteScalar


        Catch ex As Exception
            ramPrintChkEOB.Alert(ex.Message.ToString.Replace("""", "'"))
            If Not Session("ConnCreatePaymentBatch") Is Nothing Then
                If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        Session("TransCreatePaymentBatch").RollBack()
                    End If
                    Session("ConnCreatePaymentBatch").Close()
                End If
            End If
        Finally
            If con.State = ConnectionState.Open Then
                con.Close()
            End If
            cmd.Dispose()
        End Try

        Dim chkBatTypCode As String = hfChkBatType.Value
        If chkBatTypCode = "CC_PAY" Then
            repName = "cc_prov_eob"
        ElseIf chkBatTypCode = "PITNEY" Then
            repName = "check"
        Else
            repName = "check"
        End If

        If PrintMsg.Value = "SUCCESS" Then
            Dim wsBackStage As New wsBackStage
            Dim retVal As String
            If hfAction.Value = "check" And l_PrintBatID.Value > 0 Then
                Parm = "+P_CHK_BAT_ID=" + hfChkBatchid.Value + "+P_REP_ACTION_TYPE=N" + "+P_REP_BATCH_ID=" + getbatch + "+P_VIEW_ONLY=N" + "+P_SEL_CHK=" + l_PrintBatID.Value + "+P_PRINT_CHECK_STUBS=" + IIf(chkStub.Checked = True, "Y", "N") + "+P_PRINT_ZERO_DOLLAR_FLEX_CHECK=N"
                retVal = wsBackStage.GetReportFileName(repName, "PDF", Parm)
                If retVal.Split("|")(0) = "SUCCESS" Then
                    hfParam.Value = retVal.Split("|")(1)
                Else
                    RadAjaxManager.GetCurrent(Me).Alert(retVal.Split("|")(0))
                End If
                ScriptManager.RegisterStartupScript(Me, Page.GetType, "Script", "ShowGeneratedReport();", True)
                'TryCast(rdfCheckBatDtls.Items(0).FindControl("rtbChkStatus"), RadTextBox).Text = "PROCESSED"
                rcbPayBatType.Text = "PROCESSED"
            ElseIf hfAction.Value = "reprint" And l_PrintBatID.Value > 0 Then
                Parm = "+P_CHK_BAT_ID=" + hfChkBatchid.Value + "+P_REP_ACTION_TYPE=N" + "+P_REP_BATCH_ID=" + getbatch + "+P_VIEW_ONLY=N" + "+P_SEL_CHK=" + l_PrintBatID.Value + "+P_PRINT_CHECK_STUBS=" + IIf(chkStub.Checked = True, "Y", "N") + "+P_PRINT_ZERO_DOLLAR_FLEX_CHECK=N"
                retVal = wsBackStage.GetReportFileName(repName, "PDF", Parm)
                If retVal.Split("|")(0) = "SUCCESS" Then
                    hfParam.Value = retVal.Split("|")(1)
                Else
                    RadAjaxManager.GetCurrent(Me).Alert(retVal.Split("|")(0))
                End If
                ScriptManager.RegisterStartupScript(Me, Page.GetType, "Script", "ShowGeneratedReport();", True)
                'TryCast(rdfCheckBatDtls.Items(0).FindControl("rtbChkStatus"), RadTextBox).Text = "PROCESSED"
                rcbPayBatType.Text = "PROCESSED"
            End If
            btnChkBatch_Click(sender, e)
        End If
    End Sub

    Protected Sub rbPostvePay_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPostvePay.Click
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(Session("userName"), Session("login_pwd"), Session("login_db")))
        Dim daPostivePayQuery As New OracleDataAdapter
        Dim dsPostivePayQuery As New Data.DataSet

        Try
            'con.Open()
            Dim PostivePayQuery As String = "SELECT " & _
                                                    "  ' '" & _
                                                    " || RPAD(ba.bnk_acc_num, 15)" & _
                                                    " || TO_CHAR(cr.chk_date, 'MM/DD/RRRR')" & _
                                                    " || LPAD(cr.chk_number, 10) " & _
                                                    " || TO_CHAR(cr.amount_chk, '999999999.99') " & _
                                                    " || RPAD(' ', 20) l_text " & _
                                                    " , cr.chk_number chk_number" & _
                                                    " , cr.chk_date chk_date " & _
                                        " FROM      " & _
                                                    " check_batches cb " & _
                                                    " , check_register cr " & _
                                                    " , bank_accounts ba " & _
                                        " WHERE     " & _
                                                    " cb.chk_bat_id = " & hfChkBatchid.Value & "" & _
                                                    " AND cr.chk_bat_id = cb.chk_bat_id " & _
                                                    " AND ba.bnk_acc_id = cr.bnk_acc_id " & _
                                                    " AND ba.bnk_acc_code = 'ISAS-1' " & _
                                        " UNION ALL " & _
                                           " SELECT " & _
                                                    " 'V'" & _
                                                    " || RPAD(ba.bnk_acc_num, 15)" & _
                                                    " || TO_CHAR(vcr.chk_date, 'MM/DD/RRRR')" & _
                                                    " || LPAD(vcr.chk_number, 10)" & _
                                                    " || TO_CHAR(vcr.amount_void, '999999999.99') " & _
                                                    " || RPAD(' ', 20) l_text " & _
                                                    " , cr.chk_number chk_number " & _
                                                    " , vcr.chk_date chk_date" & _
                                            " FROM  " & _
                                                    " check_batches cb  " & _
                                                    " , check_register cr " & _
                                                    " , bank_accounts ba " & _
                                                    " , check_register vcr " & _
                                            " WHERE " & _
                                                    " cb.chk_bat_id = " & hfChkBatchid.Value & "" & _
                                                    " AND cr.chk_bat_id = cb.chk_bat_id " & _
                                                    " AND vcr.chk_reg_id = cr.voided_chk_reg_id " & _
                                                    " AND ba.bnk_acc_id = cr.bnk_acc_id " & _
                                                    " AND ba.bnk_acc_code = 'ISAS-1'" & _
                                         " ORDER BY " & _
                                                    " 2, 3 desc "

            If Not Session("ConnCreatePaymentBatch") Is Nothing Then
                If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                        cmd = New OracleCommand(PostivePayQuery, Session("ConnCreatePaymentBatch"))
                        cmd.Transaction = Session("TransCreatePaymentBatch")
                    Else
                        con.Open()
                        cmd = New OracleCommand(PostivePayQuery, con)
                    End If
                End If
            Else
                con.Open()
                cmd = New OracleCommand(PostivePayQuery, con)
            End If
            daPostivePayQuery.SelectCommand = cmd
            daPostivePayQuery.Fill(dsPostivePayQuery)
            If dsPostivePayQuery.Tables(0).Rows.Count > 0 Then
                rgPositivePay.DataSource = dsPostivePayQuery
                rgPositivePay.DataBind()
                rgPositivePay.MasterTableView.ExportToExcel()
            Else
                rgPositivePay.DataSource = String.Empty
                rgPositivePay.DataBind()
                rgPositivePay.MasterTableView.ExportToExcel()
            End If

        Catch ex As Exception
            ramPrintChkEOB.Alert(ex.Message.ToString.Replace("""", "'"))
            If Not Session("ConnCreatePaymentBatch") Is Nothing Then
                If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        Session("TransCreatePaymentBatch").RollBack()
                    End If
                    Session("ConnCreatePaymentBatch").Close()
                End If
            End If
        Finally
            If con.State = ConnectionState.Open Then
                con.Close()
            End If
            daPostivePayQuery.Dispose()
        End Try

    End Sub

    Protected Sub rgChkBatDtls_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgChkBatDtls.ItemCommand

        'If e.CommandName = "Page" Then
        '    If TryCast(DirectCast(rgChkBatDtls.MasterTableView.GetItems(GridItemType.Header)(0), GridHeaderItem).FindControl("SelSelectCheckBox"), CheckBox).Checked = True Then
        '        getSelAll = True
        '    Else
        '        getSelAll = False
        '    End If
        'End If

        'If e.CommandName = "ChangePageSize" Then
        '    chkRegRebind()
        'End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                chkRegRebind()
                chkRegKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("chk_reg_id").ToString
            End If
        End If

        If e.CommandName = "Page" Or e.CommandName = "Sort" Then
            chkRegRebind()
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            chkRegKey = ""
        End If

        If e.CommandName = "Update" Then
            Dim rtbMemo As String = TryCast(e.Item.FindControl("rtbMemo"), RadTextBox).Text
            Dim chk_reg_id As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("chk_reg_id").ToString
            Update_chk_reg(chk_reg_id, rtbMemo)
        End If
    End Sub

    Protected Sub rgChkBatDtls_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgChkBatDtls.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgChkBatDtls.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbMemo As RadTextBox = TryCast(edititem("memo").FindControl("rtbMemo"), RadTextBox)
                rtbMemo.Focus()


                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 101
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 102
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            'If Not e.Item.IsInEditMode Then
            '    If getSelAll = True Then
            '        e.Item.Selected = True
            '        TryCast(e.Item.FindControl("SelSelectCheckBox"), CheckBox).Checked = True
            '    End If
            'End If
        End If

        If TypeOf e.Item Is GridPagerItem Then
            Dim dataItem As GridPagerItem = TryCast(e.Item, GridPagerItem)
            rntbCheckCnt.Text = dataItem.Paging.DataSourceCount.ToString
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditChkDet").Controls(0), ImageButton)
            If rgChkBatDtls.EditIndexes.Count > 0 Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                End If
            End If
            rntbBatTotal.Text = DataBinder.Eval(e.Item.DataItem, "TotalAmount").ToString
        End If

    End Sub

    Protected Sub rgChkBatDtls_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgChkBatDtls.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgChkBatDtls_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgChkBatDtls.PreRender
        If rgChkBatDtls.Items.Count = 0 Then
            rntbBatTotal.Text = ".00"
        End If

        If chkRegKey <> "" Then
            If rgChkBatDtls.MasterTableView.FindItemByKeyValue("chk_reg_id", Convert.ToDecimal(chkRegKey)) IsNot Nothing Then
                rgChkBatDtls.MasterTableView.FindItemByKeyValue("chk_reg_id", Convert.ToDecimal(chkRegKey)).Selected = True
            End If
        End If
    End Sub

    Protected Sub rgEOB_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEOB.ItemCommand
        'To hide & show Filter
        Dim cmdItem As GridCommandItem = DirectCast(rgEOB.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgEOB.AllowFilteringByColumn = True
            ClearFilterExpression(rgEOB)
            rgEOB.Rebind()
            TryCast(rgEOB.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgEOB.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEOB.AllowFilteringByColumn = False
            rgEOB.Rebind()
            TryCast(rgEOB.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgEOB.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgEOB)
            rgEOB.Rebind()
            rgEOB.AllowFilteringByColumn = True
        End If

        'If e.CommandName = "Page" Then
        '    If TryCast(DirectCast(rgChkBatDtls.MasterTableView.GetItems(GridItemType.Header)(0), GridHeaderItem).FindControl("SelSelectCheckBox"), CheckBox).Checked = True Then
        '        getEOBSelAll = True
        '    Else
        '        getEOBSelAll = False
        '    End If
        'End If

        'If e.CommandName = "ChangePageSize" Then
        '    rgEOB.Rebind()
        'End If
    End Sub

    Protected Sub rgEOB_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEOB.ItemDataBound
        'If TypeOf e.Item Is GridDataItem Then
        '    If Not e.Item.IsInEditMode Then
        '        If getSelAll = True Then
        '            e.Item.Selected = True
        '            TryCast(e.Item.FindControl("SelSelectCheckBox"), CheckBox).Checked = True
        '        End If
        '    End If
        'End If

    End Sub

    Protected Sub rgEOB_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEOB.PreRender

        rntbEOBCnt.Text = rgEOB.MasterTableView.Items.Count '' To get count in EOB Count TextBox

        'To Hide/Show filter
        If rgEOB.AllowFilteringByColumn Then
            TryCast(rgEOB.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEOB.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEOB.AllowFilteringByColumn Then
            TryCast(rgEOB.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEOB.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEOB.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    ''Changed by Saranya. A on 05-Dec-2019 for MemberID changes
    <WebMethod(EnableSession:=True)> _
    Public Shared Function getClaimDetails(ByVal chk_reg_id As String) As Generic.List(Of ClaimDetails)
        Dim l_connString As New ConnString
        Dim consch As New OracleConnection
        consch.ConnectionString = l_connString.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdsch As New OracleCommand
        Dim query As String = String.Empty
        Dim daClmDtl As New OracleDataAdapter
        Dim dsClmDtl As New DataSet()
        Dim ClaimDetails As New System.Collections.Generic.List(Of ClaimDetails)
        Dim l_clm_det As New ClaimDetails
        Try
            query = " SELECT " &
                             " crpd.chk_reg_id " &
                             " , ch.claim_ref " &
                             " , cd.amount_paid " &
                             " , p.fid_ssn  " &
                             " , p.member_id  " &
                             " , p.name	" &
                             " , p.first_name	" &
                      " FROM " &
                             " check_reg_payment_details crpd " &
                             " JOIN claim_details cd ON (cd.clm_det_id =crpd.clm_det_id) " &
                             " JOIN claim_hdrs ch ON (ch.clm_hdr_id =cd.clm_hdr_id) " &
                             " LEFT JOIN parties p on (p.pty_id=cd.insured_pty_id) " &
                    " WHERE " &
                             " crpd.chk_reg_id =  " & chk_reg_id

            If Not HttpContext.Current.Session("ConnCreatePaymentBatch") Is Nothing Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                        cmdsch = New OracleCommand(query, HttpContext.Current.Session("ConnCreatePaymentBatch"))
                        cmdsch.Transaction = HttpContext.Current.Session("TransCreatePaymentBatch")
                    Else
                        consch.Open()
                        cmdsch = New OracleCommand(query, consch)
                    End If
                End If
            Else
                consch.Open()
                cmdsch = New OracleCommand(query, consch)
            End If

            daClmDtl.SelectCommand = cmdsch
            daClmDtl.Fill(dsClmDtl)

            For Each drClmDtl As DataRow In dsClmDtl.Tables(0).Rows
                l_clm_det = New ClaimDetails
                l_clm_det.ChkRegId = drClmDtl("chk_reg_id").ToString
                l_clm_det.ClaimRef = drClmDtl("claim_ref").ToString
                l_clm_det.AmountPaid = String.Format("{0:n}", drClmDtl("amount_paid"))
                l_clm_det.FidSSN = drClmDtl("fid_ssn").ToString
                l_clm_det.MemberID = drClmDtl("member_id").ToString
                l_clm_det.Name = drClmDtl("name").ToString
                l_clm_det.FirstName = drClmDtl("first_name").ToString
                l_clm_det.ErrMsg = "SUCCESS"
                ClaimDetails.Add(l_clm_det)
            Next

            If ClaimDetails.Count = 0 Then
                l_clm_det = New ClaimDetails
                l_clm_det.ErrMsg = "NO RECORD"
                ClaimDetails.Add(l_clm_det)
            End If

        Catch ex As Exception
            l_clm_det = New ClaimDetails
            l_clm_det.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ClaimDetails.Add(l_clm_det)
            If Not HttpContext.Current.Session("ConnCreatePaymentBatch") Is Nothing Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Not HttpContext.Current.Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        HttpContext.Current.Session("TransCreatePaymentBatch").RollBack()
                    End If
                    HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
                End If
            End If
        Finally
            cmdsch.Dispose()
            If consch.State = ConnectionState.Open Then
                consch.Close()
            End If
        End Try
        Return ClaimDetails
    End Function

    '' Added by Anandhi on 01-Oct-2015
    '' _MemberID added by Saranya. A on 05-Dec-2019
    Public Class ClaimDetails
        Private _chk_reg_id As String
        Private _claim_ref As String
        Private _amount_paid As String
        Private _fid_ssn As String
        Private _MemberID As String
        Private _name As String
        Private _first_name As String
        Private _errMsg As String

        Public Property ChkRegId() As String
            Get
                Return Me._chk_reg_id
            End Get
            Set(ByVal value As String)
                If Me._chk_reg_id <> value Then
                    Me._chk_reg_id = value
                End If
            End Set
        End Property

        Public Property ClaimRef() As String
            Get
                Return Me._claim_ref
            End Get
            Set(ByVal value As String)
                If Me._claim_ref <> value Then
                    Me._claim_ref = value
                End If
            End Set
        End Property

        Public Property AmountPaid() As String
            Get
                Return Me._amount_paid
            End Get
            Set(ByVal value As String)
                If Me._amount_paid <> value Then
                    Me._amount_paid = value
                End If
            End Set
        End Property

        Public Property FidSSN() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If (Me._fid_ssn <> value) Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property

        ''_MemberID added by Saranya. A on 05-Dec-2019
        Public Property MemberID() As String
            Get
                Return Me._MemberID
            End Get
            Set(ByVal value As String)
                If (Me._MemberID <> value) Then
                    Me._MemberID = value
                End If
            End Set
        End Property

        Public Property Name() As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If (Me._name <> value) Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property FirstName() As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If (Me._first_name <> value) Then
                    Me._first_name = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Protected Sub sdsChkBatchDetails_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.SqlDataSourceSelectingEventArgs) Handles sdsChkBatchDetails.Selecting
        If Not Session("ConnCreatePaymentBatch") Is Nothing Then
            If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                    e.Command.Connection = Session("ConnCreatePaymentBatch")
                    e.Command.Transaction = Session("TransCreatePaymentBatch")
                Else
                    e.Command.Connection = con
                End If
            End If
        Else
            e.Command.Connection = con
        End If
    End Sub

    'Protected Sub sdsChkBatc_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.SqlDataSourceSelectingEventArgs) Handles sdsChkBatc.Selecting
    '    If Not Session("ConnCreatePaymentBatch") Is Nothing Then
    '        If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
    '            If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
    '                e.Command.Connection = Session("ConnCreatePaymentBatch")
    '                e.Command.Transaction = Session("TransCreatePaymentBatch")
    '            Else
    '                e.Command.Connection = con
    '            End If
    '        End If
    '    Else
    '        e.Command.Connection = con
    '    End If
    'End Sub

    Protected Sub sdsEOBBatchList_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.SqlDataSourceSelectingEventArgs) Handles sdsEOBBatchList.Selecting
        If Not Session("ConnCreatePaymentBatch") Is Nothing Then
            If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                    e.Command.Connection = Session("ConnCreatePaymentBatch")
                    e.Command.Transaction = Session("TransCreatePaymentBatch")
                Else
                    e.Command.Connection = con
                End If
            End If
        Else
            e.Command.Connection = con
        End If
    End Sub

    Protected Sub sdsEDIBrkUp_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.SqlDataSourceSelectingEventArgs) Handles sdsEDIBrkUp.Selecting
        If Not Session("ConnCreatePaymentBatch") Is Nothing Then
            If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                    e.Command.Connection = Session("ConnCreatePaymentBatch")
                    e.Command.Transaction = Session("TransCreatePaymentBatch")
                Else
                    e.Command.Connection = con
                End If
            End If
        Else
            e.Command.Connection = con
        End If
    End Sub

    'Protected Sub btnSelAll_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSelAll.Click
    '    getSelAll = True
    '    rgChkBatDtls.AllowPaging = False
    '    chkRegRebind()
    '    hfPrintAllChecks.Value = "Yes"
    'End Sub

    'Protected Sub btnSelEOB_Click(sender As Object, e As System.EventArgs) Handles btnSelEOB.Click
    '    getSelAll = True
    '    rgChkBatDtls.AllowPaging = False
    '    chkRegRebind()
    '    hfPrintAllEOB.Value = "Yes"
    'End Sub


    Protected Sub BindBatch()
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_sqlconnstr As New ConnString
        Dim dtBatch As New DataTable
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Try
            Dim Query As String = " SELECT " & _
                               "  chk_bat_id " & _
                               "  , batch_name " & _
                               "  , TO_CHAR(batch_date,'MM-DD-YYYY')              batch_date " & _
                               " , TO_CHAR(process_through_date,'MM-DD-YYYY')    process_through_date " & _
                               "  , recipient_type " & _
                               "  , chk_bat_typ_code " & _
                               "  , creation_date " & _
                               "  , created_by " & _
                               "  , chk_bat_status " & _
                               "  , mailed_flag " & _
                               "  , description " & _
                               "  , CASE  " & _
                                  "   WHEN INSTR(Description, ',  ') = 0 THEN " & _
                                                " Description " & _
                                    " ELSE " & _
                                               "  NULL " & _
                               "  END          Description " & _
                               "  , CASE  " & _
                                  "   WHEN INSTR(print_method, ',') = 0 THEN " & _
                                                " print_method " & _
                                    " ELSE " & _
                                               "  NULL " & _
                               "  END          print_method " & _
                       "  FROM " & _
                            " (SELECT " & _
                                   "  cb.chk_bat_id " & _
                                   "  , cb.batch_name " & _
                                   "  , cb.batch_date " & _
                                   "  , cb.process_through_date " & _
                                   "  , cb.recipient_type " & _
                                   "  , cbs.chk_bat_status " & _
                                   "  , cbt.chk_bat_typ_code " & _
                                   "  , cb.creation_date " & _
                                   "  , cb.created_by " & _
                                   "  , cb.mailed_flag " & _
                                   "  , ( " & _
                                       "  SELECT  " & _
                                           "  LISTAGG (pay_bat_tmp_code || ' - ' || pay_bat_tmp_desc, ',') WITHIN GROUP (ORDER BY pay_bat_id) pay_desc " & _
                                        " FROM  " & _
                                            " check_payment_batch_view  " & _
                                        " WHERE " & _
                                            " chk_bat_id = cb.chk_bat_id " & _
                                   "  )   Description " & _
                                   "  , ( " & _
                                       "  SELECT  " & _
                                         "    LISTAGG (print_method , ', ') WITHIN GROUP (ORDER BY pay_bat_id) print_med " & _
                                      "   FROM  " & _
                                          "   check_payment_batch_view  " & _
                                       "  WHERE  " & _
                                          "   chk_bat_id = cb.chk_bat_id " & _
                                   "  )   print_method " & _
                      "   FROM " & _
                              "   check_batches cb " & _
                              "   JOIN check_batch_status cbs ON (cbs.chk_bat_status_id=cb.chk_bat_status_id ) " & _
                              "   JOIN check_batch_types cbt  ON (cbt.chk_bat_typ_id=cb.chk_bat_typ_id ) " & _
                       "  WHERE  " & _
                               "  cb.chk_bat_id = " & hfChkBatchid.Value & _
                      "   )"

            If Not HttpContext.Current.Session("ConnCreatePaymentBatch") Is Nothing Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                        cmd = New OracleCommand(Query, HttpContext.Current.Session("ConnCreatePaymentBatch"))
                        cmd.Transaction = HttpContext.Current.Session("TransCreatePaymentBatch")
                    Else
                        con.Open()
                        cmd = con.CreateCommand
                    End If
                End If
            Else
                con.Open()
                cmd = con.CreateCommand
            End If

            cmd.CommandText = Query
            dtBatch.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
            cmd.ExecuteReader()
            If dtBatch.Rows.Count > 0 Then
                rtbEditBatch.Text = dtBatch.Rows(0)("chk_bat_id").ToString
                rtbEditBatName.Text = dtBatch.Rows(0)("batch_name").ToString
                rdpBatDate.Text = dtBatch.Rows(0)("batch_date").ToString
                rtbBatType.Text = dtBatch.Rows(0)("chk_bat_typ_code").ToString
                rtbRecpType.Text = dtBatch.Rows(0)("recipient_type").ToString
                If rcbPayBatType.Items.Count = 0 Then
                    rcbPayBatType.DataBind()
                End If
                rcbPayBatType.FindItemByText(dtBatch.Rows(0)("chk_bat_status").ToString).Selected = True
                rtbProcThrDate.Text = dtBatch.Rows(0)("process_through_date").ToString
                rtbEditTemp.Text = dtBatch.Rows(0)("description").ToString
                rtbPrntMthd.Text = dtBatch.Rows(0)("print_method").ToString
                If dtBatch.Rows(0)("mailed_flag").ToString = "Y" Then
                    chkEditMail.Checked = True
                Else
                    chkEditMail.Checked = False
                End If
            Else
                rtbEditBatch.Text = ""
                rtbEditBatName.Text = ""
                rdpBatDate.Text = ""
                rtbBatType.Text = ""
                rtbRecpType.Text = ""
                rcbPayBatType.Text = ""
                rcbPayBatType.SelectedValue = ""
                rtbProcThrDate.Text = ""
                rtbEditTemp.Text = ""
                rtbPrntMthd.Text = ""
                chkEditMail.Checked = False
            End If

            If (dtBatch.Rows(0)("chk_bat_status").ToString = "NEW" And l_count > 0) Then
                rcbPayBatType.Enabled = True
                imgbtnSave.Visible = True
                imgbtnCancel.Visible = True
            Else
                rcbPayBatType.Enabled = False
                imgbtnSave.Visible = False
                imgbtnCancel.Visible = False
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            If Not Session("ConnCreatePaymentBatch") Is Nothing Then
                If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        Session("TransCreatePaymentBatch").RollBack()
                    End If
                    Session("ConnCreatePaymentBatch").Close()
                End If
            End If
        Finally
            If con.State = ConnectionState.Open Then
                con.Close()
            End If
            cmd.Dispose()
        End Try


    End Sub

    Protected Sub imgbtnSave_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs) Handles imgbtnSave.Click
        Dim con As New OracleConnection
        Dim l_sqlconnstr As New ConnString
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Try
            con.Open()
            cmd = New OracleCommand("UPDATE check_batches SET chk_bat_status_id='" & rcbPayBatType.SelectedValue & "' WHERE chk_bat_id='" & rtbEditBatch.Text & "'", con)
            cmd.ExecuteNonQuery()
            con.Close()
            If rcbPayBatType.Text = "NEW" Then
                rcbPayBatType.Enabled = True
                imgbtnSave.Visible = True
                imgbtnCancel.Visible = True
            Else
                rcbPayBatType.Enabled = False
                imgbtnSave.Visible = False
                imgbtnCancel.Visible = False
            End If
        Catch ex As Exception
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub imgbtnCancel_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs) Handles imgbtnCancel.Click
        BindBatch()
    End Sub

    'Protected Sub btnSelAllEOB_Click(sender As Object, e As System.EventArgs) Handles btnSelAllEOB.Click
    '    getSelAll = True
    '    rgEOB.AllowPaging = False
    '    rgEOB.Rebind()
    '    hfPrintEOB.Value = "Yes"
    'End Sub

    Protected Sub sdsCheckBatchStatus_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.SqlDataSourceSelectingEventArgs) Handles sdsCheckBatchStatus.Selecting
        If Not Session("ConnCreatePaymentBatch") Is Nothing Then
            If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                    e.Command.Connection = Session("ConnCreatePaymentBatch")
                    e.Command.Transaction = Session("TransCreatePaymentBatch")
                Else
                    e.Command.Connection = con
                End If
            End If
        Else
            e.Command.Connection = con
        End If
    End Sub
    '' Added by sathish kumar S R 05-sep-2020 for Telerik report conversion for - Check report
    Public Function PrintCheck() As String
        Dim l_sqlconnstr As New ConnString
        Dim getbatch As String = ""
        Dim l_query As String = ""
        Dim PrintBatMsg, l_PrtBatId As New OracleParameter
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd, cmdbatch, cmdchkreg As New OracleCommand
        Dim SelChkRegId As String = ""
        Dim l_selectedchkregid As String = ""
        Dim result As String = ""

        Try
            Dim printbatch As String = " DECLARE " &
                                            " p_action          VARCHAR2(10) := '" & hfAction.Value & "'; " &
                                            " l_view_only       VARCHAR2(1) :=  'N'; " &
                                            " l_prt_bat_id      NUMBER :=  0 ; " &
                                            " l_chk_bat_id	    NUMBER := " & hfChkBatchid.Value & "; " &
                                            " l_chk_bat_status    VARCHAR2(10) ; " &
                                            " l_chk_bat_status_id  NUMBER ; " &
                                            " l_is_selected      VARCHAR2(10)      :=  ecs_pkg.const_false ; " &
                                            " l_true_false      VARCHAR2(10)      :=  ecs_pkg.const_false ; " &
                                                " BEGIN " &
                                                         " :p_prt_bat_id   :=  NULL ; " &
                                            " FOR rec IN " &
                                                " ( " &
                                                        " SELECT " &
                                                            " cr.chk_reg_id " &
                                                            " , cr.bnk_acc_id " &
                                                            " , cr.amount_chk " &
                                                            " , cr.chk_status_id " &
                                                            " , (SELECT fid_ssn FROM parties WHERE pty_id = cr.pty_id) fid_ssn " &
                                                            " , cr.pty_id " &
                                                            " , cb.chk_bat_status_id " &
                                                            " , cbs.chk_bat_status " &
                                                            " , cbt.chk_bat_typ_code " &
                                                        " FROM " &
                                                            " check_register cr " &
                                                            " JOIN check_batches cb       ON (cb.chk_bat_id = cr.chk_bat_id ) " &
                                                            " JOIN check_batch_status cbs ON (cbs.chk_bat_status_id = cb.chk_bat_status_id ) " &
                                                            "  JOIN check_batch_types cbt  ON (cbt.chk_bat_typ_id=cb.chk_bat_typ_id )" &
                                                            " JOIN check_status cs ON ( cr.chk_status_id = cs.chk_status_id ) " &
                                                        " WHERE " &
                                                            " ( " &
                                                            "   ( " &
                                                            "       p_action = 'check' " &
                                                            "       AND cr.chk_bat_id = " & hfChkBatchid.Value &
                                                            "       AND cs.chk_status = 'NEW' " &
                                                            "   ) " &
                                                            "   OR " &
                                                            "   ( " &
                                                            "       p_action = 'reprint' " &
                                                            "       AND cr.chk_reg_id IN ( " & hfChkRegId.Value & " ) " &
                                                            "   ) " &
                                                            " ) " &
                                                " ) " &
                                            " LOOP " &
                                                        " /* Verify whether if check has a valid payee address, bank address as well as not VOID. */ " &
                                                        " /* If present, create record into check printing table. */ " &
                                                        " BEGIN " &
                                                            " l_true_false := backst_mailroom_pkg.validate_checks ( " &
                                                                " p_action            => p_action " &
                                                                " , p_chk_reg_id      => rec.chk_reg_id " &
                                                                " , p_chk_bat_typ_code => rec.chk_bat_typ_code " &
                                                                " , p_bnk_acc_id      => rec.bnk_acc_id " &
                                                                " , p_amount_chk      => rec.amount_chk " &
                                                                " , p_chk_status_id   => rec.chk_status_id " &
                                                                " , p_pty_fid_ssn     => rec.fid_ssn " &
                                                                " , p_pty_id          => rec.pty_id " &
                                                                " ) ; " &
                                                        " EXCEPTION " &
                                                            " WHEN OTHERS THEN " &
                                                            "   :P_MESSAGE := SQLERRM ;" &
                                                            " ROLLBACK ; " &
                                                            " RETURN ; " &
                                                        " END ; " &
                                                    " IF l_true_false = ecs_pkg.const_true THEN " &
                                                        " /* Get next check batch print sequence number in order to print the batch items  */ " &
                                                        " IF l_prt_bat_id = 0 THEN " &
                                                            " SELECT cla_prt_bat_seq.NEXTVAL INTO l_prt_bat_id FROM DUAL ; " &
                                                        " END IF ; " &
                                                            " INSERT INTO  " &
                                                                    " check_batch_print ( " &
                                                                    " prt_bat_id " &
                                                                    " , chk_reg_id " &
                                                                    " ) " &
                                                            " VALUES ( " &
                                                                    " l_prt_bat_id " &
                                                                    " , rec.chk_reg_id " &
                                                                    " ) ; " &
                                                  " END IF ; " &
                                                    " l_is_selected := ecs_pkg.const_true ; " &
                                                    " l_chk_bat_status_id :=  rec.chk_bat_status_id ; " &
                                                    " l_chk_bat_status := rec.chk_bat_status ; " &
                                            " END LOOP ; " &
                                                " /* Check whether if selected item has VOID and PRINTED checks   */ " &
                                                    " IF l_prt_bat_id <= 0 THEN " &
                                                        " IF p_action = 'check' THEN " &
                                                            " :P_MESSAGE := ' VOID and PRINTED checks will be re-printed .' ; " &
                                                              " RETURN ; " &
                                                        " ELSIF p_action ='reprint' THEN " &
                                                              " :P_MESSAGE := ' Print only PRINTED checks.' ; " &
                                                              " RETURN ; " &
                                                        " END IF ; " &
                                                    " END IF ; " &
                                                        " /* Check number has already been assigned in the CREATE_CHK_BATCH form */ " &
                                                        " /* Generate the check number before pritn the  checks */ " &
                                                        " /* Uncommentd the following block */ " &
                                                        " /* Generate check_number */ " &
                                                    " IF p_action = 'check'  AND l_prt_bat_id > 0 THEN " &
                                                        " BEGIN " &
                                                            " chk_pkg.chk_num_issue(  p_chk_bat_id =>  l_chk_bat_id " &
                                                                " , p_prt_bat_id =>  l_prt_bat_id) ; " &
                                                            " EXCEPTION " &
                                                            " WHEN OTHERS THEN " &
                                                            " :P_MESSAGE := 'CHK_NUM_ISSUE err=' || sqlerrm ; " &
                                                            " ROLLBACK ; " &
                                                            " RETURN ; " &
                                                        " END ; " &
                                                    " END IF ; " &
                                                " /* UPDATE the check batch status as PROCESSED IF it is a REISSUE batch.   */ " &
                                                     " IF p_action = 'check' AND " &
                                                        " l_chk_bat_status_id IN (chk_pkg.get_chk_bat_stat_id('REISSUE'), chk_pkg.get_chk_bat_stat_id('NEW')) THEN " &
                                                            " BEGIN " &
                                                                " UPDATE " &
                                                                    " check_batches " &
                                                                " SET " &
                                                                    " chk_bat_status_id = chk_pkg.get_chk_bat_stat_id('PROCESSED') " &
                                                                " WHERE " &
                                                                    " chk_bat_id = l_chk_bat_id " &
                                                                    " AND chk_bat_status_id IN ( chk_pkg.get_chk_bat_stat_id('REISSUE'), chk_pkg.get_chk_bat_stat_id('NEW')) ; " &
                                                        " EXCEPTION " &
                                                                " WHEN OTHERS THEN " &
                                                                " :P_MESSAGE :='UPDATE check_batches err=' || SQLERRM ; " &
                                                                " ROLLBACK ; " &
                                                                " RETURN ; " &
                                                            " END; " &
                                                                    " l_chk_bat_status := 'PROCESSED'; " &
                                                    " END IF ; " &
                                                      " :P_MESSAGE := 'SUCCESS' ; " &
                                                      " :P_PRT_BAT_ID := l_prt_bat_id ; " &
                                                    " EXCEPTION " &
                                                    " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := 'Error in print_batch==' || SQLERRM ; " &
                                                    " ROLLBACK ; " &
                                                    " END; "
            If Not Session("ConnCreatePaymentBatch") Is Nothing Then
                If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                        cmd = New OracleCommand(printbatch, Session("ConnCreatePaymentBatch"))
                        cmd.Transaction = Session("TransCreatePaymentBatch")
                    Else
                        con.Open()
                        cmd = New OracleCommand(printbatch, con)
                    End If
                End If
            Else
                con.Open()
                cmd = New OracleCommand(printbatch, con)
            End If

            cmd.CommandType = Data.CommandType.Text

            l_PrtBatId = New OracleParameter("P_PRT_BAT_ID", OracleType.Number, 10)
            l_PrtBatId.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_PrtBatId)

            PrintBatMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            PrintBatMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(PrintBatMsg)
            cmd.ExecuteNonQuery()
            PrintBatMsg.Value = PrintBatMsg.Value.ToString().Trim()
            If PrintBatMsg.Value = "SUCCESS" Then
                SelChkRegId = l_PrtBatId.Value
                If Not Session("ConnCreatePaymentBatch") Is Nothing Then
                    If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                        If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                            Session("TransCreatePaymentBatch").commit()
                            Session("ConnCreatePaymentBatch").Close()
                        End If
                    End If
                End If
            Else
                ramPrintChkEOB.Alert(PrintBatMsg.Value)
            End If

            Dim l_batch_id As String = "select cla_mail_sort_page_seq.nextval from dual"
            If con.State = ConnectionState.Closed Then
                con.Open()
            End If
            cmdbatch = New OracleCommand(l_batch_id, con)
            getbatch = cmdbatch.ExecuteScalar
            ' added by sathish kumar S R 08-oct-2020 for Check Report 
            Dim query As String = "select telerik_rep_pkg.check_rep_chk_reg(:P_CHK_BAT_ID, :P_SEL_CHK) from dual"
            If con.State = ConnectionState.Closed Then
                con.Open()
            End If
            cmdchkreg = New OracleCommand(query, con)
            cmdchkreg.Parameters.Add("P_CHK_BAT_ID", OracleType.Int32).Value = hfChkBatchid.Value
            cmdchkreg.Parameters.Add("P_SEL_CHK", OracleType.Int32).Value = l_PrtBatId.Value
            l_selectedchkregid = cmdchkreg.ExecuteScalar

        Catch ex As Exception
            ramPrintChkEOB.Alert(ex.Message.ToString.Replace("""", " '"))
            If Not Session("ConnCreatePaymentBatch") Is Nothing Then
                If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        Session("TransCreatePaymentBatch").RollBack()
                    End If
                    Session("ConnCreatePaymentBatch").Close()
                End If
            End If
        Finally
            If con.State = ConnectionState.Open Then
                con.Close()
            End If
            cmd.Dispose()
        End Try
        result = PrintBatMsg.Value + "|" + getbatch + "|" + l_PrtBatId.Value.ToString + "|" + l_selectedchkregid
        Return result
    End Function
End Class
