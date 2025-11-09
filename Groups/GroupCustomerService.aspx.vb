'================================================================================================================================
' Purpose : To Group Customer Service.

'   Who             When               What
'' --------        -------             -------
''  Sethu          09-Jun-2015         Intial
''
''  Sethu          10-oct-2015         GrpCustServiceModel
''
''  Anandhi        02-Nov-2015         Changed Filter Condition in RadGrid Selecting event
''
''  Anandhi        09-May-2016        To increase group name width and to allow enter key in comment textbox
''
'' Saravanan T     18-Aug-2016        "Comment" Column Tag remove function has been Implemented
''
'' Arantxa         13-Sep-2016         Added Style Sheet
''
'' Surendar        01-Dec-2016         Revisit
''
'' Surendar        12-Jan-2017         Change EDS to SQL datasource
'' ================================================================================================================================
'  Grid used
'  1. rgCustService - EntityDataSource - edsCallType
''
'' R.MANOHARAN      2-Apr-2020          Change the datatype of oracle parameter from 'varchar' into 'char'  – Oracle Migration
''
''''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services

Partial Class GroupCustomerService
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_ConnStr As New ConnString
    Dim l_GrpCustomer As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsCustomerService.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        hforgusrid.Value = Session("org_usr_id")

        If Not Page.IsPostBack Then
            Dim rwCustHist As RadWindow = TryCast(ucHistory.FindControl("rwCustHistroy"), RadWindow)
            rwCustHist.Title = "Call History"
        End If

        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "N"

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "Group_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
    End Sub

    Protected Sub rgCustService_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCustService.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgCustService.AllowFilteringByColumn = True
            TryCast(rgCustService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCustomerServiceShowFilt"), LinkButton).Text = "Hide Filter"
            TryCast(rgCustService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCustomerServiceShowFilt"), LinkButton).CommandName = "RemoveFilter"
            rgCustService.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCustService.AllowFilteringByColumn = False
            CustomerServiceClearFilter(rgCustService)
            TryCast(rgCustService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCustomerServiceShowFilt"), LinkButton).Text = "Show Filter"
            TryCast(rgCustService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCustomerServiceShowFilt"), LinkButton).CommandName = "ShowFilter"
            rgCustService.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            CustomerServiceClearFilter(rgCustService)
            rgCustService.Rebind()
            rgCustService.AllowFilteringByColumn = True
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_cst_call_typ_id As String = ""
            Dim l_called_by As String = ""
            Dim l_contact_info As String = ""
            Dim l_cst_source As String = ""
            Dim l_cs_rep_comment As String = ""
            Dim l_call_time As String = ""
            Dim l_cst_call_id As String = ""
            Dim l_mode As String = ""
            If e.CommandName = "PerformInsert" Then
                l_cst_call_typ_id = TryCast(e.Item.FindControl("rcbCallTypeCode"), RadComboBox).SelectedValue.ToString
                l_called_by = TryCast(e.Item.FindControl("rtbCalledBy"), RadTextBox).Text
                l_contact_info = TryCast(e.Item.FindControl("rtbContact"), RadTextBox).Text
                l_cst_source = TryCast(e.Item.FindControl("rcbSource"), RadComboBox).SelectedValue.ToString
                l_cs_rep_comment = rtbRepComment.Text
                l_call_time = DateAndTime.Now.ToString("MM-dd-yyyy hh:mm:ss tt")
                l_cst_call_id = ""
                l_mode = "INSERT"
            End If

            If e.CommandName = "Update" Then
                l_cst_call_typ_id = ""
                l_called_by = TryCast(e.Item.FindControl("rtbCalledBy"), RadTextBox).Text
                l_contact_info = TryCast(e.Item.FindControl("rtbContact"), RadTextBox).Text
                l_cst_source = ""
                l_cs_rep_comment = rtbRepComment.Text
                l_call_time = ""
                l_cst_call_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("cst_call_id").ToString()
                l_mode = "UPDATE"
            End If

            If e.CommandName = "Delete" Then
                l_cst_call_typ_id = ""
                l_called_by = ""
                l_contact_info = ""
                l_cst_source = ""
                l_cs_rep_comment = ""
                l_call_time = ""
                l_cst_call_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("cst_call_id").ToString()
                l_mode = "DELETE"
            End If
            SaveCustServ(l_mode, l_cst_call_id, l_cst_call_typ_id, l_called_by, l_contact_info, l_cst_source, l_cs_rep_comment, l_call_time, hfResolve.Value, hfOutCorres.Value, hforgusrid.Value, hfCSTStatus.Value, hfGroupId.Value, hfUserID.Value)
        End If

        If e.CommandName = "RowClick" Or e.CommandName = "Edit" Then
            If e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RepComment") Is Nothing Then
                rtbRepComment.Text = ""
            Else
                rtbRepComment.Text = Regex.Replace(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RepComment").ToString, "[<>]", " ")
            End If
        ElseIf e.CommandName = "InitInsert" Then
            rtbRepComment.Text = ""
        End If

        If e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                If e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RepComment") Is Nothing Then
                    rtbRepComment.Text = ""
                Else
                    rtbRepComment.Text = Regex.Replace(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RepComment").ToString, "[<>]", " ")
                End If
            Else
                rtbRepComment.Text = ""
            End If
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgCustService.ClientSettings.Selecting.AllowRowSelect = False
            rgCustService.ClientSettings.EnablePostBackOnRowClick = False
            rtbRepComment.Enabled = True
            TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox).Enabled = False
        ElseIf e.CommandName = "PerformInsert" Or e.CommandName = "Cancel" Or e.CommandName = "Update" Then
            rgCustService.ClientSettings.Selecting.AllowRowSelect = True
            rgCustService.ClientSettings.EnablePostBackOnRowClick = True
            rtbRepComment.Enabled = False
            TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox).Enabled = True
        End If

        If e.CommandName = "InitInsert" Then
            rgCustService.AllowFilteringByColumn = False
            CustomerServiceClearFilter(rgCustService)
            rgCustService.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_GrpCustomer = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("cst_call_id").ToString

            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_GrpCustomer = ""
        End If

    End Sub

    Private Sub SaveCustServ(ByVal mode As String, ByVal P_CST_CALL_ID As String, ByVal P_CST_CALL_TYP_ID As String, ByVal P_CALLED_BY As String, ByVal P_CONTACT_INFO As String, ByVal P_CST_SOURCE As String, ByVal P_CS_REP_COMMENT As String, ByVal P_CALL_TIME As String, ByVal P_NEEDS_RESFLAG As String, ByVal P_NEEDS_OUT_FLAG As String, ByVal P_CS_ORG_USR_ID As String, ByVal P_CST_STATUS As String, ByVal P_GRP_ID As String, ByVal P_RESOLV_ORG_USR_ID As String)
        Dim CstCallId As New OracleParameter
        Dim errMsg As New OracleParameter
        Dim cmd As New OracleCommand
        Dim Query As String = ""
        Try
            con.Open()
            Query = " BEGIN " & _
                       " IF :P_MODE = 'INSERT' THEN " & _
                            " INSERT INTO " & _
                                " customer_service_calls " & _
                                                    " ( " & _
                                                        " cst_call_typ_id " & _
                                                        " , called_by " & _
                                                        " , contact_info " & _
                                                        " , cst_source " & _
                                                        " , cs_rep_comment " & _
                                                        " , call_time " & _
                                                        " , needs_resolution_flag " & _
                                                        " , needs_out_corr_flag " & _
                                                        " , cs_type " & _
                                                        " , cs_org_usr_id " & _
                                                        " , resolv_org_usr_id " & _
                                                        " , cst_status " & _
                                                        " , grp_id " & _
                                                    ")" & _
                                " VALUES " & _
                                                    "(" & _
                                                    " :P_CST_CALL_TYP_ID  " & _
                                                         ", :P_CALLED_BY  " & _
                                                        " , :P_CONTACT_INFO  " & _
                                                        " , :P_CST_SOURCE " & _
                                                        " , :P_CS_REP_COMMENT " & _
                                                        " , :P_CALL_TIME  " & _
                                                        " , :P_NEEDS_RESFLAG  " & _
                                                        " , :P_NEEDS_OUT_FLAG  " & _
                                                        " , 'GROUP' " & _
                                                        " , :P_CS_ORG_USR_ID " & _
                                                        " , :P_RESOLV_ORG_USR_ID " & _
                                                        " , :P_CST_STATUS  " & _
                                                        " , :P_GRP_ID " & _
                                                     ")" & _
                                " RETURNING cst_call_id INTO :P_CST_CALL_ID ; " & _
                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                " UPDATE " & _
                                                    " customer_service_calls " & _
                                " SET " & _
                                                    " called_by 	    	= :P_CALLED_BY " & _
                                                    " , contact_info     	= :P_CONTACT_INFO " & _
                                                    " , cs_rep_comment    = :P_CS_REP_COMMENT " & _
                                " WHERE " & _
                                                    " cst_call_id = :P_CST_CALL_ID ; " & _
                        " ELSIF :P_MODE = 'DELETE' THEN " & _
                                " DELETE FROM customer_service_calls WHERE cst_call_id = :P_CST_CALL_ID ;" & _
                        " END IF ; " & _
                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                " Exception " & _
                        " WHEN OTHERS THEN " & _
                                " :P_MESSAGE := 'ERR IN CUST_SERVICE_CALLS ' || SQLERRM ; " & _
                                " ROLLBACK ; " & _
                    " END ; "

            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            CstCallId = New OracleParameter("P_CST_CALL_ID", OracleType.Number, 10)
            CstCallId.Direction = ParameterDirection.InputOutput
            If P_CST_CALL_ID = "" Then
                CstCallId.Value = DBNull.Value
            Else
                CstCallId.Value = P_CST_CALL_ID
            End If

            cmd.Parameters.Add(CstCallId)
            cmd.Parameters.Add("P_CST_CALL_TYP_ID", OracleType.Number, 10).Value = IIf(P_CST_CALL_TYP_ID = "", DBNull.Value, P_CST_CALL_TYP_ID)
            cmd.Parameters.Add("P_CALLED_BY", OracleType.VarChar, 30).Value = IIf(P_CALLED_BY = "", DBNull.Value, P_CALLED_BY)
            cmd.Parameters.Add("P_CONTACT_INFO", OracleType.VarChar, 20).Value = IIf(P_CONTACT_INFO = "", DBNull.Value, P_CONTACT_INFO)
            cmd.Parameters.Add("P_CST_SOURCE", OracleType.VarChar, 10).Value = P_CST_SOURCE
            cmd.Parameters.Add("P_CS_REP_COMMENT", OracleType.VarChar, 4000).Value = IIf(P_CS_REP_COMMENT = "", DBNull.Value, P_CS_REP_COMMENT)
            cmd.Parameters.Add("P_CALL_TIME", OracleType.DateTime).Value = IIf(P_CALL_TIME = "", DBNull.Value, P_CALL_TIME)
            cmd.Parameters.Add("P_NEEDS_RESFLAG", OracleType.VarChar, 1).Value = P_NEEDS_RESFLAG
            cmd.Parameters.Add("P_NEEDS_OUT_FLAG", OracleType.VarChar, 1).Value = P_NEEDS_OUT_FLAG
            cmd.Parameters.Add("P_CS_ORG_USR_ID", OracleType.Number, 10).Value = P_CS_ORG_USR_ID
            cmd.Parameters.Add("P_CST_STATUS", OracleType.VarChar, 10).Value = P_CST_STATUS
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = P_GRP_ID
            cmd.Parameters.Add("P_RESOLV_ORG_USR_ID", OracleType.Number, 10).Value = IIf(P_RESOLV_ORG_USR_ID = "", DBNull.Value, P_RESOLV_ORG_USR_ID)
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                If mode = "INSERT" Or mode = "UPDATE" Then
                    l_GrpCustomer = CstCallId.Value
                End If
            Else
                If mode = "DELETE" Then
                    l_GrpCustomer = ""
                End If
                ramGroupCustService.Alert(errMsg.Value.Replace("""", "'"))
            End If

        Catch ex As Exception
            ramGroupCustService.Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rgCustService_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCustService.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = TryCast(rgCustService.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If Not e.Item.IsInEditMode Then
                If e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("OrgUser").ToString = Session("org_usr_id") And
           Format(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CallTime"), "MM-dd-yyyy") = DateAndTime.Now.ToString("MM-dd-yyyy") Then
                Else
                    TryCast(dataItem("GrpCustServEditColumn").Controls(0), ImageButton).Visible = False
                End If
            End If


            ''To hide edit and delete button  while editing
            If rgCustService.EditIndexes.Count > 0 Or rgCustService.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("GrpCustServEditColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeletCustColumn").Controls(0), ImageButton).Visible = False
                    DirectCast(dataItem.FindControl("imgHistory"), ImageButton).Visible = False
                End If
                DirectCast(dataItem.FindControl("imgHistory"), ImageButton).Visible = False
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.Text = "Edit Call Type : " + DataBinder.Eval(e.Item.DataItem, "CallType").ToString
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCustomerServiceShowFilt"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCustomerServiceClearFilter"), LinkButton).Visible = False

            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmditem.FindControl("lnkCustomerServiceShowFilt"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkCustomerServiceClearFilter"), LinkButton).Visible = False
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(e.Item.FindControl("imgHistory"), ImageButton).Visible = False
            End If

            If e.Item.ItemIndex >= 0 Then
                Dim CsRepComment As String = ""
                Dim History As ImageButton = TryCast(e.Item.FindControl("imgHistory"), ImageButton)
                If Not e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RepComment") Is Nothing Then
                    CsRepComment = Regex.Replace(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RepComment").ToString, "[<>]", " ")
                End If
                History.Attributes.Add("onclick", String.Format("javascript: return imgHistory_OnClientClick('{0}','{1}','{2}');", e.Item.ItemIndex, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("cst_call_id").ToString(), CsRepComment))
            End If

            ''For Tab key Purpose while inserting 
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCustService.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item("CallType").FindControl("rcbCallTypeCode"), RadComboBox).Focus()
                    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 11
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 12
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            ''For Tab key Purpose while updating
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCustService.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    rtbRepComment.TabIndex = 4
                    TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 11
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 12
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgCustService_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCustService.PreRender

        If rgCustService.AllowFilteringByColumn Then
            TryCast(rgCustService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCustomerServiceShowFilt"), LinkButton).Text = "Hide Filter"
            TryCast(rgCustService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCustomerServiceShowFilt"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCustService.AllowFilteringByColumn Then
            TryCast(rgCustService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCustomerServiceShowFilt"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCustService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCustomerServiceShowFilt"), LinkButton).Text = "Show Filter"
            TryCast(rgCustService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCustomerServiceClearFilter"), LinkButton).Visible = False
        End If

        If l_GrpCustomer = "" Then
            If rgCustService.MasterTableView.Items.Count <> 0 And rgCustService.MasterTableView.IsItemInserted <> True Then
                If rgCustService.SelectedIndexes.Count = 0 And rgCustService.EditIndexes.Count = 0 Then
                    rgCustService.SelectedIndexes.Add(0)
                    rgCustService.MasterTableView.Items(0).Selected = True
                    rgCustService.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgCustService.MasterTableView.FindItemByKeyValue("cst_call_id", Convert.ToDecimal(l_GrpCustomer)) IsNot Nothing Then
                rgCustService.MasterTableView.FindItemByKeyValue("cst_call_id", Convert.ToDecimal(l_GrpCustomer)).Selected = True
            End If
        End If

        If rgCustService.EditIndexes.Count > 0 Then
            rgCustService.EditItems(0).Selected = True
            rgCustService.EditItems(0).FireCommandEvent("RowClick", "")
        End If

        If rgCustService.Items.Count = 0 Then
            rtbRepComment.Text = ""
        End If
    End Sub

    Protected Sub rgCustService_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCustService.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                e.KeepInInsertMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCustService_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCustService.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCustService_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCustService.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                e.KeepInEditMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub btnGrpSel_Click(sender As Object, e As System.EventArgs) Handles btnGrpSel.Click
        rgCustService.Rebind()
    End Sub

    Protected Sub CustomerServiceClearFilter(ByVal filtergrid As RadGrid)
        For Each CustomerServiceCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf CustomerServiceCol Is GridTemplateColumn Then
                Dim CustomerServiceClumn As GridTemplateColumn = TryCast(CustomerServiceCol, GridTemplateColumn)
                CustomerServiceClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCallType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = "SELECT " & _
                   "  csct.cst_call_typ_id" & _
                   " , csct.cst_call_typ_code		        Type " & _
                   " , csct.description  		        Description " & _
                   " , csct.needs_resolution_flag 	    Resolve " & _
                   " , csct.needs_out_corr_flag	        OutCorres " & _
                   " , ou.username			            UserName " & _
                   " , csct.def_supr_usr_id             UserID " & _
               " FROM " & _
                   " cust_service_call_types csct " & _
                   " LEFT JOIN organization_users ou ON ( ou.org_usr_id = csct.def_supr_usr_id ) " & _
               " WHERE " & _
                   " csct.cs_type = 'GROUP' " & _
               " ORDER BY " & _
                   " csct.cst_call_typ_code ASC "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daTyp As New OracleDataAdapter(cmd)
        Dim dtTyp As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daTyp.Fill(dtTyp)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtTyp.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("Type").ToString()
                itemData.Value = dtRow("cst_call_typ_id").ToString()
                itemData.Attributes("Description") = dtRow("Description").ToString()
                itemData.Attributes("Resolve") = dtRow("Resolve").ToString()
                itemData.Attributes("OutCorres") = dtRow("OutCorres").ToString()
                itemData.Attributes("UserName") = dtRow("UserName").ToString()
                itemData.Attributes("UserID") = dtRow("UserID").ToString()
                result.Add(itemData)
            Next

            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtTyp.Dispose()
            daTyp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData

    End Function

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgCustService.MasterTableView.GetColumn("CallType").CurrentFilterValue = "" Then
            rgCustService.MasterTableView.GetColumn("CallType").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCustService.MasterTableView.GetColumn("CalledBY").CurrentFilterValue = "" Then
            rgCustService.MasterTableView.GetColumn("CalledBY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCustService.MasterTableView.GetColumn("ContactInfo").CurrentFilterValue = "" Then
            rgCustService.MasterTableView.GetColumn("ContactInfo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCustService.MasterTableView.GetColumn("Source").CurrentFilterValue = "" Then
            rgCustService.MasterTableView.GetColumn("Source").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCustService.MasterTableView.GetColumn("Status").CurrentFilterValue = "" Then
            rgCustService.MasterTableView.GetColumn("Status").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCustService.MasterTableView.GetColumn("CsRep").CurrentFilterValue = "" Then
            rgCustService.MasterTableView.GetColumn("CsRep").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCustService.MasterTableView.GetColumn("Resolver").CurrentFilterValue = "" Then
            rgCustService.MasterTableView.GetColumn("Resolver").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCustService.MasterTableView.GetColumn("ResolverComment").CurrentFilterValue = "" Then
            rgCustService.MasterTableView.GetColumn("ResolverComment").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
