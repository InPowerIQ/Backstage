''========================================================================
' Purpose : To Tally the Quarterly based Tax calculation depends upon the clients.
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            02-Apr-15        Initial 
'' Ramsekar             06-Oct-15        Model Changes.
'' Revathi.G            02-Nov-2015      To change the Filter Condition for Upper and Lower Case
'' Bala                 30-Nov-2015      Default value set in Report Quarter column,Alignment issue fix,Using function get Filename (ShowBlobDirFile)   
'' Palani R             08-Apr-2016      Revisit and Added Redirect to Welcome Screen when session("username") is nothing, 
'' M.Ushanandhini       13-Sep-2016      To add Stylesheet
'' Reshma.R             27-Oct-2016      To change EntityDataSource(edsClientPayrollInfo) into SQLDataSource(sdsClientPayrollInfo) for RadGrid(rgMasterTaxRTSfile).
'' Vignesh Babu.S.S     09-Nov-2016      To Add Select All Checkbox in "rgMasterTaxRTSfile" grid
'' Ramsekar.K           23-Feb-2017      As per Lynnette email(02-23-2017), Changed OrderBy legal_name to grp_num in rbGetClientList_Click and rbGetAllClientList_Click.
'' Vignesh Babu.S.S     11-Apr-2017      To add ajax loading panel for Report.
'' Saranya A            25-Mar-2020      Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration
''=======================================================================
''Grid Used
'' 1. rgMasterTaxRTSfile  - SQLDataSource - sdsClientPayrollInfo
''
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Web.Services

