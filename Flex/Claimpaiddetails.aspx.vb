'================================================================================================================================
' Purpose : To Claimpaiddetails for Flex.
''Following UserControl are used in this page
' ucGroupforGrid.ascx
' ucCbPleanSearch.ascx
' ucReportingLocation.ascx

'   Who             When           What
'' --------        -------        -------
''  Saranya. A      14-Dec-15       Intial
''  Sethu. A        14-Dec-15       Completed
''  Sethupathi      21-Jan-2016     ChangeTabIndex
''  Sethu. A        12-Feb-2016     ToolTip Implemented
''  Poorna.K        13-Sep-2016     Add StyleSheeet
''  Ushanandhini M  14-Nov-2016     To add Ajax Laoding Panel
''  Rajaganapathy P 25-jan-2018     To Add Excel Format for converted RDF to generate Report.
''  Muthukaalai G   16-Nov-2018     To change report calling path via ReportsWS
''  Muthukaalai G   18-Jan-2019     Format Excel changed from xls to xlsx
''  Muthukaalai G   28-Feb-2019     To Change the alert message for rbExcel
''  Monica V K      08-Mar-2019     Rdf to Trdx Conversion and to change the report calling method via ReportsWS webservice for rbPrint(Pdf)
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports ReportsWS
Partial Class Flex_Claimpaiddetails
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage
    Dim rcbReportingLocation As RadComboBox
    Dim rcbGroup As RadComboBox
    Dim rcbPlans As RadComboBox

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rcbGroup = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "Group_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.OnClientTextChange = "Group_OnClientTextChange"
        rcbGroup.TabIndex = "1"
        rcbGroup.Focus()

        rcbPlans = TryCast(ucPlanNum.FindControl("rcbPlans"), RadComboBox)
        rcbPlans.OnClientSelectedIndexChanged = "rcbPlans_OnClientSelectedIndexChanged"
        rcbPlans.OnClientDropDownClosed = "rcbPlans_OnClientDropDownClosed"
        rcbPlans.OnClientTextChange = "rcbPlans_OnClientTextChange"
        rcbPlans.TabIndex = "3"


        rcbReportingLocation = TryCast(ucReportingLocation.FindControl("rcbReportingLocation"), RadComboBox)
        rcbReportingLocation.OnClientSelectedIndexChanged = "rcbReportingLocation_OnClientSelectedIndexChanged"
        rcbReportingLocation.OnClientTextChange = "rcbReportingLocation_OnClientTextChange"
        rcbReportingLocation.TabIndex = "2"


        rbExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function getClaimpaidSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim ClmPdDetEmpSSN As String
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("PLN_ID") <> "" Then
            ClmPdDetEmpSSN = " SELECT " &
                                "           p.pty_id   " &
                                "         , p.fid_ssn   " &
                                "         , p.name " &
                                "         , p.first_name " &
                                "         , p.gender " &
                                "         , p.marital_status " &
                                "         , p.middle_initial " &
                                "       , SUBSTR(pty_pkg.get_pty_name(p.pty_id), 1, 30)	PTY_NAME" &
                                " FROM " &
                                "         parties p " &
                                " WHERE " &
                                "        EXISTS   " &
                                "               ( " &
                                "                   SELECT " &
                                "                         pp.pty_id  " &
                                "                   FROM " &
                                "                         plan_participants pp  " &
                                "                       , plan_types pt       " &
                                "                       , plans pl            " &
                                "                   WHERE " &
                                "                       pl.pln_typ_id =  pt.pln_typ_id  " &
                                "                       AND pp.pln_id = pl.pln_id " &
                                "                       AND pt.pln_typ_code ='FLEX'  " &
                                "                       AND p.pty_id = pp.pty_id  " &
                                "                       AND pp.pln_id  = " & context("PLN_ID") & " " &
                                "           )   " &
                                "ORDER BY " &
                                "       p.name,p.first_name "


            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(ClmPdDetEmpSSN, con)
            Dim daClam As New OracleDataAdapter(cmd)
            Dim dtClam As New DataTable()

            Try
                con.Open()
                daClam.Fill(dtClam)
                For Each dtRow As DataRow In dtClam.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("first_name") = dtRow("first_name").ToString()
                    itemData.Attributes("middle_initial") = dtRow("middle_initial").ToString()
                    itemData.Attributes("PTY_NAME") = dtRow("PTY_NAME").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrMsg") = ex.Message.ToString.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtClam.Dispose()
                daClam.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    '' Added by Muthukaalai G on (16-Nov-2018) To change report calling path via ReportsWS
    '' Changed by Monica V K on 08-Mar-2019 - To change report calling path via ReportsWS for rbPrint(Pdf)
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunClaimPaidDetailsReport(ByVal reportName As String, ByVal format As String, ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", reportName, ParamList, format)
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
