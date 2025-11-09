''========================================================================
' Purpose : To Tally the Monthly based Tax calculation depends upon the clients.
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            03-Jun-15        Initial 
''
'' Bala                 06-Oct-2015      Added New Model Changes (PayrollDetailModel)
'' Revathi.G            02-Nov-2015      To change the Filter Condition for Upper and Lower Case
'' Bala                 30-Nov-2015      Default value set in Report Quarter column,Alignment issue fix,Using function get Filename (ShowBlobDirFile)
'' Ramsekar.K           08-Apr-2016      Implemented welcome screen rebind. Implementing validations in rbExportMRTSFile_OnClientClicking.
''                                       Changed hfFILENAME_WO_EXT instead of hfFILENAME in Page_Load.
'' Ramsekar.K           30-Aug-2016      Hide Select All option while select the excisting Batch.    
''M.Ushanandhini        13-Sep-2016      To add Stylesheet
'' Ramsekar.K           16-Jan-2017      Assign hidden Field hfCallingFromMRTS value ="Y". To pass '.txt' in file name.
'' Ramsekar.K           22-Feb-2017      Need to show Over all select option in all condition (Refer Lynnette email) 
'' Shabitha S           11-Apr-2017      Implemented Loading Panel for report Generation.
'' Saranya A            25-Mar-2020      Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration 
''=====================================================================================================================================================================================
''Grid Used
'' 1. rgClients  - EntityDataSource - edsClientPayrollInfo
''
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Web.Services
Partial Class Payroll_MonthlyReconciliationTaxSummaryMRTS
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_ConnStr As New ConnString
    Dim p_hfMtExpBchID As String
    Dim p_hfFILENAME As String
    Dim msg As OracleParameter
    Dim l_report As New wsBackStage
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsClientPayrollInfo.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayrollDetailModel")
        If Not Page.IsPostBack Then
            rgClients.DataSource = ""
            rgClients.Rebind()
            rntbReportYear.Text = Format(System.DateTime.Now, "yyyy")
            rcbReportMonth.SelectedValue = rcbReportMonth.Items.FindItemByText(Today.ToString("MMMM")).Value
        End If

        p_hfMtExpBchID = TryCast(ucExportBatch.FindControl("hfMtExpBchID"), HiddenField).Value
        p_hfFILENAME = TryCast(ucExportBatch.FindControl("hfFILENAME_WO_EXT"), HiddenField).Value

        Dim rdf As RadDataForm = TryCast(ucExportBatch.FindControl("rdfReconciliationTaxSummaryRTS"), RadDataForm)
        AddHandler rdf.ItemCommand, AddressOf rdfReconciliationTaxSummaryRTS_ItemCommand

        If Page.Request.Params("__EVENTTARGET") IsNot Nothing Then
            If Page.Request.Params("__EVENTTARGET").Contains("ucExportBatch$btnSelExportBatch") Then
                hfGetClientList.Value = ""
            End If
        End If

        If p_hfMtExpBchID <> "" And hfGetClientList.Value = "" Then
            edsClientPayrollInfo.Where = "EXISTS (SELECT 1 FROM master_tax_rts_txns WHERE mt_exp_bch_id = " & p_hfMtExpBchID & ")"
            rbExportMRTSFile.Visible = False
            rbMRTSViewFile.Visible = True
            rbMRTSViewFile.Enabled = True
        Else
            rbExportMRTSFile.Visible = True
            rbExportMRTSFile.Enabled = True
            rbMRTSViewFile.Visible = False
        End If

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        TryCast(ucExportBatch.FindControl("hfCallingFromMRTS"), HiddenField).Value = "Y"
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    Public Sub assign_default_where(ByVal p_filter_flag As String, ByVal p_year As String, ByVal p_month As String)
        '' Set where condition for entity data source edsClientPayrollInfo
        If p_filter_flag = "Y" Then
            edsClientPayrollInfo.Where = "  EXISTS ( " & _
                                                " SELECT  1 " & _
                                                " FROM " & _
                                                "   payroll_accum_buckets AS pab " & _
                                                "   JOIN payroll_accums AS pa  ON (pab.pay_acc_id = pa.pay_acc_id) " & _
                                                " WHERE " & _
                                                "   it.client_pay_info_id = pa.client_pay_info_id " & _
                                                "   AND pab.bucket_year = " & p_year & _
                                                "   AND pab.bucket_type = 'MTD' " & _
                                                " AND pab.bucket_number = " & p_month & _
                                            ")"
        Else
            edsClientPayrollInfo.Where = ""
        End If

    End Sub

    Protected Sub rbGetClientList_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetClientList.Click
        Dim YEAR As String = rntbReportYear.Text
        Dim MONTH As String = rcbReportMonth.SelectedValue
        assign_default_where("Y", YEAR, MONTH)
        rgClients.DataSource = edsClientPayrollInfo
        rgClients.Rebind()
    End Sub

    Protected Sub rbGetAllClientList_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetAllClientList.Click
        Dim YEAR As String = rntbReportYear.Text
        Dim MONTH As String = rcbReportMonth.SelectedValue
        assign_default_where("N", YEAR, MONTH)
        rgClients.DataSource = edsClientPayrollInfo
        rgClients.Rebind()
    End Sub
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetExportMRTSFile(ByVal ExpBchID As String, ByVal fileName As String, ByVal grp_id As String, ByVal PayMonth As String, ByVal PayYear As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim msg As New OracleParameter
        Dim result As String = "SUCCESS|"
        Dim paraFileName As New OracleParameter


        If ExpBchID <> "" And grp_id <> "" Then
            Try

                Dim ExpSelItems As String = " DECLARE " & _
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
                                                                   " mt_mrts_pkg.POP_MT_MRTS_TXNS( " & _
                                                                                    " P_GRP_ID => l_grp_id " & _
                                                                                    " ,P_BUCKET_NUMBER => :P_MONTH " & _
                                                                                    " ,P_BUCKET_YEAR => :P_YEAR " & _
                                                                                    " ,P_MT_EXP_BCH_ID => :P_MT_EXP_BCH_ID " & _
                                                                          " ); " & _
                                                     " END LOOP; " & _
                                                                     " /* Create Export _file */ " & _
                                                                               " mt_mrts_pkg.create_mt_mrts_file( " & _
                                                                               " p_mt_exp_bch_id => :P_MT_EXP_BCH_ID " & _
                                                                           " ); " & _
                                                                           " :P_MESSAGE := 'SUCCESS' ; " & _
                                                                " CLOSE l_cursor ;" & _
                                                    "EXCEPTION" & _
                                                        " WHEN OTHERS THEN " & _
                                                            " :P_MESSAGE := 'ERROR IN EXPORT ' || SQLERRM ; " & _
                                                            " ROLLBACK; " & _
                                                            " CLOSE l_cursor ; " & _
                                                    " END; "

                con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
                con.Open()

                cmd = New OracleCommand(ExpSelItems, con)
                cmd.CommandType = Data.CommandType.Text

                cmd.Parameters.Add("P_MT_EXP_BCH_ID", OracleType.Number, 10).Value = ExpBchID
                cmd.Parameters.Add("P_MONTH", OracleType.VarChar).Value = PayMonth
                cmd.Parameters.Add("P_YEAR", OracleType.VarChar).Value = PayYear
                msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)

                msg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(msg)
                cmd.ExecuteNonQuery()

                msg.Value = msg.Value.ToString().Trim()

                If msg.Value <> "SUCCESS" Then
                    result = "ERROR|" & msg.Value.ToString.Replace("""", "'")
                Else
                    result = "SUCCESS|" & fileName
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
            rgClients.DataSource = ""
            rgClients.Rebind()
            rbExportMRTSFile.Visible = True
            rbExportMRTSFile.Enabled = True
            rbMRTSViewFile.Visible = False
            p_hfMtExpBchID = ""
        ElseIf e.CommandName = "PerformInsert" Then
            rbExportMRTSFile.Visible = True
            rbMRTSViewFile.Visible = False
            rbMRTSViewFile.Enabled = False
            hfGetClientList.Value = "EXPORT"
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetViewMRTSFIle(ByVal ExpBchID As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim msg As New OracleParameter
        Dim result As String = "SUCCESS|"
        Dim parFileName As New OracleParameter


        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            Dim SelItems As String = " /* Purpose: To create export batch */ " & _
                                     " BEGIN " & _
                                                 " /* Create Export _file */ " & _
                                               " mt_mrts_pkg.create_mt_mrts_file( " & _
                                               " p_mt_exp_bch_id => :P_MT_EXP_BCH_ID " & _
                                               " ); " & _
                                     " SELECT " & _
                                         " filename " & _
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

            cmd = New OracleCommand(SelItems, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_MT_EXP_BCH_ID", OracleType.Number, 10).Value = ExpBchID
            parFileName = New OracleParameter("P_FILE_NAME", OracleType.Char, 120)
            parFileName.Direction = ParameterDirection.Output
            cmd.Parameters.Add(parFileName)
            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            parFileName.Value = parFileName.Value.ToString().Trim()
            msg.Value = msg.Value.ToString().Trim()

            If msg.Value <> "SUCCESS" Then
                result = "ERROR|" & msg.Value.ToString.Replace("""", "'")
            Else
                result = "SUCCESS|" & parFileName.Value
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function


    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
