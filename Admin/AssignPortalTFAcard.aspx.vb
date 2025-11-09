'=====================================================================================
'' Purpose : Create and Assign TFA Card

''   Who                           When                What  
'' ----------                   -----------           -------
''  Dhamu                   10-Feb-2016           Initial
''
'' Prasanna                 11-Feb-2016           Adjusted the print grid column width
''
'' Sridevi K R              28-Jun-2016           Revisit
''
'' Dhamu                22-Nov-2016         Added New Parameter for Print Option

'' Yogeshkumar KG       27-Dec-2018         To change the report calling Method

'' Sangeetha K          27-Mar-2019         To add new column effective date 
''
'' Sruthi G             25-Mar-2020         cloud migration
'=====================================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports System
Imports System.IO
Imports Telerik.ReportViewer
Imports Telerik.Reporting
Imports Telerik.ReportViewer.WebForms
Imports ReportsWS

Partial Class Admin_AssignPortalTFAcard
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim ErrMsg, tfaGridCardBchId As OracleParameter
    Dim PortalTFACardKey As String = ""
    Dim editItem As GridEditableItem
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsTFAGridCard.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPortUserName.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPrintCard.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If Not Page.IsPostBack Then
            bindTFAgrid(rcbTFAcardStatus.SelectedValue, rcbUserType.SelectedValue)
        End If

        lblError.Text = ""

    End Sub

    Protected Sub rbGetRecord_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetRecord.Click
        bindTFAgrid(rcbTFAcardStatus.SelectedValue, rcbUserType.SelectedValue)
    End Sub

    Private Sub bindTFAgrid(ByVal status As String, ByVal userType As String)
        Dim stausWhere As String = ""
        If status <> "All" Then
            stausWhere = " tgch.status='" & status & "'  " &
                                                                         " AND "
        End If

        Dim Query As String = " SELECT " &
                                        " pu.username " &
                                        " , tgch.tfa_grd_crd_hdr_id " &
                                        " , tgch.port_user_id " &
                                        " , tgch.status " &
                                        " , tgch.notes " &
                                        " , tgch.effective_date " &
                            " FROM  " &
                                        " tfa_grid_card_hdrs tgch  " &
                                        " JOIN portal_users pu ON (pu.port_user_id = tgch.port_user_id) " &
                                " WHERE " &
                                        stausWhere &
                                        " pu.internal_user = '" & userType & "' " &
                            "ORDER BY pu.username, tgch.status"

        sdsTFAGridCard.SelectCommand = Query
        rgTFAGridCard.Rebind()
    End Sub

    Protected Sub rgTFAGridCard_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTFAGridCard.ItemCommand

        If e.CommandName = "PerformInsert" Then
            Dim portUserId As String = TryCast(e.Item.FindControl("rcbUsername"), RadComboBox).SelectedValue
            Dim grdCardHdrId As String = TryCast(e.Item.FindControl("rntbCardNo"), RadNumericTextBox).Text
            Dim status As String = TryCast(e.Item.FindControl("rcbStatus"), RadComboBox).SelectedValue
            Dim effectiveDate As String = TryCast(e.Item.FindControl("rdpEffDate"), RadDatePicker).SelectedDate
            gridCardMngUser(grdCardHdrId, portUserId, IIf(status = "ASSIGNED", "ASSIGN", "DEACTIVATE"), "", effectiveDate)
        ElseIf e.CommandName = "Update" Then
            Dim portUserId As String = TryCast(e.Item.FindControl("hfPortUserId"), HiddenField).Value
            Dim grdCardHdrId As String = TryCast(e.Item.FindControl("lblCardNo"), Label).Text
            Dim status As String = TryCast(e.Item.FindControl("rcbStatus"), RadComboBox).SelectedValue
            Dim notes As String = TryCast(e.Item.FindControl("rtbNotes"), RadTextBox).Text
            Dim effectiveDate As String = TryCast(e.Item.FindControl("rdpEffDate"), RadDatePicker).SelectedDate
            gridCardMngUser(grdCardHdrId, portUserId, IIf(status = "ASSIGNED", "ASSIGN", "DEACTIVATE"), notes, effectiveDate)
        End If
        bindTFAgrid(rcbTFAcardStatus.SelectedValue, rcbUserType.SelectedValue)

        If e.CommandName = "ShowFilter" Then
            rgTFAGridCard.AllowFilteringByColumn = True
            TryCast(rgTFAGridCard.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTFAGridCard.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgTFAGridCard.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTFAGridCard.AllowFilteringByColumn = False
            PortalTFAClearFilter(rgTFAGridCard)
            TryCast(rgTFAGridCard.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTFAGridCard.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgTFAGridCard.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            PortalTFAClearFilter(rgTFAGridCard)
            rgTFAGridCard.Rebind()
            rgTFAGridCard.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            rgTFAGridCard.AllowFilteringByColumn = False
            PortalTFAClearFilter(rgTFAGridCard)
            rgTFAGridCard.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PortalTFACardKey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgTFAGridCard.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgTFAGridCard.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PortalTFACardKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("TFA_GRD_CRD_HDR_ID").ToString
            End If
        End If

    End Sub

    Protected Sub PortalTFAClearFilter(ByVal filtergrid As RadGrid)
        For Each PortalTFACardCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf PortalTFACardCol Is GridColumn Then
                PortalTFACardCol.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    ''Added by Yogeshkumar KG on 17-Jan-2019
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunGridCardReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "GridCard", ParamList, "PDF")
        Return OutFileName
    End Function
    ''Added by Yogeshkumar KG on 18-Jan-2019
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function getPortalUser(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim PortalUserQry As String
        Dim MatchStr As String

        MatchStr = context("matchStr")

        If MatchStr <> "" Then

            PortalUserQry = "SELECT " &
                                    " pu.port_user_id " &
                                    ", pu.username " &
                                    ", pu.internal_user " &
                                    ", pu.tfa_grid_no_of_attempts " &
                                    ", pty_pkg.get_pty_name(pu.pty_id) full_name " &
                            " FROM " &
                                        " portal_users pu " &
                            "WHERE " &
                                    " pu.internal_user = '" & context("InternalUserFlag") & "'    " &
                                    " AND pu.port_user_id NOT IN (SELECT NVL(tgch.port_user_id, 0) FROM tfa_grid_card_hdrs tgch WHERE tgch.status='ASSIGNED') " &
                                    " AND pu.active_flag = 'Y' " &
                                    " AND INSTR(pu.username, UPPER(TRIM('" & MatchStr & "'))) > 0"

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(PortalUserQry, con)
            Dim daPortUser As New OracleDataAdapter(cmd)
            Dim dtPortUser As New DataTable()

            If HttpContext.Current.Session("userName") Is Nothing Then
                itemData = New RadComboBoxItemData()
                itemData.Text = "Session Expired"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            End If

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daPortUser.Fill(dtPortUser)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtPortUser.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("port_user_id").ToString()
                    itemData.Text = dtRow("username").ToString()
                    itemData.Attributes("internal_user") = dtRow("internal_user").ToString()
                    itemData.Attributes("tfa_grid_no_of_attempts") = dtRow("tfa_grid_no_of_attempts").ToString()
                    itemData.Attributes("full_name") = dtRow("full_name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtPortUser.Dispose()
                daPortUser.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    Private Sub bindTFAPrintGrid()
        Dim Query As String = " SELECT " &
                                        " NULL 										                        tfa_grd_crd_bch_id	 " &
                                        " , 'GENERATED TFA GRID CARDS'                                      action_desc " &
                                        " , NULL 					                                        action_date " &
                                        " , status " &
                                        " , COUNT(*)           						                        action_rec_count " &
                                        ", MIN(tfa_grd_crd_hdr_id) || '-' || MAX(tfa_grd_crd_hdr_id)        card_serial  " &
                            " FROM " &
                                        " tfa_grid_card_hdrs " &
                            " WHERE " &
                                        " status = 'NEW' " &
                            " GROUP BY status " &
                            " UNION ALL " &
                            " SELECT " &
                                        " tgch.tfa_grd_crd_bch_id " &
                                        " , tgcb.description " &
                                        " , TO_CHAR(tgcb.action_time, 'MM-DD-YYYY') " &
                                        " , ( " &
                                        " SELECT  " &
                                                " DECODE(COUNT(*), 0, 'PRINTED', 'ASSIGNED') " &
                                        " FROM  " &
                                                " tfa_grid_card_hdrs t  " &
                                        " WHERE  " &
                                                " t.tfa_grd_crd_bch_id = tgch.tfa_grd_crd_bch_id " &
                                                " AND t.status <> 'PRINTED' " &
                                        " )  status " &
                                        " , COUNT(*) " &
                                        ", MIN(tgch.tfa_grd_crd_hdr_id) || '-' || MAX(tgch.tfa_grd_crd_hdr_id)              card_serial  " &
                            " FROM " &
                                        " tfa_grid_card_hdrs tgch " &
                                        " JOIN tfa_grid_card_batches tgcb ON (tgcb.tfa_grd_crd_bch_id = tgch.tfa_grd_crd_bch_id) " &
                            " WHERE " &
                                        " status <> 'NEW' " &
                            " GROUP BY  " &
                                        " tgch.tfa_grd_crd_bch_id " &
                                        " , tgcb.description " &
                                        "  , TO_CHAR(tgcb.action_time, 'MM-DD-YYYY') " &
                            " ORDER BY " &
                                        " tfa_grd_crd_bch_id desc NULLS FIRST"


        sdsPrintCard.SelectCommand = Query
    End Sub

    Protected Sub rcbTFAProcess_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbTFAProcess.SelectedIndexChanged
        If e.Value = "GENERATE_PRINT" Then
            bindTFAPrintGrid()
            rgPrintCard.Rebind()
        ElseIf rcbTFAProcess.SelectedValue = "ASSIGN_DEACTIVATE" Then
        End If
    End Sub

    Protected Sub rbGenerate_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGenerate.Click
        If rcbTFAProcess.SelectedValue = "GENERATE_PRINT" Then
            If rcbGenPrintCardType.SelectedValue = "GENERATE" Then
                generateCard()
            ElseIf rcbGenPrintCardType.SelectedValue = "PRINT" Then
                Dim batchId As String = printCard()
            End If
        End If
    End Sub

    Private Sub gridCardMngUser(ByVal tfaGrdCardHdrId As String, ByVal portUserId As String, ByVal action As String, ByVal Notes As String, ByVal effectiveDate As Date)
        Try
            con.Open()
            cmd = New OracleCommand("tfa_grid_pkg.tfa_grd_crd_mng_usr", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_TFA_GRD_CRD_HDR_ID", OracleType.VarChar, 10).Value = tfaGrdCardHdrId
            cmd.Parameters.Add("P_PORT_USER_ID", OracleType.VarChar, 10).Value = portUserId
            cmd.Parameters.Add("P_ACTION", OracleType.VarChar, 10).Value = action
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = Format(effectiveDate, "dd-MMM-yyyy")
            cmd.Parameters.Add("P_NOTES", OracleType.VarChar, 265).Value = Notes
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                bindTFAPrintGrid()
            ElseIf ErrMsg.Value = "INVALID_TFA_GRID_CARD" Or ErrMsg.Value = "DEACTIVATED_TFA_GRID_CARD" Or ErrMsg.Value = "NEW_TFA_GRID_CARD" Then
                lblError.Text = "Entered TFA Grid Card not yet printed or it may assigned to another User. Please contact Administrator."
            ElseIf ErrMsg.Value = "USER_ALREADY_ASSIGNED_WITH_TFA_GRID_CARD" Then
                lblError.Text = "Entered TFA Grid Card already assigned to another User."
            Else
                lblError.Text = ErrMsg.Value
            End If

        Catch ex As Exception
            lblError.Text = "Problem in Generating Cards. Please contact Administrator."
        Finally
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try
    End Sub

    Private Sub generateCard()
        Try
            con.Open()
            cmd = New OracleCommand("tfa_grid_pkg.tfa_grd_crd_pop_str", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_NO_OF_CARDS", OracleType.VarChar, 10).Value = rntbNoOfCard.Text.ToString
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                lblError.Text = ErrMsg.Value
            Else
                bindTFAPrintGrid()
            End If

        Catch ex As Exception
            lblError.Text = "Problem in Generating Cards. Please contact Administrator."
        Finally
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try
    End Sub

    Function printCard() As String
        Try
            con.Open()
            cmd = New OracleCommand("tfa_grid_pkg.TFA_GRD_CRD_PRINT", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_NO_OF_CARDS", OracleType.VarChar, 10).Value = rntbNoOfCard.Text.ToString
            tfaGridCardBchId = New OracleParameter("P_TFA_GRD_CRD_BCH_ID", OracleType.Char, 20)
            tfaGridCardBchId.Direction = ParameterDirection.Output
            cmd.Parameters.Add(tfaGridCardBchId)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            tfaGridCardBchId.Value = tfaGridCardBchId.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                lblError.Text = ErrMsg.Value
            Else
                bindTFAPrintGrid()
            End If

        Catch ex As Exception
            lblError.Text = "Problem in Generating Cards. Please contact Administrator."
        Finally
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try
        Return tfaGridCardBchId.Value
    End Function

    Protected Sub rgTFAGridCard_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTFAGridCard.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgTFAGridCard.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If Not e.Item.OwnerTableView.IsItemInserted Or Not e.Item.IsInEditMode Then
                Dim lblStatus As Label = TryCast(e.Item.FindControl("lblStatus"), Label)
                If Not lblStatus Is Nothing Then
                    If lblStatus.Text = "DEACTIVATED" Then
                        TryCast(dataitem("EditCmdClmn").Controls(0), ImageButton).Visible = False
                    End If
                End If
            End If

            If rgTFAGridCard.EditIndexes.Count > 0 Or rgTFAGridCard.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Assign Portal TFA Card : " + DataBinder.Eval(e.Item.DataItem, "Username").ToString
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Text = "Add Assign Portal TFA Card"
            End If
        End If
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTFAGridCard.MasterTableView.IsItemInserted Then
            editItem = DirectCast(e.Item, GridEditableItem)
            TryCast(editItem.FindControl("rcbUsername"), RadComboBox).Focus()
            TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 13
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 14
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTFAGridCard.MasterTableView.IsItemInserted Then
            editItem = DirectCast(e.Item, GridEditableItem)
            TryCast(editItem.FindControl("rdpEffDate"), RadDatePicker).Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 13
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 14
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

    End Sub

    Protected Sub rgTFAGridCard_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTFAGridCard.PreRender

        If PortalTFACardKey = "" Then
            If rgTFAGridCard.MasterTableView.Items.Count <> 0 And rgTFAGridCard.SelectedIndexes.Count = 0 And rgTFAGridCard.EditIndexes.Count = 0 And Not rgTFAGridCard.MasterTableView.IsItemInserted Then
                rgTFAGridCard.SelectedIndexes.Add(0)
                rgTFAGridCard.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgTFAGridCard.MasterTableView.FindItemByKeyValue("TFA_GRD_CRD_HDR_ID", Convert.ToDecimal(PortalTFACardKey)) IsNot Nothing Then
                rgTFAGridCard.MasterTableView.FindItemByKeyValue("TFA_GRD_CRD_HDR_ID", Convert.ToDecimal(PortalTFACardKey)).Selected = True
            End If
        End If

        If rgTFAGridCard.AllowFilteringByColumn Then
            TryCast(rgTFAGridCard.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTFAGridCard.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTFAGridCard.AllowFilteringByColumn Then
            TryCast(rgTFAGridCard.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTFAGridCard.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTFAGridCard.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgTFAGridCard.MasterTableView.GetColumn("Username").CurrentFilterValue = "" Then
            rgTFAGridCard.MasterTableView.GetColumn("Username").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTFAGridCard.MasterTableView.GetColumn("TFACardNo").CurrentFilterValue = "" Then
            rgTFAGridCard.MasterTableView.GetColumn("TFACardNo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgTFAGridCard.MasterTableView.GetColumn("Status").CurrentFilterValue = "" Then
            rgTFAGridCard.MasterTableView.GetColumn("Status").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rgPrintCard_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPrintCard.ItemCommand
        If e.CommandName = "Sort" Then
            bindTFAPrintGrid()
        End If
    End Sub

    Protected Sub rgPrintCard_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPrintCard.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim LnkPrnt As LinkButton = DirectCast(e.Item.FindControl("lnkPrint"), LinkButton)
            LnkPrnt.OnClientClick = String.Format("return lnkPrint_OnClientClick('{0}');", e.Item.ItemIndex)
        End If
    End Sub

    Protected Sub rgPrintCard_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPrintCard.PreRender
        If rgPrintCard.MasterTableView.Items.Count <> 0 And rgPrintCard.SelectedIndexes.Count = 0 Then
            rgPrintCard.SelectedIndexes.Add(0)
            rgPrintCard.MasterTableView.Items(0).Selected = True
            rgPrintCard.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If
    End Sub
End Class
