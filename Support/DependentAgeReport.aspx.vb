'================================================================================================================================
' Purpose : To Print Dependent Age Report.

'   Who             When           What
'' --------        -------        -------
''  Revathy         20-Oct-15     Intial
''  Manimaran       27-Jan-16     Testing and Modifing page
''  Divya Priya     12-Sep-16     To Add Style Sheet
''  Surendar        06-Oct-16     Made Changes on Button By Adding Ajax Loading panel
''  Poorna.K        09-Nov-16     Use GetServerCurrentDate function for Retriving CurrentDate in rbReporting_OnClientClicked function.
''  Shankari        23-Jan-17     To Change the output file name.
''
''  Saranya.K       12-Nov-2018   Changed Report calling path via New web service
''
''  Saranya.K       17-Jan-2019       To change Excel Format to xlsx 
''  Divya S.R       05-Apr-2019       Added Date Picker(rdpDate) and added parameter(P_AS_OF_DATE) in rbReporting_OnClientClicked function.
'' ================================================================================================================================
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services
Partial Class Support_DependentAgeReport
    Inherits System.Web.UI.Page
    Dim TelerikReport As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rdpDate.Focus()
        rdpDate.SelectedDate = Date.Now
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbReporting.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    '' Added by Saranya.K on 12-Nov-2018 for Report calling using New Web service 
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunDependentAgeReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "MedDepAgeOver26AllTreaties", ParamList, "xlsx")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
