'=====================================================================================
'' Purpose : To get Admin/Flex Benefit Types

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            30-Oct-2014           Initial
''  Ramsekar             16-Sep-2015           Added OnClientKeyPressing for ComboBox 
''  Vijayalakshmi        02-Nov-2015           Added Page_unload event and filter casesensitive added in eds selecting event and filter width adjusted
''  Azhagu Subramaniyan  09-Jul-2019           Added style sheet 
'======================================================================================
'' Grid Used 
'' 1.rgFlexBenefitTypes  - EntityDataSource  - edsFlexBenefitTypes , edsIneligibleCode
'' 2.rgBenefitCode       - EntityDataSource  - edsFlextypeBenCode , edsBenCode
''
'=======================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Admin_FlexBenefitTypes
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim l_FlexBenTypeInset As String = ""
    Dim l_FlexBenTypeUpdate As String = ""
    Dim l_FlexBenTypeInsetCount As String = ""
    Dim l_FlexBenTypeUpdateCount As String = ""
    Dim BenefitType As String = ""
    Dim l_BenefitCode As String = ""
    Dim BenCodeKey As String = ""
    Dim FlxBenTypKey As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsFlexBenefitTypes.ConnectionString = l_connstr.GetConnString(Session("userName"), Session("login_pwd"), Session("login_db"), "AdminFlexModel")
        edsBenCode.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdminFlexModel")
        edsIneligibleCode.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdminFlexModel")
        edsFlextypeBenCode.ConnectionString = l_connstr.GetConnString(Session("userName"), Session("login_pwd"), Session("login_db"), "AdminFlexModel")
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        hfFlxBenEdit.Value = ""
    End Sub

    Protected Sub rgFlexBenefitTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFlexBenefitTypes.ItemCommand

        If e.CommandName = "RowClick" Then
            rgBenefitCode.Rebind()
        End If
        If e.CommandName = "ShowFilter" Then
            rgFlexBenefitTypes.AllowFilteringByColumn = True
            TryCast(rgFlexBenefitTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxBenShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFlexBenefitTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxBenShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgFlexBenefitTypes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgFlexBenefitTypes.AllowFilteringByColumn = False
            FlxClearFilter(rgFlexBenefitTypes)
            TryCast(rgFlexBenefitTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxBenShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFlexBenefitTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxBenShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgFlexBenefitTypes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            FlxClearFilter(rgFlexBenefitTypes)
            rgFlexBenefitTypes.Rebind()
            rgFlexBenefitTypes.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgFlexBenefitTypes.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                FlxBenTypKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("FLX_BEN_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            FlxBenTypKey = ""

        End If
    End Sub

    Protected Sub FlxClearFilter(filtergrid As RadGrid)
        For Each FlxCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf FlxCol Is GridTemplateColumn Then
                Dim FlxClumn As GridTemplateColumn = TryCast(FlxCol, GridTemplateColumn)
                FlxClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgFlexBenefitTypes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgFlexBenefitTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgFlexBenefitTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgFlexBenefitTypes.EditIndexes.Count > 0 Or rgFlexBenefitTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkFlxBenShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkFlxBenClearFilter"), LinkButton).Visible = False
                linkinsbtn.Text = "Edit Flex Benefit Type : " + DataBinder.Eval(e.Item.DataItem, "FLX_BEN_TYPE").ToString
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkFlxBenShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkFlxBenClearFilter"), LinkButton).Visible = False
                linkinsbtn.Text = "Add Flex Benefit Type "
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgFlexBenefitTypes.MasterTableView.IsItemInserted Then  ''Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("FLX_BEN_TYPE").FindControl("rtbBenefitType"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgFlexBenefitTypes.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("DESCRIPTION").FindControl("rtbFlexDescription"), RadTextBox).Focus()
            TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

    End Sub

    Protected Sub edsFlexBenefitTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFlexBenefitTypes.Inserted
        If e.Exception Is Nothing Then
            FlxBenTypKey = DirectCast(e.Entity, AdminFlexModel.FLEX_BENEFIT_TYPES).FLX_BEN_ID
        End If
    End Sub

    Protected Sub edsFlexBenefitTypes_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsFlexBenefitTypes.Inserting
        Dim l_FlexBenTypeInset = TryCast(e.Entity, AdminFlexModel.FLEX_BENEFIT_TYPES)
        If l_FlexBenTypeInset IsNot Nothing Then
            Try
                con.Open()
                Dim BentypeInsertCount As String = " SELECT  " & _
                                                                               " COUNT(*) " & _
                                                               " FROM " & _
                                                                              " flex_benefit_types " & _
                                                              " WHERE " & _
                                                                               " FLX_BEN_TYPE = '" & l_FlexBenTypeInset.FLX_BEN_TYPE.Trim.ToUpper & "' "
                cmd = New OracleCommand(BentypeInsertCount, con)
                l_FlexBenTypeInsetCount = cmd.ExecuteScalar()
                If l_FlexBenTypeInsetCount <> "0" Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                ramFlexBenefitTypes.Alert(ex.Message)
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub edsFlexBenefitTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsFlexBenefitTypes.Selecting
        '' Filter Case sensitive changes
        If rgFlexBenefitTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgFlexBenefitTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsFlexBenefitTypes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFlexBenefitTypes.Updated
        If e.Exception Is Nothing Then
            FlxBenTypKey = DirectCast(e.Entity, AdminFlexModel.FLEX_BENEFIT_TYPES).FLX_BEN_ID
        End If

    End Sub



    Protected Sub edsFlexBenefitTypes_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsFlexBenefitTypes.Updating
        Dim l_FlexBenTypeUpdate = TryCast(e.Entity, AdminFlexModel.FLEX_BENEFIT_TYPES)
        If l_FlexBenTypeUpdate IsNot Nothing Then
            Try
                con.Open()
                Dim BentypeUpdateCount As String = " SELECT  " & _
                                                                               " COUNT(*) " & _
                                                               " FROM " & _
                                                                              " flex_benefit_types " & _
                                                              " WHERE " & _
                                                                               " FLX_BEN_TYPE = '" & l_FlexBenTypeUpdate.FLX_BEN_TYPE & "' " & _
                                                                               "AND FLX_BEN_ID <> " & l_FlexBenTypeUpdate.FLX_BEN_ID
                cmd = New OracleCommand(BentypeUpdateCount, con)
                l_FlexBenTypeUpdateCount = cmd.ExecuteScalar()
                If l_FlexBenTypeUpdateCount <> "0" Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                ramFlexBenefitTypes.Alert(ex.Message)
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub rgFlexBenefitTypes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgFlexBenefitTypes.ItemInserted
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        BenefitType = TryCast(edititem.FindControl("rtbBenefitType"), RadTextBox).Text

        If l_FlexBenTypeInsetCount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            ramFlexBenefitTypes.Alert(BenefitType.ToUpper + " - Flex Benefit already exists")
        End If
    End Sub

    Protected Sub rgFlexBenefitTypes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgFlexBenefitTypes.ItemUpdated
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        BenefitType = TryCast(edititem.FindControl("lblEditBenefitType"), Label).Text

        If l_FlexBenTypeUpdateCount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            ramFlexBenefitTypes.Alert(BenefitType.ToUpper + " - Flex Benefit already exists")
        End If
    End Sub

    Protected Sub rgBenefitCode_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBenefitCode.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgBenefitCode.AllowFilteringByColumn = True
            TryCast(rgBenefitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBenefitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgBenefitCode.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBenefitCode.AllowFilteringByColumn = False
            FlxClearFilter(rgBenefitCode)
            TryCast(rgBenefitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBenefitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgBenefitCode.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            FlxClearFilter(rgBenefitCode)
            rgBenefitCode.Rebind()
            rgBenefitCode.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfFlxBenEdit.Value = "YES"
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                BenCodeKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("FLX_TYP_BEN_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            BenCodeKey = ""
        End If

    End Sub

    Protected Sub rgBenefitCode_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgBenefitCode.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgBenefitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgBenefitCode.EditIndexes.Count > 0 Or rgBenefitCode.MasterTableView.IsItemInserted Then
                Dim ImgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    ImgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkBenCodeShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkBenCodeClearFilter"), LinkButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                linkinsbtn.Text = "Edit Benefit Code : " + DataBinder.Eval(e.Item.DataItem, "BENEFIT_CODES.BEN_CODE").ToString
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")

            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkBenCodeShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkBenCodeClearFilter"), LinkButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                linkinsbtn.Text = "Add Benefit Code "
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBenefitCode.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("BENEFIT_CODES.BEN_CODE").FindControl("rcbBenCode"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBenefitCode.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("BENEFIT_CODES.BEN_CODE").FindControl("rcbBenCode"), RadComboBox).Focus()
            TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 2
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 3
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

    End Sub

    Public Sub edsFlextypeBenCode_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_BenefitCode = TryCast(e.Entity, AdminFlexModel.FLEX_TYPE_BEN_CODES)
        If l_BenefitCode IsNot Nothing Then
            l_BenefitCode.BEN_ID = l_BenefitCode.BEN_ID
            l_BenefitCode.FLX_BEN_ID = rgFlexBenefitTypes.SelectedValue
        End If
    End Sub

    Protected Sub rgBenefitCode_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBenefitCode.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBenefitCode_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBenefitCode.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBenefitCode_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgBenefitCode.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgFlexBenefitTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgFlexBenefitTypes.PreRender
        If FlxBenTypKey = "" Then
            If rgFlexBenefitTypes.MasterTableView.Items.Count <> 0 And rgFlexBenefitTypes.SelectedIndexes.Count = 0 And rgFlexBenefitTypes.EditIndexes.Count = 0 And Not rgFlexBenefitTypes.MasterTableView.IsItemInserted Then
                rgFlexBenefitTypes.SelectedIndexes.Add(0)
                rgFlexBenefitTypes.MasterTableView.Items(0).Selected = True
                rgFlexBenefitTypes.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgFlexBenefitTypes.MasterTableView.FindItemByKeyValue("FLX_BEN_ID", Convert.ToInt32(FlxBenTypKey)) IsNot Nothing Then
                rgFlexBenefitTypes.MasterTableView.FindItemByKeyValue("FLX_BEN_ID", Convert.ToInt32(FlxBenTypKey)).Selected = True
                rgFlexBenefitTypes.MasterTableView.FindItemByKeyValue("FLX_BEN_ID", Convert.ToInt32(FlxBenTypKey)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgFlexBenefitTypes.EditItems.Count <> 0 Then
            rgFlexBenefitTypes.SelectedIndexes.Add(rgFlexBenefitTypes.EditItems.Item(0).ItemIndex)
            rgFlexBenefitTypes.MasterTableView.Items(rgFlexBenefitTypes.EditItems.Item(0).ItemIndex).Selected = True
            rgFlexBenefitTypes.EditItems.Item(0).FireCommandEvent("RowClick", "")

        End If
        If rgFlexBenefitTypes.MasterTableView.IsItemInserted Then
            rgBenefitCode.Rebind()
        End If
        If rgFlexBenefitTypes.EditIndexes.Count = 1 Or rgFlexBenefitTypes.MasterTableView.IsItemInserted = True Then
            rgFlexBenefitTypes.ClientSettings.Selecting.AllowRowSelect = False
            rgFlexBenefitTypes.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgFlexBenefitTypes.ClientSettings.Selecting.AllowRowSelect = True
            rgFlexBenefitTypes.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If rgFlexBenefitTypes.AllowFilteringByColumn Then
            TryCast(rgFlexBenefitTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxBenShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFlexBenefitTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxBenShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgFlexBenefitTypes.AllowFilteringByColumn Then
            TryCast(rgFlexBenefitTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxBenShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgFlexBenefitTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxBenShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFlexBenefitTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxBenClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsFlextypeBenCode_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFlextypeBenCode.Inserted
        If e.Exception Is Nothing Then
            BenCodeKey = DirectCast(e.Entity, AdminFlexModel.FLEX_TYPE_BEN_CODES).FLX_TYP_BEN_ID
        End If
    End Sub

    Protected Sub edsFlextypeBenCode_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsFlextypeBenCode.Selecting

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        '' Filter Case sensitive changes
        If rgBenefitCode.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgBenefitCode, e.DataSource.Where).ToUpper
        End If

        e.DataSource.Where += "it.FLX_BEN_ID=" & If(rgFlexBenefitTypes.SelectedValue Is Nothing, "0", rgFlexBenefitTypes.SelectedValue)
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgFlexBenefitTypes.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFlexBenefitTypes.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFlexBenefitTypes.Columns(3).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgBenefitCode.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgBenefitCode.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgBenefitCode_PreRender(sender As Object, e As System.EventArgs) Handles rgBenefitCode.PreRender
        If BenCodeKey = "" Then
            If rgBenefitCode.MasterTableView.Items.Count <> 0 And rgBenefitCode.SelectedIndexes.Count = 0 And rgBenefitCode.EditIndexes.Count = 0 And Not rgBenefitCode.MasterTableView.IsItemInserted Then
                rgBenefitCode.SelectedIndexes.Add(0)
                rgBenefitCode.MasterTableView.Items(0).Selected = True
                rgBenefitCode.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgBenefitCode.MasterTableView.FindItemByKeyValue("FLX_TYP_BEN_ID", Convert.ToInt32(BenCodeKey)) IsNot Nothing Then
                rgBenefitCode.MasterTableView.FindItemByKeyValue("FLX_TYP_BEN_ID", Convert.ToInt32(BenCodeKey)).Selected = True

            End If

        End If
        If rgBenefitCode.AllowFilteringByColumn Then
            TryCast(rgBenefitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBenefitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgBenefitCode.AllowFilteringByColumn Then
            TryCast(rgBenefitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgBenefitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBenefitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsFlextypeBenCode_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFlextypeBenCode.Updated
        If e.Exception Is Nothing Then
            BenCodeKey = DirectCast(e.Entity, AdminFlexModel.FLEX_TYPE_BEN_CODES).FLX_TYP_BEN_ID
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
