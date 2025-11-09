'========================================================================
' Purpose : Coverage Types
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
''   Saranya       15-Aug-14      Initial 
''
''   Shahithya     05-Oct-2015    Model Name = AdmGeneralModel
''
''  Malathy       02-Nov-2015   show filter, hide filter 
''                              Filter case sensitive changes   
''=======================================================================
'' Modification History:
''
''   Who              When           What
''  --------        ---------       -------
''  Uma             14-Jul-2015    Functionalities & Alignments    
''
'' poorna.K         13-Sep-2016    Add StyleSheeet
'' 
'' Jagatish M		23-NOv-2022		Coverage Plan sort by Display Order. 
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Admin_CoverageTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim editItem As GridEditableItem
    Dim CTkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsCoverageTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmGeneralModel")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgCoverageTypes.MasterTableView.GetColumn("CVG_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgCoverageTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgCoverageTypes.MasterTableView.GetColumn("EDI_COVERAGE_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgCoverageTypes.MasterTableView.GetColumn("DISPLAY_SEQUENCE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
    End Sub

    Protected Sub rgCoverageTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCoverageTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                CTkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CVG_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            CTkey = ""
        End If
        If e.CommandName = "ShowFilter" Then
            rgCoverageTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgCoverageTypes)
            rgCoverageTypes.Rebind()
            TryCast(rgCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCoverageTypes.AllowFilteringByColumn = False
            rgCoverageTypes.Rebind()
            TryCast(rgCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgCoverageTypes)
        End If
    End Sub

    Protected Sub rgCoverageTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCoverageTypes.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing
            If rgCoverageTypes.EditIndexes.Count > 0 Or rgCoverageTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("CoverageTypesEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("CvgDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            ' hide add new record button and show edit imagebutton.
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Coverage Type : " + DataBinder.Eval(e.Item.DataItem, "CVG_TYP_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            ' hide add new record button and show add imagebutton.
            If e.Item.OwnerTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add Coverage Type"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If

        ' set focus and tabindex for insert and cancel imagebutton

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCoverageTypes.MasterTableView.IsItemInserted Then  ' while inserting
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbCvgTypeCode As RadTextBox = TryCast(item("CVG_TYP_CODE").FindControl("rtbCvgTypeCode"), RadTextBox)
            rtbCvgTypeCode.Focus()
            TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        ' set focus and tabindex for update and cancel imagebutton

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCoverageTypes.MasterTableView.IsItemInserted Then  ' while updating
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbCvgTypeCode As RadTextBox = TryCast(item("CVG_TYP_CODE").FindControl("rtbCvgTypeCode"), RadTextBox)
            rtbCvgTypeCode.Focus()
            TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        End If
    End Sub

    Protected Sub rgCoverageTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCoverageTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCoverageTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCoverageTypes.ItemInserted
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

    Protected Sub rgCoverageTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCoverageTypes.ItemUpdated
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

    Protected Sub edsCoverageTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCoverageTypes.Inserted
        If e.Exception Is Nothing Then
            CTkey = DirectCast(e.Entity, AdmGeneralModel.COVERAGE_TYPES).CVG_TYP_ID
        End If
    End Sub

    Protected Sub edsCoverageTypes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCoverageTypes.Inserting
        Dim l_CoverageTypes = TryCast(e.Entity, AdmGeneralModel.COVERAGE_TYPES)
        If l_CoverageTypes IsNot Nothing Then
            l_CoverageTypes.CVG_TYP_CODE = l_CoverageTypes.CVG_TYP_CODE.Trim
        End If
    End Sub

    Protected Sub edsCoverageTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCoverageTypes.Selecting
        If rgCoverageTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgCoverageTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsCoverageTypes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCoverageTypes.Updated
        If e.Exception Is Nothing Then
            CTkey = DirectCast(e.Entity, AdmGeneralModel.COVERAGE_TYPES).CVG_TYP_ID
        End If
    End Sub

    Protected Sub edsCoverageTypes_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCoverageTypes.Updating
        Dim l_CoverageTypes = TryCast(e.Entity, AdmGeneralModel.COVERAGE_TYPES)
        If l_CoverageTypes IsNot Nothing Then
            l_CoverageTypes.CVG_TYP_CODE = l_CoverageTypes.CVG_TYP_CODE.Trim
        End If
    End Sub

    Protected Sub rgCoverageTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCoverageTypes.PreRender
        If CTkey = "" Then
            If rgCoverageTypes.Items.Count > 0 And rgCoverageTypes.EditIndexes.Count = 0 And Not rgCoverageTypes.MasterTableView.IsItemInserted And rgCoverageTypes.SelectedIndexes.Count = 0 Then
                rgCoverageTypes.Items(0).Selected = True
                rgCoverageTypes.SelectedIndexes.Add(0)
                rgCoverageTypes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgCoverageTypes.MasterTableView.FindItemByKeyValue("CVG_TYP_ID", Convert.ToInt32(CTkey)) IsNot Nothing Then
                rgCoverageTypes.MasterTableView.FindItemByKeyValue("CVG_TYP_ID", Convert.ToInt32(CTkey)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgCoverageTypes.AllowFilteringByColumn Then
                TryCast(rgCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgCoverageTypes.AllowFilteringByColumn Then
                TryCast(rgCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clmn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
