'=========================================================
'' Purpose : To Generate Report for Beneficiaries
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Nandhini R           09-Jul-2018           Initial
'' 
''  Sridevi K R          18-Jul-2018           Changed Report path calling from New Server
''
''  Deepika G            22-Jan-2019           Changed the Excel format as xlsx.
''========================================================

Imports System.Data.OracleClient
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services
Imports Telerik.Web.UI
Imports ReportsWS

Partial Class Support_Beneficiaries
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rdpAsOfDate.SelectedDate = Date.Today
        Dim rcbGrp As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGrp.Focus()
        rcbGrp.OnClientSelectedIndexChanged = "rcbGrp_SelectedIndexChanged"
        rcbGrp.OnClientDropDownClosed = "rcbGrp_OnClientDropDownClosed"
        rcbGrp.TabIndex = 1
        rbGenerate.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPlanDetails(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlConnStr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim wherecond As String
        Dim query As String
        Dim con As New OracleConnection

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray
            Return comboData
        End If

        If context("matchStr") <> "" Then
            wherecond = "  AND p.pln_num LIKE '" & context("matchStr").ToString.ToUpper & "%" & "'"
        Else
            wherecond = ""
        End If


        query = " SELECT DISTINCT " &
                            " p.pln_num " &
                            ", p.pln_id " &
                            " , p.description " &
                            " , p.effective_date " &
                            " , p.termination_date " &
                            " , plt.pln_typ_code " &
                " FROM " &
                            " part_beneficiaries        pb " &
                            " JOIN plan_participants    pp  ON ( pp.pln_prt_id = pb.pln_prt_id ) " &
                            " JOIN plans                p   ON ( p.pln_id = pp.pln_id ) " &
                            " JOIN plan_types           plt ON ( p.pln_typ_id = plt.pln_typ_id ) " &
                            " JOIN groups               g   ON ( g.grp_id = p.grp_id ) " &
                " WHERE " &
                            " g.grp_id = " & context("GrpID") &
                            " AND ' " & context("AsOfDate") & " ' BETWEEN pp.effective_date AND NVL(pp.termination_date, p.termination_date) " &
                            wherecond &
                " ORDER BY " &
                            " plt.pln_typ_code " &
                            " , p.pln_num " &
                            " , p.description "


        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daStud As New OracleDataAdapter(cmd)
        Dim dtStud As New DataTable()

        Try
            con.Open()
            daStud.Fill(dtStud)
            For Each drRow As DataRow In dtStud.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = drRow("pln_num").ToString()
                itemData.Value = drRow("pln_id").ToString()
                itemData.Attributes("description") = drRow("description").ToString()
                itemData.Attributes("effective_date") = Format(Convert.ToDateTime(drRow("effective_date")), "MM-dd-yyyy")
                itemData.Attributes("termination_date") = Format(Convert.ToDateTime(drRow("termination_date")), "MM-dd-yyyy")
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtStud.Dispose()
            daStud.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    Public Class ComboBoxItem
        Private _text As String
        Private _value As String

        Public Property Text() As String
            Get
                Return _text
            End Get
            Set(ByVal value As String)
                _text = value
            End Set
        End Property

        Public Property Value() As String
            Get
                Return _value
            End Get
            Set(ByVal value As String)
                _value = value
            End Set
        End Property

    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunBeneficiaryReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "BeneficiariesPlans", ParamList, "xlsx")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub

    Private Sub Support_Beneficiaries_Unload(sender As Object, e As EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
