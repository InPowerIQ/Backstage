''====================================================================================
'' Purpose :To Enter current ACA Reporting year and TCC Info

''   Who                     When                What  
'' ----------             -----------          -------
'' Malathy                08-Nov-2016          Initial
''
'' Malathy                03-09-2017           Added TCC Info Tab
'======================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data

Partial Class ACA_ACAReportingYear
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim RepYearkey, ACAUpdInfoKey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsACAReportingYear.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminACAModel")
        edsACAUploadInfo.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminACAModel")
    End Sub

    Protected Sub rgACAReportingYear_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACAReportingYear.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                RepYearkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_REP_YEAR_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            RepYearkey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgACAReportingYear.AllowFilteringByColumn = False
            ClearFilterExpression(rgACAReportingYear)
            rgACAReportingYear.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgACAReportingYear.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgACAReportingYear.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "PerformInsert" Then
            edsACAReportingYear.InsertParameters("CURRENT_YEAR_FLAG").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbCurrentYearFlag"), CheckBox).Checked, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsACAReportingYear.UpdateParameters("CURRENT_YEAR_FLAG").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbCurrentYearFlag"), CheckBox).Checked, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgACAReportingYear.AllowFilteringByColumn = True
            ClearFilterExpression(rgACAReportingYear)
            rgACAReportingYear.Rebind()
            TryCast(rgACAReportingYear.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgACAReportingYear.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgACAReportingYear.AllowFilteringByColumn = False
            rgACAReportingYear.Rebind()
            TryCast(rgACAReportingYear.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgACAReportingYear.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgACAReportingYear)
        End If

    End Sub

    Protected Sub rgACAReportingYear_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgACAReportingYear.ItemDataBound
        Dim cmdItem As GridCommandItem = DirectCast(rgACAReportingYear.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            'Hide edit and delete button while insert/edit
            If rgACAReportingYear.EditIndexes.Count > 0 Or rgACAReportingYear.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditACAReportingYear").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.Text = "Edit ACA Reporting Year : " + DataBinder.Eval(e.Item.DataItem, "REPORT_YEAR").ToString
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
            End If
        End If

        'Hide add new record button while insert
        If e.Item.OwnerTableView.IsItemInserted Then
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
            Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
            lnkAddBtn.OnClientClick = "return false"
            lnkAddBtn.Style.Add("Cursor", "default")
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgACAReportingYear.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("REPORT_YEAR").FindControl("rntbReportYear"), RadNumericTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgACAReportingYear.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("REPORT_YEAR").FindControl("rntbReportYear"), RadNumericTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgACAReportingYear_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgACAReportingYear.PreRender
        If RepYearkey = "" Then
            If rgACAReportingYear.Items.Count > 0 And rgACAReportingYear.EditIndexes.Count = 0 And Not rgACAReportingYear.MasterTableView.IsItemInserted And rgACAReportingYear.SelectedIndexes.Count = 0 Then
                rgACAReportingYear.Items(0).Selected = True
                rgACAReportingYear.SelectedIndexes.Add(0)
            End If
        Else
            If rgACAReportingYear.MasterTableView.FindItemByKeyValue("ACA_REP_YEAR_ID", Convert.ToInt32(RepYearkey)) IsNot Nothing Then
                rgACAReportingYear.MasterTableView.FindItemByKeyValue("ACA_REP_YEAR_ID", Convert.ToInt32(RepYearkey)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgACAReportingYear.AllowFilteringByColumn Then
                TryCast(rgACAReportingYear.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgACAReportingYear.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgACAReportingYear.AllowFilteringByColumn Then
                TryCast(rgACAReportingYear.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgACAReportingYear.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgACAReportingYear.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgACAReportingYear_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgACAReportingYear.ItemInserted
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

    Protected Sub rgACAReportingYear_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgACAReportingYear.ItemUpdated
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

    Protected Sub edsACAReportingYear_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsACAReportingYear.Selecting
        If rgACAReportingYear.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgACAReportingYear, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsACAReportingYear_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsACAReportingYear.Inserted
        If e.Exception Is Nothing Then
            RepYearkey = DirectCast(e.Entity, AdminACAModel.ACA_REPORTING_YEAR).ACA_REP_YEAR_ID
        End If
    End Sub

    Protected Sub edsACAReportingYear_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsACAReportingYear.Updated
        If e.Exception Is Nothing Then
            RepYearkey = DirectCast(e.Entity, AdminACAModel.ACA_REPORTING_YEAR).ACA_REP_YEAR_ID
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        '' rgACAReportingYear
        If rgACAReportingYear.MasterTableView.GetColumn("REPORT_YEAR").CurrentFilterValue = "" Then
            rgACAReportingYear.MasterTableView.GetColumn("REPORT_YEAR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgACAReportingYear.MasterTableView.GetColumn("SUBMISSION_BEGIN_DATE").CurrentFilterValue = "" Then
            rgACAReportingYear.MasterTableView.GetColumn("SUBMISSION_BEGIN_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgACAReportingYear.MasterTableView.GetColumn("SUBMISSION_END_DATE").CurrentFilterValue = "" Then
            rgACAReportingYear.MasterTableView.GetColumn("SUBMISSION_END_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        '' rgACAUploadInfo
        If rgACAUploadInfo.MasterTableView.GetColumn("TCC_ID").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("TCC_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("TCC_PWD").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("TCC_PWD").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("SOFTWARE_ID").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("SOFTWARE_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("EIN").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("EIN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("BUSINESS_NAME").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("BUSINESS_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("LEGAL_NAME").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("LEGAL_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("CITY").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("STATE").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("ZIP").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("CON_PER_FIRST_NAME").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("CON_PER_FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("CON_PER_MIDDLE_INITIAL").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("CON_PER_MIDDLE_INITIAL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("CON_PER_LAST_NAME").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("CON_PER_LAST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("CONTACT_NUMBER").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("CONTACT_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("VENDOR_CON_PER_FIRST_NM").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("VENDOR_CON_PER_FIRST_NM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("VENDOR_CON_PER_MI").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("VENDOR_CON_PER_MI").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("VENDOR_CON_PER_LAST_NM").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("VENDOR_CON_PER_LAST_NM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("VENDOR_CONTACT_NUMBER").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("VENDOR_CONTACT_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("FILE_INDICATOR").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("FILE_INDICATOR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgACAUploadInfo.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgACAUploadInfo.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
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

    Protected Sub rgACAUploadInfo_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACAUploadInfo.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ACAUpdInfoKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_UPD_INFO_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            ACAUpdInfoKey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgACAUploadInfo.AllowFilteringByColumn = False
            ClearFilterExpression(rgACAUploadInfo)
            rgACAUploadInfo.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgACAUploadInfo.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgACAUploadInfo.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgACAUploadInfo.AllowFilteringByColumn = True
            ClearFilterExpression(rgACAUploadInfo)
            rgACAUploadInfo.Rebind()
            TryCast(rgACAUploadInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgACAUploadInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgACAUploadInfo.AllowFilteringByColumn = False
            rgACAUploadInfo.Rebind()
            TryCast(rgACAUploadInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgACAUploadInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgACAUploadInfo)
        End If

    End Sub

    Protected Sub rgACAUploadInfo_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgACAUploadInfo.ItemDataBound
        Dim cmdItem As GridCommandItem = DirectCast(rgACAUploadInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            'Hide edit and delete button while insert/edit
            If rgACAUploadInfo.EditIndexes.Count > 0 Or rgACAUploadInfo.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditACAUploadInfo").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                Dim form As String
                Dim term As String
                Dim FileInd As String
                If DataBinder.Eval(e.Item.DataItem, "FORM_TYPE_CODE").ToString = "B_FORMS" Then
                    form = "1094/1095B"
                Else
                    form = "1094/1095C"
                End If
                If DataBinder.Eval(e.Item.DataItem, "TERMINATION_DATE") Is Nothing Then
                    term = ""
                Else
                    term = Format(DataBinder.Eval(e.Item.DataItem, "TERMINATION_DATE"), "MM-dd-yyyy")
                End If
                If DataBinder.Eval(e.Item.DataItem, "FILE_INDICATOR") Is Nothing Then
                    FileInd = ""
                Else
                    FileInd = DataBinder.Eval(e.Item.DataItem, "FILE_INDICATOR").ToString
                End If
                lnkAddBtn.Text = "Edit Form : " + form + "/ File Indicator : " + FileInd + "/ Eff Date : " + Format(DataBinder.Eval(e.Item.DataItem, "EFFECTIVE_DATE"), "MM-dd-yyyy") + "/ Term Date : " + term
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
            End If
        End If

        'Hide add new record button while insert
        If e.Item.OwnerTableView.IsItemInserted Then
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
            Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
            lnkAddBtn.OnClientClick = "return false"
            lnkAddBtn.Style.Add("Cursor", "default")
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgACAUploadInfo.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("FORM_TYPE_CODE").FindControl("rcbACAForm"), RadComboBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 26
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 27
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgACAUploadInfo.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("FORM_TYPE_CODE").FindControl("rcbACAForm"), RadComboBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 26
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 27
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgACAUploadInfo_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgACAUploadInfo.ItemInserted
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

    Protected Sub rgACAUploadInfo_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgACAUploadInfo.ItemUpdated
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

    Protected Sub rgACAUploadInfo_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgACAUploadInfo.PreRender
        If ACAUpdInfoKey = "" Then
            If rgACAUploadInfo.Items.Count > 0 And rgACAUploadInfo.EditIndexes.Count = 0 And Not rgACAUploadInfo.MasterTableView.IsItemInserted And rgACAUploadInfo.SelectedIndexes.Count = 0 Then
                rgACAUploadInfo.Items(0).Selected = True
                rgACAUploadInfo.SelectedIndexes.Add(0)
            End If
        Else
            If rgACAUploadInfo.MasterTableView.FindItemByKeyValue("ACA_UPD_INFO_ID", Convert.ToInt32(ACAUpdInfoKey)) IsNot Nothing Then
                rgACAUploadInfo.MasterTableView.FindItemByKeyValue("ACA_UPD_INFO_ID", Convert.ToInt32(ACAUpdInfoKey)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgACAUploadInfo.AllowFilteringByColumn Then
                TryCast(rgACAUploadInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgACAUploadInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgACAUploadInfo.AllowFilteringByColumn Then
                TryCast(rgACAUploadInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgACAUploadInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgACAUploadInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsACAUploadInfo_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsACAUploadInfo.Selecting
        If rgACAUploadInfo.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgACAUploadInfo, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsACAUploadInfo_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsACAUploadInfo.Inserted
        If e.Exception Is Nothing Then
            ACAUpdInfoKey = DirectCast(e.Entity, AdminACAModel.ACA_UPLOAD_INFO).ACA_UPD_INFO_ID
        End If
    End Sub

    Protected Sub edsACAUploadInfo_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsACAUploadInfo.Updated
        If e.Exception Is Nothing Then
            ACAUpdInfoKey = DirectCast(e.Entity, AdminACAModel.ACA_UPLOAD_INFO).ACA_UPD_INFO_ID
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
