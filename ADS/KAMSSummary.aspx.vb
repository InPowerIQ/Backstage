'purpose To Generate report for KAMS SUMMARY

''   Who                        When                What  
'' ----------              -----------         ----------------------------
'' Sathish Kumar S R      28-May-2021             Initial
''
'=========================================================================================================


Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Partial Class ADS_KAMS_Summary
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        ''Added by Sathish Kumar S R rcbGroup combo box showing schools only 
        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.Focus()
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.OnClientKeyPressing = "rcbGroup_OnClientKeyPressing"
        rcbGroup.TabIndex = "1"
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function CallTRDXReport(ByVal grpId As String, ByVal fromDate As String, ByVal toDate As String) As String
        Dim grpwhereQuery As String = ""
        Dim dateWhereQuery As String = ""
        Dim con As New OracleConnection
        Dim connStr As New ConnString
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim retVal As String = ""
        Dim destinationFileName, errMsg As New OracleParameter

        If grpId <> "" Then
            grpwhereQuery = " AND g.grp_id = " & grpId
        End If

        If fromDate <> "" And toDate = "" Then
            dateWhereQuery = " AND TRUNC(a.creation_date) >= '" & fromDate & "' "
        ElseIf fromDate = "" And toDate <> "" Then
            dateWhereQuery = " AND TRUNC(a.creation_date) <= '" & toDate & "' "
        ElseIf fromDate <> "" And toDate <> "" Then
            dateWhereQuery = " AND TRUNC(a.creation_date) BETWEEN  '" & fromDate & "' AND '" & toDate & "' "
        End If

        Try
            query = " SELECT  " &
                                    " g.name                                        school " &
                                    " , p.name || ', ' || p.first_name 			    student " &
                                    " , a.creation_date 					        assessment_date" &
                          " FROM    " &
                                    " attachments             a " &
                                    " JOIN attachment_types   at 	ON (at.att_typ_id = a.att_typ_id) " &
                                    " JOIN students 		  s 	ON (s.stu_id = a.stu_id) " &
                                    " JOIN parties 			  p 	ON (p.pty_id = s.pty_id) " &
                                    " JOIN groups 			  g 	ON (g.grp_id = s.grp_id) " &
                          " WHERE   " &
                                    " at.att_typ_code = 'MOVEMENT' " &
                                    " AND g.grp_num <> 'ABCADS' " &
                                     grpwhereQuery &
                                     dateWhereQuery &
                          " ORDER BY school, student, assessment_date "

            con.ConnectionString = connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("telerik_rep_pkg.create_delimit_file", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_REPORT_NAME", OracleType.VarChar, 200).Value = "KAMSSummary"
            cmd.Parameters.Add("P_REPORT_HEADING", OracleType.Clob).Value = "KAMS Summary" + Chr(10) + "Runtime Date: " + Format(DateTime.Now(), "MM-dd-yyyy hh:mm:ss tt")
            cmd.Parameters.Add("P_SQL_QUERY", OracleType.Clob).Value = query
            cmd.Parameters.Add("P_FILE_FORMAT", OracleType.VarChar, 20).Value = "XLS"
            cmd.Parameters.Add("P_RPT_SOURCE", OracleType.VarChar, 20).Value = "BS"
            destinationFileName = New OracleParameter("P_DES_FILE_NAME", OracleType.Char, 200)
            destinationFileName.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(destinationFileName)
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            destinationFileName.Value = destinationFileName.Value.ToString().Trim()
            If errMsg.Value <> "SUCCESS" Then
                retVal = errMsg.Value
            Else
                retVal = errMsg.Value + "|" + destinationFileName.Value
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal
    End Function
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportParam.Value)
    End Sub
End Class
