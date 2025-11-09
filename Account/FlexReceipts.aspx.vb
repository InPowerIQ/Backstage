'=====================================================================================
'' Purpose : Flex Receipts

''   Who                    When                What  
'' ----------            -----------           -------
'' Santhi                26-Aug-2015            Initial
''
'' Vijayalakshmi          02-Nov-2015            Added page_unload events and filter case sensitive changed in eds selecting event and filter width changed and added Redirect function in pageload
''
'' Santhi                 03-Nov-2015            Remove ShowFilter/HideFilter LinkButton
''
'' Santhi                 30-Dec-2015            Fixed issue in DocumentNum validation, Remove Premium Check# and Prem Chk Amount columns
''
'' Santhi                 01-Jun-2016            Revisit
''
'' Karthik                26-Dec-2016            Implemented F3 option.
'' 
'' Vignesh Babu.S.S       09-Jan-2017           To add F8 option in "rgFlxRecQuery" RadGrid in Query Tab
''
'' Karthik                10-Aug-2017            Added F6 option, removed validate_batch_date, added Hotkeys icon and fixed issue with rcbFlxGroup combobox.
'====================================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data

Partial Class Account_FlexReceipts
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim wsBackStage As New wsBackStage
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~\wsBackStage.asmx"))
        edsFlexReceiptBatches.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "AccFlexReceiptsModel")
        edsBankAccounts.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "AccFlexReceiptsModel")
        edsFlexReceipts.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "AccFlexReceiptsModel")

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccount.asmx"))
        If Request("Context") = "View" Then
            rgFlexReceipts.MasterTableView.GetColumn("Delete").Display = False
            rgFlexReceipts.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        End If

        If Not Page.IsPostBack Then
            rtsFlexReceipts_TabClick(rtsFlexReceipts, New Telerik.Web.UI.RadTabStripEventArgs(rtsFlexReceipts.SelectedTab))
        End If
        rlbDocNumValClient.Items.Clear()
    End Sub

    Protected Sub rtsFlexReceipts_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsFlexReceipts.TabClick
        If rtsFlexReceipts.SelectedTab.Value = "Query" Then
            rgFlxRecQuery.DataSource = String.Empty
            rgFlxRecQuery.Rebind()
        End If
    End Sub

    Protected Sub rdfFlexReceipts_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfFlexReceipts.ItemCommand
        If e.CommandName = "InitInsert" Then
            hfRecBchID.Value = ""
            rgFlexReceipts.Rebind()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Edit" Then
            rgFlexReceipts.Rebind()
        End If
        
        If e.CommandName = "Delete" Then
            rdfFlexReceipts.Rebind()
        End If
    End Sub

    Protected Sub rdfFlexReceipts_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfFlexReceipts.ItemCreated
        If TypeOf e.Item Is IRadDataFormInsertItem Then
            Dim insertitem As RadDataFormInsertItem = DirectCast(e.Item, RadDataFormInsertItem)
            Dim rdpDate As RadDatePicker = TryCast(insertitem.FindControl("rdpDate"), RadDatePicker)
            Dim rdiGLDate As RadDateInput = TryCast(insertitem.FindControl("rdiGLDate"), RadDateInput)

            rdpDate.SelectedDate = Date.Today
            rdiGLDate.SelectedDate = Date.Today
        End If
    End Sub

    Protected Sub rdfFlexReceipts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfFlexReceipts.ItemDataBound
        If Request("Context") = "View" Then
            If TypeOf e.Item Is RadDataFormEditableItem AndAlso e.Item.IsInEditMode Then
                Dim edititem As RadDataFormEditableItem = DirectCast(e.Item, RadDataFormEditableItem)

                TryCast(edititem.FindControl("ibAddReceipt"), ImageButton).Visible = False
                TryCast(edititem.FindControl("rbSaveReceipt"), RadButton).Visible = False
                TryCast(edititem.FindControl("rbCancelReceipt"), RadButton).Visible = False
                TryCast(edititem.FindControl("rbDeleteReceipt"), RadButton).Visible = False
            End If

        End If
    End Sub

    Protected Sub rdfFlexReceipts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfFlexReceipts.PreRender
        If hfRecBchID.Value = "" Then
            rdfFlexReceipts.IsItemInserted = True
            rdfFlexReceipts.Rebind()
        End If

        If rdfFlexReceipts.Items.Count > 0 Then
            rdfFlexReceipts.Items(0).FireCommandEvent("Edit", "")
            rdfFlexReceipts.Rebind()
            If Request("Context") = "View" Then
                rdfFlexReceipts.Items(0).FindControl("rbSaveReceipt").Visible = False
                rdfFlexReceipts.Items(0).FindControl("rbCancelReceipt").Visible = False
                rdfFlexReceipts.Items(0).FindControl("rbDeleteReceipt").Visible = False
                rdfFlexReceipts.Items(0).FindControl("ibAddReceipt").Visible = False
                TryCast(rdfFlexReceipts.Items(0).FindControl("rdpDate"), RadDatePicker).Enabled = False
                TryCast(rdfFlexReceipts.Items(0).FindControl("rtbDescription"), RadTextBox).Enabled = False
                TryCast(rdfFlexReceipts.Items(0).FindControl("rcbBank"), RadComboBox).Enabled = False
            End If
        Else
            rdfFlexReceipts.IsItemInserted = True
            rdfFlexReceipts.Rebind()
            If Request("Context") = "View" Then
                rdfFlexReceipts.InsertItem.FindControl("rbSaveReceipt").Visible = False
                rdfFlexReceipts.InsertItem.FindControl("rbCancelReceipt").Visible = False
                TryCast(rdfFlexReceipts.InsertItem.FindControl("rdpDate"), RadDatePicker).Enabled = False
                TryCast(rdfFlexReceipts.InsertItem.FindControl("rtbDescription"), RadTextBox).Enabled = False
                TryCast(rdfFlexReceipts.InsertItem.FindControl("rcbBank"), RadComboBox).Enabled = False
            End If
        End If
    End Sub

    Protected Sub edsFlexReceiptBatches_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFlexReceiptBatches.Deleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfRecBchID.Value = ""
            rgFlexReceipts.Rebind()
        End If
    End Sub

    Protected Sub edsFlexReceiptBatches_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFlexReceiptBatches.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfRecBchID.Value = TryCast(e.Entity, AccFlexReceiptsModel.FLEX_RECEIPT_BATCHES).FLX_REC_BCH_ID
        End If
    End Sub
    
    Protected Sub edsFlexReceiptBatches_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFlexReceiptBatches.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsFlexReceiptBatches_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsFlexReceiptBatches.Updating
        Dim retVal As Boolean
        retVal = validate_rct_bch_change()
        If retVal = False Then
            e.Cancel = True
        End If
    End Sub

    Protected Sub edsFlexReceiptBatches_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsFlexReceiptBatches.Selecting
        If e.DataSource.Where <> "" Then
            e.DataSource.Where += " AND "
        End If

        If hfRecBchID.Value <> "" Then
            rdfFlexReceipts.IsItemInserted = False
        End If
        e.DataSource.Where += "it.FLX_REC_BCH_ID= " & IIf(hfRecBchID.Value = "", "0", hfRecBchID.Value)
    End Sub

    Protected Sub btnClick_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnClick.Click
        rdfFlexReceipts.Rebind()
        rgFlexReceipts.Rebind()

    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFlexReceipts(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of FlexReceipts)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daFlxRec As New OracleDataAdapter
        Dim dsFlxRec As New DataSet()
        Dim FlexReceipts As New System.Collections.Generic.List(Of FlexReceipts)
        Dim l_FlxRec As New FlexReceipts
        Dim query As String = String.Empty

        If HttpContext.Current.Session("username") Is Nothing Then
            l_FlxRec = New FlexReceipts
            l_FlxRec.ErrMsg = "Session Expired"
            FlexReceipts.Add(l_FlxRec)
            Return FlexReceipts
        End If
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "RecBchDate desc", sortExpression)

        If filterExpression <> "" Then
            filterExpression = " WHERE 1 = 1 " & filterExpression
        Else
            filterExpression = ""
        End If

        If filterExpression <> "" Then
            Try
                query = " SELECT " & _
                                " flx_rec_bch_id        FlxRecBchID " & _
                                " , rec_bch_date        RecBchDate " & _
                                " , description         Description " & _
                                " , gl_date             GlDate " & _
                         " FROM " & _
                                " flex_receipt_batches " & _
                                filterExpression.ToUpper & _
                                sortExpression

                cmd = New OracleCommand(query, con)
                daFlxRec.SelectCommand = cmd
                daFlxRec.Fill(dsFlxRec)

                For Each drFlxRec As DataRow In dsFlxRec.Tables(0).Rows
                    l_FlxRec = New FlexReceipts
                    l_FlxRec.FlxRecBchID = drFlxRec("FlxRecBchID").ToString

                    If drFlxRec("RecBchDate").ToString <> "" Then
                        l_FlxRec.RecBchDate = Format(drFlxRec("RecBchDate"), "dd-MMM-yy").ToUpper
                    End If

                    l_FlxRec.Description = drFlxRec("Description").ToString

                    If drFlxRec("GlDate").ToString <> "" Then
                        l_FlxRec.GlDate = Format(drFlxRec("GlDate"), "dd-MMM-yy").ToUpper
                    End If

                    l_FlxRec.ErrMsg = "SUCCESS"
                    FlexReceipts.Add(l_FlxRec)
                Next
            Catch ex As Exception
                l_FlxRec = New FlexReceipts
                l_FlxRec.ErrMsg = "Problem in retriving Flex Receipt List. Please contact Administrator"
                FlexReceipts.Add(l_FlxRec)
            Finally
                dsFlxRec.Clear()
                daFlxRec.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return FlexReceipts
    End Function

    Protected Sub rbFind_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFind.Click
        rgReceiptBatch.Rebind()
    End Sub

    Protected Sub edsFlexReceipts_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFlexReceipts.Deleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsFlexReceipts_Deleting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsFlexReceipts.Deleting
        Dim retVal As Boolean
        If e.Exception Is Nothing Then
            retVal = validate_rct_changes(TryCast(e.Entity, AccFlexReceiptsModel.FLEX_RECEIPTS).FLX_REC_ID)
            If retVal = False Then
                e.Cancel = True
            End If
        End If
    End Sub

    Protected Sub edsFlexReceipts_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFlexReceipts.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsFlexReceipts_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsFlexReceipts.Inserting
        Dim retVal As Boolean
        TryCast(e.Entity, AccFlexReceiptsModel.FLEX_RECEIPTS).FLX_REC_BCH_ID = hfRecBchID.Value
        retVal = validate_rct_bch_change()
        If retVal = False Then
            e.Cancel = True
        End If
    End Sub

    Protected Sub edsFlexReceipts_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFlexReceipts.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsFlexReceipts_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsFlexReceipts.Updating
        Dim retVal As Boolean
        If e.Exception Is Nothing Then
            retVal = validate_rct_changes(TryCast(e.Entity, AccFlexReceiptsModel.FLEX_RECEIPTS).FLX_REC_ID)
            If retVal = False Then
                e.Cancel = True
            End If
        End If
    End Sub

    Protected Sub edsFlexReceipts_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsFlexReceipts.Selecting
        If e.DataSource.Where <> "" Then
            e.DataSource.Where += " AND "
        End If

        '' Filter Case sensitive changes
        If rgFlexReceipts.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgFlexReceipts, e.DataSource.Where).ToUpper
        End If


        e.DataSource.Where += "it.FLX_REC_BCH_ID= " & IIf(hfRecBchID.Value = "", "0", hfRecBchID.Value)
    End Sub

    Protected Function validate_rct_changes(ByVal flx_rec_id As Int32) As Boolean
        Dim result As String
        Dim query As String
        Try
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            query = " SELECT " & _
                        " TO_CHAR(frb.rec_bch_date,'RRRRMM') || '|' || fr.exp_bch_id " & _
                    " FROM " & _
                        " flex_receipt_batches frb, flex_receipts fr " & _
                    " WHERE " & _
                        " frb.flx_rec_bch_id=fr.flx_rec_bch_id " & _
                        " AND fr.flx_rec_id=" & flx_rec_id
            con.Open()
            cmd = New OracleCommand(query, con)
            result = cmd.ExecuteScalar
            If result.Split("|")(0) <> Format(Date.Today, "yyyy''MM") Then
                RadAjaxManager.GetCurrent(Me).Alert("The receipt month has passed. Can not alter record")
                Return False
            End If
            If result.Split("|")(1) <> "" Then
                RadAjaxManager.GetCurrent(Me).Alert("This receipt is exported to Accounting System. Can not alter the record")
                Return False
            End If
            Return True
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            Return False
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Function

    Protected Function validate_rct_bch_change() As Boolean
        Dim query As String
        Dim count As Int32
        Dim month As Int32

        Try
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            
            query = " SELECT " & _
                       " TO_CHAR(frb.rec_bch_date,'RRRRMM') " & _
                   " FROM " & _
                       " flex_receipt_batches frb " & _
                   " WHERE " & _
                       " frb.flx_rec_bch_id=" & hfRecBchID.Value
            con.Open()
            cmd = New OracleCommand(query, con)
            Month = cmd.ExecuteScalar
            If month <> Format(Date.Today, "yyyy''MM") Then
                RadAjaxManager.GetCurrent(Me).Alert("The receipt month has passed. Can not alter batch")
                Return False
            End If

            query = " SELECT " & _
                        " count(*) " & _
                    " FROM " & _
                        " flex_receipts fr " & _
                    " WHERE " & _
                        " fr.flx_rec_bch_id = " & hfRecBchID.Value & _
                        " AND fr.exp_bch_id IS NOT NULL "

            cmd = New OracleCommand(query, con)
            count = cmd.ExecuteScalar
            If count > 0 Then
                RadAjaxManager.GetCurrent(Me).Alert("The receipt batch has receipts that are exported to Accounting System. Can not alter batch")
                Return False
            End If
            Return True
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            Return False
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function validateDocNum(ByVal flx_rec_id As String, ByVal rep_loc_id As String, ByVal doc_num As String, ByVal index As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim whereCond As String = ""
        Dim message As New OracleParameter

       Try

            query = " BEGIN " & _
                        " /* -- The document number should not be duplicated for a given */ " & _
                        " /* -- interface party number (thru reporting location) */ " & _
                        " IF flx_rct_pkg.flx_doc_num_is_dup(:P_DOCUMENT_NUM, :P_REP_LOC_ID, :P_FLX_REC_ID) = ecs_pkg.const_true THEN " & _
                        " /*--Message*/ " & _
                           " :P_MESSAGE := 'The check number can not be duplicated for this Location.  Please suffix the number with MM-DD-YYYY ' ;" & _
                           " RETURN ; " & _
                        " ELSE " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                            " RETURN ; " & _
                        " END IF ; " & _
                        " Exception " & _
                            " WHEN OTHERS THEN " & _
                                   " :P_MESSAGE := sqlerrm ; " & _
                                   " RETURN ; " & _
                        " END; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_DOCUMENT_NUM", OracleType.VarChar).Value = doc_num
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.VarChar).Value = rep_loc_id
            cmd.Parameters.Add("P_FLX_REC_ID", OracleType.VarChar).Value = flx_rec_id
            message = New OracleParameter("P_MESSAGE", OracleType.VarChar, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            If message.Value <> "SUCCESS" Then
                retVal = message.Value + "|" + index
            End If

        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'") + "|" + index
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    Protected Sub rgFlexReceipts_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFlexReceipts.ItemCommand
        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim oldValues As Hashtable = argument.OldValues
            Dim newValues As Hashtable = argument.NewValues
            newValues.Remove("REPORTING_LOCATIONS.GROUPS.NAME")
            newValues.Remove("REPORTING_LOCATIONS.REP_LOC_CODE")
            newValues.Remove("REPORTING_LOCATIONS.GROUPS.GRP_NUM")
        End If

        If e.CommandName = "ShowFilter" Then
            rgFlexReceipts.AllowFilteringByColumn = True
            FlexRcptClearFilter(rgFlexReceipts)
            TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgFlexReceipts.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgFlexReceipts.AllowFilteringByColumn = False
            FlexRcptClearFilter(rgFlexReceipts)
            TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgFlexReceipts.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            FlexRcptClearFilter(rgFlexReceipts)
            rgFlexReceipts.Rebind()
            rgFlexReceipts.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub FlexRcptClearFilter(ByVal filtergrid As RadGrid)
        For Each RecFltrCoulmn As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf RecFltrCoulmn Is GridTemplateColumn Then
                Dim RecCoulmn As GridTemplateColumn = TryCast(RecFltrCoulmn, GridTemplateColumn)
                RecCoulmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgFlexReceipts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgFlexReceipts.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("Delete").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete - {0}?');", TryCast(dataItem.FindControl("lblGrpName"), Label).Text)
            End If
        End If

        If TypeOf e.Item Is GridCommandItem Then
            Dim cmdItem As GridCommandItem = TryCast(e.Item, GridCommandItem)
            If Request("Context") = "View" Then
                DirectCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).Text = "Flex Receipts"
                DirectCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).Style.Add("cursor", "default")
                DirectCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).ToolTip = ""
                DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgFlexReceipts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFlexReceipts.PreRender
        If rgFlexReceipts.AllowFilteringByColumn Then
            If rgFlexReceipts.MasterTableView.CommandItemDisplay <> GridCommandItemDisplay.None Then
                TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            End If
        ElseIf Not rgFlexReceipts.AllowFilteringByColumn Then
            If rgFlexReceipts.MasterTableView.CommandItemDisplay <> GridCommandItemDisplay.None Then
                TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClrFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgFlexReceipts.MasterTableView.GetColumn("GRP_ID").CurrentFilterValue = "" Then
            rgFlexReceipts.MasterTableView.GetColumn("GRP_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgFlexReceipts.MasterTableView.GetColumn("GRP_NUM").CurrentFilterValue = "" Then
            rgFlexReceipts.MasterTableView.GetColumn("GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgFlexReceipts.MasterTableView.GetColumn("DOCUMENT_NUM").CurrentFilterValue = "" Then
            rgFlexReceipts.MasterTableView.GetColumn("DOCUMENT_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgFlexReceipts.MasterTableView.GetColumn("AMOUNT").CurrentFilterValue = "" Then
            rgFlexReceipts.MasterTableView.GetColumn("AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgFlexReceipts.MasterTableView.GetColumn("REP_LOC_CODE").CurrentFilterValue = "" Then
            rgFlexReceipts.MasterTableView.GetColumn("REP_LOC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgFlexReceipts.MasterTableView.GetColumn("MEMO").CurrentFilterValue = "" Then
            rgFlexReceipts.MasterTableView.GetColumn("MEMO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgFlxRecQuery.MasterTableView.GetColumn("GrpName").CurrentFilterValue = "" Then
            rgFlxRecQuery.MasterTableView.GetColumn("GrpName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgFlxRecQuery.MasterTableView.GetColumn("GrpNum").CurrentFilterValue = "" Then
            rgFlxRecQuery.MasterTableView.GetColumn("GrpNum").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgFlxRecQuery.MasterTableView.GetColumn("DocNum").CurrentFilterValue = "" Then
            rgFlxRecQuery.MasterTableView.GetColumn("DocNum").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgFlxRecQuery.MasterTableView.GetColumn("Amount").CurrentFilterValue = "" Then
            rgFlxRecQuery.MasterTableView.GetColumn("Amount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgFlxRecQuery.MasterTableView.GetColumn("Memo").CurrentFilterValue = "" Then
            rgFlxRecQuery.MasterTableView.GetColumn("Memo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgFlxRecQuery.MasterTableView.GetColumn("RecBchDate").CurrentFilterValue = "" Then
            rgFlxRecQuery.MasterTableView.GetColumn("RecBchDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgFlxRecQuery.MasterTableView.GetColumn("Description").CurrentFilterValue = "" Then
            rgFlxRecQuery.MasterTableView.GetColumn("Description").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class

Public Class FlexReceipts
    Private _FlxRecBchID As Int32
    Private _RecBchDate As String
    Private _Description As String
    Private _GlDate As String
    Private _errMsg As String

    Public Property FlxRecBchID As Int32
        Get
            Return _FlxRecBchID
        End Get
        Set(ByVal value As Int32)
            If Me._FlxRecBchID <> value Then
                Me._FlxRecBchID = value
            End If
        End Set
    End Property

    Public Property RecBchDate() As String
        Get
            Return Me._RecBchDate
        End Get
        Set(ByVal value As String)
            If Me._RecBchDate <> value Then
                Me._RecBchDate = value
            End If
        End Set
    End Property

    Public Property Description() As String
        Get
            Return Me._Description
        End Get
        Set(ByVal value As String)
            If Me._Description <> value Then
                Me._Description = value
            End If
        End Set
    End Property

    Public Property GlDate() As String
        Get
            Return Me._GlDate
        End Get
        Set(ByVal value As String)
            If Me._GlDate <> value Then
                Me._GlDate = value
            End If
        End Set
    End Property

    Public Property ErrMsg As String
        Get
            Return _errMsg
        End Get
        Set(ByVal value As String)
            If Me._errMsg <> value Then
                Me._errMsg = value
            End If
        End Set
    End Property
End Class
