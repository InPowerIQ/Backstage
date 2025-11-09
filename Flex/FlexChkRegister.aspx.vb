'==============================================================================
''Purpose : To run the report for Flex Check Register.
''Following UserControl are used in this page
' ucGroupforGrid.ascx
' ucReportingLocation.ascx
'ucBankAccForGrid.ascx

''Who             When               What
''--------        -------        -----------------------
'' Shahithya       04-Nov-2015      Initial
'' Sethu. A        02-Feb-2016      Revisit
'' Poorna.K        13-Sep-2016      Add StyleSheeet
'' Surendar.R      15-Nov-2016      To Add Ajax Loading Panel
'' Yogeshkumar KG  13-Nov-2019      RDF to TRDX Conversion - To change the report calling Method.
'' Madan           06-Apr-2020      Fixed blank report issue and removed "0" value in manual and debit pay type
''================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class Flex_FlexChkRegister
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_Connstr As New ConnString
    Dim Report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        sdsFlxPlan.ConnectionString = l_Connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsFlxPlnNum.ConnectionString = l_Connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbBankAcc As RadComboBox = TryCast(ucBankAccForGrid.FindControl("rcbBankAcc"), RadComboBox)
        rcbBankAcc.OnClientSelectedIndexChanged = "rcbBankAcc_OnClientSelectedIndexChanged"
        rcbBankAcc.OnClientDropDownClosed = "rcbBankAcc_OnClientDropDownClosed"
        rcbBankAcc.TabIndex = "1"
        rcbBankAcc.Focus()

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.Width = System.Web.UI.WebControls.Unit.Pixel(130)
        rcbGroup.TabIndex = "2"

        Dim rcbReportingLocation As RadComboBox = TryCast(ucReportingLocation.FindControl("rcbReportingLocation"), RadComboBox)
        rcbReportingLocation.OnClientSelectedIndexChanged = "rcbReportingLocation_OnClientSelectedIndexChanged"
        rcbReportingLocation.OnClientDropDownClosed = "rcbReportingLocation_OnClientDropDownClosed"
        rcbReportingLocation.Width = System.Web.UI.WebControls.Unit.Pixel(130)
        rcbReportingLocation.TabIndex = "3"

        rbPrintExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFlxPlnNum(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim l_sqlconnstr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("pln_typ_id").ToString <> "" Then
            whereCond = " AND p.pln_typ_id = " & context("pln_typ_id").ToString
        End If

        If context("grp_id").ToString <> "" Then
            Dim query As String = " SELECT " &
                              " p.pln_id " &
                              " , p.pln_num " &
                              " , p.effective_date  " &
                              " , p.termination_date " &
                              " , p.description " &
                       " FROM " &
                                " plans p " &
                       " WHERE " &
                                " p.grp_id = " & context("grp_id").ToString &
                                whereCond &
                                " AND EXISTS(SELECT 1 FROM plan_types pt WHERE pt.pln_typ_code =  'FLEX') " &
                      " ORDER BY " &
                                " p.effective_date desc , p.termination_date desc , p.pln_num "

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daFlexChkRegister As New OracleDataAdapter(cmd)
            Dim dtFlexChkRegister As New DataTable()
            Try
                con.Open()
                daFlexChkRegister.Fill(dtFlexChkRegister)
                For Each dtRow As DataRow In dtFlexChkRegister.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pln_num").ToString
                    itemData.Value = dtRow("pln_id").ToString()
                    itemData.Attributes("pln_num") = dtRow("pln_num").ToString
                    itemData.Attributes("effective_date") = dtRow("effective_date").ToString
                    itemData.Attributes("termination_date") = dtRow("termination_date").ToString
                    itemData.Attributes("description") = dtRow("description").ToString
                    itemData.Attributes("eff_date") = Format(dtRow("effective_date"), "dd-MMM-yy").ToUpper
                    itemData.Attributes("term_date") = Format(dtRow("termination_date"), "dd-MMM-yy").ToUpper
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtFlexChkRegister.Dispose()
                daFlexChkRegister.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFlexCheckRegisterReport(ByVal format As String, ByVal trdxParam As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "FlexCheckRegister", trdxParam, format)
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
