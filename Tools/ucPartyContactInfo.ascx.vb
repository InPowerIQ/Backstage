''================================================================================================================================
' Purpose : To add Contact Info

'    Who             When           What
'' --------        -------        -------
'' Kavikumar       14-Nov-14      Intial
'' Siddharth       02-Nov-15      Fixed the show filter alignment issues and fixed the filtering allows uppercase, lowercase
'' Siddharth       29-Feb-16      Changed the caption in CommandItemTemplate.   
'' Sridevi K R     06-Jun-16      Changed Item Style Wrap- true in Notes column
'' Sridevi K R     24-Jun-16      Changed rgContactInfo_OnGridCreated 
'' Santhi          02-Nov-16      Use GetServerCurrentDate(wsBackStage) function for Retriving CurrentDate in rgContactInfo_OnBatchEditOpened function 
'' Santhi          11-Apr-17      While Updating Termination Date as null check the condition in edsContactInfo_Updating
''================================================================================================================================
' Grid used
' 1. rgContactInfo - EntityDataSource - edsContactInfo, edsContactInfoType

''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Tools_ucPartyContactInfo
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim l_ContactInfo As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        edsContactInfo.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "ucContactsModel")
        edsContactInfoType.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "ucContactsModel")
        If Request("Context") = "View" Then
            rgContactInfo.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            rgContactInfo.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        End If
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
    End Sub

    Protected Sub rgContactInfo_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgContactInfo.ItemCommand
        If e.CommandName = "InitInsert" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)

            Dim newValues As Hashtable = argument.NewValues
            '   newValues.Remove("PLANS.PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE")
        ElseIf e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues
            Dim OldValue As Hashtable = argument.OldValues
        End If

        If e.CommandName = "RebindGrid" Then

        End If

        If e.CommandName = "ShowFilter" Then
            rgContactInfo.AllowFilteringByColumn = True
            TryCast(rgContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContactInfoFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContactInfoFilter"), LinkButton).CommandName = "RemoveFilter"
            rgContactInfo.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgContactInfo.AllowFilteringByColumn = False
            ContactInfoClearFilter(rgContactInfo)
            TryCast(rgContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContactInfoFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContactInfoFilter"), LinkButton).CommandName = "ShowFilter"
            rgContactInfo.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ContactInfoClearFilter(rgContactInfo)
            rgContactInfo.Rebind()
            rgContactInfo.AllowFilteringByColumn = True
        End If


        If e.CommandName = "InitInsert" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            If Not argument.NewValues Is Nothing Then
                l_ContactInfo = argument.NewValues("CONTACT_INFO_TYPES.INF_TYP_CODE")
                Dim oldValues As Hashtable = argument.OldValues
                Dim newValues As Hashtable = argument.NewValues
                newValues.Remove("CONTACT_INFO_TYPES.INF_TYP_CODE")
                newValues.Add("INF_TYP_ID", l_ContactInfo)
            End If
        End If

        If e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            If Not argument.NewValues Is Nothing Then
                l_ContactInfo = argument.NewValues("CONTACT_INFO_TYPES.INF_TYP_CODE")
                Dim oldValues As Hashtable = argument.OldValues
                Dim newValues As Hashtable = argument.NewValues
                newValues.Remove("CONTACT_INFO_TYPES.INF_TYP_CODE")
            End If
        End If
    End Sub

    Protected Sub ContactInfoClearFilter(filtergrid As RadGrid)
        For Each Plncvgcol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Plncvgcol Is GridTemplateColumn Then
                Dim CvgClumn As GridTemplateColumn = TryCast(Plncvgcol, GridTemplateColumn)
                CvgClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgContactInfo_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgContactInfo.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)


            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete the Contact Info - {0}?');", TryCast(dataitem.FindControl("lblContactType"), Label).Text)
            End If

        End If

        If TypeOf e.Item Is GridCommandItem Then
            Dim cmditem As GridCommandItem = TryCast(e.Item, GridCommandItem)
            Dim lnkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
            If Request("Context") = "View" Then
                DirectCast(cmditem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("ibCancelChanges"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("ibSaveChanges"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lbSaveChanges"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lbCancelChanges"), LinkButton).Visible = False
                lnkinsbtn.Text = "Contact Info"
                lnkinsbtn.OnClientClick = "return false"
                lnkinsbtn.Style.Add("Cursor", "default")
            End If
        End If
    End Sub

    Protected Sub rgContactInfo_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgContactInfo.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgContactInfo_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgContactInfo.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgContactInfo_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgContactInfo.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgContactInfo_PreRender(sender As Object, e As System.EventArgs) Handles rgContactInfo.PreRender
        Dim Combobox = DirectCast(rgContactInfo.MasterTableView.GetBatchEditorContainer("CONTACT_INFO_TYPES.INF_TYP_CODE").Controls(1).FindControl("rcbContactType"), RadComboBox)
        Combobox.DataSourceID = "edsContactInfoType"
        Combobox.DataValueField = "INF_TYP_ID"
        Combobox.DataTextField = "INF_TYP_CODE"
        Combobox.DataBind()


        If rgContactInfo.MasterTableView.Items.Count <> 0 And rgContactInfo.MasterTableView.IsItemInserted <> True Then
            If rgContactInfo.SelectedIndexes.Count = 0 And rgContactInfo.EditIndexes.Count = 0 Then
                rgContactInfo.SelectedIndexes.Add(0)
                rgContactInfo.MasterTableView.Items(0).Selected = True
                rgContactInfo.Items(0).FireCommandEvent("RowClick", "")
            End If
        End If


        If rgContactInfo.AllowFilteringByColumn Then
            TryCast(rgContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContactInfoFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContactInfoFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgContactInfo.AllowFilteringByColumn Then
            TryCast(rgContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContactInfoFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContactInfoFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgContactInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkContactInfoClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsContactInfo_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsContactInfo.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.PTY_ID=" & If(hfContactPtyId.Value = "", "0", hfContactPtyId.Value)

        If rgContactInfo.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgContactInfo, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender

        If rgContactInfo.MasterTableView.GetColumn("CONTACT_INFO_TYPES.INF_TYP_CODE").CurrentFilterValue = "" Then
            rgContactInfo.MasterTableView.GetColumn("CONTACT_INFO_TYPES.INF_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgContactInfo.MasterTableView.GetColumn("INFO").CurrentFilterValue = "" Then
            rgContactInfo.MasterTableView.GetColumn("INFO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgContactInfo.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgContactInfo.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgContactInfo.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgContactInfo.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgContactInfo.MasterTableView.GetColumn("QUALIFIER").CurrentFilterValue = "" Then
            rgContactInfo.MasterTableView.GetColumn("QUALIFIER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub edsContactInfo_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsContactInfo.Updating
        If e.Exception IsNot Nothing Then
            ''   e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))

            End If
        Else
            If TryCast(e.Entity, ucContactsModel.CONTACT_INFO).TERMINATION_DATE Is Nothing Then
                TryCast(e.Entity, ucContactsModel.CONTACT_INFO).TERMINATION_DATE = Nothing
            End If
        End If
    End Sub
End Class
