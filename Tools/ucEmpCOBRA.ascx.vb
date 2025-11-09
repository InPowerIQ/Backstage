'' ===============================================================================================================================================================================
'' Modification History:
'' 
''
''  Who             When            What
'' --------         ---------       ------------------------------------------
''
'' KaviKumar                        Inital
'' KaviKumar        01-Oct-2015     Model Name = EnrollFlexModel
'' Shahithya        02-Nov-2015     To Remove Refresh Text

''=============================================================================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.IO


Partial Class Tools_ucEmpCOBRA
    Inherits System.Web.UI.UserControl
    Dim con As New OracleConnection
    Dim l_connstr As New ConnString
    Dim Recpcon As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_ReceipentPart As String
    Dim report As New wsBackStage
    Dim Report_file_name As New OracleParameter

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Recpcon.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsCobraTypes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EnrollFlexModel")
        edsCobra.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EnrollFlexModel")
        edsCobraEnrollEvents.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EnrollFlexModel")
        edsCobraEventTypes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EnrollFlexModel")

        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        If hfCobraContext.Value = "DEPENDANT" Then
            rgCobraLetters.Visible = False
            rbPaymentHistroy.Visible = False
        Else
            rgCobraLetters.Visible = True
            rbPaymentHistroy.Visible = True
        End If

        If Request("Context") = "View" Then
            rgCobraEventDates.MasterTableView.Columns.FindByUniqueName("EditColumn").Visible = False
            rgCobraEventDates.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False

            rgCobraLetters.MasterTableView.Columns.FindByUniqueName("editCobraColumn").Visible = False
        End If

    End Sub

    Protected Sub rgCobraLetters_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCobraLetters.ItemCommand
        rwCOBRAEvents.VisibleOnPageLoad = True
        Dim rcbCobraEnrollTermEvents As RadComboBox = TryCast(e.Item.FindControl("rcbCobraEnrollTermEvents"), RadComboBox)
        If e.CommandName = "Update" Then
            edsCobra.UpdateParameters("ENR_TRM_EVT_ID").DefaultValue = rcbCobraEnrollTermEvents.SelectedValue
        End If
    End Sub

    Protected Sub rgCobraLetters_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCobraLetters.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim Item As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim Recepient As Integer
            Recepient = Item.GetDataKeyValue("RECIPIENT_PTY_ID")

            If e.Item.ItemIndex >= 0 Then
                Dim ibViewAttachment As ImageButton = TryCast(dataitem.FindControl("ibViewCobra"), ImageButton)
                ibViewAttachment.OnClientClick = String.Format("return ibViewCobra_OnClientClick(this,'{0}','{1}')", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CBR_OUT_ID").ToString(), DataBinder.Eval(e.Item.DataItem, "COBRA_LETTER_TYPES.RDF_NAME"))
            End If

            Try
                Recpcon.Open()
                Dim ReceipentParty As String = "SELECT " & _
                                                " SUBSTR (pty_pkg.get_pty_name(" & Recepient & " ),1,128) " & _
                                                " From Dual"

                cmd = New OracleCommand(ReceipentParty, Recpcon)
                l_ReceipentPart = cmd.ExecuteScalar.ToString
            Catch ex As Exception

            Finally
                Recpcon.Close()
                cmd.Dispose()
            End Try

            Dim lblRecipent As Label = TryCast(dataitem.FindControl("lblReceipentName"), Label)
            lblRecipent.Text = l_ReceipentPart
        End If
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode Then
                Dim rcbEnrTermEvent As RadComboBox = TryCast(e.Item.FindControl("rcbCobraEnrollTermEvents"), RadComboBox)
                Dim lblEditDesc As Label = TryCast(e.Item.FindControl("lblEditLetter"), Label)
                Dim EnrTrmItem As New RadComboBoxItem()
                EnrTrmItem.Value = DirectCast(e.Item.DataItem, EnrollFlexModel.COBRA_OUTBOUND_LETTERS).ENROLL_TERM_EVENTS.ENR_TRM_EVT_ID
                EnrTrmItem.Text = DirectCast(e.Item.DataItem, EnrollFlexModel.COBRA_OUTBOUND_LETTERS).ENROLL_TERM_EVENTS.EVENT_CODE
                EnrTrmItem.Selected = True
                rcbEnrTermEvent.Items.Add(EnrTrmItem)
            End If
        End If
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgCobraEventDates.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgCobraLetters.EditIndexes.Count > 0 Or rgCobraLetters.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("editCobraColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False

                End If
            End If
        End If
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCobraEventDates.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("ENR_TRM_EVT_ID").FindControl("rcbCobraEnrollTermEvents"), RadComboBox).Focus()
            TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 29
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 30
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        End If
    End Sub

    Protected Sub rgCobraEventDates_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCobraEventDates.ItemCommand
        rwCOBRAEvents.VisibleOnPageLoad = True
        Dim cbActive As CheckBox = DirectCast(e.Item.FindControl("cbActive"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsCobraTypes.InsertParameters("ACTIVE_FLAG").DefaultValue = IIf(cbActive.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Update" Then
            edsCobraTypes.UpdateParameters("ACTIVE_FLAG").DefaultValue = IIf(cbActive.Checked = True, "Y", "N")
        End If

    End Sub

    Protected Sub rgCobraEventDates_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCobraEventDates.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgCobraEventDates.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)


            If rgCobraEventDates.EditIndexes.Count > 0 Or rgCobraEventDates.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If


            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit COBRA Event Date : " + DataBinder.Eval(e.Item.DataItem, "COBRA_EVENT_DATE_TYPES.CBR_EVT_DT_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")

            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add COBRA Event Date"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCobraEventDates.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("CBR_EVT_DT_ID").FindControl("rcbEventType"), RadComboBox).Focus()
            TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 14
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 15
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCobraEventDates.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("EVENT_DATE").FindControl("rdpEventDate"), RadDatePicker).Focus()
            TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 14
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 15
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        End If
        If Request("Context") = "View" Then
            BindViewPage(rgCobraEventDates, "COBRA Event")
        End If
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)

        DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
        lnkinsBtn.OnClientClick = "return false"
        lnkinsBtn.Text = "COBRA Event"
        lnkinsBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub rgCobraEventDates_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCobraEventDates.PreRender
        If rgCobraEventDates.MasterTableView.Items.Count <> 0 And rgCobraEventDates.SelectedIndexes.Count = 0 And rgCobraEventDates.EditIndexes.Count = 0 And Not rgCobraEventDates.MasterTableView.IsItemInserted Then
            rgCobraEventDates.SelectedIndexes.Add(0)
            rgCobraEventDates.MasterTableView.Items(0).Selected = True
            rgCobraEventDates.MasterTableView.Items(0).FireCommandEvent("RowClick", "")

        End If

        If rgCobraEventDates.EditItems.Count <> 0 Then
            rgCobraEventDates.SelectedIndexes.Add(rgCobraEventDates.EditItems.Item(0).ItemIndex)
            rgCobraEventDates.MasterTableView.Items(rgCobraEventDates.EditItems.Item(0).ItemIndex).Selected = True
            rgCobraEventDates.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgCobraEventDates.EditIndexes.Count = 1 Then
            rgCobraEventDates.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgCobraEventDates.ClientSettings.Selecting.AllowRowSelect = True

        End If
    End Sub


    Protected Sub rbViewReport_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbViewReport.Click
        Dim paramlist As String
        If hfCbrOutID.Value <> "" Then
            paramlist = "+P_CBR_OUT_ID=" + hfCbrOutID.Value
            report.RunReport(hfCbRdfName.Value.ToLower, "PDF", paramlist)

        End If

    End Sub

    Protected Sub rdPaymentPrint_Click(sender As Object, e As System.EventArgs) Handles rdPaymentPrint.Click
        Dim paramlist As String
        paramlist = "+p_grp_id=" + hfCobraGrpID.Value + "+p_pty_id=" + hfCobraPtyID.Value + "+p_asofdate=" + Date.Today
        report.RunReport("cobra_payment_detail", "PDF", paramlist)
    End Sub


    Protected Sub rgCobraLetters_PreRender(sender As Object, e As System.EventArgs) Handles rgCobraLetters.PreRender
        If rgCobraLetters.MasterTableView.Items.Count <> 0 And rgCobraLetters.SelectedIndexes.Count = 0 And rgCobraLetters.EditIndexes.Count = 0 Then
            rgCobraLetters.SelectedIndexes.Add(0)
            rgCobraLetters.MasterTableView.Items(0).Selected = True
            rgCobraLetters.MasterTableView.Items(0).FireCommandEvent("RowClick", "")

        End If

        If rgCobraLetters.EditItems.Count <> 0 Then
            rgCobraLetters.SelectedIndexes.Add(rgCobraLetters.EditItems.Item(0).ItemIndex)
            rgCobraLetters.MasterTableView.Items(rgCobraLetters.EditItems.Item(0).ItemIndex).Selected = True
            rgCobraLetters.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

    End Sub

    Protected Sub rgCobraEventDates_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCobraEventDates.ItemDeleted
        If Not e.Exception Is Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCobraEventDates_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCobraEventDates.ItemInserted
        If Not e.Exception Is Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCobraEventDates_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCobraEventDates.ItemUpdated
        If Not e.Exception Is Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
End Class
