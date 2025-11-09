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
'' TryCast(ucPayrollGL.FindControl("hfPayInfoIdGL"), HiddenField).Value = hfPayrollid.Value
''
''================================================================================================================================
''
''Modification History:
''
'' Who              When           What
''--------        ---------        -------
''
''Uma             03-Aug-15        Fixed issues in inserting records, alignment changes, view page
''Uma             07-Oct-15       Made Changes for loading usercontrol Ondemand
''Saranya.R       02-Nov-15       Made changes for multiple filter conditions 
''Uma             19-Nov-15       changed view only from itemdatabound to preRender, Hide filter on inserting
'' Yogesh R       04-Mar-16       Rework  
'' Yogesh R       10-May-16        Fixed the alignment issue for combobox.
'' Saranya. A     25-Aug-16        To change passing the value for rbtnCopyDefaultGL_Click for copy default gl.
''
'' Karthik        30-Nov-16      Fixed issue with grid height.
'' Anuranjana A   19-Aug-19      Fixed issue while updating record in rgSpecialGLforReporting. 
''                               Added If condition in rgSpecialGLforReporting_ItemDataBound for showing the Edit Text.
'' Divya V        01-Apr-2020    Cloud Migration - Changed Varchar as char with size 2000
''================================================================================================================================


Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Partial Class Tools_Payroll_ucPayrollGL
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim GLkey, GRkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsClientPayrollGl.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLegalGLModel")
        edsClientSpecialGL.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLegalGLModel")
        edsReportingLocation.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLegalGLModel")
        edsClientPayrollGlLiability.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLegalGLModel")
        edsClentGLCategory.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLegalGLModel")
        sdsClientWorkSiteView.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsClientCostCenterView.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        hfSaveGLChanges.Value = ""

    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        lnkAddBtn.Text = heading
        lnkAddBtn.OnClientClick = "return false"
        lnkAddBtn.Style.Add("Cursor", "default")
        rgGL.MasterTableView.Columns.FindByUniqueName("EditGl").Visible = False
        rgGL.MasterTableView.Columns.FindByUniqueName("DeleteGl").Visible = False
        rgSpecialGLforReporting.MasterTableView.Columns.FindByUniqueName("EditSpecialGl").Visible = False
        rgSpecialGLforReporting.MasterTableView.Columns.FindByUniqueName("DeleteSpecialGl").Visible = False
        rbtnCopyDefaultGL.Enabled = False
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgGL.MasterTableView.GetColumn("GL_TYPE").CurrentFilterValue = "" Then
            rgGL.MasterTableView.GetColumn("GL_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGL.MasterTableView.GetColumn("GL_NUMBER").CurrentFilterValue = "" Then
            rgGL.MasterTableView.GetColumn("GL_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGL.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgGL.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGL.MasterTableView.GetColumn("CLIENT_GL_CATEGORY.CATEGORY_CODE").CurrentFilterValue = "" Then
            rgGL.MasterTableView.GetColumn("CLIENT_GL_CATEGORY.CATEGORY_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGL.MasterTableView.GetColumn("CLIENT_PAYROLL_GL2.GL_NUMBER").CurrentFilterValue = "" Then
            rgGL.MasterTableView.GetColumn("CLIENT_PAYROLL_GL2.GL_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGL.MasterTableView.GetColumn("CLIENT_GL_CATEGORY.DESCRIPTION").CurrentFilterValue = "" Then
            rgGL.MasterTableView.GetColumn("CLIENT_GL_CATEGORY.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGL.MasterTableView.GetColumn("CLIENT_PAYROLL_GL2.DESCRIPTION").CurrentFilterValue = "" Then
            rgGL.MasterTableView.GetColumn("CLIENT_PAYROLL_GL2.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


        If rgSpecialGLforReporting.MasterTableView.GetColumn("REPORTING_LOCATIONS.REP_LOC_CODE").CurrentFilterValue = "" Then
            rgSpecialGLforReporting.MasterTableView.GetColumn("REPORTING_LOCATIONS.REP_LOC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSpecialGLforReporting.MasterTableView.GetColumn("CLIENT_WORK_SITES.WORK_SITE_CODE").CurrentFilterValue = "" Then
            rgSpecialGLforReporting.MasterTableView.GetColumn("CLIENT_WORK_SITES.WORK_SITE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSpecialGLforReporting.MasterTableView.GetColumn("CLIENT_COST_CENTERS.COST_CENTER_CODE").CurrentFilterValue = "" Then
            rgSpecialGLforReporting.MasterTableView.GetColumn("CLIENT_COST_CENTERS.COST_CENTER_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSpecialGLforReporting.MasterTableView.GetColumn("GL_NUMBER").CurrentFilterValue = "" Then
            rgSpecialGLforReporting.MasterTableView.GetColumn("GL_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSpecialGLforReporting.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgSpecialGLforReporting.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If


    End Sub

    Protected Sub rgGL_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgGL.PreRender

        If GLkey = "" Then
            If rgGL.MasterTableView.Items.Count <> 0 And rgGL.SelectedItems.Count = 0 And Not rgGL.MasterTableView.IsItemInserted And rgGL.EditIndexes.Count = 0 Then
                rgGL.SelectedIndexes.Add(0)
                rgGL.Items(0).Selected = True
                rgGL.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgGL.MasterTableView.FindItemByKeyValue("PAY_GL_ID", Convert.ToInt32(GLkey)) IsNot Nothing Then
                rgGL.MasterTableView.FindItemByKeyValue("PAY_GL_ID", Convert.ToInt32(GLkey)).Selected = True
                rgGL.MasterTableView.FindItemByKeyValue("PAY_GL_ID", Convert.ToInt32(GLkey)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgGL.MasterTableView.IsItemInserted Or rgGL.MasterTableView.Items.Count = 0 Then
            rgSpecialGLforReporting.Rebind()

        End If

        If rgGL.MasterTableView.IsItemInserted Or rgGL.EditIndexes.Count = 1 Then
            rgGL.ClientSettings.Selecting.AllowRowSelect = False
            rgGL.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgGL.ClientSettings.Selecting.AllowRowSelect = True
            rgGL.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If rgGL.AllowFilteringByColumn Then
            TryCast(rgGL.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgGL.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf Not rgGL.AllowFilteringByColumn Then
            TryCast(rgGL.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgGL.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgGL.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgGL, "GL")
        End If
    End Sub

    Protected Sub ClearGLFilterFunction(ByVal filtergrid As RadGrid)
        For Each GridCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf GridCol Is GridTemplateColumn Then
                Dim TemplaClmn As GridTemplateColumn = TryCast(GridCol, GridTemplateColumn)
                TemplaClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgGL_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGL.ItemCommand

        If e.CommandName = "RowClick" Then
            GRkey = ""
            rgSpecialGLforReporting.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgGL.AllowFilteringByColumn = False
            ClearGLFilterFunction(rgGL)
            rgGL.MasterTableView.ClearSelectedItems()
            rgSpecialGLforReporting.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                GLkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PAY_GL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            GLkey = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveGLChanges.Value = "yes"

        ElseIf e.CommandName = "Cancel" Then
            hfSaveGLChanges.Value = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgGL.AllowFilteringByColumn = True
            ClearGLFilterFunction(rgGL)
            rgGL.Rebind()
            TryCast(rgGL.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgGL.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgGL.AllowFilteringByColumn = False
            rgGL.Rebind()
            TryCast(rgGL.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgGL.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearGLFilterFunction(rgGL)
        End If

    End Sub

    Protected Sub rgGL_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgGL.ItemDataBound



        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgGL.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgGL.EditIndexes.Count > 0 Or rgGL.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditGl").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteGl").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit GL : " + DataBinder.Eval(e.Item.DataItem, "GL_TYPE").ToString
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton)
                lnkShowFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
            End If


            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgGL.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("GL_TYPE").FindControl("rcbGLType"), RadComboBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgGL.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("GL_TYPE").FindControl("rcbGLType"), RadComboBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgGL_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgGL.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgGL_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgGL.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfSaveGLChanges.Value = ""
        End If
    End Sub

    Protected Sub rgGL_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgGL.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfSaveGLChanges.Value = ""
        End If
    End Sub

    Protected Sub edsClientPayrollGl_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientPayrollGl.Inserted
        If e.Exception Is Nothing Then
            GLkey = DirectCast(e.Entity, PayLegalGLModel.CLIENT_PAYROLL_GL).PAY_GL_ID
        End If
    End Sub

    Protected Sub edsClientPayrollGl_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientPayrollGl.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdGL.Value = "", "0", hfPayInfoIdGL.Value)
        If rgGL.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgGL, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsClientSpecialGL_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientSpecialGL.Inserted
        If e.Exception Is Nothing Then
            GRkey = DirectCast(e.Entity, PayLegalGLModel.CLIENT_SPECIAL_GL).CLI_SPECIAL_GL_ID
        End If
    End Sub

    Protected Sub edsClientSpecialGL_Selected(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsClientSpecialGL.Selected
        edsClientSpecialGL.Where = ""
    End Sub

    Protected Sub edsClientSpecialGL_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientSpecialGL.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += String.Format(" it.PAY_GL_ID = {0}", If(rgGL.SelectedValue Is Nothing, "0", rgGL.SelectedValue))
        If rgSpecialGLforReporting.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgSpecialGLforReporting, e.DataSource.Where).ToUpper
        End If
    End Sub

    Public Sub Copy_GL(ByVal p_client_pay_info_id As Int32)
        Dim ErrMsg As New OracleParameter
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ErrMsg As String = ""
        Try
            Dim sQuery As String = " DECLARE " & _
                                        " l_count NUMBER ;" & _
                                        " l_liability_gl_number VARCHAR2(30) ; " & _
                                        " l_new_liab_gl_id number ; " & _
                                   " BEGIN " & _
                                        " IF :P_CLIENT_PAY_INFO_ID IS NULL THEN " & _
                                             " :P_MESSAGE := 'Please select a client record' ; " & _
                                              " RETURN ; " & _
                                        " END IF ; " & _
                                  " COMMIT ; " & _
                                     " Select " & _
                                          " count(*) " & _
                                     " INTO " & _
                                         " l_count" & _
                                     " FROM " & _
                                         " client_payroll_gl " & _
                                     " WHERE " & _
                                         " client_pay_info_id = :P_CLIENT_PAY_INFO_ID ; " & _
                                " IF l_count > 0 THEN " & _
                                     " :P_MESSAGE := 'No record should be present to copy' ; " & _
                                     " RETURN ; " & _
                                " END IF ; " & _
                          " INSERT INTO client_payroll_gl ( " & _
                                     "  gl_number " & _
                                     " , description " & _
                                     " , gl_type " & _
                                     " , gl_category_id " & _
                                     " , client_pay_info_id ) " & _
                         " Select " & _
                                 " gl_number " & _
                                 " , description  " & _
                                 " , gl_type " & _
                                 " , gl_category_id " & _
                                 " , :P_CLIENT_PAY_INFO_ID " & _
                         " FROM client_default_payroll_gl ;" & _
                         " FOR rec IN (SELECT " & _
                                    "  * " & _
                                " FROM " & _
                                      " client_default_payroll_gl " & _
                                " WHERE " & _
                                      " er_liability_cli_def_pay_gl_id IS NOT NULL) " & _
                        " LOOP " & _
                                 " SELECT " & _
                                        " gl_number " & _
                                 " INTO " & _
                                        " l_liability_gl_number" & _
                                 " FROM " & _
                                        " client_default_payroll_gl " & _
                                 " WHERE " & _
                                       " cli_def_pay_gl_id = rec.er_liability_cli_def_pay_gl_id ; " & _
                                 "  Select " & _
                                        " pay_gl_id " & _
                                 " INTO " & _
                                        " l_new_liab_gl_id " & _
                                 " FROM " & _
                                        " client_payroll_gl " & _
                                 " WHERE " & _
                                        " client_pay_info_id = :P_CLIENT_PAY_INFO_ID " & _
                                        " AND gl_number = l_liability_gl_number ; " & _
                                 " UPDATE " & _
                                        " client_payroll_gl " & _
                                 " SET " & _
                                        " er_liability_pay_gl_id = l_new_liab_gl_id " & _
                                 " WHERE " & _
                                       " client_pay_info_id = :P_CLIENT_PAY_INFO_ID  " & _
                                       "  AND gl_number = rec.gl_number ; " & _
                      " END LOOP ;" & _
                        " :P_MESSAGE := 'Copying completed' ; " & _
                        " COMMIT ; " & _
                    " EXCEPTION " & _
                                " WHEN OTHERS THEN " & _
                                " :P_MESSAGE := SQLERRM ; " & _
                                " ROLLBACK ; " & _
                     " END ; "
            con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CLIENT_PAY_INFO_ID", OracleType.Int32, 10).Value = p_client_pay_info_id
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.Replace("""", "'"))
            rgGL.Rebind()
            con.Close()

        Catch ex As Exception
            If ex.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try



    End Sub

    Protected Sub rbtnCopyDefaultGL_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbtnCopyDefaultGL.Click
        'Dim client_pay_info_id As Integer = rgGL.MasterTableView.GetSelectedItems(0).GetDataKeyValue("CLIENT_PAY_INFO_ID")
        Copy_GL(hfPayInfoIdGL.Value)
    End Sub

    Protected Sub rgSpecialGLforReporting_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSpecialGLforReporting.PreRender
        If rgSpecialGLforReporting.AllowFilteringByColumn Then
            TryCast(rgSpecialGLforReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSpecialGLforReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf Not rgSpecialGLforReporting.AllowFilteringByColumn Then
            TryCast(rgSpecialGLforReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSpecialGLforReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSpecialGLforReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If GRkey = "" Then
            If rgSpecialGLforReporting.Items.Count > 0 And rgSpecialGLforReporting.EditIndexes.Count = 0 And Not rgSpecialGLforReporting.MasterTableView.IsItemInserted And rgSpecialGLforReporting.SelectedIndexes.Count = 0 Then
                rgSpecialGLforReporting.Items(0).Selected = True
                rgSpecialGLforReporting.SelectedIndexes.Add(0)
            End If

        Else
            If rgSpecialGLforReporting.MasterTableView.FindItemByKeyValue("CLI_SPECIAL_GL_ID", Convert.ToInt32(GRkey)) IsNot Nothing Then
                rgSpecialGLforReporting.MasterTableView.FindItemByKeyValue("CLI_SPECIAL_GL_ID", Convert.ToInt32(GRkey)).Selected = True
            End If
        End If

        If rgSpecialGLforReporting.MasterTableView.IsItemInserted Or rgSpecialGLforReporting.EditIndexes.Count = 1 Then
            rgSpecialGLforReporting.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgSpecialGLforReporting.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgSpecialGLforReporting, "Special GL for Reporting")
        End If
    End Sub

    Protected Sub rgSpecialGLforReporting_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSpecialGLforReporting.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgSpecialGLforReporting.AllowFilteringByColumn = True
            ClearGLFilterFunction(rgSpecialGLforReporting)
            rgSpecialGLforReporting.Rebind()
            TryCast(rgSpecialGLforReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSpecialGLforReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgSpecialGLforReporting.AllowFilteringByColumn = False
            rgSpecialGLforReporting.Rebind()
            TryCast(rgSpecialGLforReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSpecialGLforReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearGLFilterFunction(rgSpecialGLforReporting)
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveGLChanges.Value = "yes"
        ElseIf e.CommandName = "Cancel" Then
            hfSaveGLChanges.Value = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgSpecialGLforReporting.AllowFilteringByColumn = False
            ClearGLFilterFunction(rgSpecialGLforReporting)
            rgSpecialGLforReporting.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                GRkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_SPECIAL_GL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            GRkey = ""
        End If

    End Sub

    Protected Sub rgSpecialGLforReporting_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSpecialGLforReporting.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgSpecialGLforReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgSpecialGLforReporting.EditIndexes.Count > 0 Or rgSpecialGLforReporting.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditSpecialGl").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteSpecialGl").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim AdditionalEditText As String = ""
                If DataBinder.Eval(e.Item.DataItem, "REPORTING_LOCATIONS.REP_LOC_CODE") IsNot Nothing Then
                    AdditionalEditText = " Location - " + DataBinder.Eval(e.Item.DataItem, "REPORTING_LOCATIONS.REP_LOC_CODE")
                ElseIf DataBinder.Eval(e.Item.DataItem, "CLIENT_WORK_SITES.WORK_SITE_CODE") IsNot Nothing Then
                    AdditionalEditText = " Worksite - " + DataBinder.Eval(e.Item.DataItem, "CLIENT_WORK_SITES.WORK_SITE_CODE")
                Else
                    AdditionalEditText = " Cost Center - " + DataBinder.Eval(e.Item.DataItem, "CLIENT_COST_CENTERS.COST_CENTER_CODE")
                End If
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Special GL for Reporting :" + AdditionalEditText
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton)
                lnkShowFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
            End If


            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSpecialGLforReporting.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("REPORTING_LOCATIONS.REP_LOC_CODE").FindControl("rcbLocation"), RadComboBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSpecialGLforReporting.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("REPORTING_LOCATIONS.REP_LOC_CODE").FindControl("rcbLocation"), RadComboBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgSpecialGLforReporting_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSpecialGLforReporting.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSpecialGLforReporting_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSpecialGLforReporting.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfSaveGLChanges.Value = ""
        End If
    End Sub

    Protected Sub rgSpecialGLforReporting_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSpecialGLforReporting.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfSaveGLChanges.Value = ""
        End If
    End Sub

    Protected Sub edsClientPayrollGl_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientPayrollGl.Updated
        If e.Exception Is Nothing Then
            GLkey = DirectCast(e.Entity, PayLegalGLModel.CLIENT_PAYROLL_GL).PAY_GL_ID
        End If
    End Sub

    Protected Sub edsClientSpecialGL_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientSpecialGL.Updated
        If e.Exception Is Nothing Then
            GRkey = DirectCast(e.Entity, PayLegalGLModel.CLIENT_SPECIAL_GL).CLI_SPECIAL_GL_ID
        End If
    End Sub
End Class
