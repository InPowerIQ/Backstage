''================================================================================================================================
''================================================================================================================================
' This user control is being called from the following pages:
'' Page Name                           Menu Name                           Created By
'' ------------------           --------------------------------     ------------------------------------------
'' PayrollClientInfo.aspx              Payroll                              Saranya
''================================================================================================================================
''Following code should be added in calling programs :
''
'' Pass CLIENT_PAY_INFO_ID while calling the usercontrol as a hiddenfield(hfPayInfoIdWorkComp)
'' TryCast(ucPayrollBank.FindControl("hfPayInfoIdBank"), HiddenField).Value = hfPayrollid.Value
''
''================================================================================================================================
''
''Modification History:
''
''
'' Who              When           What
''--------        ---------        -------
''
''Saranya.K       12-Mar-15      Intial
''Palani          05-Oct-15      Added new model PayDedERMatchModel and removed PayrollModel for performance issue.
''Saranya.R       02-11-15       Made changes for multiple filter conditions
''Kavikumar       11-Nov-15      Fixed the alignment issues and Insert, Update issues.
''Ramsekar.K      03-Mar-15      Last Check Number Mandatory column implemented, Department Dropdown orber by implemented to rep_loc_code, 
''                               newly order by implemented to gl_number column and Number data type column right alignment fixed.
'' Yogesh R       11-May-16        Added the If Condition while assigning the CurrentFilter function in Page_PreRender event.
'' Saranya. A     01-Sep-16      Account Number and Routing Number column into right align
'' Saranya. A     23-Sep-16      To fix FrozenColumns issue  
''
'' Karthik        30-Nov-16      Fixed issue with grid height.
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Tools_Payroll_ucPayrollBank
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim PBkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsClientPayrollGl.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayBankSitesModel")
        edsDirectDeposits.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayBankSitesModel")
        edsReportingLocation.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayBankSitesModel")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgBank.MasterTableView.GetColumn("DISTRIBUTION_TYPE").CurrentFilterValue = "" Then
            rgBank.MasterTableView.GetColumn("DISTRIBUTION_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBank.MasterTableView.GetColumn("BANK_NAME").CurrentFilterValue = "" Then
            rgBank.MasterTableView.GetColumn("BANK_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBank.MasterTableView.GetColumn("ACCOUNT_NUMBER").CurrentFilterValue = "" Then
            rgBank.MasterTableView.GetColumn("ACCOUNT_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBank.MasterTableView.GetColumn("ROUTING_NUMBER").CurrentFilterValue = "" Then
            rgBank.MasterTableView.GetColumn("ROUTING_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBank.MasterTableView.GetColumn("LAST_CHK_NUM").CurrentFilterValue = "" Then
            rgBank.MasterTableView.GetColumn("LAST_CHK_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgBank.MasterTableView.GetColumn("CHECK_NUM_FORMAT_WIDTH").CurrentFilterValue = "" Then
            rgBank.MasterTableView.GetColumn("CHECK_NUM_FORMAT_WIDTH").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgBank.MasterTableView.GetColumn("REPORTING_LOCATIONS.REP_LOC_CODE").CurrentFilterValue = "" Then
            rgBank.MasterTableView.GetColumn("REPORTING_LOCATIONS.REP_LOC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBank.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.GL_NUMBER").CurrentFilterValue = "" Then
            rgBank.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.GL_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBank.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.DESCRIPTION").CurrentFilterValue = "" Then
            rgBank.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBank.MasterTableView.GetColumn("ABA_NUMBER").CurrentFilterValue = "" Then
            rgBank.MasterTableView.GetColumn("ABA_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBank.MasterTableView.GetColumn("SIGNATURES.NAME").CurrentFilterValue = "" Then
            rgBank.MasterTableView.GetColumn("SIGNATURES.NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each BankCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf BankCol Is GridTemplateColumn Then
                Dim BankClmn As GridTemplateColumn = TryCast(BankCol, GridTemplateColumn)
                BankClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgBank_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBank.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PBkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DIR_DEP_ID").ToString
            End If
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgBank.ClientSettings.Scrolling.FrozenColumnsCount = 2
            rgBank.ClientSettings.Scrolling.ScrollLeft = True
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PBkey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgBank.AllowFilteringByColumn = False
            ClearFilterExpression(rgBank)
            rgBank.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgBank.AllowFilteringByColumn = True
            ClearFilterExpression(rgBank)
            rgBank.Rebind()
            TryCast(rgBank.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgBank.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBank.AllowFilteringByColumn = False
            rgBank.Rebind()
            TryCast(rgBank.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgBank.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgBank)
        End If
    End Sub

    Protected Sub rgBank_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBank.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgBank.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgBank.EditIndexes.Count > 0 Or rgBank.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditBank").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteBank").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                rgBank.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Bank : " + DataBinder.Eval(e.Item.DataItem, "DISTRIBUTION_TYPE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                rgBank.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBank.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("DISTRIBUTION_TYPE").FindControl("rcbDistributionType"), RadComboBox).Focus()
                TryCast(e.Item.FindControl("rntbCheckNumFormateWidth"), RadNumericTextBox).Text = 7
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 10
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 11
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBank.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("DISTRIBUTION_TYPE").FindControl("rcbDistributionType"), RadComboBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 10
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 11
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
       
    End Sub

    Protected Sub rgBank_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBank.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBank_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBank.ItemInserted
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

    Protected Sub rgBank_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgBank.ItemUpdated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsDirectDeposits_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDirectDeposits.Inserted
        If e.Exception Is Nothing Then
            PBkey = DirectCast(e.Entity, PayBankSitesModel.DIRECT_DEPOSITS).DIR_DEP_ID
        End If
    End Sub

    Protected Sub edsDirectDeposits_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsDirectDeposits.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgBank.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgBank, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdBank.Value = "", "0", hfPayInfoIdBank.Value)
    End Sub

    Protected Sub rgBank_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBank.PreRender
        If PBkey = "" Then
            If rgBank.MasterTableView.Items.Count > 0 And rgBank.EditIndexes.Count = 0 And Not rgBank.MasterTableView.IsItemInserted And rgBank.SelectedIndexes.Count = 0 Then
                rgBank.Items(0).Selected = True
                rgBank.SelectedIndexes.Add(0)
            End If
        Else
            If rgBank.MasterTableView.FindItemByKeyValue("DIR_DEP_ID", Convert.ToInt32(PBkey)) IsNot Nothing Then
                rgBank.MasterTableView.FindItemByKeyValue("DIR_DEP_ID", Convert.ToInt32(PBkey)).Selected = True
            End If
        End If

        If rgBank.EditIndexes.Count = 1 Or rgBank.MasterTableView.IsItemInserted Then
            rgBank.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgBank.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgBank.AllowFilteringByColumn Then
            TryCast(rgBank.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBank.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgBank.AllowFilteringByColumn Then
            TryCast(rgBank.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgBank.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBank.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgBank, "Bank")
        End If

    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim InitInsertButton As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        InitInsertButton.Text = heading
        InitInsertButton.OnClientClick = "return false"
        InitInsertButton.Style.Add("Cursor", "default")
        GridName.MasterTableView.GetColumn("EditBank").Visible = False
        GridName.MasterTableView.GetColumn("DeleteBank").Visible = False
    End Sub

    Protected Sub edsDirectDeposits_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDirectDeposits.Updated
        If e.Exception Is Nothing Then
            PBkey = DirectCast(e.Entity, PayBankSitesModel.DIRECT_DEPOSITS).DIR_DEP_ID
        End If
    End Sub
End Class
