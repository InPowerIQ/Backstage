'========================================================================================================================
''Purpose : To Print checks and EOB's

''  Who                     When            What
''--------------        ------------      ----------------------
'' Shahithya,Anandhi     01-Sep-15          Initial
'' Uma                   28-Jan-16          Reports implementation, implemented validations for hiding buttons & revisit 
'' Freeda                16-sep-2016        To add StyleSheet
'' Nandhinidevi          19-oct-2016        Added Ajax Loading Panel

''=======================================================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO

Partial Class MailRoom_PrintChecksAndEOBs
    Inherits System.Web.UI.Page
    Dim l_connString As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim Report As New wsBackStage
    Dim l_errmsg As String
    Dim chkRegKey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_connString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsChkBatc.ConnectionString = l_connString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsEOBBatchList.ConnectionString = l_connString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsEDIBrkUp.ConnectionString = l_connString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsChkBatchDetails.ConnectionString = l_connString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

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
    End Sub

    Protected Sub hideReprint()
        Dim l_sqlconnstr As New ConnString
        Dim result As String
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(Session("userName"), Session("login_pwd"), Session("login_db")))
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

    Protected Sub chkRegRebind()

        '''' Bind Check details Grid Based on View only combobox's selected value, By default the value is Null
        Dim where As String
        If rcbViewOnly.SelectedValue = "" Then
            where = ""
        Else
            where = "AND cr.chk_status_id= chk_pkg.get_chk_stat_id('" & rcbViewOnly.SelectedValue & "')"
        End If

        Dim ChkReg As String = " SELECT  " & _
                                  "             chk_reg_id  " & _
                                  "             , fid_ssn   " & _
                                  "             , pty_id " & _
                                  "             , RecipientName   " & _
                                  "             , chk_number   " & _
                                  "             , chk_date   " & _
                                  "             , amount_chk   " & _
                                  "             , CASE  " & _
                                  "                         WHEN grp_num IS NULL THEN " & _
                                  "                                     NULL " & _
                                  "                         WHEN INSTR(grp_num, ', ') = 0 THEN " & _
                                  "                                     grp_num " & _
                                  "                         ELSE " & _
                                  "                                     '**MULTIPLE**' " & _
                                  "                         END                                               GroupNum " & _
                                  "             , amount_dep   " & _
                                  "             , amount_void   " & _
                                  "             , chk_status   " & _
                                  "             , memo   " & _
                                  "             , TotalAmount   " & _
                                  "             , ReprintCount  " & _
                                  "   FROM  " & _
                                  "       (SELECT " & _
                                  "             cr.chk_reg_id   " & _
                                  "             , p.fid_ssn   " & _
                                  "             , p.pty_id   " & _
                                  "             , pty_pkg.get_pty_name(p.pty_id)                              RecipientName   " & _
                                  "             , chk_number   " & _
                                  "             , chk_date   " & _
                                  "             , amount_chk   " & _
                                  "             , (SELECT LISTAGG (grp_num, ', ' ) WITHIN GROUP (ORDER BY grp_num) FROM (SELECT DISTINCT g.grp_num, crpd.chk_reg_id  FROM groups g JOIN  " & _
                                  "               check_reg_payment_details crpd ON (crpd.grp_id = g.grp_id)) WHERE chk_reg_id = cr.chk_reg_id) grp_num " & _
                                  "             , amount_dep   " & _
                                  "             , amount_void   " & _
                                  "             , chk_status   " & _
                                  "             , memo   " & _
                                  "             , SUM(amount_chk) over()                                      TotalAmount  " & _
                                  "             , chk_pkg.get_reprint_count(cr.chk_reg_id)                    ReprintCount  " & _
                                  " FROM " & _
                                  "             check_register        cr       " & _
                                  "             JOIN parties          p       ON (p.pty_id = cr.pty_id) " & _
                                  "             JOIN check_status     cs      ON (cs.chk_status_id=cr.chk_status_id) " & _
                                  " WHERE " & _
                                  "             cr.chk_bat_id= " & hfChkBatchid.Value & "" & _
                                  "             " & where & " " & _
                                  " ) " & _
                                  " ORDER BY " & _
                                  "             RecipientName "
        sdsChkBatchDetails.SelectCommand = ChkReg
        rgChkBatDtls.DataSourceID = sdsChkBatchDetails.ID
        rgChkBatDtls.DataBind()

    End Sub

    Protected Sub Update_chk_reg(ByVal chk_reg_id As String, ByVal rtbMemo As String)
        Dim ErrMsg As New OracleParameter
        Try
            con.ConnectionString = l_connString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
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
            cmd = con.CreateCommand
            cmd.CommandText = UpdateChkRegQuery
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            cmd.Parameters.Add("P_MEMO", OracleType.VarChar).Value = rtbMemo
            cmd.Parameters.Add("P_CHK_REG_ID", OracleType.VarChar).Value = chk_reg_id
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            If ErrMsg.Value = "SUCCESS" Then
                chkRegKey = chk_reg_id
                rgChkBatDtls.AllowAutomaticUpdates = False
                chkRegRebind()
            End If

        Catch ex As Exception
            ramPrintChkEOB.Alert(ErrMsg.Value.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function IsDepositChk(ByVal chk_bat_id As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim ChkQry As String
        Dim DepositChk As String = ""
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Try
            con.Open()
            ChkQry = "SELECT chk_pkg.is_deposit_chk(" & chk_bat_id & ")from dual"
            Dim cmd As New OracleCommand(ChkQry, con)
            DepositChk = cmd.ExecuteScalar.ToString

        Catch ex As Exception
            DepositChk = ex.Message.ToString
        Finally
            con.Dispose()
            con.Close()
        End Try

        Return DepositChk
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetClaimGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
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
                Dim lt As New Generic.List(Of RadComboBoxItem)
                con.Open()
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
            Finally
                dtGroup.Dispose()
                daGroup.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function insertChkBatchPrint(ByVal InsuredPtyId As String) As String
        Dim ErrMsg As OracleParameter
        Dim PrntBatId As OracleParameter
        Dim result As String = ""
        Dim l_Sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim PrintBatchId As String = ""
        Dim insertChkBatchQuery As String = ""

        Try
            con.Open()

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
            cmd = New OracleCommand(insertChkBatchQuery, con)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 250)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            PrntBatId = New OracleParameter("P_PRNT_BAT_ID", OracleType.Number, 10)
            PrntBatId.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(PrntBatId)

            cmd.ExecuteNonQuery()

            If ErrMsg.Value.ToString <> "SUCCESS" Then
                PrintBatchId = ErrMsg.Value
            Else
                PrintBatchId = PrntBatId.Value
            End If
        Catch ex As Exception
            PrintBatchId = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            con.Dispose()
        End Try

        Return PrintBatchId

    End Function

    Protected Sub GetFilePath(ByVal filepath As String, ByVal desname As String, ByVal fileextension As String)
        Dim retval As String = "SUCCESS"
        HttpContext.Current.Response.Clear()
        HttpContext.Current.Response.AddHeader("Content-disposition", "attachment; filename=" & desname & fileextension)

        If UCase(HttpContext.Current.Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(desname, 4) = ".PDF") Then
            HttpContext.Current.Response.ContentType = "application/pdf"
        Else
            HttpContext.Current.Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(filepath) Then
            HttpContext.Current.Response.TransmitFile(filepath)
        End If

        HttpContext.Current.Response.End()
    End Sub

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
        rdfCheckBatDtls.Rebind()
        rgEOB.Rebind()
        rgBatchEDIBrkUp.Rebind()
        chkRegRebind()
        rcbGroup.ClearSelection()
        rcbGroup.Text = ""

        '''' To enable/disable positivePay button 
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(Session("userName"), Session("login_pwd"), Session("login_db")))
        Dim Count As String = ""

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
            con.Open()
            Dim cmd As New OracleCommand(PostivePayQry, con)
            Count = cmd.ExecuteScalar.ToString

            If Count > 0 Then
                rbPostvePay.Enabled = True
            Else
                rbPostvePay.Enabled = False
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
        End Try
    End Sub

    Protected Sub rcbViewOnly_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbViewOnly.SelectedIndexChanged
        chkRegRebind()
    End Sub
  
    Protected Sub btnPrintChk_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnPrintChk.Click
        Dim getbatch As String = ""
        Dim PrintBatMsg, l_PrtBatId As New OracleParameter
        Dim l_Sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd, cmdbatch As New OracleCommand
        Dim SelChkRegId As String
        Dim Parm As String
        Dim repName As String

        Try
            Dim printbatch As String = " DECLARE " & _
                                            " p_action          VARCHAR2(10) := '" & hfAction.Value & "'; " & _
                                            " l_view_only       VARCHAR2(1) :=  'N'; " & _
                                            " l_prt_bat_id      NUMBER :=  0 ; " & _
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
                                                        " WHERE " & _
                                                            " cr.chk_reg_id IN (" & hfChkRegId.Value & " ) " & _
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
                                                            "   :P_MESSAGE := SQLERRM ;" & _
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
                                                    " l_chk_bat_status_id :=  rec.chk_bat_status_id ; " & _
                                                    " l_chk_bat_status := rec.chk_bat_status ; " & _
                                            " END LOOP ; " & _
                                                " /* Check whether if selected item has VOID and PRINTED checks   */ " & _
                                                    " IF l_prt_bat_id <= 0 THEN " & _
                                                        " IF p_action = 'check' THEN " & _
                                                            " :P_MESSAGE := ' VOID and PRINTED checks will be re-printed .' ; " & _
                                                              " RETURN ; " & _
                                                        " ELSIF p_action ='reprint' THEN " & _
                                                              " :P_MESSAGE := ' Print only PRINTED checks.' ; " & _
                                                              " RETURN ; " & _
                                                        " END IF ; " & _
                                                    " END IF ; " & _
                                                        " /* Check number has already been assigned in the CREATE_CHK_BATCH form */ " & _
                                                        " /* Generate the check number before pritn the  checks */ " & _
                                                        " /* Uncommentd the following block */ " & _
                                                        " /* Generate check_number */ " & _
                                                    " IF p_action = 'check'  AND l_prt_bat_id > 0 THEN " & _
                                                        " BEGIN " & _
                                                            " chk_pkg.chk_num_issue(  p_chk_bat_id =>  l_chk_bat_id " & _
                                                                " , p_prt_bat_id =>  l_prt_bat_id) ; " & _
                                                            " EXCEPTION " & _
                                                            " WHEN OTHERS THEN " & _
                                                            " :P_MESSAGE := 'CHK_NUM_ISSUE err=' || sqlerrm ; " & _
                                                            " ROLLBACK ; " & _
                                                            " RETURN ; " & _
                                                        " END ; " & _
                                                    " END IF ; " & _
                                                " /* UPDATE the check batch status as PROCESSED IF it is a REISSUE batch.   */ " & _
                                                     " IF p_action = 'check' AND " & _
                                                        " l_chk_bat_status_id IN (chk_pkg.get_chk_bat_stat_id('REISSUE'), chk_pkg.get_chk_bat_stat_id('NEW')) THEN " & _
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
                                                                " :P_MESSAGE :='UPDATE check_batches err=' || SQLERRM ; " & _
                                                                " ROLLBACK ; " & _
                                                                " RETURN ; " & _
                                                            " END; " & _
                                                                    " l_chk_bat_status := 'PROCESSED'; " & _
                                                    " END IF ; " & _
                                                      " :P_MESSAGE := 'SUCCESS' ; " & _
                                                      " :P_PRT_BAT_ID := l_prt_bat_id ; " & _
                                                    " EXCEPTION " & _
                                                    " WHEN OTHERS THEN " & _
                                                    " :P_MESSAGE := 'Error in print_batch==' || SQLERRM ; " & _
                                                    " ROLLBACK ; " & _
                                                    " END; "
            con.Open()
            cmd = New OracleCommand(printbatch, con)
            cmd.CommandType = Data.CommandType.Text

            l_PrtBatId = New OracleParameter("P_PRT_BAT_ID", OracleType.Number, 10)
            l_PrtBatId.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_PrtBatId)

            PrintBatMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 250)
            PrintBatMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(PrintBatMsg)
            cmd.ExecuteNonQuery()

            If PrintBatMsg.Value = "SUCCESS" Then
                SelChkRegId = l_PrtBatId.Value
            Else
                ramPrintChkEOB.Alert(PrintBatMsg.Value)
            End If

            Dim l_batch_id As String = "select cla_mail_sort_page_seq.nextval from dual"
            cmdbatch = New OracleCommand(l_batch_id, con)
            getbatch = cmdbatch.ExecuteScalar


        Catch ex As Exception
            ramPrintChkEOB.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Dim chkBatTypCode As String = hfChkBatType.Value
        If chkBatTypCode = "CC_PAY" Then
            repName = "cc_prov_eob"
        ElseIf chkBatTypCode = "PITNEY" Then
            repName = "check_barcode"
        Else
            repName = "check_barcode"
        End If

        If PrintBatMsg.Value = "SUCCESS" Then
            If hfAction.Value = "check" And SelChkRegId > 0 Then
                Parm = "+P_CHK_BAT_ID=" + hfChkBatchid.Value + "+P_REP_ACTION_TYPE=N" + "+P_REP_BATCH_ID=" + getbatch + "+P_VIEW_ONLY=N" + "+P_SEL_CHK=" + SelChkRegId + "+P_PRINT_CHECK_STUBS=" + IIf(chkStub.Checked = True, "Y", "N") + "+P_PRINT_ZERO_DOLLAR_FLEX_CHECK=N"
                hfChkParam.Value = Parm
                hfRepName.Value = repName
                ScriptManager.RegisterStartupScript(Me, Page.GetType, "Script", "GenerateChkReport();", True)

            ElseIf hfAction.Value = "reprint" And SelChkRegId > 0 Then
                Parm = "+P_CHK_BAT_ID=" + hfChkBatchid.Value + "+P_REP_ACTION_TYPE=N" + "+P_REP_BATCH_ID=" + getbatch + "+P_VIEW_ONLY=N" + "+P_SEL_CHK=" + SelChkRegId + "+P_PRINT_CHECK_STUBS=" + IIf(chkStub.Checked = True, "Y", "N") + "+P_PRINT_ZERO_DOLLAR_FLEX_CHECK=N"
                hfChkParam.Value = Parm
                hfRepName.Value = repName
                ScriptManager.RegisterStartupScript(Me, Page.GetType, "Script", "GenerateChkReport();", True)
            End If
        End If

    End Sub

    Protected Sub btnPrintCCBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnPrintCCBatch.Click

        Dim PrintMsg, l_PrintBatID As New OracleParameter
        Dim l_Sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd, cmdbatch As New OracleCommand
        Dim getbatch As String = ""
        Dim repName As String
        Dim Parm As String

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
                                                        " WHERE " & _
                                                            " cr.chk_reg_id IN (" & hfChkRegId.Value & " ) " & _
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
            con.Open()
            cmd = New OracleCommand(printccbatch, con)
            cmd.CommandType = Data.CommandType.Text

            l_PrintBatID = New OracleParameter("P_PRT_BAT_ID", OracleType.VarChar, 250)
            l_PrintBatID.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_PrintBatID)

            PrintMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 250)
            PrintMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(PrintMsg)
            cmd.ExecuteNonQuery()

            If PrintMsg.Value = "SUCCESS" Then
            Else
                ramPrintChkEOB.Alert(PrintMsg.Value)
            End If

            Dim l_batch_id As String = "select cla_mail_sort_page_seq.nextval from dual"
            cmdbatch = New OracleCommand(l_batch_id, con)
            getbatch = cmdbatch.ExecuteScalar


        Catch ex As Exception
            ramPrintChkEOB.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Dim chkBatTypCode As String = hfChkBatType.Value
        If chkBatTypCode = "CC_PAY" Then
            repName = "cc_prov_eob"
        ElseIf chkBatTypCode = "PITNEY" Then
            repName = "pitney_bowse_check"
        Else
            repName = "check"
        End If

        If PrintMsg.Value = "SUCCESS" Then
            If hfAction.Value = "check" And l_PrintBatID.Value > 0 Then
                Parm = "+P_CHK_BAT_ID=" + hfChkBatchid.Value + "+P_REP_ACTION_TYPE=N" + "+P_REP_BATCH_ID=" + getbatch + "+P_VIEW_ONLY=N" + "+P_SEL_CHK=" + l_PrintBatID.Value + "+P_PRINT_CHECK_STUBS=" + IIf(chkStub.Checked = True, "Y", "N") + "+P_PRINT_ZERO_DOLLAR_FLEX_CHECK=N"
                hfChkParam.Value = Parm
                hfRepName.Value = repName
                ScriptManager.RegisterStartupScript(Me, Page.GetType, "Script", "GenerateChkReport();", True)
            ElseIf hfAction.Value = "reprint" And l_PrintBatID.Value > 0 Then
                Parm = "+P_CHK_BAT_ID=" + hfChkBatchid.Value + "+P_REP_ACTION_TYPE=N" + "+P_REP_BATCH_ID=" + getbatch + "+P_VIEW_ONLY=N" + "+P_SEL_CHK=" + l_PrintBatID.Value + "+P_PRINT_CHECK_STUBS=" + IIf(chkStub.Checked = True, "Y", "N") + "+P_PRINT_ZERO_DOLLAR_FLEX_CHECK=N"
                hfChkParam.Value = Parm
                hfRepName.Value = repName
                ScriptManager.RegisterStartupScript(Me, Page.GetType, "Script", "GenerateChkReport();", True)
            End If

        End If
    End Sub

    Protected Sub rbPostvePay_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPostvePay.Click
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(Session("userName"), Session("login_pwd"), Session("login_db")))
        Dim daPostivePayQuery As New OracleDataAdapter
        Dim dsPostivePayQuery As New Data.DataSet

        Try
            con.Open()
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

            daPostivePayQuery = New OracleDataAdapter(PostivePayQuery, con)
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
        Finally
            con.Close()
            daPostivePayQuery.Dispose()
        End Try

    End Sub

    Protected Sub rgChkBatDtls_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgChkBatDtls.ItemCommand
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
        'GetFilePath(hffilename.Value, hfdesname.Value, hffileextension.Value)
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
