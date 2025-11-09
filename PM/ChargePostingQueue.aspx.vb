'=====================================================================================
'' Purpose : To show charge posting queue
''
'' User Controls used:
''
'' User Control Name                        Created By
'' ----------------------------------------------------------------------------------------
'' ucChargePosting.ascx                     Balkis
''
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Prasanna               21-Apr-15          Initial
''  , Balkis
''
''================================================================================================ 

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient

Partial Class PM_ChargePostingQueue
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As OracleCommand
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        EDSReceipts.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMModel")
    End Sub

    Protected Sub EDSReceipts_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles EDSReceipts.Selecting
        If e.DataSource.Where <> "" Then
            e.DataSource.Where += " AND "
        End If

        e.DataSource.Where += "it.STATUS = 'VERIFIED'"
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgReceipts.MasterTableView.GetColumn("GROUPS.NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgReceipts.MasterTableView.GetColumn("INSURANCE_CARRIERS.CARRIER_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgReceipts.MasterTableView.GetColumn("PAYMENT_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgReceipts.MasterTableView.GetColumn("DOCUMENT_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgReceipts.MasterTableView.GetColumn("AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgReceipts.MasterTableView.GetColumn("BILLING_MEMO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgReceipts.MasterTableView.GetColumn("GROUPS.GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        If hfFiltering.Value = "Yes" Then
            rgReceipts.MasterTableView.CommandItemSettings.RefreshText = "Show Filter"
        Else
            rgReceipts.MasterTableView.CommandItemSettings.RefreshText = "Hide Filter"
        End If
        rgReceipts.DataBind()
    End Sub

    Protected Sub rgReceipts_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReceipts.ItemCommand
        If e.CommandName = "RebindGrid" Then
            If hfFiltering.Value = "Yes" Then
                rgReceipts.AllowFilteringByColumn = True
                hfFiltering.Value = "No"
            Else
                rgReceipts.AllowFilteringByColumn = False
                rgReceipts.MasterTableView.GetColumn("GROUPS.NAME").CurrentFilterValue = ""
                rgReceipts.MasterTableView.GetColumn("INSURANCE_CARRIERS.CARRIER_NAME").CurrentFilterValue = ""
                rgReceipts.MasterTableView.GetColumn("PAYMENT_TYPE").CurrentFilterValue = ""
                rgReceipts.MasterTableView.GetColumn("DOCUMENT_NUM").CurrentFilterValue = ""
                rgReceipts.MasterTableView.GetColumn("AMOUNT").CurrentFilterValue = ""
                rgReceipts.MasterTableView.GetColumn("BILLING_MEMO").CurrentFilterValue = ""
                rgReceipts.MasterTableView.GetColumn("GROUPS.GRP_NUM").CurrentFilterValue = ""
                hfFiltering.Value = "Yes"
            End If
        End If
    End Sub

    Protected Sub rgReceipts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReceipts.PreRender
        TryCast(DirectCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("RefreshButton"), Button).Visible = False
    End Sub

    Protected Sub imgbtnAttach_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        'TryCast(ucAttachment.FindControl("hfCurrentContextAttchmtId"), HiddenField).Value = "GRP_ID"
        'TryCast(ucAttachment.FindControl("hfGrpId"), HiddenField).Value = "166"
        'TryCast(ucAttachment.FindControl("hfShowHierarchy"), HiddenField).Value = "Y"
        TryCast(ucAttachment.FindControl("rwAttachment"), RadWindow).VisibleOnPageLoad = True
        TryCast(ucAttachment.FindControl("rwAttachment"), RadWindow).Visible = True

        TryCast(TryCast(ucAttachment.FindControl("rwAttachment"), RadWindow).Controls(0).FindControl("rgAttachment"), RadGrid).MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
        TryCast(TryCast(ucAttachment.FindControl("rwAttachment"), RadWindow).Controls(0).FindControl("rgAttachment"), RadGrid).MasterTableView.GetColumn("EditAttachCommandColumn").Visible = False
        TryCast(TryCast(ucAttachment.FindControl("rwAttachment"), RadWindow).Controls(0).FindControl("rgAttachment"), RadGrid).Rebind()
    End Sub
End Class
