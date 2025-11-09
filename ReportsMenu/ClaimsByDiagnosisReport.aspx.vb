'=====================================================================================================
'' Purpose :To Print Claims By Diagnosis Report.

''   Who                                 When                What  
'' ----------                           -----------           -------
''  Saravanan Thangaraj   15-Jun-2016          Initial
''
''  Ushanandhini M        15-Sep-2016           To add Ajax Loading Panel
''
''  Nishanthi D           27-Sep-2017           To Add Print (xls) and Print Reins claims (xls)
''
''  Nishanthi D           29-Sep-2017           To Add the CheckBox ( Mask SSN? ) for Report
''
''  Sarulatha T S         12-Dec-2018           Changed report calling path via new web service
''
''  Sarulatha T S         17-Jan-2019           To change DesFormat xls to xlsx
''
''  Karthika R            13-Nov-2019           Rdf to Trdx Conversion and Trdx report calling via New Webservice for ReinsClmByDiagnosis report
''
''  Ramya V                27-Dec-2019          Rdf to Trdx Conversion and Trdx report calling via New Webservice for ClmByDiaReport                         
'=====================================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports ReportsWS

Partial Class Support_ClaimsByDiagnosisReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbGroup As RadComboBox
        rcbGroup = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroupSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroupOnClientDropDownClosed"
        rcbGroup.Width = System.Web.UI.WebControls.Unit.Pixel(150)
        rcbGroup.TabIndex = "1"
        rcbGroup.Focus()
        rbPrintReinsClaimsXLS.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    '' Added by Sarulatha (12-Dec-18) for Reports conversion
    '' Added by Karthika R (09-Dec-2019) for Report conversion (ReinsClmByDiagnosis)
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunClaimsByDiagnosisReport(ByVal reportname As String, ByVal param As String, ByVal destformat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportname, param, destformat)
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function Get_Report_Claim_ClaimByDiag_SSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then


            query = " SELECT " &
                             " *" &
                    " FROM " &
                            " ( " &
                                " SELECT " &
                                         "   employees.pty_id	 " &
                                         " , employees.fid_ssn	                       ssn" &
                                         " , employees.name	                           name	 " &
                                         " , employees.first_name                      first_name" &
                                " FROM " &
                                          " parties    employees " &
                                          " WHERE  " &
                                           " EXISTS " &
                                                 " ( " &
                                                        " SELECT " &
                                                                " 1 " &
                                                        " FROM " &
                                                                " group_insured gi " &
                                                                " , plan_participants pp  " &
                                                        " WHERE " &
                                                                " gi.grp_id = " & IIf(context("GrpID").ToString = "", "gi.grp_id", context("GrpID")) &
                                                                " AND  " &
                                                                " pp.grp_ins_id = gi.grp_ins_id " &
                                                                " AND " &
                                                                " pp.pty_id = employees.pty_id " &
                                                 " ) " &
                                                        " AND  " &
                                                        "employees.fid_ssn " & IIf(context("matchStr").ToString = "", " = employees.fid_ssn ", " like '" & context("matchStr") & "%'") &
                    " ORDER BY " &
                                " employees.name ASC, employees.first_name ASC) " &
                    " WHERE " &
                                " rownum <= 50"

            Dim con As New OracleConnection
            Dim l_sqlConnStr As New ConnString
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("ssn") = dtRow("ssn").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("first_name") = dtRow("first_name").ToString()
                    itemData.Attributes("pty_id") = dtRow("pty_id").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Dispose()
                daStud.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function
End Class

