'=====================================================================================
'' Purpose : To view the Unposted ERAs
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Santhi                 08-Feb-2016           Initial
''
''  Santhi                 04-Mar-2016           To Bind the Check # Column and Change the Total Amount Format.
''
''  Vijaya Vaishnavi.J.M   13-Sep-2016           Add StyleSheet
''
''  Priyanka C.S.          30-Jan-2019           Changed report calling path via new webservice.
'=====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports ReportsWS

Partial Class PM_UnpostedERA
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim GetFile As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsERAClaims.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Not Page.IsPostBack Then
            rgERAClaims.DataSource = String.Empty
            rdpFromDate.Focus()
        End If
    End Sub

    Protected Sub rbGetERA_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetERA.Click
        BindERAClaims()
    End Sub

    Public Sub BindERAClaims()

        Dim from_date As String = Format(rdpFromDate.SelectedDate, "dd-MMM-yyyy")
        Dim to_date As String = Format(rdpToDate.SelectedDate, "dd-MMM-yyyy")

        Try
            sdsERAClaims.SelectCommand = " SELECT " & _
                                                " ee.edi_era_id         " & _
                                                " , ee.pm_rec_id        " & _
                                                " , ee.check_date       " & _
                                                " , ee.payer_id         " & _
                                                " , ee.payer_name       " & _
                                                " , ee.payee_id         " & _
                                                " , ee.payee_name        " & _
                                                " , ee.total_payment_amt " & _
                                                " , ee.check_number      " & _
                                        " FROM " & _
                                                " edi_eras      ee " & _
                                        " WHERE " & _
                                                " ee.status = 'MATCHED' " & _
                                                " AND ee.pm_rec_id IS NULL " & _
                                                " AND TRUNC(ee.check_date) BETWEEN '" & from_date & "' AND '" & to_date & "'" & _
                                        " ORDER BY " & _
                                                " ee.check_date desc,ee.total_payment_amt "
            rgERAClaims.DataSourceID = sdsERAClaims.ID
            rgERAClaims.Rebind()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
        End Try
    End Sub

    Protected Sub rgERAClaims_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgERAClaims.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgERAClaims.AllowFilteringByColumn = True
            TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            BindERAClaims()

        ElseIf e.CommandName = "RemoveFilter" Then
            rgERAClaims.AllowFilteringByColumn = False
            ERAClaimsClearFilter(rgERAClaims)
            TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            BindERAClaims()

        ElseIf e.CommandName = "ClearFilter" Then
            ERAClaimsClearFilter(rgERAClaims)
            BindERAClaims()
            rgERAClaims.AllowFilteringByColumn = True

        ElseIf e.CommandName = "RebindGrid" Or e.CommandName = "Filter" Or e.CommandName = "Sort" Then
            BindERAClaims()
        End If

        If e.CommandName = "Preview" Then
            Dim OutFileName As String = ""
            Dim paramList As String = ""
            Dim ReportsWSObj As New ReportsWS.wsTelerikReport
            Dim l_EDIERAID As String = rgERAClaims.MasterTableView.DataKeyValues(e.Item.ItemIndex)("edi_era_id")
            paramList = "+P_EDI_ERA_ID=" + l_EDIERAID
            OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "Report_ERA", paramList, "PDF")
            If OutFileName.Split("|")(0) = "ERROR" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(OutFileName.Split("|")(1).ToString)
            Else
                GetFile.ShowBlobDirFile(OutFileName.Split("|")(1).ToString)
            End If
        End If
    End Sub

    Protected Sub ERAClaimsClearFilter(ByVal filtergrid As RadGrid)
        For Each Col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clumn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgERAClaims_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgERAClaims.PreRender
        If rgERAClaims.AllowFilteringByColumn Then
            If rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            End If

        ElseIf Not rgERAClaims.AllowFilteringByColumn Then
            If rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem).Length <> 0 Then
                TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgERAClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgERAClaims.MasterTableView.GetColumn("ERADate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgERAClaims.MasterTableView.GetColumn("PayerID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgERAClaims.MasterTableView.GetColumn("PayerName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgERAClaims.MasterTableView.GetColumn("PayeeName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgERAClaims.MasterTableView.GetColumn("Amount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgERAClaims.MasterTableView.GetColumn("check_number").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
