'===============================================================
'' Purpose :Update Claim Status and Reprocess the Claims.

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   10-May-2016          Initial
''
''  Saravanan Thangaraj   02-Jun-2016          Added Addtional Patient Search Option.
''
''  Saravanan Thangaraj   20-Jul-2016          Removed the Unwanted row click event in rgInboundRMI for Status unable to Change.

''  Reshma.R              06-Oct-2016          To add Ajax Loading Panel  
''
''  M.Ushanandhini        13-Dec-2016          ucAttachment changed to ucClientAttachment
''
'' Malathy S            05-May-2017           Added Claim Number text box
''
'' Malathy              09-Aug-2018           Added Clear button
''
'' Gowtham RK           31-Dec-2019           Made changes for Member ID
'' , Divyaeswari R
''
'' Vijaya Vaishnavi J M 27-Feb-2020           Changed set_value to set_text in rcbPartySearch_OnClientSelectedIndexChanging function.
''
'' Sahimeenal K         30-Mar-2020           To change the datatype of oracleParameter VarChar to Char
''
''  Anusha S            12-Jun-2020           Changed Report calling path via ReportsWS webservice.
''
'' Sruthi V             09-Nov-2020           Changed Report calling path via ReportsWS webservice.
'=====================================================================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services


Partial Class Claims_InboundRMI
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim report As New wsBackStage
    Dim l_rmiHdrId, rmiDetKey As String
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Public errMsg As New OracleParameter
    Dim Query As String


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If rgInboundRMI.MasterTableView.Items.Count = 0 Then
            rgInboundRMI.DataSourceID = sdsEmpty.ID
        End If
        sdsEmpty.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsInboundRMI.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsRMIDetails.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        TryCast(ucPartyTypeSearch.FindControl("hfPtyType"), HiddenField).Value = "INS"

        If Request("Context") = "View" Then
            rbtnClaim.Visible = False
            rbtnAdjust.Visible = False
            rbtnReprocess.Visible = False
            rbtnRetrieve.Visible = False
            rgInboundRMI.MasterTableView.GetColumn("EditCommandColumn").Display = False
        End If

        If IsPostBack = False Then
            Dim drInboundRMI As OracleDataReader
            Try
                Query = String.Format(" SELECT " &
                                                "	  TRUNC(sysdate)		                      currentDate " &
                                                "	, ecs_pkg.get_org_usr_id(user)			      userID " &
                                                "   , clm_pkg.get_clm_sta_id('ADJUDICATE')        AdjudicateStaID " &
                                                "   , clm_pkg.get_clm_sta_id('CANCEL')            CancelStaID" &
                                        " FROM " &
                                        "	    DUAL ")
                con.Open()
                cmd = New OracleCommand(Query, con)

                drInboundRMI = cmd.ExecuteReader
                If drInboundRMI.HasRows Then
                    drInboundRMI.Read()
                    hfCurrentDate.Value = Format(drInboundRMI("currentDate"), "MM-dd-yyyy")
                    hfReceiverOrgUsrID.Value = drInboundRMI("userID").ToString
                    hfAdjudicateStaID.Value = drInboundRMI("AdjudicateStaID").ToString
                    hfCancelStaID.Value = drInboundRMI("CancelStaID").ToString
                    drInboundRMI.Close()
                End If
                drInboundRMI.Dispose()
            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-30-2020 By Sahimeenal K
    Protected Sub rgInboundRMI_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInboundRMI.ItemCommand
        If e.CommandName = "Update" Then
            Dim ReceiveDate As Date = Nothing
            Dim VoidDate As Date = Nothing

            If hfRMIReceivedDate.Value.ToString() <> "" Then
                ReceiveDate = hfRMIReceivedDate.Value.ToString()
            End If
            If hfRMIVoidDate.Value.ToString() <> "" Then
                VoidDate = hfRMIVoidDate.Value.ToString()
            End If

            Try
                con.Open()
                cmd = New OracleCommand("backst_claim_pkg.upd_inbound_rmi_hdrs", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_RMI_HDR_ID", OracleType.Number, 10).Value = IIf(hfRmiHdrID.Value = "", DBNull.Value, hfRmiHdrID.Value)
                cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 4000).Value = IIf(hfRMIStatus.Value = "", DBNull.Value, hfRMIStatus.Value)
                cmd.Parameters.Add("P_RECEIVER_COMMENTS", OracleType.VarChar, 4000).Value = IIf(hfReceiverComments.Value = "", DBNull.Value, hfReceiverComments.Value)
                cmd.Parameters.Add("P_RECEIVER_ORG_USR_ID", OracleType.Number, 10).Value = IIf(hfReceiverOrgUsrID.Value = "", DBNull.Value, hfReceiverOrgUsrID.Value)
                cmd.Parameters.Add("P_RMI_VOID_DATE", OracleType.DateTime).Value = IIf(hfRMIVoidDate.Value.ToString() = "", DBNull.Value, VoidDate.ToString("dd-MMM-yyyy"))
                cmd.Parameters.Add("P_RMI_RECEIVED_DATE", OracleType.DateTime).Value = IIf(hfRMIReceivedDate.Value.ToString() = "", DBNull.Value, ReceiveDate.ToString("dd-MMM-yyyy"))
                errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                errMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(errMsg)
                cmd.ExecuteNonQuery()
                errMsg.Value = errMsg.Value.ToString().Trim()
                If errMsg.Value.ToString <> "SUCCESS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.Replace("""", "'"))
                End If
            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            rbtnGetRMIs_Click(sender, e)
            l_rmiHdrId = hfRmiHdrID.Value
        End If



        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                l_rmiHdrId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RMI_HDR_ID").ToString
                hfRMIStatus.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("STATUS").ToString
                hfRmiHdrID.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RMI_HDR_ID")
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "Delete" Then
            l_rmiHdrId = ""
        End If
        If e.CommandName = "RowClick" Then
            l_rmiHdrId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RMI_HDR_ID")
            hfClmHdrID.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLM_HDR_ID")
            hfPatientPtyId.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PATIENT_PTY_ID")
            hfRmiHdrID.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RMI_HDR_ID")
            hfClaimStatus.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLAIM_STATUS")
            rgRMIDetails.Rebind()  ' Rebinding child grid
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "Update" Then
            rgInboundRMI.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            rbtnGetRMIs_Click(sender, e)
        End If


        If e.CommandName = "ShowFilter" Then
            rgInboundRMI.AllowFilteringByColumn = True
            TryCast(rgInboundRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInboundRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            setDataSourceInboundRMI()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgInboundRMI.AllowFilteringByColumn = False
            ClearFilterExpression(rgInboundRMI)
            TryCast(rgInboundRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInboundRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            setDataSourceInboundRMI()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgInboundRMI)
            setDataSourceInboundRMI()
            rgInboundRMI.AllowFilteringByColumn = True
        End If
        If e.CommandName = "RebindGrid" Then
            setDataSourceInboundRMI()
        End If

        If e.CommandName = "Filter" Or e.CommandName = "Sort" Then
            setDataSourceInboundRMI()
        End If

    End Sub

    Protected Sub rgInboundRMI_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInboundRMI.ItemDataBound
        If TypeOf e.Item Is GridEditableItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing
            If rgInboundRMI.EditIndexes.Count > 0 Or rgInboundRMI.MasterTableView.IsItemInserted Then
                Dim imgEditCommand As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                Dim imgAttachments As ImageButton = DirectCast(dataitem.FindControl("imgAttachment"), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEditCommand.Visible = False
                    imgAttachments.Visible = False
                End If
            End If
            If TypeOf e.Item Is GridDataItem Then
                If e.Item.IsInEditMode Then
                    DirectCast(dataitem.FindControl("imgAttachment"), ImageButton).Visible = False
                End If
            End If
            ' hide add new record button and show edit  imagebutton.
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.Text = "Edit Claim Ref : " + DataBinder.Eval(e.Item.DataItem, "CLAIM_REF").ToString
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
            End If

            ' hide add new record button and show add  imagebutton.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            Dim imgAttachment As ImageButton = TryCast(e.Item.FindControl("imgAttachment"), ImageButton)
            imgAttachment.Attributes.Add("onclick", String.Format("javascript: return imgAttachment_OnClientClick('{0}','{1}','{2}');", e.Item.ItemIndex, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLM_HDR_ID").ToString(), e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PATIENT_PTY_ID").ToString()))
        End If




        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgInboundRMI.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 23
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 24
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgInboundRMI_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgInboundRMI.ItemUpdated

        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If

    End Sub

    Protected Sub rgInboundRMI_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInboundRMI.PreRender
        If l_rmiHdrId = "" Then
            If rgInboundRMI.Items.Count > 0 And rgInboundRMI.EditIndexes.Count = 0 And Not rgInboundRMI.MasterTableView.IsItemInserted And rgInboundRMI.SelectedIndexes.Count = 0 Then
                rgInboundRMI.Items(0).Selected = True
                rgInboundRMI.SelectedIndexes.Add(0)
                rgInboundRMI.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgInboundRMI.MasterTableView.FindItemByKeyValue("RMI_HDR_ID", Convert.ToDecimal(l_rmiHdrId)) IsNot Nothing Then
                rgInboundRMI.MasterTableView.FindItemByKeyValue("RMI_HDR_ID", Convert.ToDecimal(l_rmiHdrId)).Selected = True
                ' rgInboundRMI.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
                rgInboundRMI.MasterTableView.FindItemByKeyValue("RMI_HDR_ID", Convert.ToDecimal(l_rmiHdrId)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgInboundRMI.MasterTableView.IsItemInserted Or rgInboundRMI.MasterTableView.Items.Count = 0 Then
            rgRMIDetails.Rebind()
        End If

        If rgInboundRMI.EditIndexes.Count = 1 Or rgInboundRMI.MasterTableView.IsItemInserted Then
            rgInboundRMI.ClientSettings.Selecting.AllowRowSelect = False
            rgInboundRMI.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgInboundRMI.ClientSettings.Selecting.AllowRowSelect = True
            rgInboundRMI.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgInboundRMI.AllowFilteringByColumn Then
                TryCast(rgInboundRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgInboundRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgInboundRMI.AllowFilteringByColumn Then
                TryCast(rgInboundRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgInboundRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgInboundRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each InboundCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf InboundCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(InboundCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    'Protected Sub btnRMIView_Click(sender As Object, e As System.EventArgs) Handles btnRMIView.Click
    '    Dim report As New wsBackStage
    '    Dim param As String
    '    param = "+P_RMI_HDR_ID=" & hfRmiHdrID.Value
    '    report.RunReport("rmi_letter", "PDF", param)
    'End Sub

    Protected Sub rbtnGetRMIs_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbtnGetRMIs.Click

        hfInboundRMIFilter.Value = ""
        If rcbPartySearch.Text <> "" Then
            hfInboundRMIFilter.Value = hfInboundRMIFilter.Value & " AND rmih.PATIENT_PTY_ID = " & hfPatientPtyId.Value
        End If
        If rtbRMINumber.Text <> "" Then
            hfInboundRMIFilter.Value = hfInboundRMIFilter.Value & " AND rmih.RMI_HDR_ID = " & rtbRMINumber.Text
        End If
        If cbShowResolvedRMIs.Checked = False Then
            hfInboundRMIFilter.Value = hfInboundRMIFilter.Value & " AND rmih.status   IN ('NEW','PRINTED')"
        End If
        If rtbclaimnumber.Text <> "" Then
            hfInboundRMIFilter.Value = hfInboundRMIFilter.Value & " AND ch.claim_ref = '" & rtbclaimnumber.Text.Trim & "'"
        End If
        setDataSourceInboundRMI()

    End Sub

    Private Sub setDataSourceInboundRMI()


        If hfInboundRMIFilter.Value <> String.Empty Then
            sdsInboundRMI.SelectCommand = " SELECT  " &
                                                    "   rmih.rmi_hdr_id                                   RMI_HDR_ID 	" &
                                                    " , rmih.examiner_comments                            EXAMINER_COMMENTS  " &
                                                    " , rmih.recipient_type                               RECIPIENT_TYPE  " &
                                                    " , rmih.status                                       STATUS  " &
                                                    " , rmih.patient_pty_id                               PATIENT_PTY_ID  " &
                                                    " , rmih.receiver_comments                            RECEIVER_COMMENTS  " &
                                                    " , TO_CHAR( rmih.rmi_received_date,'MM-dd-yyyy')     RMI_RECEIVED_DATE " &
                                                    " , TO_CHAR( rmih.rmi_auto_denied_date,'MM-dd-yyyy')  RMI_AUTO_DENIED_DATE   " &
                                                    " , TO_CHAR( rmih.rmi_void_date,'MM-dd-yyyy')         RMI_VOID_DATE  " &
                                                    " , TO_CHAR( rmih.creation_date,'MM-dd-yyyy')         CREATION_DATE  " &
                                                    " , TO_CHAR( rmih.rmi_printed_date,'MM-dd-yyyy')      RMI_PRINTED_DATE  " &
                                                    " , TO_CHAR( rmih.rmi_auto_denial_date,'MM-dd-yyyy')  RMI_AUTO_DENIAL_DATE  " &
                                                    " , p.fid_ssn                                         FID_SSN  " &
                                                    " , ch.claim_ref                                      CLAIM_REF " &
                                                    " , rmih.clm_hdr_id                                   CLM_HDR_ID  " &
                                                    " , rmih.provider_pty_id                              PROVIDER_PTY_ID   " &
                                                    " , ch.grp_id                                         GRP_ID   " &
                                                    " , ch.frm_typ_id                                     FRM_TYP_ID  " &
                                                    " , ch.complete_flag                                  COMPLETE_FLAG  " &
                                                    " , receiver.username                                 RECEIVER   " &
                                                    " , requester.username                                REQUESTER  " &
                                                    " , assignedto.username                               ASSIGNEDTO  " &
                                                    " , cs.clm_sta_code                                   CLAIM_STATUS " &
                                                    " , ch.clm_sta_id                                     CLM_STA_ID " &
                                          " FROM    " &
                                                    " request_more_info_hdrs            rmih  " &
                                                    " JOIN organization_users           requester   ON (requester.org_usr_id=rmih.requester_org_usr_id)   " &
                                                    " LEFT JOIN organization_users      receiver    ON  (receiver.org_usr_id=rmih.receiver_org_usr_id)  " &
                                                    " LEFT JOIN parties                 p           ON  (p.pty_id=rmih.other_prov_pty_id)   " &
                                                    " JOIN claim_hdrs                   ch          ON  (ch.clm_hdr_id=rmih.clm_hdr_id) " &
                                                    " JOIN claim_status                 cs          ON  (cs.clm_sta_id = ch.clm_sta_id)    " &
                                                    " JOIN organization_users           assignedto  ON  (assignedto.org_usr_id=ch.org_usr_id)  " &
                                          " WHERE " &
                                                    " 1=1 " & hfInboundRMIFilter.Value &
                                          " ORDER BY " &
                                                    " rmih.creation_date DESC "


            rgInboundRMI.DataSourceID = sdsInboundRMI.ID
            rgInboundRMI.DataBind()
        End If
    End Sub

    Protected Sub rgRMIDetails_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRMIDetails.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgRMIDetails.AllowFilteringByColumn = True
            TryCast(rgRMIDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRMIDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgRMIDetails.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRMIDetails.AllowFilteringByColumn = False
            ClearFilterExpression(rgRMIDetails)
            TryCast(rgRMIDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRMIDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgRMIDetails.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgRMIDetails)
            rgRMIDetails.Rebind()
            rgRMIDetails.AllowFilteringByColumn = True
        End If


        If e.CommandName = "Cancel" Then
            rgRMIDetails.ClientSettings.Selecting.AllowRowSelect = True
        End If


        If e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                rmiDetKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RMI_DTL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Then
            rmiDetKey = ""
        End If

    End Sub



    Protected Sub rgRMIDetailsails_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgRMIDetails.PreRender
        If rmiDetKey = "" Then
            If rgRMIDetails.Items.Count > 0 And rgRMIDetails.EditIndexes.Count = 0 And Not rgRMIDetails.MasterTableView.IsItemInserted And rgRMIDetails.SelectedIndexes.Count = 0 Then
                rgRMIDetails.Items(0).Selected = True
                rgRMIDetails.SelectedIndexes.Add(0)
                rgRMIDetails.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgRMIDetails.MasterTableView.FindItemByKeyValue("rmi_dtl_id", Convert.ToDecimal(rmiDetKey)) IsNot Nothing Then
                rgRMIDetails.MasterTableView.FindItemByKeyValue("rmi_dtl_id", Convert.ToDecimal(rmiDetKey)).Selected = True
            End If
        End If

        If rgRMIDetails.EditIndexes.Count = 1 Or rgRMIDetails.MasterTableView.IsItemInserted Then
            rgRMIDetails.ClientSettings.Selecting.AllowRowSelect = False
            rgRMIDetails.ClientSettings.EnablePostBackOnRowClick = False
        End If



        If rgRMIDetails.AllowFilteringByColumn Then
            TryCast(rgRMIDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRMIDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRMIDetails.AllowFilteringByColumn Then
            TryCast(rgRMIDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRMIDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRMIDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub


    'Protected Sub btnEOB_Click(sender As Object, e As System.EventArgs) Handles btnEOB.Click
    '    Dim report As New wsBackStage
    '    Dim param As String
    '    param = "+P_CLM_HDR_ID=" & hfClmHdrID.Value
    '    report.RunReport("eob_med", "PDF", param)
    'End Sub

    '' To Change the Oracle Parameter datatype VarChar to Char On 03-30-2020 By Sahimeenal K
    Protected Sub rbtnRetrieve_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbtnRetrieve.Click
        Try
            Query = String.Format(" BEGIN " &
                                        " UPDATE " &
                                                    " claim_hdrs " &
                                        " SET " &
                                                    " complete_flag = 'N' " &
                                        " WHERE " &
                                                    " clm_hdr_id = :P_CLM_HDR_ID ;" &
                                    " :P_MESSAGE := 'SUCCESS'; " &
                            " EXCEPTION " &
                                   " WHEN OTHERS THEN " &
                                       " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " &
                                       " ROLLBACK ; " &
                               " END ; ")

            Dim ErrorMsg As New OracleParameter
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = CommandType.Text

            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = hfClmHdrID.Value
            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)
            cmd.ExecuteNonQuery()
            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
            If ErrorMsg.Value = "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert("The Claim has been retrieved to the examiner INBOX")
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrorMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-30-2020 By Sahimeenal K
    Protected Sub btnAdjust_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnAdjust.Click

        Dim l_reversal_clm_hdr_id As String = ""
        Dim l_adj_clm_hdr_id As String = ""
        Dim l_org_usr_id As String = ""
        'Create Reversal claim
        Query = String.Format(" BEGIN " &
                                        " :P_REVERSAL_CLM_HDR_ID := clm_pkg.clm_copy(:P_CLM_HDR_ID,'REVERSE'); " &
                                        " :P_MESSAGE := 'SUCCESS'; " &
                             " EXCEPTION " &
                                    " WHEN OTHERS THEN " &
                                        " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " &
                                        " :P_REVERSAL_CLM_HDR_ID := NULL ; " &
                                        " ROLLBACK ; " &
                                " END; ")
        Try
            Dim ErrorMsg As New OracleParameter
            Dim ReversalClmHdrId As New OracleParameter
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = hfClmHdrID.Value
            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)
            ReversalClmHdrId = New OracleParameter("P_REVERSAL_CLM_HDR_ID", OracleType.Number)
            ReversalClmHdrId.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ReversalClmHdrId)
            cmd.ExecuteNonQuery()
            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
            If ErrorMsg.Value = "SUCCESS" Then
                l_reversal_clm_hdr_id = ReversalClmHdrId.Value.ToString
            Else
                l_reversal_clm_hdr_id = ""
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        If l_reversal_clm_hdr_id = "" Then
            RadAjaxManager.GetCurrent(Me.Page).Alert("Unable to create a Reversal Claim.  Contact the Help Desk.")
        End If

        'Create Adjstment claim
        If l_reversal_clm_hdr_id <> "" Then
            Query = String.Format(" BEGIN " &
                                         " :P_ADJ_CLM_HDR_ID := clm_pkg.clm_copy(:P_CLM_HDR_ID,'ADJUST'); " &
                                         " :P_MESSAGE := 'SUCCESS'; " &
                              " EXCEPTION " &
                                     " WHEN OTHERS THEN " &
                                         " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " &
                                         " :P_ADJ_CLM_HDR_ID := NULL ; " &
                                         " ROLLBACK ; " &
                                 " END; ")
            Try
                Dim ErrorMsg As New OracleParameter
                Dim AdjustClmHdrId As New OracleParameter
                con.Open()
                cmd = New OracleCommand(Query, con)
                cmd.CommandType = CommandType.Text
                cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = hfClmHdrID.Value
                ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrorMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(ErrorMsg)
                AdjustClmHdrId = New OracleParameter("P_ADJ_CLM_HDR_ID", OracleType.Number)
                AdjustClmHdrId.Direction = ParameterDirection.Output
                cmd.Parameters.Add(AdjustClmHdrId)
                cmd.ExecuteNonQuery()
                ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
                If ErrorMsg.Value = "SUCCESS" Then
                    l_adj_clm_hdr_id = AdjustClmHdrId.Value.ToString
                Else
                    l_adj_clm_hdr_id = ""
                End If
            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            If l_adj_clm_hdr_id = "" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert("Unable to create an Adjustment Claim.  Contact the Help Desk.")
            End If
        End If


        If l_adj_clm_hdr_id <> "" And l_reversal_clm_hdr_id <> "" Then

            Query = String.Format("SELECT ecs_pkg.get_org_usr_id(clm_pkg.get_clm_prv_examiner(" & hfClmHdrID.Value & ")) l_org_usr_id  FROM DUAL ")
            Try
                con.Open()
                cmd = New OracleCommand(Query, con)
                l_org_usr_id = cmd.ExecuteScalar().ToString()
            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                cmd.Dispose()
                con.Close()
            End Try



            Try
                Query = String.Format(" BEGIN " &
                                           " UPDATE claim_hdrs SET org_usr_id =" & l_org_usr_id & " WHERE clm_hdr_id IN (" & l_reversal_clm_hdr_id & "," & l_adj_clm_hdr_id & ") ;" &
                                        " :P_MESSAGE := 'SUCCESS'; " &
                                " EXCEPTION " &
                                       " WHEN OTHERS THEN " &
                                           " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " &
                                           " ROLLBACK ; " &
                                   " END ; ")

                Dim ErrorMsg As New OracleParameter
                con.Open()
                cmd = New OracleCommand(Query, con)
                cmd.CommandType = CommandType.Text
                ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrorMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(ErrorMsg)
                cmd.ExecuteNonQuery()
                ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
                If ErrorMsg.Value = "SUCCESS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert("The Adjustment Claim has been created and routed to the examiner")
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ErrorMsg.Value.ToString.Replace("""", "'"))
                End If
            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    'Protected Sub btnAttach_Click(sender As Object, e As System.EventArgs) Handles btnAttach.Click
    'TryCast(ucAttachment.FindControl("rwAttachment"), RadWindow).VisibleOnPageLoad = True
    'If hfRmiHdrID.Value <> "" Then
    '    l_rmiHdrId = hfRmiHdrID.Value
    'End If
    'End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgInboundRMI.MasterTableView.GetColumn("CLAIM_REF").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("CLAIM_REF").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInboundRMI.MasterTableView.GetColumn("CLAIM_STATUS").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("CLAIM_STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInboundRMI.MasterTableView.GetColumn("COMPLETE_FLAG").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("COMPLETE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgInboundRMI.MasterTableView.GetColumn("RMI_HDR_ID").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("RMI_HDR_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInboundRMI.MasterTableView.GetColumn("EXAMINER_COMMENTS").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("EXAMINER_COMMENTS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInboundRMI.MasterTableView.GetColumn("RECIPIENT_TYPE").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("RECIPIENT_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInboundRMI.MasterTableView.GetColumn("STATUS").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInboundRMI.MasterTableView.GetColumn("RECEIVER_COMMENTS").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("RECEIVER_COMMENTS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgInboundRMI.MasterTableView.GetColumn("RMI_RECEIVED_DATE").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("RMI_RECEIVED_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInboundRMI.MasterTableView.GetColumn("ASSIGNEDTO").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("ASSIGNEDTO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInboundRMI.MasterTableView.GetColumn("RMI_AUTO_DENIED_DATE").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("RMI_AUTO_DENIED_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInboundRMI.MasterTableView.GetColumn("RECEIVER").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("RECEIVER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInboundRMI.MasterTableView.GetColumn("RMI_VOID_DATE").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("RMI_VOID_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInboundRMI.MasterTableView.GetColumn("REQUESTER").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("REQUESTER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInboundRMI.MasterTableView.GetColumn("CREATION_DATE").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("CREATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInboundRMI.MasterTableView.GetColumn("FID_SSN").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("FID_SSN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInboundRMI.MasterTableView.GetColumn("RMI_PRINTED_DATE").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("RMI_PRINTED_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgInboundRMI.MasterTableView.GetColumn("RMI_AUTO_DENIAL_DATE").CurrentFilterValue = "" Then
            rgInboundRMI.MasterTableView.GetColumn("RMI_AUTO_DENIAL_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If



        If rgRMIDetails.MasterTableView.GetColumn("RMI_SEQUENCE").CurrentFilterValue = "" Then
            rgRMIDetails.MasterTableView.GetColumn("RMI_SEQUENCE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgRMIDetails.MasterTableView.GetColumn("RMI_CODE").CurrentFilterValue = "" Then
            rgRMIDetails.MasterTableView.GetColumn("RMI_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgRMIDetails.MasterTableView.GetColumn("EXAMINER_COMMENT").CurrentFilterValue = "" Then
            rgRMIDetails.MasterTableView.GetColumn("EXAMINER_COMMENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbtnClear_Click(sender As Object, e As System.EventArgs) Handles rbtnClear.Click
        rcbPartySearch.Text = ""
        rcbPartyName.Text = ""
        rtbRMINumber.Text = ""
        rtbclaimnumber.Text = ""
        rtbMemberID.Text = ""
        cbShowResolvedRMIs.Checked = False
        hfPatientPtyId.Value = ""
        hfInboundRMIFilter.Value = " AND rmih.RMI_HDR_ID = 0 "
        setDataSourceInboundRMI()
    End Sub
    ''Added by Anusha S on 12-Jun-2020 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunInboundRMIReport(ByVal reportName As String, ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportName, ParamList, "pdf")
        Return OutFileName
    End Function
End Class

