'=====================================================================================
'' Purpose : To Add Commission 
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Prasanna             14-Apr-2015           Initial

'' Vigneshwari           28-Aug-2015           Allow row select for grid
'' Jaiyanthi             18-Sep-2015          In all Combo Box did Changes for dropDown selection using Tab
'' Palani                02-Oct-2015          Added the new model PMContractSetup instead of PMModel
'' Yogesh                02-Nov-2015          Removed the Refresh text in grid.
''
'' Vigneshwari           13-Nov-2015          focus for commission grid
'' Vignesh Babu.S.S      02-Nov-2016          Added GetServerCurrentDate function to get Current Date. 
'=====================================================================================
' Need to Pass Parameters to this  hidden field
' hfSelContractID
' hfContractMode


Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Tools_ucCommission
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        sdsGLAccount.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsCommission.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PMContractSetup")
        If hfSelContractID.Value <> "" Then
            GetContractEffTermDate()
        End If
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
    End Sub

    Protected Sub rgCommission_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCommission.ItemCommand

        If e.CommandName = "PerformInsert" Then
            edsCommission.InsertParameters("PTY_ID").DefaultValue = TryCast(e.Item.FindControl("ucPartyForGrid").FindControl("rcbPartySearch"), RadComboBox).SelectedValue

        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                hfCommKey.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_REV_SHARE_COMM_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            hfCommKey.Value = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgCommission.ClientSettings.Selecting.AllowRowSelect = False
            rgCommission.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgCommission.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgCommission_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCommission.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim cmdItem As GridCommandItem = DirectCast(rgCommission.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
            Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                lnkinsBtn.Text = String.Format("Edit Commission : {0}", TryCast(e.Item.FindControl("lblEPartyName"), Label).Text)
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                lnkinsBtn.Text = "Add Commission"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")

            End If

            If rgCommission.EditIndexes.Count > 0 Or rgCommission.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If (e.Item.IsInEditMode And rgCommission.MasterTableView.IsItemInserted) Or e.Item.IsInEditMode Then

                If rgCommission.MasterTableView.IsItemInserted Then
                    TryCast(e.Item.FindControl("ucPartyForGrid").FindControl("hfPartyType"), HiddenField).Value = "'AGN', 'AGY', 'BRO'"
                    TryCast(e.Item.FindControl("ucPartyForGrid").FindControl("rcbPartySearch"), RadComboBox).OnClientLoad = "rcbPartySearch_OnClientLoad"
                    TryCast(e.Item.FindControl("ucPartyForGrid").FindControl("rcbPartySearch"), RadComboBox).TabIndex = 100
                    TryCast(e.Item.FindControl("ucPartyForGrid").FindControl("rcbPartySearch"), RadComboBox).Width = 190


                End If

            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCommission.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem.FindControl("ucPartyForGrid").FindControl("rcbPartySearch"), RadComboBox).Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 106
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 107
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCommission.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rdpTermdate As RadDatePicker = TryCast(edititem("TERMINATION_DATE").FindControl("rdpTermdate"), RadDatePicker)
                    rdpTermdate.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 106
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 107
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If
    End Sub

    Protected Sub edsCommission_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCommission.Deleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub edsCommission_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCommission.Inserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If

        Else
            hfCommKey.Value = DirectCast(e.Entity, PMContractSetupModel.PM_REV_SHARE_COMMISSIONS).PM_REV_SHARE_COMM_ID
        End If
    End Sub

    Public Sub GetContractEffTermDate()
        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim drContract As OracleDataReader


        Try
            Dim l_query As String = " SELECT " & _
                                        " TO_CHAR(effective_date,'MM-DD-YYYY')  effective_date " & _
                                        " , TO_CHAR(Termination_date,'MM-DD-YYYY')  Termination_date" & _
                                " FROM " & _
                                        " pm_contracts " & _
                                " WHERE " & _
                                        " pm_contract_id = " & hfSelContractID.Value
            cmd = New OracleCommand(l_query, con)
            con.Open()
            drContract = cmd.ExecuteReader()
            If drContract.HasRows Then
                drContract.Read()
                hfContractEffDate.Value = drContract("effective_date")
                hfContractTermDate.Value = drContract("Termination_date")
                drContract.Close()
            End If
            drContract.Dispose()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message)
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub edsCommission_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCommission.Updated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfCommKey.Value = DirectCast(e.Entity, PMContractSetupModel.PM_REV_SHARE_COMMISSIONS).PM_REV_SHARE_COMM_ID
        End If
    End Sub

    Protected Sub rgCommission_PreRender(sender As Object, e As System.EventArgs) Handles rgCommission.PreRender
        If hfCommKey.Value = "" Then
            If rgCommission.Items.Count > 0 And rgCommission.EditIndexes.Count = 0 And Not rgCommission.MasterTableView.IsItemInserted And rgCommission.SelectedIndexes.Count = 0 Then
                rgCommission.Items(0).Selected = True
                rgCommission.SelectedIndexes.Add(0)
                rgCommission.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgCommission.MasterTableView.FindItemByKeyValue("PM_REV_SHARE_COMM_ID", Convert.ToInt32(hfCommKey.Value)) IsNot Nothing Then
                rgCommission.MasterTableView.FindItemByKeyValue("PM_REV_SHARE_COMM_ID", Convert.ToInt32(hfCommKey.Value)).Selected = True
            End If
        End If

    End Sub

End Class
