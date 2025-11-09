'=====================================================================================
'' Purpose : To get Admin/ProcedureCode

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            30-Sep-2014           Initial
''  Ramsekar             16-Sep-2015           Added OnClientKeyPressing for ComboBox 
''  Vijayalakshmi        06-Oct-2015           Changed the Entity Model 'AdminModel' as  'AdminUnderWritingModel'
'=====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services

Partial Class Admin_UWProcdureCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim ProcKey As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsProcdureCodes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdminUnderWritingModel")
    End Sub

    Protected Sub rgProcdureCodes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgProcdureCodes.ItemCommand
        If e.CommandName = "PerformInsert" Then
            edsProcdureCodes.InsertParameters("PRC_ID").DefaultValue = TryCast(e.Item.FindControl("rcbUwProcCodes"), RadComboBox).SelectedValue
        ElseIf e.CommandName = "Update" Then
            edsProcdureCodes.UpdateParameters("PRC_ID").DefaultValue = TryCast(e.Item.FindControl("rcbUwProcCodes"), RadComboBox).SelectedValue
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ProcKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("UW_PRC_CD_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            ProcKey = ""
        End If
        If e.CommandName = "ShowFilter" Then
            rgProcdureCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgProcdureCodes)
            rgProcdureCodes.Rebind()
            TryCast(rgProcdureCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgProcdureCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"


        ElseIf e.CommandName = "RemoveFilter" Then
            rgProcdureCodes.AllowFilteringByColumn = False
            rgProcdureCodes.Rebind()
            TryCast(rgProcdureCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgProcdureCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgProcdureCodes)
        End If
    End Sub

    Protected Sub rgProcdureCodes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgProcdureCodes.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgProcdureCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)


            If rgProcdureCodes.EditIndexes.Count > 0 Or rgProcdureCodes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Procedure Code :  " + DataBinder.Eval(e.Item.DataItem, "PROCEDURE_CODES.PRC_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If


            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgProcdureCodes.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PROCEDURE_CODES.PRC_CODE").FindControl("rcbUwProcCodes"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgProcdureCodes.MasterTableView.IsItemInserted Then    '' Update
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("PROCEDURE_CODES.PRC_CODE").FindControl("rcbUwProcCodes"), RadComboBox).Focus()
            TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 2
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 3
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        End If

        If TypeOf e.Item Is GridEditableItem And Not e.Item.OwnerTableView.IsItemInserted Then
            If e.Item.IsInEditMode Then
                Dim rcbProcCode As RadComboBox = TryCast(e.Item.FindControl("rcbUwProcCodes"), RadComboBox)
                Dim ProcCodeItem As New RadComboBoxItem()
                If DirectCast(e.Item.DataItem, AdminUnderWritingModel.UW_PRC_CODES).PROCEDURE_CODES IsNot Nothing Then
                    ProcCodeItem.Value = DirectCast(e.Item.DataItem, AdminUnderWritingModel.UW_PRC_CODES).PROCEDURE_CODES.PRC_ID
                    ProcCodeItem.Text = DirectCast(e.Item.DataItem, AdminUnderWritingModel.UW_PRC_CODES).PROCEDURE_CODES.PRC_CODE
                    ProcCodeItem.Selected = True
                    rcbProcCode.Items.Add(ProcCodeItem)
                End If
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgProcdureCodes.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgProcdureCodes.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgProcdureCodes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgProcdureCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgProcdureCodes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgProcdureCodes.ItemInserted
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

    Protected Sub rgProcdureCodes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgProcdureCodes.ItemUpdated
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

    Protected Sub rgProcdureCodes_PreRender(sender As Object, e As System.EventArgs) Handles rgProcdureCodes.PreRender
        If ProcKey = "" Then
            If rgProcdureCodes.MasterTableView.Items.Count <> 0 And rgProcdureCodes.SelectedIndexes.Count = 0 And rgProcdureCodes.EditIndexes.Count = 0 And Not rgProcdureCodes.MasterTableView.IsItemInserted Then
                rgProcdureCodes.SelectedIndexes.Add(0)
                rgProcdureCodes.MasterTableView.Items(0).Selected = True
                rgProcdureCodes.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgProcdureCodes.MasterTableView.FindItemByKeyValue("UW_PRC_CD_ID", Convert.ToInt32(ProcKey)) IsNot Nothing Then
                rgProcdureCodes.MasterTableView.FindItemByKeyValue("UW_PRC_CD_ID", Convert.ToInt32(ProcKey)).Selected = True
                rgProcdureCodes.MasterTableView.FindItemByKeyValue("UW_PRC_CD_ID", Convert.ToInt32(ProcKey)).FireCommandEvent("RowClick", "")
            End If
        End If
        If rgProcdureCodes.EditItems.Count <> 0 Then
            rgProcdureCodes.SelectedIndexes.Add(rgProcdureCodes.EditItems.Item(0).ItemIndex)
            rgProcdureCodes.MasterTableView.Items(rgProcdureCodes.EditItems.Item(0).ItemIndex).Selected = True
            rgProcdureCodes.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If
        If rgProcdureCodes.AllowFilteringByColumn Then
            TryCast(rgProcdureCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgProcdureCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgProcdureCodes.AllowFilteringByColumn Then
            TryCast(rgProcdureCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgProcdureCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgProcdureCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsProcdureCodes_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_ProcCode = TryCast(e.Entity, AdminUnderWritingModel.UW_PRC_CODES)
        If l_ProcCode IsNot Nothing Then
            l_ProcCode.PRC_ID = l_ProcCode.PRC_ID
        End If

    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetProcCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Query As String
        Dim match As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        If context("match").ToString <> "" Then
            match = context("match").ToString.ToUpper & "%"
            Query = "SELECT " & _
                        "  pc.prc_id " & _
                        ", pc.prc_code " & _
                        ", pc.description " & _
            " FROM " & _
                          " procedure_codes pc " & _
            " WHERE " & _
                          " pc.prc_code  LIKE '" & match & "'" & _
                          " AND  pc.prc_id NOT IN (select prc_id from uw_PRC_codes) " & _
            " ORDER BY " & _
                             "pc.prc_code "

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(Query, con)
            Dim daProcCode As New OracleDataAdapter(cmd)
            Dim dtProcCode As New DataTable()

            Try
                con.Open()

                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daProcCode.Fill(dtProcCode)
                If endOffset > dtProcCode.Rows.Count Then
                    endOffset = dtProcCode.Rows.Count
                End If

                If endOffset = dtProcCode.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If
                For DataItem As Integer = itemOffset To endOffset - 1

                    Dim rcbItemData As New RadComboBoxItemData()
                    rcbItemData.Text = dtProcCode.Rows(DataItem)("prc_code").ToString()
                    rcbItemData.Value = dtProcCode.Rows(DataItem)("prc_id").ToString()
                    rcbItemData.Attributes.Add("prc_code", dtProcCode.Rows(DataItem)("prc_code").ToString())
                    rcbItemData.Attributes.Add("description", dtProcCode.Rows(DataItem)("description").ToString())
                    result.Add(rcbItemData)
                Next
                comboData.Items = result.ToArray()
                
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtProcCode.Dispose()
                dtProcCode.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub edsProcdureCodes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsProcdureCodes.Inserted
        If e.Exception Is Nothing Then
            ProcKey = DirectCast(e.Entity, AdminUnderWritingModel.UW_PRC_CODES).UW_PRC_CD_ID
        End If
    End Sub

    Protected Sub edsProcdureCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsProcdureCodes.Selecting
        If rgProcdureCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgProcdureCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsProcdureCodes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsProcdureCodes.Updated
        If e.Exception Is Nothing Then
            ProcKey = DirectCast(e.Entity, AdminUnderWritingModel.UW_PRC_CODES).UW_PRC_CD_ID
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
End Class
