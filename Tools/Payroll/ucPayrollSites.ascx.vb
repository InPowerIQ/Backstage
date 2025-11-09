''================================================================================================================================
''================================================================================================================================
' This user control is being called from the following pages:
'' Page Name                           Menu Name                           Created By
'' ------------------           --------------------------------     ------------------------------------------
'' PayrollClientInfo.aspx              Payroll                              Saranya
''================================================================================================================================
''Modification History:
''
''
'' Who              When           What
''--------        ---------        -------
''
''Saranya.K       06-Mar-15      Intial
''Palani          05-Oct-15      Added new model PayBankSitesModel and removed PayrollModel for performance issue.
''Uma             02-Nov-15      Made changes for filtering 
''Kavikumar       11-Nov-15      Fixed the Insert, Update issues.
''Ramsekar.K      04-Mar-15      Fixed Caption changes, fixed Restrict Enter key for text box and date picker, fixed tab index,
''                               Alignment issue fixed and Remove unwanted codes.
'' Yogesh R       11-May-16        Added the If Condition while assigning the CurrentFilter function in Page_PreRender event.
'' Saranya. A     23-Sep-16      To fix FrozenColumns issue  
''
'' Karthik        30-Nov-16      Fixed issue with grid height.
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Xml

Partial Class Tools_Payroll_ucPayrollSites
    Inherits System.Web.UI.UserControl
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim TaxFlagDtl As New Data.DataTable
    Dim l_STEType, l_STECode, l_STEName As String
    Dim rcbTaxLocationID, rcbMuniLocationID, rcbSchoolLocationID As RadComboBox
    Dim Sitekey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsClientWorkSites.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayBankSitesModel")
        edsGeographicCodes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayBankSitesModel")
        edsPayrollStates.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayBankSitesModel")
        edsWorksiteTimezone.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayBankSitesModel")
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgSites.MasterTableView.GetColumn("WORK_SITE_CODE").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("WORK_SITE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("WORKSITE_TIMEZONES.WRK_TIME_ZONE_CODE").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("WORKSITE_TIMEZONES.WRK_TIME_ZONE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("ADDRESS1").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("ADDRESS1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("ADDRESS2").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("ADDRESS2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("CITY").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("STATE").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("ZIP").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("TAX_LOCATION_ID").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("TAX_LOCATION_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("COUNTY_NAME").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("COUNTY_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("MUNI_LOCATION_ID").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("MUNI_LOCATION_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("MUNI_NAME").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("MUNI_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("SCHOOL_LOCATION_ID").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("SCHOOL_LOCATION_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("SCHOOL_DIST_NAME").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("SCHOOL_DIST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("CLOSE_DATE").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("CLOSE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgSites.MasterTableView.GetColumn("MASTER_TAX_COMMENTS").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("MASTER_TAX_COMMENTS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("MT_REPORT_UNIT_NUM").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("MT_REPORT_UNIT_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("MT_ALT_WORKSITE_ID").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("MT_ALT_WORKSITE_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("GEOGRAPHIC_CODES.GEO_CODE").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("GEOGRAPHIC_CODES.GEO_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSites.MasterTableView.GetColumn("GEOGRAPHIC_CODES.DESCRIPTION").CurrentFilterValue = "" Then
            rgSites.MasterTableView.GetColumn("GEOGRAPHIC_CODES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub rgSites_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSites.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Sitekey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLIENT_WORK_SITE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Sitekey = ""
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgSites.ClientSettings.Scrolling.FrozenColumnsCount = 2
            rgSites.ClientSettings.Scrolling.ScrollLeft = True

        End If

        If e.CommandName = "InitInsert" Then
            rgSites.AllowFilteringByColumn = False
            ClearFilterExpression(rgSites)
            rgSites.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkActive As CheckBox = DirectCast(e.Item.FindControl("chkActive"), CheckBox)
            edsClientWorkSites.InsertParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActive.Checked, "Y", "N")
            edsClientWorkSites.InsertParameters("TAX_LOCATION_ID").DefaultValue = TryCast(e.Item.FindControl("rcbTaxLocationID"), RadComboBox).SelectedValue
            edsClientWorkSites.InsertParameters("STATE").DefaultValue = TryCast(e.Item.FindControl("rcbPayrollState"), RadComboBox).SelectedValue
            edsClientWorkSites.InsertParameters("MUNI_LOCATION_ID").DefaultValue = TryCast(e.Item.FindControl("rcbMuniLocationID"), RadComboBox).SelectedValue
            edsClientWorkSites.InsertParameters("SCHOOL_LOCATION_ID").DefaultValue = TryCast(e.Item.FindControl("rcbSchoolLocationID"), RadComboBox).SelectedValue

            edsClientWorkSites.UpdateParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActive.Checked, "Y", "N")
            edsClientWorkSites.UpdateParameters("TAX_LOCATION_ID").DefaultValue = TryCast(e.Item.FindControl("rcbTaxLocationID"), RadComboBox).SelectedValue
            edsClientWorkSites.UpdateParameters("STATE").DefaultValue = TryCast(e.Item.FindControl("rcbPayrollState"), RadComboBox).SelectedValue
            edsClientWorkSites.UpdateParameters("MUNI_LOCATION_ID").DefaultValue = TryCast(e.Item.FindControl("rcbMuniLocationID"), RadComboBox).SelectedValue
            edsClientWorkSites.UpdateParameters("SCHOOL_LOCATION_ID").DefaultValue = TryCast(e.Item.FindControl("rcbSchoolLocationID"), RadComboBox).SelectedValue
        End If

        If e.CommandName = "ShowFilter" Then
            rgSites.AllowFilteringByColumn = True
            ClearFilterExpression(rgSites)
            rgSites.Rebind()
            TryCast(rgSites.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgSites.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSites.AllowFilteringByColumn = False
            rgSites.Rebind()
            TryCast(rgSites.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgSites.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgSites)
        End If

    End Sub

    Protected Sub rgSites_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSites.ItemDataBound

        ' taxlocation combobox
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                rcbTaxLocationID = TryCast(e.Item.FindControl("rcbTaxLocationID"), RadComboBox)
                If Not DirectCast(e.Item.DataItem, PayBankSitesModel.CLIENT_WORK_SITES).TAX_LOCATION_ID Is Nothing Then
                    Dim TaxLocationID As New RadComboBoxItem()
                    TaxLocationID.Value = DirectCast(e.Item.DataItem, PayBankSitesModel.CLIENT_WORK_SITES).TAX_LOCATION_ID
                    TaxLocationID.Text = DirectCast(e.Item.DataItem, PayBankSitesModel.CLIENT_WORK_SITES).TAX_LOCATION_ID
                    TaxLocationID.Selected = True
                    rcbTaxLocationID.Items.Add(TaxLocationID)
                End If
            End If
        End If

        ' schoollocation combobox
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                rcbSchoolLocationID = TryCast(e.Item.FindControl("rcbSchoolLocationID"), RadComboBox)
                Dim SchoolLocationID As New RadComboBoxItem()
                SchoolLocationID.Text = DirectCast(e.Item.DataItem, PayBankSitesModel.CLIENT_WORK_SITES).SCHOOL_LOCATION_ID
                SchoolLocationID.Value = DirectCast(e.Item.DataItem, PayBankSitesModel.CLIENT_WORK_SITES).SCHOOL_LOCATION_ID
                SchoolLocationID.Selected = True
                rcbSchoolLocationID.Items.Add(SchoolLocationID)
            End If
        End If

        '' munilocation(ComboBox)
        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                rcbMuniLocationID = TryCast(e.Item.FindControl("rcbMuniLocationID"), RadComboBox)
                Dim MuniLocationID As New RadComboBoxItem()
                MuniLocationID.Text = DirectCast(e.Item.DataItem, PayBankSitesModel.CLIENT_WORK_SITES).MUNI_LOCATION_ID
                MuniLocationID.Value = DirectCast(e.Item.DataItem, PayBankSitesModel.CLIENT_WORK_SITES).MUNI_LOCATION_ID
                MuniLocationID.Selected = True
                rcbMuniLocationID.Items.Add(MuniLocationID)
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgSites.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgSites.EditIndexes.Count > 0 Or rgSites.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditSites").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteSites").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                rgSites.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Site :  " + DataBinder.Eval(e.Item.DataItem, "WORK_SITE_CODE").ToString
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                rgSites.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSites.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("WORK_SITE_CODE").FindControl("rtbWorkSiteCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 21
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 22
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSites.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 21
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 22
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub edsClientWorkSites_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientWorkSites.Inserting
        Dim WorkSites = TryCast(e.Entity, PayBankSitesModel.CLIENT_WORK_SITES)
        If WorkSites IsNot Nothing Then
            If WorkSites.MASTER_TAX_COMMENTS IsNot Nothing Then
                WorkSites.MASTER_TAX_COMMENTS = WorkSites.MASTER_TAX_COMMENTS.Trim.ToUpper
            End If
        End If
    End Sub

    Protected Sub edsClientWorkSites_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientWorkSites.Inserted
        If e.Exception Is Nothing Then
            Sitekey = DirectCast(e.Entity, PayBankSitesModel.CLIENT_WORK_SITES).CLIENT_WORK_SITE_ID
        End If
    End Sub

    Protected Sub edsClientWorkSites_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientWorkSites.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgSites.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgSites, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdSites.Value = "", "0", hfPayInfoIdSites.Value)
    End Sub

    Protected Sub rgSites_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSites.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSites_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSites.ItemInserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSites_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSites.ItemUpdated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rtbzip_TextChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim dr As OracleDataReader
        Dim location As String = ""
        Dim rtbZip As RadTextBox = TryCast(sender, RadTextBox)
        Dim rcbPayrollState As RadComboBox = TryCast(rtbZip.NamingContainer.FindControl("rcbPayrollState"), RadComboBox)
        Dim rtbCity As RadTextBox = TryCast(rtbZip.NamingContainer.FindControl("rtbCity"), RadTextBox)
        rcbTaxLocationID = TryCast(rtbZip.NamingContainer.FindControl("rcbTaxLocationID"), RadComboBox)
        rcbMuniLocationID = TryCast(rtbZip.NamingContainer.FindControl("rcbMuniLocationID"), RadComboBox)
        rcbSchoolLocationID = TryCast(rtbZip.NamingContainer.FindControl("rcbSchoolLocationID"), RadComboBox)

        If rcbPayrollState.SelectedValue <> "" Then
            Try
                Dim l_query As String = " SELECT " & _
                                                 " ps.municipal_tax_flag " & _
                                                 " , ps.school_tax_flag " & _
                                        " FROM " & _
                                                 " payroll_states ps " & _
                                       " WHERE " & _
                                                 " ps.state_code =  '" & rcbPayrollState.SelectedValue & "' "
                con.Open()
                cmd = New OracleCommand(l_query, con)
                dr = cmd.ExecuteReader()

                If dr.HasRows Then
                    dr.Read()
                    location = String.Format("{0}|{1}|{2}|{3}|{4}|{5}", 0, rtbZip.Text, rcbPayrollState.SelectedValue, rtbCity.Text.ToUpper, dr("municipal_tax_flag").ToString, dr("school_tax_flag").ToString)
                    ReadSTELocation(location)
                    dr.Close()
                End If

            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If

    End Sub

    Sub ReadSTELocation(ByVal p_location As String)

        Dim ws As New WSSTE.STEEngine
        Dim l_xmlnode As XmlNode = ws.GetLocation(p_location)
        Dim xnList As XmlNodeList = l_xmlnode.SelectNodes("/Add_ID/LocType")
        Dim Dttaxloc As New DataTable
        Dim dtMunicipal As New DataTable
        Dim dtscholl As New DataTable

        Try
            'Read method loops through the XML stream
            Dttaxloc.Columns.Add("County")
            Dttaxloc.Columns.Add("Tax_id")
            Dim drcoutyRow As DataRow

            dtMunicipal.Columns.Add("MunicipalName")
            dtMunicipal.Columns.Add("Municipal_id")
            Dim drMunicipalRow As DataRow

            dtscholl.Columns.Add("SchoolName")
            dtscholl.Columns.Add("School_id")
            Dim drschollRow As DataRow

            For Each xn As XmlNode In xnList
                drcoutyRow = Dttaxloc.NewRow()
                drMunicipalRow = dtMunicipal.NewRow()
                drschollRow = dtscholl.NewRow()

                l_STECode = xn("STECode").InnerText
                l_STEType = xn("STEType").InnerText
                l_STEName = xn("STEName").InnerText

                If l_STEType = "LOCATION" Then  '' County 
                    drcoutyRow("County") = l_STEName
                    drcoutyRow("Tax_id") = l_STECode
                    Dttaxloc.Rows.Add(drcoutyRow)

                ElseIf l_STEType = "MUNICIPALITY" Then
                    drMunicipalRow("MunicipalName") = l_STEName
                    drMunicipalRow("Municipal_id") = l_STECode
                    dtMunicipal.Rows.Add(drMunicipalRow)

                ElseIf l_STEType = "SCHOOL" Then
                    drschollRow("SchoolName") = l_STEName
                    drschollRow("School_id") = l_STECode
                    dtscholl.Rows.Add(drschollRow)
                End If
            Next

            rcbTaxLocationID.DataSource = Dttaxloc
            rcbTaxLocationID.DataTextField = "Tax_id"
            rcbTaxLocationID.DataValueField = "Tax_id"
            rcbTaxLocationID.DataBind()

            rcbSchoolLocationID.DataSource = dtscholl
            rcbSchoolLocationID.DataTextField = "School_id"
            rcbSchoolLocationID.DataValueField = "School_id"
            rcbSchoolLocationID.DataBind()

            rcbMuniLocationID.DataSource = dtMunicipal
            rcbMuniLocationID.DataTextField = "Municipal_id"
            rcbMuniLocationID.DataValueField = "Municipal_id"
            rcbMuniLocationID.DataBind()

            If rcbTaxLocationID.Items.Count = 0 Then
                RadAjaxManager.GetCurrent(Me.Page).Alert("Unable to find valid County information.  Please update employee's address with the valid City,State and Zip Code.")
            End If
        Catch Ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(Ex.Message.ToString.Replace("""", "'"))
        End Try

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each SiteCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf SiteCol Is GridTemplateColumn Then
                Dim SiteClmn As GridTemplateColumn = TryCast(SiteCol, GridTemplateColumn)
                SiteClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgSites_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSites.PreRender
        If Sitekey = "" Then
            If rgSites.Items.Count > 0 And rgSites.EditIndexes.Count = 0 And Not rgSites.MasterTableView.IsItemInserted And rgSites.SelectedIndexes.Count = 0 Then
                rgSites.Items(0).Selected = True
                rgSites.SelectedIndexes.Add(0)
            End If
        Else
            If rgSites.MasterTableView.FindItemByKeyValue("CLIENT_WORK_SITE_ID", Convert.ToInt32(Sitekey)) IsNot Nothing Then
                rgSites.MasterTableView.FindItemByKeyValue("CLIENT_WORK_SITE_ID", Convert.ToInt32(Sitekey)).Selected = True
            End If
        End If

        If rgSites.EditIndexes.Count = 1 Or rgSites.MasterTableView.IsItemInserted Then
            rgSites.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgSites.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgSites.AllowFilteringByColumn Then
            TryCast(rgSites.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSites.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSites.AllowFilteringByColumn Then
            TryCast(rgSites.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSites.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSites.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgSites, "Sites")
        End If

    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim InitInsertButton As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        InitInsertButton.Text = "Sites"
        InitInsertButton.OnClientClick = "return false"
        InitInsertButton.Style.Add("Cursor", "default")
        GridName.MasterTableView.GetColumn("EditSites").Visible = False
        GridName.MasterTableView.GetColumn("DeleteSites").Visible = False
    End Sub

    Protected Sub edsClientWorkSites_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientWorkSites.Updated
        If e.Exception Is Nothing Then
            Sitekey = DirectCast(e.Entity, PayBankSitesModel.CLIENT_WORK_SITES).CLIENT_WORK_SITE_ID
        End If
    End Sub

    Protected Sub edsClientWorkSites_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientWorkSites.Updating
        Dim WorkSites = TryCast(e.Entity, PayBankSitesModel.CLIENT_WORK_SITES)
        If WorkSites IsNot Nothing Then
            If WorkSites.MASTER_TAX_COMMENTS IsNot Nothing Then
                WorkSites.MASTER_TAX_COMMENTS = WorkSites.MASTER_TAX_COMMENTS.Trim.ToUpper
            End If
        End If
    End Sub
End Class
