'================================================================================================================================
' Purpose : To Treatment List.

'   Who             When           What
'' --------        -------        -------
''  Bala          21-Apr-15        Intial
''
''  Jeyashree     09-Sep-15        set value for grp_id while selecting from group dropdown
''
''  Revathy     10-Sep-15          set value to hfGrpUniversity as Y while selecting from group dropdown, 
''                                 Avoided clearing group name after copying
''
'' Jeyashree    05-Oct-2015        Changed insert and update parameter of Billing flag and allow for preventative flag
''
'' Jeyashree    07-Oct-2015        Not allowed to edit treatment if  its cpt code is associated with treatment details
''
'' Jeyashree    08-Oct-2015        Disabled treatment, cpt code and treatment type alone
'' 
'' Revathy      26-Oct-2015        Added Show All Option. 

'' Bala         02-Nov-2015        Done changes for case sensitivity in entity grid filter, commanditemtemplate alignment.
''
'' Uma          05-Nov-2015        Changed to Batch edit 
''
'' Jeyashree    23-Jun-2016        Hided unit minutes column, changed billed unit to Unit Multiplier, Added copy option
''                                 Added select column
''
'' Karthik      16-Nov-2016        Fixed issue while updating treatments. (It allowed to edit even if records in child table)
''
'' Karthik      17-Nov-2016        Implemented batch edit close if select column checkbox is checked, Fixed issue while updating records.
''
'' Saranya R    15-Feb-2017        Allowed editing for Treatment and CPT code ( Assigned the editing to a ECS_ATHLETIC_TREATMENT_EDIT role.Only that 
''                                 users can edit.
''
'' Poorna K     12-Jul-2017        Added a column Allow for Unbillable Injuries in rgTreatmentList.

'' Sruthi G     07-may-2018        added Modifier column asper Miranda's suggestion
''
'' Abinaya B,Bilal J, 28-Jun-2018  Move ShowAll option to Grid
'' Deepika G
''
'' Santhi       11-Jan-2019        While collecting the trmt_mod_id in rbCopy_Click function add restriction for filter expression.
''
''Divyalakshmi S 14-Jan-2019       To remove the imgHidden button.
'' 
''Jeevithamary   02-14-2019        To Validate the CPT Code.
'' 
'' Jeevithamary  04-10-2019        To added the P_SHOW_ALL parameter for ads_group_treatments.rdf report.
''
'' Santhi       09-Jul-2019      Check condition for Modifier column in edsTreatmentList Inserting and Updating functions.
''
'' Sruthi G     27-Mar-2020     Cloud Migration
''
'' Balabhuvana  03-Nov-2020     Added CallTRDXStoredProcedure function to run the excel report from procedure(Report Conversion),rbFile_Click and removed rbPrint_Click 
'' ================================================================================================================================
'  Grid used
'  1. rgTreatmentList - EntityDataSource - edsTreatmentList
''
''  Manimaran.M           09-10-2015          To add Upload Function    
''
''  Surendar.R            09-13-2016          To add style sheet 
''
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.IO
Partial Class ADS_ADSTreatmentList
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim report As New wsBackStage
    Dim TreatmentListkey As String
    Dim cbShowAllChk As Boolean = False

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        ' Added by Saranya R on 14-Feb-2017
        If Page.IsPostBack = False Then
            Dim count As String = ""
            Try
                Dim Query As String = " SELECT " & _
                                            " count(*) " & _
                                        " FROM " & _
                                            " dba_role_privs " & _
                                        " WHERE " & _
                                            " grantee = '" & Session("username") & "'" & _
                                                            " AND granted_role in ('ECS_ATHLETIC_TREATMENT_EDIT') "

                con.Open()
                cmd = con.CreateCommand
                cmd.CommandText = Query
                hfTrmtCanEdit.Value = cmd.ExecuteScalar.ToString()
            Catch ex As Exception
                ramADSTreatList.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        edsTreatmentList.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSMenuModel")
        Dim rcbDestinationGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbDestinationGroup.OnClientSelectedIndexChanged = "rcbDestinationGroup_SelectedIndexChanged"
        rcbDestinationGroup.OnClientDropDownClosed = "rcbDestinationGroup_DropDownClosed"
        rcbDestinationGroup.OnClientTextChange = "rcbDestinationGroup_TextChange"
        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"

        TryCast(ucGroupForGridgrp.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim rcbSourceGrp As RadComboBox = TryCast(ucGroupForGridgrp.FindControl("rcbGroup"), RadComboBox)
        rcbSourceGrp.OnClientSelectedIndexChanged = "rcbSourceGrp_SelectedIndexChange"
        AddHandler rcbSourceGrp.SelectedIndexChanged, AddressOf rcbSourceAddGroup_SelectedIndexChanged
        rcbSourceGrp.OnClientTextChange = "rcbSourceGrp_OnClientTextChange"
        rcbSourceGrp.OnClientKeyPressing = "rcbSourceGrp_OnClientKeyPressing"

        rcbSourceGrp.AutoPostBack = True
        rcbDestinationGroup.AutoPostBack = False

        If Page.IsPostBack Then
            Dim cmdItem As GridCommandItem = DirectCast(rgTreatmentList.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            cbShowAllChk = DirectCast(cmdItem.FindControl("cbShowall"), CheckBox).Checked
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub rcbSourceAddGroup_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        Dim rcbGroup As RadComboBox = TryCast(sender, RadComboBox)
        If sender.SelectedValue <> "" Then
            rgTreatmentList.Rebind()
        Else
            rgTreatmentList.Rebind()
        End If
    End Sub

    Protected Sub btnGrpSelect_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnGrpSelect.Click
        Dim sdr As OracleDataReader

        Try
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            cmd.Connection = con
            cmd.CommandText = " SELECT " & _
                                          " g.grp_id " & _
                                        " , g.grp_num  " & _
                                        " , g.name  " & _
                                        " , g.amd_office_key " & _
                              " FROM " & _
                                        " groups g " & _
                              " WHERE " & _
                                        "g.grp_id = " & hfGroupId.Value
            con.Open()
            sdr = cmd.ExecuteReader()
            If sdr.HasRows Then
                sdr.Read()
                Dim rtbSourceName As RadTextBox = DirectCast(rpbGroups.FindItemByValue("rpiGroups").FindControl("rtbSourceName"), RadTextBox)
                Dim rcbSourceGrpNum As RadComboBox = DirectCast(rpbGroups.Items(0).FindControl("ucGroupForGridGrp").FindControl("rcbGroup"), RadComboBox)
                rcbSourceGrpNum.Text = sdr("grp_num").ToString
                rtbSourceName.Text = sdr("name").ToString
                rgTreatmentList.Rebind()
                sdr.Close()
            End If
            sdr.Dispose()
        Catch ex As Exception
            ramADSTreatList.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub edsTreatmentList_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTreatmentList.Inserting
        TryCast(e.Entity, ADSMenuModel.TREATMENTS).UNIT_BASED_BILLING = If(CBool(TryCast(e.Entity, ADSMenuModel.TREATMENTS).UNIT_BASED_BILLING), "Y", "N")
        TryCast(e.Entity, ADSMenuModel.TREATMENTS).DISPLAY_FLAG = If(CBool(TryCast(e.Entity, ADSMenuModel.TREATMENTS).DISPLAY_FLAG), "Y", "N")
        TryCast(e.Entity, ADSMenuModel.TREATMENTS).ALLOW_FOR_PREVENTATIVE_FLAG = If(CBool(TryCast(e.Entity, ADSMenuModel.TREATMENTS).ALLOW_FOR_PREVENTATIVE_FLAG), "Y", "N")
        TryCast(e.Entity, ADSMenuModel.TREATMENTS).BILLABLE_FLAG = If(CBool(TryCast(e.Entity, ADSMenuModel.TREATMENTS).BILLABLE_FLAG), "Y", "N")
        TryCast(e.Entity, ADSMenuModel.TREATMENTS).ALLOW_FOR_UNBILLABLE_INJ_FLAG = If(CBool(TryCast(e.Entity, ADSMenuModel.TREATMENTS).ALLOW_FOR_UNBILLABLE_INJ_FLAG), "Y", "N")
        If TryCast(e.Entity, ADSMenuModel.TREATMENTS).MODIFIER.ToUpper = "SELECT" Then
            TryCast(e.Entity, ADSMenuModel.TREATMENTS).MODIFIER = ""
        End If
    End Sub

    Protected Sub edsTreatmentList_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTreatmentList.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgTreatmentList.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgTreatmentList, e.DataSource.Where).ToUpper
            End If
        End If

        If Not cbShowAllChk = True Then
            e.DataSource.Where += String.Format(" it.GRP_ID = {0} AND it.DISPLAY_FLAG = 'Y'", If(hfGroupId.Value = "", "0", hfGroupId.Value))
        Else
            e.DataSource.Where += " it.GRP_ID =" & If(hfGroupId.Value = "", "0", hfGroupId.Value)
        End If

    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetTreatmentList(ByVal trmt_mod_id As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim count As String = ""
        Try

            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            cmd.Connection = con
            cmd.CommandText = " SELECT " & _
                                          "count(*) " & _
                              " FROM " & _
                                        " treatment_details td " & _
                              " WHERE " & _
                                        "td.trmt_mod_id =" & trmt_mod_id
            con.Open()
            count = cmd.ExecuteScalar.ToString()
            ' To check the trmt_mod_id in treatment_schedule_dtls
            If count = "0" Then
                cmd.CommandText = "SELECT COUNT (*) FROM treatment_schedule_dtls tsd WHERE tsd.trmt_mod_id = " & trmt_mod_id
                count = cmd.ExecuteScalar.ToString()
            End If
        Catch ex As Exception
            count = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return count
    End Function

    Protected Sub rgTreatmentList_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTreatmentList.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                TreatmentListkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("TRMT_MOD_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            TreatmentListkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgTreatmentList.AllowFilteringByColumn = True
            HCClearFilter(rgTreatmentList)
            rgTreatmentList.Rebind()
            TryCast(rgTreatmentList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmtShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTreatmentList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmtShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgTreatmentList.AllowFilteringByColumn = False
            rgTreatmentList.Rebind()
            TryCast(rgTreatmentList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmtShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTreatmentList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmtShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            HCClearFilter(rgTreatmentList)
        End If
        hfCopyInsert.Value = "N"
    End Sub

    Protected Sub HCClearFilter(ByVal filtergrid As RadGrid)
        For Each HCCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf HCCol Is GridTemplateColumn Then
                Dim HCClumn As GridTemplateColumn = TryCast(HCCol, GridTemplateColumn)
                HCClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsTreatmentList_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTreatmentList.Inserted, edsTreatmentList.Updated

        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                ramADSTreatList.Alert(e.Exception.InnerException.ToString.Replace("""", "'"))
            Else
                ramADSTreatList.Alert(e.Exception.ToString.Replace("""", "'"))
            End If
        Else
            TreatmentListkey = DirectCast(e.Entity, ADSMenuModel.TREATMENTS).TRMT_MOD_ID
        End If

    End Sub

    Protected Sub rgTreatmentList_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTreatmentList.PreRender
        TryCast(rgTreatmentList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("cbShowAll"), CheckBox).Checked = cbShowAllChk

        If TreatmentListkey = "" Then
            If rgTreatmentList.Items.Count > 0 And rgTreatmentList.EditIndexes.Count = 0 And Not rgTreatmentList.MasterTableView.IsItemInserted And rgTreatmentList.SelectedIndexes.Count = 0 Then
                rgTreatmentList.Items(0).Selected = True
                rgTreatmentList.SelectedIndexes.Add(0)
                rgTreatmentList.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgTreatmentList.MasterTableView.FindItemByKeyValue("TRMT_MOD_ID", Convert.ToInt32(TreatmentListkey)) IsNot Nothing Then
                rgTreatmentList.MasterTableView.FindItemByKeyValue("TRMT_MOD_ID", Convert.ToInt32(TreatmentListkey)).Selected = True
                rgTreatmentList.MasterTableView.FindItemByKeyValue("TRMT_MOD_ID", Convert.ToInt32(TreatmentListkey)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgTreatmentList.AllowFilteringByColumn Then
            TryCast(rgTreatmentList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmtShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTreatmentList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmtShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTreatmentList.AllowFilteringByColumn Then
            TryCast(rgTreatmentList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmtShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTreatmentList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmtShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTreatmentList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTrmtClearFilter"), LinkButton).Visible = False
        End If
        hfItemsCount.Value = rgTreatmentList.MasterTableView.Items.Count
    End Sub

    Protected Sub rgTreatmentList_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTreatmentList.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgTreatmentList_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgTreatmentList.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgTreatmentList_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTreatmentList.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgTreatmentList_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTreatmentList.ItemDataBound
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        If TypeOf e.Item Is GridDataItem Then
            TryCast(DirectCast(rgTreatmentList.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("lbAddNewRecord"), LinkButton).OnClientClick = String.Format("return InitInsert_Click(this);")
            TryCast(DirectCast(rgTreatmentList.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem).FindControl("ibAddNewRecord"), ImageButton).OnClientClick = String.Format("return InitInsert_Click(this);")

            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("TrmtListDelcmdClmn").Controls(0), ImageButton).OnClientClick = String.Format("return deleteButton_OnClientClick(this,'{0}','{1}');", TryCast(dataItem.FindControl("lblITreatment"), Label).Text, e.Item.ItemIndex)
                DirectCast(e.Item.FindControl("imgCopy"), ImageButton).OnClientClick = String.Format("return imgCopy_OnClientClick('{0}','{1}','{2}','{3}','{4}','{5}','{6}', '{7}','{8}');", TryCast(dataItem.FindControl("lblITreatment"), Label).Text, TryCast(dataItem.FindControl("lblTrmtType"), Label).Text, TryCast(dataItem.FindControl("lblICptCode"), Label).Text, TryCast(dataItem.FindControl("lblUnitCost"), Label).Text, TryCast(dataItem.FindControl("lblBilledUnit"), Label).Text, TryCast(dataItem.FindControl("cbIDisp"), CheckBox).Checked, TryCast(dataItem.FindControl("cbIBillFlag"), CheckBox).Checked, TryCast(dataItem.FindControl("cbIAllowPreven"), CheckBox).Checked, TryCast(dataItem.FindControl("cbIUnitBase"), CheckBox).Checked)
            End If

        End If
    End Sub

    Protected Sub rbCopy_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCopy.Click
        Dim rcbDestinationGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        Dim msg As OracleParameter
        Dim wheretrmtID As String = ""
        Dim trmtID As String = ""
        If rgTreatmentList.Items.Count <> rgTreatmentList.SelectedItems.Count Or rgTreatmentList.MasterTableView.FilterExpression <> "" Then
            For Each item As GridDataItem In rgTreatmentList.SelectedItems
                If trmtID = "" Then
                    trmtID = item.GetDataKeyValue("TRMT_MOD_ID")
                Else
                    trmtID = trmtID & "," & item.GetDataKeyValue("TRMT_MOD_ID")
                End If
            Next

            wheretrmtID = " AND trmt_mod_id IN (" & trmtID & ") "
        End If

        'Copy Treatment having display_flag = 'Y' to destination group
        Try
            Dim CopyQuery As String = " DECLARE " & _
                                                " BEGIN " & _
                                                " INSERT INTO treatments " & _
                                                          " ( treatment, cpt_code, modifier, unit_based_billing, unit_cost, unit_time_minutes " & _
                                                          " , treatment_type, billable_flag, display_flag, allow_for_preventative_flag, billed_units, grp_id, allow_for_unbillable_inj_flag ) " & _
                                                     " SELECT " & _
                                                              " treatment, cpt_code, modifier, unit_based_billing, unit_cost, unit_time_minutes " & _
                                                              ", treatment_type, billable_flag, display_flag, allow_for_preventative_flag, billed_units,:P_DESTINATION_GRP_ID, allow_for_unbillable_inj_flag " & _
                                                     " FROM " & _
                                                              " treatments " & _
                                                     " WHERE " & _
                                                              " grp_id = :P_SOURCE_GRP_ID " & _
                                                               " AND display_flag = 'Y' " & _
                                                                wheretrmtID & _
                                                               " ; " & _
                                                     " COMMIT ; " & _
                                                     " :P_MESSAGE := 'SUCCESS' ; " & _
                                                "  EXCEPTION " & _
                                                             " WHEN OTHERS THEN " & _
                                                             " :P_MESSAGE := SQLERRM ; " & _
                                                             " ROLLBACK ;" & _
                                                " END; "
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(CopyQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_SOURCE_GRP_ID", OracleType.Number, 10).Value = hfGroupId.Value
            cmd.Parameters.Add("P_DESTINATION_GRP_ID", OracleType.Number, 10).Value = rcbDestinationGroup.SelectedValue
            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()
            msg.Value = msg.Value.ToString().Trim()
            If msg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me).Alert(msg.Value.ToString.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert("Treatment records have been copied;  Query the group to see the records")
                Dim rtbTrmtCpyGrpName As RadTextBox = DirectCast(pnlCpyTrmtList.FindControl("rtbTrmtCpyGrpName"), RadTextBox)
                Dim rcbDestinationGrpNum As RadComboBox = DirectCast(pnlCpyTrmtList.FindControl("ucGroupForGrid").FindControl("rcbGroup"), RadComboBox)
                rtbTrmtCpyGrpName.Text = ""
                rcbDestinationGrpNum.SelectedValue = ""
                rcbDestinationGrpNum.Text = ""
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgTreatmentList.MasterTableView.GetColumn("ListTreatment").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTreatmentList.MasterTableView.GetColumn("TypeTrmtList").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTreatmentList.MasterTableView.GetColumn("CPT_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTreatmentList.MasterTableView.GetColumn("BILLED_UNITS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTreatmentList.MasterTableView.GetColumn("UNIT_COST").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTreatmentList.MasterTableView.GetColumn("DISPLAY_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTreatmentList.MasterTableView.GetColumn("BILLABLE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTreatmentList.MasterTableView.GetColumn("ALLOW_FOR_UNBILLABLE_INJ_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTreatmentList.MasterTableView.GetColumn("ALLOW_FOR_PREVENTATIVE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTreatmentList.MasterTableView.GetColumn("UNIT_BASED_BILLING").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTreatmentList.MasterTableView.GetColumn("UNIT_TIME_MINUTES").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
    End Sub

    Protected Sub cbShowAll_CheckedChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        cbShowAllChk = TryCast(sender, CheckBox).Checked
        HCClearFilter(rgTreatmentList)
        rgTreatmentList.MasterTableView.FilterExpression = ""
        rgTreatmentList.Rebind()
    End Sub

    Protected Sub edsTreatmentList_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTreatmentList.Updating
        TryCast(e.Entity, ADSMenuModel.TREATMENTS).UNIT_BASED_BILLING = If(CBool(TryCast(e.Entity, ADSMenuModel.TREATMENTS).UNIT_BASED_BILLING), "Y", "N")
        TryCast(e.Entity, ADSMenuModel.TREATMENTS).DISPLAY_FLAG = If(CBool(TryCast(e.Entity, ADSMenuModel.TREATMENTS).DISPLAY_FLAG), "Y", "N")
        TryCast(e.Entity, ADSMenuModel.TREATMENTS).ALLOW_FOR_PREVENTATIVE_FLAG = If(CBool(TryCast(e.Entity, ADSMenuModel.TREATMENTS).ALLOW_FOR_PREVENTATIVE_FLAG), "Y", "N")
        TryCast(e.Entity, ADSMenuModel.TREATMENTS).BILLABLE_FLAG = If(CBool(TryCast(e.Entity, ADSMenuModel.TREATMENTS).BILLABLE_FLAG), "Y", "N")
        TryCast(e.Entity, ADSMenuModel.TREATMENTS).ALLOW_FOR_UNBILLABLE_INJ_FLAG = If(CBool(TryCast(e.Entity, ADSMenuModel.TREATMENTS).ALLOW_FOR_UNBILLABLE_INJ_FLAG), "Y", "N")
        If TryCast(e.Entity, ADSMenuModel.TREATMENTS).MODIFIER.ToUpper = "SELECT" Then
            TryCast(e.Entity, ADSMenuModel.TREATMENTS).MODIFIER = ""
        End If
    End Sub
    '' Added by Balabhuvana on 03-Nov-2020 - To run the excel report via procedure
    <WebMethod(EnableSession:=True)>
    Public Shared Function CallTRDXStoredProcedure(ByVal GroupId As String, ByVal ShowAll As String) As String
        Dim Con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmd As New OracleCommand
        Dim p_sql_query As String = ""
        Dim retVal As String = ""
        Dim destination_file_name, message As New OracleParameter


        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If
        Try

            p_sql_query = " SELECT                                                                                                   " &
                               " trmt.treatment                                                     ""Treatment""                        " &
                               " , trmt.treatment_type	                                            ""Treatment Type""		             " &
                               " , trmt.cpt_code                                                    ""CPT Code""  	                     " &
                               " , trmt.modifier		                                            ""Modifier""		                 " &
                               " , trmt.unit_cost	                                                ""Unit Cost""                        " &
                               " , trmt.billed_units                                                ""Unit Multiplier""                  " &
                               " , DECODE(trmt.display_flag, 'Y', 'Yes', 'No')                      ""Display?""		                     " &
                               " , DECODE(trmt.billable_flag, 'Y', 'Yes', 'No') 	                ""Billable?""                         " &
                               " , DECODE(trmt.allow_for_unbillable_inj_flag, 'Y', 'Yes', 'No') 	""Allow For Unbillable Injuries?""    " &
                               " , DECODE(trmt.allow_for_preventative_flag, 'Y', 'Yes', 'No') 	    ""Allow For Preventative?""           " &
                               " , DECODE(trmt.unit_based_billing, 'Y', 'Yes', 'No')                ""Unit Based?""                       " &
                        " FROM                                                                                                       " &
                               " treatments                                                         trmt                             " &
                        " WHERE                                                                                                      " &
                                " trmt.grp_id = " & GroupId &
                                " AND (                                                                                              " &
                                                " (  '" & ShowAll & "' = 'N'  AND trmt.display_flag = 'Y')                           " &
                                                   " OR ( '" & ShowAll & "' = 'Y')                                                   " &
                                             " )                                                                                     " &
                        " ORDER BY                                                                                                   " &
                                " trmt.treatment                                                                                     "
            Con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            cmd = New OracleCommand("telerik_rep_pkg.create_delimit_file", Con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_REPORT_NAME", OracleType.VarChar, 200).Value = "ADSGroupTreatments"
            cmd.Parameters.Add("P_SQL_QUERY", OracleType.Clob).Value = p_sql_query
            cmd.Parameters.Add("P_FILE_FORMAT", OracleType.VarChar, 20).Value = "XLS"
            cmd.Parameters.Add("P_RPT_SOURCE", OracleType.VarChar, 20).Value = "BS"
            destination_file_name = New OracleParameter("P_DES_FILE_NAME", OracleType.Char, 200)
            destination_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(destination_file_name)
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            destination_file_name.Value = destination_file_name.Value.ToString().Trim()
            If message.Value <> "SUCCESS" Then
                retVal = message.Value
            Else
                retVal = message.Value + "|" + destination_file_name.Value
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", " '")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return retVal
    End Function
    '' Added by Balabhuvana on 03-Nov-2020
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetModifier(ByVal context As RadComboBoxContext) As RadComboBoxData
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


        query = " SELECT " & _
                        " m.mod_code " & _
                        " , m.description " & _
                        " , m.mod_id " & _
                " FROM " & _
                        " modifiers	m	 " & _
                " ORDER BY " & _
                        " mod_code "



        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            da.Fill(dt)
            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("mod_code").ToString()
                itemData.Text = dtRow("mod_code").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "ERROR"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetErrorCount(ByVal GrpId As String) As System.Collections.Generic.List(Of CPTCode)
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim daCPTCode As New OracleDataAdapter
        Dim dsCPTCode As New DataSet
        Dim l_CPTCode As New CPTCode
        Dim CPTCodeList As New System.Collections.Generic.List(Of CPTCode)

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CPTCode = New CPTCode
            l_CPTCode.ErrMsg = "Session Expired"
            CPTCodeList.Add(l_CPTCode)
            Return CPTCodeList
        End If

        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            Con.Open()
            Dim l_query As String = " SELECT " &
                                          " cpt_code " &
                                          " , billable_yes_count " &
                                          " , billable_no_count " &
                                    " FROM " &
                                       " ( " &
                                        " SELECT " &
                                                " cpt_code " &
                                                " ,  SUM(DECODE(billable_flag, 'Y',1,0)) billable_yes_count " &
                                                " ,  SUM(DECODE(billable_flag, 'N',1,0)) billable_no_count " &
                                        " FROM " &
                                                " treatments t " &
                                        " WHERE " &
                                                " t.grp_id = " & GrpId &
                                                " AND t.display_flag = 'Y' " &
                                        " GROUP BY " &
                                                " cpt_code " &
                                        " HAVING " &
                                                " COUNT(cpt_code) >1 " &
                                        " ORDER BY " &
                                                " cpt_code " &
                                    " ) " &
                                    " WHERE " &
                                        " billable_no_count > 0 " &
                                        " AND " &
                                        " billable_yes_count > 0 "

            cmd = New OracleCommand(l_query, Con)
            daCPTCode.SelectCommand = cmd
            daCPTCode.Fill(dsCPTCode)
            For Each drCPTCode As DataRow In dsCPTCode.Tables(0).Rows
                l_CPTCode = New CPTCode
                l_CPTCode.CPTCode = drCPTCode("cpt_code").ToString()
                l_CPTCode.BillableYesCount = drCPTCode("billable_yes_count").ToString()
                l_CPTCode.BillableNoCount = drCPTCode("billable_no_count").ToString()
                l_CPTCode.RowCount = dsCPTCode.Tables(0).Rows.Count
                l_CPTCode.ErrMsg = "SUCCESS"
                CPTCodeList.Add(l_CPTCode)
            Next

        Catch ex As Exception
            l_CPTCode = New CPTCode
            l_CPTCode.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CPTCodeList.Add(l_CPTCode)
        Finally
            dsCPTCode.Clear()
            daCPTCode.Dispose()
            cmd.Dispose()
            Con.Close()
        End Try
        Return CPTCodeList
    End Function

    Public Class CPTCode
        Private _CPTCode As String
        Private _BillableYesCount As String
        Private _BillableNoCount As String
        Private _RowCount As String
        Private _ErrMsg As String


        Public Property CPTCode() As String
            Get
                Return Me._CPTCode
            End Get
            Set(ByVal value As String)
                If Me._CPTCode <> value Then
                    Me._CPTCode = value
                End If
            End Set
        End Property
        Public Property BillableYesCount() As String
            Get
                Return Me._BillableYesCount
            End Get
            Set(ByVal value As String)
                If Me._BillableYesCount <> value Then
                    Me._BillableYesCount = value
                End If
            End Set
        End Property
        Public Property BillableNoCount() As String
            Get
                Return Me._BillableNoCount
            End Get
            Set(ByVal value As String)
                If Me._BillableNoCount <> value Then
                    Me._BillableNoCount = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
End Class