Partial Class Payroll_ReconciliationTaxSummary
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_ConnStr As New ConnString
    Dim daRTS As New OracleDataAdapter
    Dim dsRTS As New DataSet
    Dim p_hfMtExpBchID As String
    Dim msg As OracleParameter
    Dim report As New wsBackStage


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''  edsClientPayrollInfo.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayrollDetailModel")
        sdsClientPayrollInfo.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If Not Page.IsPostBack Then
            '' Updated By Vignesh Babu.S.S on 11-09-2016
            rgMasterTaxRTSfile.DataSourceID = ""
            rgMasterTaxRTSfile.DataSource = String.Empty
            rgMasterTaxRTSfile.DataBind()
            'rgMasterTaxRTSfile.DataSource = ""
            'rgMasterTaxRTSfile.Rebind()
            rntbReportYear.Text = Format(System.DateTime.Now, "yyyy")
        End If

        p_hfMtExpBchID = TryCast(ucExportBatch.FindControl("hfMtExpBchID"), HiddenField).Value

        Dim rdf As RadDataForm = TryCast(ucExportBatch.FindControl("rdfReconciliationTaxSummaryRTS"), RadDataForm)
        AddHandler rdf.ItemCommand, AddressOf rdfReconciliationTaxSummaryRTS_ItemCommand

        If Page.Request.Params("__EVENTTARGET") IsNot Nothing Then
            If Page.Request.Params("__EVENTTARGET").Contains("ucExportBatch$btnSelExportBatch") Then
                hfGetClientList.Value = ""
            End If
        End If

        If p_hfMtExpBchID <> "" And hfGetClientList.Value = "" Then
            rgMasterTaxRTSfile.ClientSettings.Selecting.UseClientSelectColumnOnly = False
            ''  edsClientPayrollInfo.Where = "EXISTS (SELECT 1 FROM master_tax_rts_txns WHERE mt_exp_bch_id = " & p_hfMtExpBchID & ")"
            rbExportRTSFile.Visible = False
            rbViewFile.Visible = True
            rbViewFile.Enabled = True
        Else
            rbExportRTSFile.Visible = True
            rbExportRTSFile.Enabled = True
            rbViewFile.Visible = False
        End If
        'rgMasterTaxRTSfile.DataSourceID = ""
        'rgMasterTaxRTSfile.DataSource = String.Empty
        'rgMasterTaxRTSfile.DataBind() 
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    '' commented by Reshma.R on 0ct-28-2016
    'Public Sub assign_default_where(ByVal p_filter_flag As String, ByVal p_year As String, ByVal p_qtr As String)
    '    '' Set where condition for entity data source edsClientPayrollInfo

    '    If p_filter_flag = "Y" Then
    '        sdsClientPayrollInfo.Where = "  EXISTS ( " & _
    '                                                " SELECT " & _
    '                                                    " 1 " & _
    '                                                " FROM " & _
    '                                                    " payroll_accum_buckets AS pab " & _
    '                                                    " JOIN payroll_accums AS pa  ON (pab.pay_acc_id = pa.pay_acc_id) " & _
    '                                                " WHERE " & _
    '                                                    " it.client_pay_info_id = pa.client_pay_info_id " & _
    '                                                    " AND pab.bucket_year = " & p_year & _
    '                                                    " AND pab.bucket_type = 'QTD' " & _
    '                                                    " AND pab.bucket_number = " & rcbReportQuarter.SelectedValue & _
    '                                                ")"
    '    Else
    '        sdsClientPayrollInfo.Where = ""
    '    End If

    'End Sub

    Protected Sub rbGetClientList_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetClientList.Click
        Dim YEAR As String = rntbReportYear.Text
        Dim QTR As String = rcbReportQuarter.SelectedValue
        'assign_default_where("Y", YEAR, QTR)

        Try
            Dim ClientList As String = " WITH cpi_qry AS ( " & _
                                                            " SELECT " & _
                                                                    " DISTINCT pa.client_pay_info_id  " & _
                                                            " FROM " & _
                                                                    " payroll_accum_buckets pab " & _
                                                                    " JOIN payroll_accums pa  ON (pab.pay_acc_id = pa.pay_acc_id) " & _
                                                            " WHERE " & _
                                                                    " pab.bucket_year =  " & YEAR & _
                                                                    " AND pab.bucket_type = 'QTD' " & _
                                                                    " AND pab.bucket_number =  " & QTR & _
                                                        " ) " & _
                                                            " SELECT " & _
                                                                    " cpi.client_pay_info_id    client_pay_info_id   " & _
                                                                    " , cpi.grp_id                grp_id " & _
                                                                    " , cpi.legal_name            legal_name " & _
                                                                    " , g.grp_num                 grp_num " & _
                                                            " FROM " & _
                                                                    " client_payroll_info cpi " & _
                                                                    " JOIN groups         g   ON    ( g.grp_id = cpi.grp_id) " & _
                                                                    "JOIN cpi_qry cq ON (cq.client_pay_info_id = cpi.client_pay_info_id) " & _
                                                             " ORDER BY " & _
                                                                    " grp_num "


            con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(ClientList, con)
            sdsClientPayrollInfo.SelectCommand = ClientList
            daRTS.SelectCommand = cmd
            daRTS.Fill(dsRTS)
            rgMasterTaxRTSfile.DataSource = dsRTS
            rgMasterTaxRTSfile.DataBind()
        Catch ex As Exception
            ramReconciliationTaxSummaryRTS.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            daRTS.Dispose()
            dsRTS.Dispose()
            cmd.Dispose()
            con.Close()

        End Try

    End Sub

    Protected Sub rbGetAllClientList_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetAllClientList.Click
        'Dim YEAR As String = rntbReportYear.Text
        'Dim QTR As String = rcbReportQuarter.SelectedValue
        'assign_default_where("N", YEAR, QTR)

        Try
            Dim ClientAllList As String = " SELECT " & _
                                              "   cpi.client_pay_info_id    client_pay_info_id   " & _
                                              " , cpi.grp_id                grp_id " & _
                                              " , cpi.legal_name            legal_name " & _
                                              " , g.grp_num                 grp_num " & _
                                          " FROM " & _
                                              " client_payroll_info cpi " & _
                                              " JOIN groups         g   ON    ( g.grp_id = cpi.grp_id) " & _
                                          " ORDER BY " & _
                                              " grp_num "


            con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(ClientAllList, con)
            sdsClientPayrollInfo.SelectCommand = ClientAllList
            daRTS.SelectCommand = cmd
            daRTS.Fill(dsRTS)
            rgMasterTaxRTSfile.DataSource = dsRTS
            rgMasterTaxRTSfile.DataBind()
        Catch ex As Exception
            ramReconciliationTaxSummaryRTS.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            daRTS.Dispose()
            dsRTS.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    '' Modified By Vignesh Babu.S.S on 04-11-2017
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetExportFileReport(ByVal grp_id As String, ByVal ExpBchID As String, ByVal P_QTD_from As String, ByVal P_QTD_to As String, ByVal P_YTD_from As String, ByVal P_YTD_to As String, ByVal fileName As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim msg As New OracleParameter
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If


        If ExpBchID <> "" And grp_id <> "" Then
            Try
                Dim SQuery As String = " DECLARE " & _
                                                 " l_cursor		SYS_REFCURSOR ; " & _
                                                 " l_grp_id		NUMBER ; " & _
                                       " BEGIN " & _
                                               " OPEN l_cursor FOR " & _
                                     "  SELECT " & _
                                                " grp_id " & _
                                     " FROM " & _
                                               " groups " & _
                                     " WHERE " & _
                                             " grp_id  IN ( " & grp_id & " )  ; " & _
                                     " LOOP " & _
                                              " FETCH " & _
                                                      " l_cursor " & _
                                              " INTO " & _
                                                      " l_grp_id  ; " & _
                               " EXIT WHEN l_cursor%NOTFOUND ; " & _
                                                   " mt_rts_pkg.POP_MT_RTS_TXNS( " & _
                                                                    " P_GRP_ID => l_grp_id " & _
                                                                    " ,P_QTD_FROM_DATE => :P_QTD_FROM_DATE " & _
                                                                    " ,P_QTD_TO_DATE =>  :P_QTD_TO_DATE " & _
                                                                    " ,P_YTD_FROM_DATE => :P_YTD_FROM_DATE " & _
                                                                    " ,P_YTD_TO_DATE => :P_YTD_TO_DATE " & _
                                                                    " ,P_MT_EXP_BCH_ID => :P_MT_EXP_BCH_ID " & _
                                                          " ); " & _
                                     " END LOOP; " & _
                                                     " /* Create Export _file */ " & _
                                                               " mt_rts_pkg.create_mt_rts_file( " & _
                                                               " p_mt_exp_bch_id => :P_MT_EXP_BCH_ID " & _
                                                           " ); " & _
                                                    " CLOSE l_cursor ;" & _
                                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                    "EXCEPTION" & _
                                        " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'ERROR IN EXPORT ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                    " END; "

                con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
                con.Open()
                cmd = New OracleCommand(SQuery, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_MT_EXP_BCH_ID", OracleType.Number, 10).Value = ExpBchID
                cmd.Parameters.Add("P_QTD_FROM_DATE", OracleType.DateTime).Value = CDate(P_QTD_from)
                cmd.Parameters.Add("P_QTD_TO_DATE", OracleType.DateTime).Value = CDate(P_QTD_to)
                cmd.Parameters.Add("P_YTD_FROM_DATE", OracleType.DateTime).Value = CDate(P_YTD_from)
                cmd.Parameters.Add("P_YTD_TO_DATE", OracleType.DateTime).Value = CDate(P_YTD_to)
                msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                msg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(msg)
                cmd.ExecuteNonQuery()

                msg.Value = msg.Value.ToString().Trim()

                If msg.Value <> "SUCCESS" Then
                    result = "ERROR|" & msg.Value.ToString.Replace("""", "'")
                Else
                    result = "SUCCESS|" & fileName & ".RTS"
                End If
            Catch ex As Exception
                result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return result
    End Function

    Protected Sub rdfReconciliationTaxSummaryRTS_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs)
        If e.CommandName = "InitInsert" Then
            rgMasterTaxRTSfile.DataSource = ""
            rgMasterTaxRTSfile.Rebind()
            rbExportRTSFile.Visible = True
            rbExportRTSFile.Enabled = True
            rbViewFile.Visible = False
            p_hfMtExpBchID = ""
        ElseIf e.CommandName = "PerformInsert" Then
            rbExportRTSFile.Visible = True
            rbViewFile.Visible = False
            rbViewFile.Enabled = False
            hfGetClientList.Value = "EXPORT"
        End If
    End Sub

    Protected Sub rgMasterTaxRTSfile_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMasterTaxRTSfile.ItemCommand
        'Dim YEAR As String = rntbReportYear.Text
        'Dim QTR As String = rcbReportQuarter.SelectedValue
        'If e.CommandName = "RebindGrid" Then
        '    assign_default_where("N", YEAR, QTR)
        '    rgMasterTaxRTSfile.DataSource = edsClientPayrollInfo
        '    rgMasterTaxRTSfile.Rebind()
        'End If

    End Sub

    ' Commented by Reshma.R on Oct-28-2016

    'Protected Sub edsClientPayrollInfo_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientPayrollInfo.Selecting
    '    If rgMasterTaxRTSfile.MasterTableView.FilterExpression <> "" Then
    '        e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgMasterTaxRTSfile, e.DataSource.Where).ToUpper
    '    End If
    'End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    '' Added By Vignesh Babu.S.S on 11-08-2016 To Get the Selected Check box Values 
    Protected Sub rgMasterTaxRTSfile_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgMasterTaxRTSfile.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim cbSelect As CheckBox = TryCast(e.Item.FindControl("cbSelect"), CheckBox)
            cbSelect.Attributes.Add("onclick", String.Format("javascript: return cbSelect_onclick(this,'{0}');", e.Item.ItemIndex))
        End If
    End Sub

    '' Added By Vignesh Babu.S.S on 11-09-2016 To Get the Selected Check box Values 
    Protected Sub rgMasterTaxRTSfile_PreRender(sender As Object, e As System.EventArgs) Handles rgMasterTaxRTSfile.PreRender
        If rgMasterTaxRTSfile.MasterTableView.Items.Count > 0 Then
            rgMasterTaxRTSfile.SelectedIndexes.Add(0)
            TryCast(rgMasterTaxRTSfile.MasterTableView.Items(0).FindControl("cbSelect"), CheckBox).Checked = True
        End If
    End Sub

    '' Added By Vignesh Babu.S.S on 04-11-2017
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    '' Modified By Vignesh Babu.S.S on 04-11-2017
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetViewFile(ByVal ExpBchID As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim msg As New OracleParameter
        Dim result As String = "SUCCESS|"
        Dim parFileName As OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            Dim ExpSelItems As String = " /* Purpose: To create export batch */ " & _
                                    " BEGIN " & _
                                        " /* Create Export _file */ " & _
                                        " mt_rts_pkg.create_mt_rts_file( " & _
                                            " p_mt_exp_bch_id => :P_MT_EXP_BCH_ID " & _
                                        " ); " & _
                                        " SELECT " & _
                                            " filename_wo_ext " & _
                                        " INTO " & _
                                            " :P_FILE_NAME " & _
                                        " FROM " & _
                                            " master_tax_export_batches " & _
                                        " WHERE " & _
                                            " mt_exp_bch_id = :P_MT_EXP_BCH_ID ;" & _
                                            " :P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                                " WHEN OTHERS THEN " & _
                                                ":P_MESSAGE := 'ERROR : ' || SQLERRM ; " & _
                                                " ROLLBACK ; " & _
                                         " END; "


            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand(ExpSelItems, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_MT_EXP_BCH_ID", OracleType.Number, 10).Value = ExpBchID
            parFileName = New OracleParameter("P_FILE_NAME", OracleType.Char, 120)
            parFileName.Direction = ParameterDirection.Output
            cmd.Parameters.Add(parFileName)
            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 250)
            msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            parFileName.Value = parFileName.Value.ToString().Trim()
            msg.Value = msg.Value.ToString().Trim()

            If msg.Value <> "SUCCESS" Then
                result = "ERROR|" & msg.Value.ToString.Replace("""", "'")
            Else
                result = "SUCCESS|" & parFileName.Value & ".RTS"
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

End Class
