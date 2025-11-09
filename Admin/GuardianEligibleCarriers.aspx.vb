'========================================================================
' Purpose : Guardian Eligible Carriers
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
'' Poorna k         24-Jan-17       Initial 

Imports System.Web.Services
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Admin_GuardianEligibleCarriers
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim GuardianEligCarrId As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsGuardian.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PartyModel")
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgGuardEligCarriers.MasterTableView.GetColumn("PARTIES.PTY_NUM").CurrentFilterValue = "" Then
            rgGuardEligCarriers.MasterTableView.GetColumn("PARTIES.PTY_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGuardEligCarriers.MasterTableView.GetColumn("PARTIES.NAME").CurrentFilterValue = "" Then
            rgGuardEligCarriers.MasterTableView.GetColumn("PARTIES.NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getPtyNum(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String = ""
        Dim l_connstr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " & _
                                " pty.pty_num " & _
                                " , pty.name " & _
                                " , pty.pty_id " & _
                " FROM " & _
                                " parties           pty " & _
                                " JOIN party_usages pu  ON (pu.pty_id = pty.pty_id) " & _
                                " JOIN party_types  pt  ON (pt.pty_typ_id = pu.pty_typ_id) " & _
                " WHERE " & _
                                " pty.pty_num LIKE 'GUARDIAN%' " & _
                                " AND pt.pty_typ_code = 'CAR' " & _
                                " AND NOT EXISTS (SELECT 1 FROM guardian_eligible_carriers gec WHERE gec.pty_id = pty.pty_id) " & _
                                "" & _
                " ORDER BY " & _
                                " pty.pty_num "


        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daPlanNum As New OracleDataAdapter(cmd)
        Dim dtPlanNum As New DataTable()

        Try
            con.Open()
            daPlanNum.Fill(dtPlanNum)

            For Each dtRow As DataRow In dtPlanNum.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("pty_num").ToString()
                itemData.Value = dtRow("pty_id").ToString()
                itemData.Attributes("name") = dtRow("name").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("err_msg") = ex.Message.ToString.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtPlanNum.Dispose()
            daPlanNum.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData

    End Function

    Protected Sub rgGuardEligCarriers_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGuardEligCarriers.ItemCommand
        If e.CommandName = "PerformInsert" Then
            Dim rcbPtyNum As String = TryCast(e.Item.FindControl("rcbPtyNum"), RadComboBox).SelectedValue.ToString
            Dim diEffDate As String = TryCast(e.Item.FindControl("rdpEffDate"), RadDatePicker).SelectedDate.ToString
            Dim diTermDAte As String = TryCast(e.Item.FindControl("rdptermdate"), RadDatePicker).SelectedDate.ToString

            edsGuardian.InsertParameters("PTY_ID").DefaultValue = rcbPtyNum
            edsGuardian.InsertParameters("EFFECTIVE_DATE").DefaultValue = diEffDate
            If diTermDAte IsNot Nothing Then
                edsGuardian.InsertParameters("TERMINATION_DATE").DefaultValue = diTermDAte
            End If

        ElseIf e.CommandName = "Update" Then
            Dim diEffDate As String = TryCast(e.Item.FindControl("rdpEffDate"), RadDatePicker).SelectedDate.ToString
            Dim diTermDAte As String = TryCast(e.Item.FindControl("rdptermdate"), RadDatePicker).SelectedDate.ToString

            edsGuardian.UpdateParameters("EFFECTIVE_DATE").DefaultValue = diEffDate
            If diTermDAte IsNot Nothing Then
                edsGuardian.UpdateParameters("TERMINATION_DATE").DefaultValue = diTermDAte
            End If
        End If

        If e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                GuardianEligCarrId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PTY_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            GuardianEligCarrId = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgGuardEligCarriers.AllowFilteringByColumn = True
            ClearFilterExpression(rgGuardEligCarriers)
            rgGuardEligCarriers.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgGuardEligCarriers.AllowFilteringByColumn = False
            rgGuardEligCarriers.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgGuardEligCarriers)
        End If

        '' While initinsert filter need to off
        If e.CommandName = "InitInsert" Then
            rgGuardEligCarriers.AllowFilteringByColumn = False
            ClearFilterExpression(rgGuardEligCarriers)
            rgGuardEligCarriers.MasterTableView.ClearSelectedItems()
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each GuardEligCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf GuardEligCol Is GridTemplateColumn Then
                Dim GuardEligColmn As GridTemplateColumn = TryCast(GuardEligCol, GridTemplateColumn)
                GuardEligColmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgGuardEligCarriers_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgGuardEligCarriers.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgGuardEligCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgGuardEligCarriers.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("DeleteCommand").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("EditCommand").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkGuardian"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkGuardianShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkGuardianClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgGuardEligCarriers_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgGuardEligCarriers.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    
    Protected Sub rgGuardEligCarriers_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgGuardEligCarriers.ItemInserted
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

    Protected Sub rgGuardEligCarriers_PreRender(sender As Object, e As System.EventArgs) Handles rgGuardEligCarriers.PreRender

        If GuardianEligCarrId = "" Then
            If rgGuardEligCarriers.MasterTableView.Items.Count > 0 And rgGuardEligCarriers.SelectedIndexes.Count = 0 And Not rgGuardEligCarriers.MasterTableView.IsItemInserted Then
                rgGuardEligCarriers.MasterTableView.Items(0).Selected = True
                rgGuardEligCarriers.SelectedIndexes.Add(0)
            End If
        Else
            If rgGuardEligCarriers.MasterTableView.FindItemByKeyValue("GUAR_ELIG_CAR_ID", Convert.ToInt32(GuardianEligCarrId)) IsNot Nothing Then
                rgGuardEligCarriers.MasterTableView.FindItemByKeyValue("GUAR_ELIG_CAR_ID", Convert.ToInt32(GuardianEligCarrId)).Selected = True
            End If
        End If

        If rgGuardEligCarriers.AllowFilteringByColumn Then
            TryCast(rgGuardEligCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGuardianShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgGuardEligCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGuardianShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf Not rgGuardEligCarriers.AllowFilteringByColumn Then
            TryCast(rgGuardEligCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGuardianShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgGuardEligCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGuardianShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgGuardEligCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGuardianClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub edsGuardian_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGuardian.Inserted
        If e.Exception Is Nothing Then
            GuardianEligCarrId = TryCast(e.Entity, Model.GUARDIAN_ELIGIBLE_CARRIERS).GUAR_ELIG_CAR_ID
        End If
    End Sub

    Protected Sub edsGuardian_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsGuardian.Selecting
        If e.DataSource.Where <> String.Empty Then
            If rgGuardEligCarriers.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgGuardEligCarriers, e.DataSource.Where).ToUpper
            End If
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub edsGuardian_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGuardian.Updated
        If e.Exception Is Nothing Then
            GuardianEligCarrId = TryCast(e.Entity, Model.GUARDIAN_ELIGIBLE_CARRIERS).GUAR_ELIG_CAR_ID
        End If
    End Sub
End Class
