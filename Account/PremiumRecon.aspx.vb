'================================================================================================================================
' Purpose : Report for Premium Reconciliation.

'   Who             When           What
'' --------        -------        -------
''  Karthik        29-Dec-15       Intial
'' 
''  Karthik        20-Sep-16       Revisit, Loading panel changes.
''
''  Muthukaalai     05-Aug-2020     Added CallTRDXStoredProcedure function to run the excel report (PremReconcileXls) from Procedure
''
'' Naveen Kumar S   10-Sep-2020     Report calling path via ReportsWS webservice in the pages.
'' ====================================================================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports ReportsWS

Partial Class Account_PremiumRecon
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Account_PremiumRecon_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbTreaties As RadComboBox = TryCast(ucTreaties.FindControl("rcbTreaties"), RadComboBox)
        rcbTreaties.OnClientSelectedIndexChanged = "rcbTreaties_OnClientSelectedIndexChanged"
        rcbTreaties.OnClientBlur = "rcbTreaties_OnClientBlur"
        rcbTreaties.TabIndex = 1
        rcbTreaties.Width = 250
        Dim rcbFromGroup As RadComboBox = TryCast(ucFromGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbFromGroup.OnClientSelectedIndexChanged = "Group_SelectedIndexChanged"
        rcbFromGroup.OnClientBlur = "Group_OnClientBlur"
        rcbFromGroup.TabIndex = 7
        Dim rcbToGroup As RadComboBox = TryCast(ucToGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbToGroup.OnClientSelectedIndexChanged = "Group_SelectedIndexChanged"
        rcbToGroup.OnClientBlur = "Group_OnClientBlur"
        rcbToGroup.TabIndex = 8
        If hfTryID.Value = "" Then
            rcbParties.Enabled = False
        End If
        If Not Page.IsPostBack Then
            rcbTreaties.Focus()
            rbGenReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( p.pty_num like '{0}' OR p.name LIKE '{0}' OR p.first_name LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                             " p.pty_num " &
                             " , p.name " &
                             " , p.pty_id " &
                    " FROM " &
                             " parties p " &
                    " WHERE " &
                             EnterKeyCond &
                             " AND EXISTS ( " &
                                " SELECT " &
                                    " 1 " &
                                " FROM " &
                                    " party_usages pu " &
                                    " JOIN party_types pt ON(pt.pty_typ_id = pu.pty_typ_id) " &
                                " WHERE " &
                                    " pu.pty_id = p.pty_id " &
                                    " AND pt.pty_typ_code = 'CAR') " &
                             " AND pty_id IN (select pty_id from treaties where try_id= " & context("try_id") & ")" &
                    " ORDER BY " &
                             " p.pty_num, p.name"


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daParties As New OracleDataAdapter(cmd)
            Dim dtParties As New DataTable()

            Try
                con.Open()
                daParties.Fill(dtParties)

                For Each dtRow As DataRow In dtParties.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pty_num").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("err_msg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtParties.Dispose()
                daParties.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPartiesList(ByVal sortExpression As String, ByVal filterCond As String, ByVal try_id As String) As Generic.List(Of Parties)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim PartiesList As New System.Collections.Generic.List(Of Parties)
        Dim daParties As New OracleDataAdapter
        Dim dtParties As New DataTable
        Dim l_parties As New Parties

        If HttpContext.Current.Session("username") Is Nothing Then
            l_parties = New Parties
            l_parties.ErrMsg = "Session Expired"
            PartiesList.Add(l_parties)
            Return PartiesList
        End If

        If sortExpression = "" Then
            sortExpression = "p.pty_num, p.name"
        End If
        Try
            query = " SELECT " &
                              "   p.pty_num " &
                              " , p.pty_id " &
                              " , p.name " &
                        " FROM " &
                              " parties p " &
                        " WHERE " &
                            " EXISTS ( " &
                                " SELECT " &
                                    " 1 " &
                                " FROM " &
                                    " party_usages pu " &
                                    " JOIN party_types pt ON(pt.pty_typ_id = pu.pty_typ_id) " &
                                " WHERE " &
                                    " pu.pty_id = p.pty_id " &
                                    " AND pt.pty_typ_code = 'CAR') " &
                            " AND p.pty_id IN (select pty_id from treaties where try_id =" & try_id & ")" & filterCond.ToUpper &
                        " ORDER BY " & sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daParties.SelectCommand = cmd
            daParties.Fill(dtParties)
            For Each drParties As DataRow In dtParties.Rows
                l_parties = New Parties
                l_parties.pty_id = drParties("pty_id").ToString
                l_parties.pty_num = drParties("pty_num").ToString
                l_parties.Name = drParties("name").ToString
                l_parties.ErrMsg = "SUCCESS"
                PartiesList.Add(l_parties)
            Next
        Catch ex As Exception
            l_parties = New Parties
            l_parties.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PartiesList.Add(l_parties)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return PartiesList
    End Function

    '' Added by Muthukaalai on 05-Aug-2020 - To run the excel report (PremReconcileXls) via procedure
    <WebMethod(EnableSession:=True)>
    Public Shared Function CallTRDXStoredProcedure(ByVal p_try_id As String, ByVal rcbFromGroup As String, ByVal rcbToGroup As String, ByVal p_from_earn_date As String,
                                                   ByVal p_to_earn_date As String, ByVal p_rec_from_date As String, ByVal p_rec_to_date As String) As String
        Dim Con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmd As New OracleCommand
        Dim p_sql_query As String = ""
        Dim retVal As String = ""
        Dim l_where As String = ""
        Dim destination_file_name, message As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        If rcbFromGroup <> "" And rcbToGroup <> "" Then
            l_where = " AND g.grp_num BETWEEN NVL('" & rcbFromGroup & "', g.grp_num ) AND NVL('" & rcbToGroup & "', g.grp_num) "
        ElseIf rcbFromGroup = "" And rcbToGroup = "" Then
            l_where = " AND g.grp_num BETWEEN NVL(NULL, g.grp_num ) AND NVL( NULL , g.grp_num) "
        ElseIf rcbFromGroup <> "" And rcbToGroup = "" Then
            l_where = " AND g.grp_num BETWEEN NVL('" & rcbFromGroup & "', g.grp_num ) AND NVL(NULL, g.grp_num) "
        ElseIf rcbFromGroup = "" And rcbToGroup <> "" Then
            l_where = " AND g.grp_num BETWEEN NVL(NULL, g.grp_num ) AND NVL('" & rcbToGroup & "', g.grp_num) "
        End If

        Try
            p_sql_query = " SELECT                                                                                                                                                          " &
                                    " treaty_name                                                                       ""Treaty Name""                                                     " &
                                    " , group_number                                                                    ""Group Number""                                                    " &
                                    " , plan_type                                                                       ""Plan Type""                                                       " &
                                    " , plan_number                                                                     ""Plan Number""                                                     " &
                                    " , earned_month                                                                    ""Earned Month""                                                    " &
                                    " , received_month                                                                  ""Reeived Month""                                                   " &
                                    " , party_number                                                                    ""Party Number""                                                    " &
                                    " , premium_received                                                                ""Premium Received""                                                " &
                                    " , percentage                                                                      ""Percentage""                                                      " &
                                    " ,(premium_received*.01*percentage )                                               ""Commission""                                                      " &
                                    " ,(premium_received - (premium_received*.01*percentage ))                          ""Net Premium""                                                     " &
                            " FROM                                                                                                                                                          " &
                                    " (                                                                                                                                                     " &
                                        " SELECT                                                                                                                                            " &
                                                " treaty_desc                                                           treaty_name                                                         " &
                                                " , try_id                                                              sql_try_id                                                          " &
                                                " , grp_num			                                                    group_number                                                        " &
                                                " , pln_typ_code                                                        plan_type                                                           " &
                                                " , pln_num                                                             plan_number                                                         " &
                                                " , pln_id                                                              sql_pln_id                                                          " &
                                                " , TO_CHAR(earned_date, 'MM-DD-YYYY')	                                earned_month                                                        " &
                                                " , TO_CHAR(receipt_date, 'MM-DD-YYYY')	                                received_month                                                      " &
                                                " , percentage                                                          percentage                                                          " &
                                                " , pty_num                                                             party_number                                                        " &
                                                " , SUM(bill_receipt_amount)		                                    premium_received                                                    " &
                                        " FROM                                                                                                                                              " &
                                            " (                                                                                                                                             " &
                                                " SELECT                                                                                                                                    " &
                                                        " t.description                                 treaty_desc                                                                         " &
                                                        " , t.try_id                                    try_id                                                                              " &
                                                        " , g.grp_num                                   grp_num                                                                             " &
                                                        " , bh.bill_date                                earned_date                                                                         " &
                                                        " , pt.pln_typ_code                             pln_typ_code                                                                        " &
                                                        " , bd.pln_id                                   pln_id                                                                              " &
                                                        " , pl.pln_num                                  pln_num                                                                             " &
                                                        " , rb.rec_bch_date                             receipt_date                                                                        " &
                                                        " , ftrn.percentage                             percentage                                                                          " &
                                                        " , p.pty_num                                   pty_num                                                                             " &
                                                        " ,  ba.amount	                                bill_receipt_amount                                                                 " &
                                                 " FROM " &
                                                        " bill_hdrs                     bh                                                                                                  " &
                                                        " , reporting_locations         rl                                                                                                  " &
                                                        " , groups                      g                                                                                                   " &
                                                        " , bill_details                bd                                                                                                  " &
                                                        " , plan_fund_allocations       pfa                                                                                                 " &
                                                        " , plans                       pl                                                                                                  " &
                                                        " , plan_types                  pt                                                                                                  " &
                                                        " , treaties                    t                                                                                                   " &
                                                        " , treaty_fee_types            tft                                                                                                 " &
                                                        " , bill_applications           ba                                                                                                  " &
                                                        " , receipt_hdrs                rh                                                                                                  " &
                                                        " , receipt_batches             rb                                                                                                  " &
                                                        " , fund_allocation_trns        ftrn                                                                                                " &
                                                        " , parties                     p                                                                                                   " &
                                                " WHERE " &
                                                        " bh.bil_sta_id = bil_pkg.get_bil_sta_appr_id                                                                                       " &
                                                        " AND bh.bill_date BETWEEN NVL('" & p_from_earn_date & "', bh.bill_date) AND NVL('" & p_to_earn_date & "', bh.bill_date)            " &
                                                        " AND bh.rep_loc_id = rl.rep_loc_id                                                                                                 " &
                                                        " AND rl.grp_id = g.grp_id                                                                                                          " &
                                                        " AND bh.bil_hdr_id = bd.bil_hdr_id                                                                                                 " &
                                                        " AND bd.bil_receivable_flag = 'Y'                                                                                                  " &
                                                        " AND bd.pln_id = pfa.pln_id                                                                                                        " &
                                                        " AND pfa.fnd_all_type = 'TRY ALL'                                                                                                  " &
                                                        " AND pfa.try_id = t.try_id                                                                                                         " &
                                                        " AND t.try_id = NVL( " & p_try_id & ", t.try_id)                                                                                   " &
                                                        " AND t.try_id = tft.try_id                                                                                                         " &
                                                        " AND bd.fee_typ_id = tft.fee_typ_id                                                                                                " &
                                                        " AND bd.bil_dtl_id = ba.bil_dtl_id                                                                                                 " &
                                                        " AND ba.rec_hdr_id = rh.rec_hdr_id                                                                                                 " &
                                                        " AND rh.rec_bch_id = rb.rec_bch_id                                                                                                 " &
                                                        " AND rb.rec_bch_date BETWEEN NVL('" & p_rec_from_date & "', rb.rec_bch_date) AND NVL('" & p_rec_to_date & "', rb.rec_bch_date)     " &
                                                        " AND pl.pln_id = pfa.pln_id                                                                                                        " &
                                                        " AND ftrn.bil_dtl_id = bd.bil_dtl_id                                                                                               " &
                                                        " AND p.pty_id = ftrn.pty_id                                                                                                        " &
                                                        " AND pl.pln_typ_id = pt.pln_typ_id                                                                                                 " &
                                                        l_where &
                                                    " )                                                                                                                                     " &
                                    " Group BY                                                                                                                                              " &
                                            " treaty_desc                                                                                                                                   " &
                                            " , try_id                                                                                                                                      " &
                                            " , grp_num                                                                                                                                     " &
                                            " , TO_CHAR(earned_date, 'MM-DD-YYYY')                                                                                                          " &
                                            " , TO_CHAR(receipt_date, 'MM-DD-YYYY')                                                                                                         " &
                                            " , pln_typ_code                                                                                                                                " &
                                            " , pln_num                                                                                                                                     " &
                                            " , pln_id                                                                                                                                      " &
                                            " , percentage                                                                                                                                  " &
                                            " , pty_num                                                                                                                                     " &
                            " ORDER BY                                                                                                                                                      " &
                                        " treaty_name                                                                                                                                       " &
                                        " , group_number                                                                                                                                    " &
                                        " , plan_type                                                                                                                                       " &
                                        " , plan_number                                                                                                                                     " &
                                        " , earned_month                                                                                                                                    " &
                                        " , received_month                                                                                                                                  " &
                                " ) "

            Con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            cmd = New OracleCommand("telerik_rep_pkg.create_delimit_file", Con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_REPORT_NAME", OracleType.VarChar, 200).Value = "PremReconcileXls"
            cmd.Parameters.Add("P_SQL_QUERY", OracleType.Clob).Value = p_sql_query
            cmd.Parameters.Add("P_FILE_FORMAT", OracleType.VarChar, 20).Value = "XLS"
            cmd.Parameters.Add("P_RPT_SOURCE", OracleType.VarChar, 20).Value = "BS"
            destination_file_name = New OracleParameter("P_DES_FILE_NAME", OracleType.Char, 200)
            destination_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(destination_file_name)
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            destination_file_name.Value = destination_file_name.Value.ToString().Trim()
            If message.Value <> "SUCCESS" Then
                retVal = message.Value
            Else
                retVal = message.Value + "|" + destination_file_name.Value
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return retVal
    End Function

    Public Class Parties
        Private _pty_id As String
        Private _pty_num As String
        Private _Name As String
        Private _ErrMsg As String

        Public Property pty_id As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property pty_num As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
                End If
            End Set
        End Property

        Public Property Name As String
            Get
                Return _Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
    ' Added by Naveen Kumar S on  05-Aug-2020 for Rdf to Trdx conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPremReconRpt(ByVal reportname As String, ByVal param As String, ByVal destformat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportname, param, destformat)
        Return OutFileName
    End Function
End Class
