'===========================================================================================================
'' Purpose :  To add Enroll and Term Events

''  Who                           When                What  
''----------                    -----------         -------
''  Siddharth                   19-sep-2014         Initial
''
''  Shahithya                   05-Oct-2015         Model Name = GeneralModel
''
''   Saravanan Thangaraj        02-Nov-2015         implemented Show filter and Filter insensitive Implemented
''
''  Vignesh                     12-Sep-2016         Added Stylesheet Link.
'===========================================================================================================
' Grid used
' 1. rgEnrlTermEvnts - EntityDataSource - edsEnrlTermEvnts, edsCobraLetterTypes

'===========================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_EnrollAndTerminationEvents
    Inherits System.Web.UI.Page
    Dim EventCode As String = ""
    Dim l_connstr As New ConnString
    Dim l_EnrlAndTerm As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsEnrlTermEvnts.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "GeneralModel")
        edsCobraLetterTypes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "GeneralModel")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgEnrlTermEvnts.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgEnrlTermEvnts.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgEnrlTermEvnts.Columns(3).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgEnrlTermEvnts.Columns(4).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgEnrlTermEvnts.Columns(5).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgEnrlTermEvnts.Columns(6).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgEnrlTermEvnts.Columns(7).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgEnrlTermEvnts.Columns(8).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgEnrlTermEvnts.Columns(9).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgEnrlTermEvnts.Columns(10).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgEnrlTermEvnts.Columns(11).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgEnrlTermEvnts.Columns(12).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgEnrlTermEvnts.Columns(13).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgEnrlTermEvnts.Columns(14).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgEnrlTermEvnts.Columns(15).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgEnrlTermEvnts.Columns(16).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgEnrlTermEvnts.Columns(17).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgEnrlTermEvnts.Columns(18).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgEnrlTermEvnts_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEnrlTermEvnts.ItemCommand
        Dim CbFlag As CheckBox = DirectCast(e.Item.FindControl("CbFlag"), CheckBox)
        Dim CbEmpFlag As CheckBox = DirectCast(e.Item.FindControl("CbEmpFlag"), CheckBox)
        Dim CbPlnFlag As CheckBox = DirectCast(e.Item.FindControl("CbPlnFlag"), CheckBox)
        Dim cbDepFlag As CheckBox = DirectCast(e.Item.FindControl("cbDepFlag"), CheckBox)
        Dim cbCbrFlag As CheckBox = DirectCast(e.Item.FindControl("cbCbrFlag"), CheckBox)
        Dim cbPlnCbrFlag As CheckBox = DirectCast(e.Item.FindControl("cbPlnCbrFlag"), CheckBox)
        Dim cbCbrDepFlag As CheckBox = DirectCast(e.Item.FindControl("cbCbrDepFlag"), CheckBox)
        Dim cbReqLetterFlag As CheckBox = DirectCast(e.Item.FindControl("cbReqLetterFlag"), CheckBox)
        Dim cbMailEmpFlag As CheckBox = DirectCast(e.Item.FindControl("cbMailEmpFlag"), CheckBox)
        Dim cbMailSpouseFlag As CheckBox = DirectCast(e.Item.FindControl("cbMailSpouseFlag"), CheckBox)
        Dim cbMailDepFlag As CheckBox = DirectCast(e.Item.FindControl("cbMailDepFlag"), CheckBox)
        Dim cbMandateFlag As CheckBox = DirectCast(e.Item.FindControl("cbMandateFlag"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsEnrlTermEvnts.InsertParameters("SHOW_USER_FLAG").DefaultValue = IIf(CbFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.InsertParameters("SHOW_USER_EMP_FLAG").DefaultValue = IIf(CbEmpFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.InsertParameters("SHOW_USER_PLN_FLAG").DefaultValue = IIf(CbPlnFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.InsertParameters("SHOW_USER_DEP_FLAG").DefaultValue = IIf(cbDepFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.InsertParameters("SHOW_USER_CBR_FLAG").DefaultValue = IIf(cbCbrFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.InsertParameters("SHOW_USER_PLN_CBR_FLAG").DefaultValue = IIf(cbPlnCbrFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.InsertParameters("SHOW_USER_DEP_CBR_FLAG").DefaultValue = IIf(cbCbrDepFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.InsertParameters("REQUIRED_LETTER_FLAG").DefaultValue = IIf(cbReqLetterFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.InsertParameters("MAIL_EMPLOYEE_FLAG").DefaultValue = IIf(cbMailEmpFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.InsertParameters("MAIL_SPOUSE_FLAG").DefaultValue = IIf(cbMailSpouseFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.InsertParameters("MAIL_DEPENDANT_FLAG").DefaultValue = IIf(cbMailDepFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.InsertParameters("MANDATE_TERM_DATE_FLAG").DefaultValue = IIf(cbMandateFlag.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsEnrlTermEvnts.UpdateParameters("SHOW_USER_FLAG").DefaultValue = IIf(CbFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.UpdateParameters("SHOW_USER_EMP_FLAG").DefaultValue = IIf(CbEmpFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.UpdateParameters("SHOW_USER_PLN_FLAG").DefaultValue = IIf(CbPlnFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.UpdateParameters("SHOW_USER_DEP_FLAG").DefaultValue = IIf(cbDepFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.UpdateParameters("SHOW_USER_CBR_FLAG").DefaultValue = IIf(cbCbrFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.UpdateParameters("SHOW_USER_PLN_CBR_FLAG").DefaultValue = IIf(cbPlnCbrFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.UpdateParameters("SHOW_USER_DEP_CBR_FLAG").DefaultValue = IIf(cbCbrDepFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.UpdateParameters("REQUIRED_LETTER_FLAG").DefaultValue = IIf(cbReqLetterFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.UpdateParameters("MAIL_EMPLOYEE_FLAG").DefaultValue = IIf(cbMailEmpFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.UpdateParameters("MAIL_SPOUSE_FLAG").DefaultValue = IIf(cbMailSpouseFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.UpdateParameters("MAIL_DEPENDANT_FLAG").DefaultValue = IIf(cbMailDepFlag.Checked = True, "Y", "N")
            edsEnrlTermEvnts.UpdateParameters("MANDATE_TERM_DATE_FLAG").DefaultValue = IIf(cbMandateFlag.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Delete" Then
            If e.Item.ItemIndex <> -1 Then
                l_EnrlAndTerm = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ENR_TRM_EVT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Cancel" Then
            l_EnrlAndTerm = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgEnrlTermEvnts.AllowFilteringByColumn = True
            TryCast(rgEnrlTermEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEnrlTermEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgEnrlTermEvnts.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEnrlTermEvnts.AllowFilteringByColumn = False
            ClearFilter(rgEnrlTermEvnts)
            TryCast(rgEnrlTermEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEnrlTermEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgEnrlTermEvnts.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgEnrlTermEvnts)
            rgEnrlTermEvnts.Rebind()
            rgEnrlTermEvnts.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgEnrlTermEvnts.Rebind()
        End If
    End Sub

    Protected Sub rgEnrlTermEvnts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEnrlTermEvnts.ItemDataBound
     
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgEnrlTermEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide edit and delete button while editing
            If rgEnrlTermEvnts.EditIndexes.Count > 0 Or rgEnrlTermEvnts.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linInsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linInsBtn.Text = "Edit Enroll and Term Event : " + DataBinder.Eval(e.Item.DataItem, "EVENT_CODE").ToString
                linInsBtn.OnClientClick = "return false"
                linInsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linkinsBtn.Text = "Add Enroll and Term Event"
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("Cursor", "default")

            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgEnrlTermEvnts.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 18
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 19
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgEnrlTermEvnts.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 18
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 19
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsEnrlTermEvnts_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_EnrlTermEvnts = TryCast(e.Entity, GeneralModel.ENROLL_TERM_EVENTS)
        If l_EnrlTermEvnts IsNot Nothing Then
            l_EnrlTermEvnts.EVENT_CODE = l_EnrlTermEvnts.EVENT_CODE.Trim
        End If
    End Sub

    Protected Sub rgEnrlTermEvnts_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEnrlTermEvnts.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEnrlTermEvnts_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEnrlTermEvnts.ItemInserted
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

    Protected Sub rgEnrlTermEvnts_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEnrlTermEvnts.ItemUpdated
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

    Protected Sub edsEnrlTermEvnts_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEnrlTermEvnts.Inserted
        If e.Exception Is Nothing Then
            l_EnrlAndTerm = TryCast(e.Entity, GeneralModel.ENROLL_TERM_EVENTS).ENR_TRM_EVT_ID
        End If
    End Sub

    Protected Sub edsEnrlTermEvnts_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEnrlTermEvnts.Selecting
        If e.DataSource.Where <> String.Empty Then
            If rgEnrlTermEvnts.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgEnrlTermEvnts, e.DataSource.Where).ToUpper
            End If
        End If

    End Sub

    Protected Sub edsEnrlTermEvnts_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEnrlTermEvnts.Updated
        If e.Exception Is Nothing Then
            l_EnrlAndTerm = TryCast(e.Entity, GeneralModel.ENROLL_TERM_EVENTS).ENR_TRM_EVT_ID
        End If
    End Sub

    Protected Sub rgEnrlTermEvnts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEnrlTermEvnts.PreRender
        If l_EnrlAndTerm = "" Then
            If rgEnrlTermEvnts.MasterTableView.Items.Count <> 0 And rgEnrlTermEvnts.MasterTableView.IsItemInserted <> True Then
                If rgEnrlTermEvnts.SelectedIndexes.Count = 0 And rgEnrlTermEvnts.EditIndexes.Count = 0 Then
                    rgEnrlTermEvnts.SelectedIndexes.Add(0)
                    rgEnrlTermEvnts.MasterTableView.Items(0).Selected = True
                    rgEnrlTermEvnts.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgEnrlTermEvnts.MasterTableView.FindItemByKeyValue("ENR_TRM_EVT_ID", Convert.ToInt32(l_EnrlAndTerm)) IsNot Nothing Then
                rgEnrlTermEvnts.MasterTableView.FindItemByKeyValue("ENR_TRM_EVT_ID", Convert.ToInt32(l_EnrlAndTerm)).Selected = True
            End If
        End If
        If rgEnrlTermEvnts.AllowFilteringByColumn Then
            TryCast(rgEnrlTermEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEnrlTermEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEnrlTermEvnts.AllowFilteringByColumn Then
            TryCast(rgEnrlTermEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEnrlTermEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEnrlTermEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    Protected Sub ClearFilter(ByVal filtergrid As RadGrid)
        For Each col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf col Is GridTemplateColumn Then
                Dim Clumn As GridTemplateColumn = TryCast(col, GridTemplateColumn)
                Clumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

   
End Class

