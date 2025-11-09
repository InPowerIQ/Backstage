'=====================================================================================
'' Purpose : To get PM/Immu Admin Code

''   Who                    When                What  
'' ----------            -----------           -------
'' Vijayalakshmi        19-Mar-2015            Initial
''
'' vijayalakshmi         24-Aug-2015            Add a allow row select condition [while insert and edit,the rows are not selected]
'' Jaiyanthi             11-Sep-2015            Set show Filter and Hide Filter
'' prem                 2-Oct-2015              PMModel to change PMAdmin vbside only
''
'' Prasanna             09-Oct-2015             Added Page_Unload Event  
'' Vijayalakshmi        02-Nov-2015             Filter Case sensitive changes 
'' Jaiyanthi            13-Nov-2015             While filtering if we click add means, Hide the filter
'' Vijaya Vaishnavi.J.M  13-Sep-2016            Add StyleSheet
'====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class PM_ImmuAdminCode
    Inherits System.Web.UI.Page
    Dim conImmuCode As New OracleConnection
    Dim cmdImmuCode As New OracleCommand
    Dim l_ConnStr As New ConnString
    Dim dtImmuCode As New DataTable
    Dim ImmuAdminKey As String

    Protected Sub rgImmuAdminCode_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgImmuAdminCode.ItemCommand

        ''while insert and edit select a record

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                ImmuAdminKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_IMM_PRC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ImmuAdminKey = ""
        End If


        If e.CommandName = "PerformInsert" Then
            EDSImmuAdminCode.InsertParameters("PRC_CODE").DefaultValue = TryCast(e.Item.FindControl("rcbImmuAdminCode"), RadComboBox).SelectedValue
        ElseIf e.CommandName = "Update" Then
            EDSImmuAdminCode.UpdateParameters("PRC_CODE").DefaultValue = TryCast(e.Item.FindControl("rcbImmuAdminCode"), RadComboBox).SelectedValue
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgImmuAdminCode.ClientSettings.Selecting.AllowRowSelect = False
            rgImmuAdminCode.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgImmuAdminCode.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgImmuAdminCode.AllowFilteringByColumn = False
            ClearFilterExpression(rgImmuAdminCode)
            rgImmuAdminCode.MasterTableView.ClearSelectedItems()

        End If

        Dim cmdItem As GridCommandItem = DirectCast(rgImmuAdminCode.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgImmuAdminCode.AllowFilteringByColumn = True
            ClearFilterExpression(rgImmuAdminCode)
            rgImmuAdminCode.Rebind()
            TryCast(rgImmuAdminCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgImmuAdminCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgImmuAdminCode.AllowFilteringByColumn = False
            rgImmuAdminCode.Rebind()
            TryCast(rgImmuAdminCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgImmuAdminCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgImmuAdminCode)
        End If
    End Sub

    Protected Sub rgImmuAdminCode_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgImmuAdminCode.ItemDataBound
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim cmdItem As GridCommandItem = DirectCast(rgImmuAdminCode.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

        If TypeOf e.Item Is GridDataItem Then

            If Not e.Item.IsInEditMode And dtImmuCode.Rows.Count > 0 Then
                TryCast(e.Item.FindControl("lblDescription"), Label).Text = dtImmuCode.Select("prc_code = '" & rgImmuAdminCode.MasterTableView.DataKeyValues(e.Item.ItemIndex)("PRC_CODE") & "'")(0)("description")
            End If


            ''To hide edit and delete button  while editing
            If rgImmuAdminCode.EditIndexes.Count > 0 Or rgImmuAdminCode.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DelCmdClmn").Controls(0), ImageButton).Visible = False
                End If

            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkImmuAdmin"), LinkButton).Text = "Edit Immu Admin Code : " + DataBinder.Eval(e.Item.DataItem, "PRC_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkImmuAdmin"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkImmuAdmin"), LinkButton).Style.Add("Cursor", "default")

            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImmuAdmin"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkImmuAdmin"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgImmuAdminCode.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbTitle As RadComboBox = TryCast(edititem("PRC_CODE").FindControl("rcbImmuAdminCode"), RadComboBox)
                    rtbTitle.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgImmuAdminCode.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbTitle As RadComboBox = TryCast(edititem("PRC_CODE").FindControl("rcbImmuAdminCode"), RadComboBox)
                    rtbTitle.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If

    End Sub

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        EDSImmuAdminCode.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMAdminModel")
        If Session("UserName") Is Nothing Then
            Response.Redirect("~/WelcomeScreen.aspx")
        End If

        GetProcCodeDescription()

    End Sub

    Public Sub GetProcCodeDescription()
        conImmuCode = New OracleConnection(l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Try

            Dim daImmuCode As New OracleDataAdapter

            Dim query As String = " SELECT " & _
                                        "  pip.prc_code " & _
                                         " ,pc.description " & _
                                    " FROM " & _
                                        " pm_immu_procedures pip " & _
                                        " JOIN procedure_codes pc ON (pc.prc_code = pip.prc_code) " & _
                                 " ORDER BY " & _
                                         "pc.prc_code "

            conImmuCode.Open()
            cmdImmuCode = New OracleCommand(query, conImmuCode)
            daImmuCode.SelectCommand = cmdImmuCode
            daImmuCode.Fill(dtImmuCode)
            daImmuCode.Dispose()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in getting Immu Admin Code")
        Finally
            cmdImmuCode.Dispose()
            conImmuCode.Close()
        End Try
    End Sub

    Protected Sub rgImmuAdminCode_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgImmuAdminCode.ItemDeleted
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        Title = TryCast(dataitem.FindControl("lblAdminCode"), Label).Text

        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
        End If
    End Sub

    Protected Sub rgImmuAdminCode_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgImmuAdminCode.ItemInserted
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)

        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
        End If
    End Sub

    Protected Sub rgImmuAdminCode_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgImmuAdminCode.ItemUpdated
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    Protected Sub rgImmuAdminCode_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgImmuAdminCode.PreRender
        If ImmuAdminKey = "" Then
            If rgImmuAdminCode.Items.Count > 0 And rgImmuAdminCode.EditIndexes.Count = 0 And Not rgImmuAdminCode.MasterTableView.IsItemInserted And rgImmuAdminCode.SelectedIndexes.Count = 0 Then
                rgImmuAdminCode.Items(0).Selected = True
                rgImmuAdminCode.SelectedIndexes.Add(0)
                rgImmuAdminCode.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgImmuAdminCode.MasterTableView.FindItemByKeyValue("PM_IMM_PRC_ID", Convert.ToInt32(ImmuAdminKey)) IsNot Nothing Then
                rgImmuAdminCode.MasterTableView.FindItemByKeyValue("PM_IMM_PRC_ID", Convert.ToInt32(ImmuAdminKey)).Selected = True
            End If
        End If
        If rgImmuAdminCode.AllowFilteringByColumn Then
            TryCast(rgImmuAdminCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgImmuAdminCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgImmuAdminCode.AllowFilteringByColumn Then
            TryCast(rgImmuAdminCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgImmuAdminCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgImmuAdminCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
        dtImmuCode.Dispose()
    End Sub

    Protected Sub EDSImmuAdminCode_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSImmuAdminCode.Deleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            GetProcCodeDescription()
        End If

    End Sub

    Protected Sub EDSImmuAdminCode_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSImmuAdminCode.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else

            ImmuAdminKey = DirectCast(e.Entity, PMAdmin.PM_IMMU_PROCEDURES).PM_IMM_PRC_ID
            GetProcCodeDescription()
        End If
    End Sub

    Protected Sub EDSImmuAdminCode_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles EDSImmuAdminCode.Inserting
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If

        End If
    End Sub

    Protected Sub EDSImmuAdminCode_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles EDSImmuAdminCode.Selecting
        ''Filter case sensitive changes
        If rgImmuAdminCode.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgImmuAdminCode, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub EDSImmuAdminCode_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSImmuAdminCode.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            ImmuAdminKey = DirectCast(e.Entity, PMAdmin.PM_IMMU_PROCEDURES).PM_IMM_PRC_ID
            GetProcCodeDescription()
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
