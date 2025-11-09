'================================================================================================================================
' Purpose : Report for Life Benefit Details.

'   Who             When           What
'' --------        -------        -------
''  Karthik        30-Dec-15       Intial
'' 
''  Karthik        19-Sep-16       Revisit, Loading panel changes.
''
''  Anisha A       29-Jun-2020      Trdx Report Calling Via New Webservice.
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports ReportsWS

Partial Class Account_LifeBenefitDetails
    Inherits System.Web.UI.Page
    Dim l_conn_str As New ConnString
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientBlur = "rcbGroup_OnClientBlur"
        rcbGroup.TabIndex = 5
        sdsFundAllocType.ConnectionString = l_conn_str.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        If Not Page.IsPostBack Then
            rdpBillDate.Focus()
            rbGenerateExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        End If
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function LifeBenefitDetails(ByVal format As String, ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "BillBenefitRep01", paramlist, format)
        Return OutFileName
    End Function
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( p.pln_typ_code like '{0}' OR p.description LIKE '{0}')", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT DISTINCT " & _
                             " p.pln_typ_id " & _
                             " , p.pln_typ_code " & _
                             " , p.description " & _
                    " FROM " & _
                             " plan_types p " & _
                    " WHERE " & _
                             EnterKeyCond &
                    " ORDER BY " & _
                             " p.pln_typ_code "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daPlanTypes As New OracleDataAdapter(cmd)
            Dim dtPlanTypes As New DataTable()

            Try
                con.Open()
                daPlanTypes.Fill(dtPlanTypes)

                For Each dtRow As DataRow In dtPlanTypes.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pln_typ_code").ToString()
                    itemData.Value = dtRow("pln_typ_id").ToString()
                    itemData.Attributes("desc") = dtRow("description").ToString()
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
                dtPlanTypes.Dispose()
                daPlanTypes.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPlanTypesList(ByVal sortExpression As String, ByVal filterCond As String) As Generic.List(Of PlanTypes)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim PlanTypesList As New System.Collections.Generic.List(Of PlanTypes)
        Dim daPlanTypes As New OracleDataAdapter
        Dim dtPlanTypes As New DataTable
        Dim l_plan_types As New PlanTypes

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_plan_types = New PlanTypes
            l_plan_types.ErrMsg = "Session Expired"
            PlanTypesList.Add(l_plan_types)
            Return PlanTypesList
        End If

        If sortExpression = "" Then
            sortExpression = "p.pln_typ_code"
        End If
        Try
            query = " SELECT DISTINCT " & _
                             " p.pln_typ_id " & _
                             " , p.pln_typ_code " & _
                             " , p.description " & _
                    " FROM " & _
                             " plan_types p " & _
                    " WHERE " & _
                             filterCond.ToUpper &
                    " ORDER BY " & sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daPlanTypes.SelectCommand = cmd
            daPlanTypes.Fill(dtPlanTypes)
            For Each drPlnTypes As DataRow In dtPlanTypes.Rows
                l_plan_types = New PlanTypes
                l_plan_types.pln_typ_id = drPlnTypes("pln_typ_id").ToString
                l_plan_types.pln_typ_code = drPlnTypes("pln_typ_code").ToString
                l_plan_types.desc = drPlnTypes("description").ToString
                l_plan_types.ErrMsg = "SUCCESS"
                PlanTypesList.Add(l_plan_types)
            Next
        Catch ex As Exception
            l_plan_types = New PlanTypes
            l_plan_types.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PlanTypesList.Add(l_plan_types)
        Finally
            con.Close()
            cmd.Dispose()
            daPlanTypes.Dispose()
            dtPlanTypes.Dispose()
        End Try
        Return PlanTypesList
    End Function

    Public Class PlanTypes
        Private _pln_typ_id As String
        Private _pln_typ_code As String
        Private _desc As String
        Private _ErrMsg As String

        Public Property pln_typ_id As String
            Get
                Return Me._pln_typ_id
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_id <> value Then
                    Me._pln_typ_id = value
                End If
            End Set
        End Property

        Public Property pln_typ_code As String
            Get
                Return Me._pln_typ_code
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_code <> value Then
                    Me._pln_typ_code = value
                End If
            End Set
        End Property

        Public Property desc As String
            Get
                Return _desc
            End Get
            Set(ByVal value As String)
                If Me._desc <> value Then
                    Me._desc = value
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
End Class
