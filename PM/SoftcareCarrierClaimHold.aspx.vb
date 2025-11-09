'=====================================================================================
'' Purpose : To hold Claims

''   Who                    When                What  
'' ----------            -----------           -------
'' Jaiyanthi P H        05-Nov-2015          Initial
''
'' Jaiyanthi P H        12-Nov-2015          Title Punctuation Change done.Sorting modified for Released Date.
''
'' Jaiyanthi P H        17-Nov-2015          While filtering if we click add means, Hide the filter
''
'' Jaiyanthi P H        24-Nov-2015          Added a new column Payer ID,and while adding in Carrier Name dropdown changed to EMCID(Payer ID) instead of PrimaryIdentifier.
''
'' Jaiyanthi P H        25-Nov-2015          Added Show All? check Box.if Check box unchecked it shows only Release recods else it shows all records.
''                                           In Carrier Name dropdown Added Address1, Address2,City, State,Zip
''
'' Jaiyanthi P H        01-Dec-2015          Added columns Address1, Address2,City, State,Zip.
''
'' Jaiyanthi P H        10-Dec-2015          For  Insert,using RadWindow is Implemented.View Softcare Claim Holds Implemented.
''
'' Jaiyanthi P H        28-Jan-2016          Added a New Column-APPLICATION_NAME
''
'' Jaiyanthi P.H        08-Mar-2016          Added a New Column-MEMO,Allignment Changed,Application Name column replaced after Memo.
''                                           In View Softcare Claim Holds These Changes are Replicated.
''
'' Vijaya Vaishnavi.J.M  13-Sep-2016         Add StyleSheet
'' 
'' Jaiyanthi P H        29-Sep-2016          Removed restriction for getting carrier name
''
'' Shabitha S           23-Dec-2016          Added F8 option to filter records.
''
'' Priyanka C.S.        25-Jun-2018          Move Show All? into Grid.
''
'' Sruthi V             17-Jan-2019          Added a checkbox named Hold all carriers and made corresponding changes.
''                                           BackStage_CommonStyles.css reference is removed from the page to show background color based on pm_ins_car_id.
'' 
'' Sruthi V             24-Jan-2019          BackStage_CommonStyles.css reference is included and made changes to set the background color for the grid.
''
''Yohapriyadharshni S   31-May-2019          Add New Column in Claim Hold Grid
''
''Miranda,Mohanapriya   07-Apr-2020          Changed to Char datatype for the output oracle parameter for cloud migration
'==================================================================================================================================================
Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports System.Web.Services


Partial Class PM_SoftcareCarrierClaimHold
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim SCClaimKey As String
    Dim cbShowAllChk As Boolean = False

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsSoftcareClaimHold.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PMSoftcareClaimHoldsModel")
        rwMultiHold.VisibleOnPageLoad = False
        hfViewContext.Value = Request("Context")

        If Page.IsPostBack Then
            Dim cmdItem As GridCommandItem = DirectCast(rgClaimHold.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            cbShowAllChk = DirectCast(cmdItem.FindControl("cbShowAll"), CheckBox).Checked
        End If

    End Sub

    Protected Sub rgClaimHold_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgClaimHold.ItemCommand
        cbShowAllChk = TryCast(rgClaimHold.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("cbShowAll"), CheckBox).Checked
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Or e.CommandName = "Release" Or e.CommandName = "Update" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                SCClaimKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EDI_CAR_CLM_HOLD_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            SCClaimKey = ""
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            edsSoftcareClaimHold.InsertParameters("HOLD_FLAG").DefaultValue = "Y"
        End If

        If e.CommandName = "Edit" Then
            rgClaimHold.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgClaimHold.ClientSettings.Selecting.AllowRowSelect = True
        End If

        Dim cmdItem As GridCommandItem = DirectCast(rgClaimHold.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgClaimHold.AllowFilteringByColumn = True
            ClearFilterExpression(rgClaimHold)
            rgClaimHold.Rebind()
            TryCast(rgClaimHold.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgClaimHold.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgClaimHold.AllowFilteringByColumn = False
            rgClaimHold.Rebind()
            TryCast(rgClaimHold.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgClaimHold.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgClaimHold)
        End If

        If e.CommandName = "Release" Then
            Dim con As OracleConnection
            Dim cmd As OracleCommand
            Dim ErrMsg As OracleParameter
            con = New OracleConnection(l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

            Try
                Dim query As String = " BEGIN " &
                                            " UPDATE edi_car_clm_holds SET hold_flag='N' WHERE edi_car_clm_hold_id= " & SCClaimKey & " ; " &
                                                " :P_MESSAGE := 'SUCCESS'; " &
                                      " EXCEPTION " &
                                            " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := 'Error in updation' || SQLERRM ;" &
                                      " END ;"
                con.Open()
                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 300)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                con.Close()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                If ErrMsg.Value.ToString <> "SUCCESS" Then
                    ramClaimHold.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
                End If
            Catch ex As Exception
                ramClaimHold.Alert("Problem in Release, Please contact adminstrator")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            rgClaimHold.ClientSettings.Selecting.AllowRowSelect = True
            rgClaimHold.Rebind()
        End If

        If e.CommandName = "Update" Then
            Dim con As OracleConnection
            Dim cmd As OracleCommand
            Dim ErrMsg As OracleParameter
            con = New OracleConnection(l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

            Try
                Dim query As String = " BEGIN " &
                                            " UPDATE edi_car_clm_holds SET MEMO = :P_MEMO WHERE edi_car_clm_hold_id= " & SCClaimKey & " ; " &
                                                " :P_MESSAGE := 'SUCCESS'; " &
                                      " EXCEPTION " &
                                            " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := 'Error in updation' || SQLERRM ;" &
                                      " END ;"
                con.Open()
                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_MEMO", OracleType.VarChar, 4000).Value = TryCast(e.Item.FindControl("rtbMemoE"), RadTextBox).Text
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 300)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                con.Close()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                If ErrMsg.Value.ToString <> "SUCCESS" Then
                    ramClaimHold.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
                End If
            Catch ex As Exception
                ramClaimHold.Alert("Problem in Release, Please contact adminstrator")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            rgClaimHold.ClientSettings.Selecting.AllowRowSelect = True
            rgClaimHold.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgClaimHold.MasterTableView.GetColumn("ClaimHoldEditCmdClmn").Visible = True
        End If
    End Sub

    Protected Sub rgClaimHold_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgClaimHold.ItemDataBound

        Dim cmdItem As GridCommandItem = DirectCast(rgClaimHold.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If Request("Context") = "View" Then
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("lnkMultiHold"), LinkButton).Text = ""
            DirectCast(cmdItem.FindControl("lnkMultiHold"), LinkButton).OnClientClick = "return false"
            DirectCast(cmdItem.FindControl("lnkMultiHold"), LinkButton).Style.Add("Cursor", "default")
            If TypeOf e.Item Is GridDataItem Then
                Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
                Dim lnkRelease As LinkButton = TryCast(e.Item.FindControl("lnkRelease"), LinkButton)
                lnkRelease.Text = "On Hold"
                lnkRelease.ForeColor = Drawing.Color.Black
                lnkRelease.Font.Underline = False
                lnkRelease.Style.Add("Cursor", "default")
                TryCast(dataitem("ClaimHoldEditCmdClmn").Controls(0), ImageButton).Visible = False
                TryCast(rgClaimHold.MasterTableView.GetColumn("ClaimHoldEditCmdClmn"), GridEditCommandColumn).Visible = False
            End If
        End If


        If TypeOf e.Item Is GridDataItem AndAlso e.Item.IsInEditMode = False Then
            Dim lnkRelease As LinkButton = TryCast(e.Item.FindControl("lnkRelease"), LinkButton)
            lnkRelease.OnClientClick = String.Format("return lnkRelease_OnClientClick(this, '{0}');", e.Item.ItemIndex)
            Dim lblCarrierName As Label = TryCast(e.Item.FindControl("lblCarrierName"), Label)
            If e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_INS_CAR_ID") Is Nothing Then
                lblCarrierName.Text = "ALL CARRIERS"
                e.Item.Style.Add("background", "LightYellow !important")
                e.Item.Attributes("isYellow") = "True"
            Else
                e.Item.Attributes("isYellow") = "False"
                lblCarrierName.Text = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC").ToString()
            End If
            e.Item.Attributes.Add("onclick", "return setBackgroundColor(this);")
        End If

        If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then '' Edit
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            DirectCast(cmdItem.FindControl("lnkMultiHold"), LinkButton).Text = "Edit Claim Hold: " + DataBinder.Eval(e.Item.DataItem, "GROUPS.NAME").ToString
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
            lnkShowHideFilter.Visible = False
            Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
            lnkClearFilter.Visible = False
            DirectCast(cmdItem.FindControl("lnkMultiHold"), LinkButton).OnClientClick = "return false"
            DirectCast(cmdItem.FindControl("lnkMultiHold"), LinkButton).Style.Add("Cursor", "default")
            Dim lblCarrierName As Label = TryCast(e.Item.FindControl("lblCarrierName"), Label)
            If e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_INS_CAR_ID") Is Nothing Then
                lblCarrierName.Text = "ALL CARRIERS"
            Else
                lblCarrierName.Text = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC").ToString()
            End If
        End If


        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgClaimHold.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbMemoE As RadTextBox = TryCast(edititem("MEMO").FindControl("rtbMemoE"), RadTextBox)
                'rtbMemoE.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If


        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)

            ''To hide edit and delete button  while editing
            If rgClaimHold.EditIndexes.Count > 0 Or rgClaimHold.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("ClaimHoldEditCmdClmn").Controls(0), ImageButton).Visible = False
                    Dim lnkRelease As LinkButton = TryCast(e.Item.FindControl("lnkRelease"), LinkButton)
                    lnkRelease.OnClientClick = "return false"
                    lnkRelease.ForeColor = Drawing.Color.Black
                    lnkRelease.Font.Underline = False
                    lnkRelease.Style.Add("Cursor", "default")
                End If
            End If
        End If
    End Sub

    Protected Sub edsSoftcareClaimHold_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSoftcareClaimHold.Selecting
        If cbShowAllChk = True Then
            e.DataSource.Where += ""
        Else
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND it.HOLD_FLAG = 'Y'"
            Else
                e.DataSource.Where = "it.HOLD_FLAG = 'Y'"
            End If

        End If
        If rgClaimHold.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = GenerateWhereClause(rgClaimHold, e.DataSource.Where).ToUpper
        End If
    End Sub

    Public Function GenerateWhereClause(ByVal rgFilterGrid As RadGrid, ByVal l_where As String) As String
        Dim local_where As String = ""
        For Each col As GridColumn In rgFilterGrid.MasterTableView.Columns
            If TypeOf col Is GridTemplateColumn Or TypeOf col Is GridBoundColumn Then
                If l_where.IndexOf(col.UniqueName) > 0 And col.DataType.FullName = "System.String" Then
                    l_where = l_where.Replace("it." & col.UniqueName, "ToUpper(it." & col.UniqueName & ")")
                    If col.UniqueName = "LAST_UPDATED_BY" Then
                        l_where = l_where & " AND it.HOLD_FLAG='N'"
                    End If
                End If
                If l_where.IndexOf(col.UniqueName) > 0 And col.DataType.FullName = "System.DateTime" Then
                    If col.UniqueName = "LAST_UPDATE_DATE" Then
                        l_where = l_where & " AND it.HOLD_FLAG='N'"
                    End If
                End If
                If col.UniqueName = "PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC" Then
                    col.CurrentFilterValue = col.CurrentFilterValue.ToUpper()
                    If col.CurrentFilterValue.StartsWith("ALL CARRIERS") = True Then
                        If l_where <> "" Then
                            local_where = l_where.Replace("it.PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC) LIKE", "it.PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC) IS NULL")
                            If local_where.Contains("ALL CARRIERS") = True Then
                                l_where = local_where.Replace("""ALL CARRIERS%""", "")
                            Else
                                l_where = local_where.Replace("""all carriers%""", "")
                            End If
                        End If
                    End If
                End If

            End If
        Next
        Return l_where
    End Function

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgClaimHold_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgClaimHold.PreRender
        TryCast(rgClaimHold.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("cbShowAll"), CheckBox).Checked = cbShowAllChk
        If SCClaimKey = "" Then
            If rgClaimHold.Items.Count > 0 And rgClaimHold.EditIndexes.Count = 0 And Not rgClaimHold.MasterTableView.IsItemInserted And rgClaimHold.SelectedIndexes.Count = 0 Then
                rgClaimHold.Items(0).Selected = True
                rgClaimHold.SelectedIndexes.Add(0)
                rgClaimHold.Items(0).FireCommandEvent("RowClick", "")
                rgClaimHold.Items(0).Style.Add("background", "rgb(204, 229, 255) !important")
            End If
        Else
            If rgClaimHold.MasterTableView.FindItemByKeyValue("EDI_CAR_CLM_HOLD_ID", Convert.ToInt32(SCClaimKey)) IsNot Nothing Then
                rgClaimHold.MasterTableView.FindItemByKeyValue("EDI_CAR_CLM_HOLD_ID", Convert.ToInt32(SCClaimKey)).Selected = True
                rgClaimHold.MasterTableView.FindItemByKeyValue("EDI_CAR_CLM_HOLD_ID", Convert.ToInt32(SCClaimKey)).Style.Add("background", "rgb(204, 229, 255) !important")
            End If
        End If

        If rgClaimHold.AllowFilteringByColumn Then
            TryCast(rgClaimHold.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgClaimHold.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgClaimHold.AllowFilteringByColumn Then
            TryCast(rgClaimHold.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgClaimHold.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgClaimHold.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgClaimHold.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC").CurrentFilterValue = "" Then
            rgClaimHold.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.VIVATURE_PAYER_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        rgClaimHold.MasterTableView.GetColumn("GROUPS.NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgClaimHold.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.EMCID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgClaimHold.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgClaimHold.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgClaimHold.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.ID_PAYER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgClaimHold.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgClaimHold.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.ADDR_STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgClaimHold.MasterTableView.GetColumn("PM_INSURANCE_CARRIERS.ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgClaimHold.MasterTableView.GetColumn("CREATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgClaimHold.MasterTableView.GetColumn("LAST_UPDATE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgClaimHold.MasterTableView.GetColumn("CREATED_BY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgClaimHold.MasterTableView.GetColumn("LAST_UPDATED_BY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgClaimHold.MasterTableView.GetColumn("MEMO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetClaimHoldGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim GroupcomboBox As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String = ""
        Dim matchStr As String = ""
        Dim l_connstr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            GroupcomboBox.Items = result.ToArray()
            Return GroupcomboBox
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"

            query = String.Format(" SELECT " &
                                " g.name " &
                                " , g.grp_id " &
                                " , g.grp_num " &
                    " FROM " &
                                " groups  g  " &
                    " WHERE  " &
                                " g.school_flag = 'Y' " &
                    " ORDER BY " &
                                " g.grp_num  ", matchStr)

            Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daClaimGroups As New OracleDataAdapter(cmd)
            Dim dtClaimGroups As New DataTable()

            Try
                con.Open()
                daClaimGroups.Fill(dtClaimGroups)
                For Each dtRow As DataRow In dtClaimGroups.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("name").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("grp_num") = dtRow("grp_num").ToString()
                    result.Add(itemData)
                Next
                GroupcomboBox.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                GroupcomboBox.Items = result.ToArray()
            Finally
                dtClaimGroups.Dispose()
                daClaimGroups.Dispose()
                cmd.Dispose()
                con.Close()
            End Try


        End If
        Return GroupcomboBox
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCarrierAddress(ByVal sortExpression As String, ByVal filterExpression As String, ByVal GrpId As String, ByVal appName As String) As System.Collections.Generic.IList(Of CarrierName)
        Dim ErrMsg As New OracleParameter
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim dacarrier As New OracleDataAdapter
        Dim dtCarrier As New DataTable()
        Dim CarrierList As New System.Collections.Generic.List(Of CarrierName)
        Dim Carrier As New CarrierName
        Dim query As String = String.Empty
        Dim table As String = String.Empty

        filterExpression = filterExpression.ToUpper & "%"
        filterExpression = " AND ( " &
                              " UPPER(pic.vivature_payer_desc) LIKE '" & filterExpression & "' " &
                              " OR UPPER(pic.emcid) LIKE '" & filterExpression & "' " &
                              " OR UPPER(pic.address_1) LIKE '" & filterExpression & "' " &
                            " ) "
        Try
            query = " SELECT " &
                            " pic.pm_ins_car_id " &
                            " , pic.vivature_payer_desc " &
                            " , pic.emcid " &
                            " , pic.address_1 " &
                            " , pic.address_2 " &
                            " , pic.id_payer " &
                            " , pic.city " &
                            " , pic.zip " &
                            " , pic.addr_state " &
                    " FROM " &
                            " pm_insurance_carriers pic " &
                    " WHERE " &
                        " NOT EXISTS ( " &
                            " SELECT " &
                                " 1 " &
                            " FROM " &
                                " edi_car_clm_holds ec " &
                            " WHERE " &
                                " ec.grp_id = " & GrpId &
                                " AND ec.pm_ins_car_id = pic.pm_ins_car_id " &
                                " AND ec.hold_flag = 'Y' " &
                                " AND ec.application_name = '" & appName & "'" &
                        ")" &
                        filterExpression &
                    "ORDER BY pic.vivature_payer_desc "
            cmd = New OracleCommand(query, con)
            dacarrier.SelectCommand = cmd
            con.Open()
            dacarrier.Fill(dtCarrier)

            For Each drRecp As DataRow In dtCarrier.Rows
                Carrier = New CarrierName
                Carrier.PM_INS_CAR_ID = drRecp("pm_ins_car_id").ToString
                Carrier.VIVATURE_PAYER_DESC = drRecp("vivature_payer_desc").ToString
                Carrier.EMCID = drRecp("emcid").ToString
                Carrier.ADDRESS_1 = drRecp("address_1").ToString
                Carrier.ADDRESS_2 = drRecp("address_2").ToString
                Carrier.ID_PAYER = drRecp("id_payer").ToString
                Carrier.CITY = drRecp("city").ToString
                Carrier.ZIP = drRecp("zip").ToString
                Carrier.ADDR_STATE = drRecp("addr_state").ToString
                Carrier.ErrMsg = "SUCCESS"
                CarrierList.Add(Carrier)
            Next
        Catch ex As Exception
            Carrier = New CarrierName
            Carrier.ErrMsg = "Problem in Carrier List. Please contact Administrator"
            CarrierList.Add(Carrier)
        Finally
            dtCarrier.Clear()
            dacarrier.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CarrierList
    End Function

    Public Class CarrierName

        Private _vivature_payer_desc As String
        Private _emcid As String
        Private _errMsg As String
        Private _address_1 As String
        Private _address_2 As String
        Private _id_payer As String
        Private _city As String
        Private _zip As String
        Private _addr_state As String
        Private _pm_ins_car_id As Int32


        Public Property PM_INS_CAR_ID As Int32
            Get
                Return _pm_ins_car_id
            End Get
            Set(ByVal value As Int32)
                If Me._pm_ins_car_id <> value Then
                    Me._pm_ins_car_id = value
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

        Public Property VIVATURE_PAYER_DESC() As String
            Get
                Return Me._vivature_payer_desc
            End Get
            Set(ByVal value As String)
                If Me._vivature_payer_desc <> value Then
                    Me._vivature_payer_desc = value
                End If
            End Set
        End Property

        Public Property EMCID() As String
            Get
                Return Me._emcid
            End Get
            Set(ByVal value As String)
                If Me._emcid <> value Then
                    Me._emcid = value
                End If
            End Set
        End Property
        Public Property ADDRESS_1() As String
            Get
                Return Me._address_1
            End Get
            Set(ByVal value As String)
                If Me._address_1 <> value Then
                    Me._address_1 = value
                End If
            End Set
        End Property
        Public Property ADDRESS_2() As String
            Get
                Return Me._address_2
            End Get
            Set(ByVal value As String)
                If Me._address_2 <> value Then
                    Me._address_2 = value
                End If
            End Set
        End Property
        Public Property ID_PAYER() As String
            Get
                Return Me._id_payer
            End Get
            Set(ByVal value As String)
                If Me._id_payer <> value Then
                    Me._id_payer = value
                End If
            End Set
        End Property
        Public Property CITY() As String
            Get
                Return Me._city
            End Get
            Set(ByVal value As String)
                If Me._city <> value Then
                    Me._city = value
                End If
            End Set
        End Property
        Public Property ZIP() As String
            Get
                Return Me._zip
            End Get
            Set(ByVal value As String)
                If Me._zip <> value Then
                    Me._zip = value
                End If
            End Set
        End Property
        Public Property ADDR_STATE() As String
            Get
                Return Me._addr_state
            End Get
            Set(ByVal value As String)
                If Me._addr_state <> value Then
                    Me._addr_state = value
                End If
            End Set
        End Property

    End Class

    Protected Sub rbMultiInsert_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbMultiInsert.Click
        Dim query As String = ""
        Dim ErrMsg, edi_car_clm_hold_id As OracleParameter
        Dim ConMultiInsert As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim CmdMultiInsert As New OracleCommand(query, ConMultiInsert)
        Dim whereCondition As String = ""
        If cbHoldAllCarriers.Checked = True Then
            whereCondition = " 'Y' "
        Else
            whereCondition = " pic.pm_ins_car_id IN (" & hfSelectedCarrierId.Value & ") AND 'N' "
        End If
        Try
            query = "DECLARE" &
                        " l_count           NUMBER ; " &
                    " BEGIN  " &
                        " FOR clm_rec IN (  " &
                        " SELECT pic.pm_ins_car_id, 'N' all_carr_flag FROM pm_insurance_carriers pic WHERE " & whereCondition & " = 'N'" &
                        " UNION " &
                        " SELECT NULL pm_ins_car_id, 'Y' all_carr_flag  FROM pm_insurance_carriers pic WHERE " & whereCondition & " = 'Y' AND rownum < 2 " &
                        " ) " &
                        " LOOP  " &
                            " IF clm_rec.all_carr_flag = 'Y' THEN " &
                                " SELECT " &
                                    " COUNT(*) " &
                                "INTO" &
                                    " l_count" &
                                " FROM " &
                                    " edi_car_clm_holds " &
                                " WHERE " &
                                    " grp_id = :P_GRP_ID " &
                                    " AND hold_flag = 'Y'" &
                                    " AND pm_ins_car_id IS NULL " &
                                    " AND (:P_APPLICATION_NAME = 'ALL' OR (:P_APPLICATION_NAME <> 'ALL' AND application_name IN (:P_APPLICATION_NAME, 'ALL'))) ; " &
                                " IF l_count > 0 THEN " &
                                    " :P_MESSAGE := 'DUPLICATE EXISTS' ; " &
                                    " RETURN ;" &
                                " END IF ;" &
                            " END IF ;" &
                            " INSERT INTO " &
                                " edi_car_clm_holds ( " &
                                    " pm_ins_car_id " &
                                    " , grp_id         " &
                                    " , hold_flag        " &
                                    " , application_name " &
                                    " , memo             " &
                                    " )  " &
                                " VALUES (     " &
                                    " clm_rec.pm_ins_car_id " &
                                    " , :P_GRP_ID               " &
                                    " , 'Y'             " &
                                    " , :P_APPLICATION_NAME " &
                                    " , :P_MEMO        " &
                                    " )              " &
                             " RETURNING " &
                                    " edi_car_clm_hold_id " &
                             " INTO " &
                                    " :P_EDI_CAR_CLM_HOLD_ID ; " &
                        " END LOOP ;     " &
                        " :P_MESSAGE := 'SUCCESS' ;     " &
                    "  EXCEPTION         " &
                        " WHEN OTHERS THEN     " &
                            " :P_MESSAGE := SQLERRM ;      " &
                    " END ; "


            ConMultiInsert.Open()
            CmdMultiInsert = New OracleCommand(query, ConMultiInsert)
            CmdMultiInsert.CommandType = Data.CommandType.Text
            CmdMultiInsert.Parameters.Add("P_GRP_ID", OracleType.Double).Value = rcbMultiGroup.SelectedValue
            CmdMultiInsert.Parameters.Add("P_APPLICATION_NAME", OracleType.VarChar).Value = rcbApplicationName.SelectedValue
            CmdMultiInsert.Parameters.Add("P_MEMO", OracleType.VarChar).Value = rtbMemo.Text

            edi_car_clm_hold_id = New OracleParameter("P_EDI_CAR_CLM_HOLD_ID", OracleType.Number, 10)
            edi_car_clm_hold_id.Direction = Data.ParameterDirection.InputOutput
            CmdMultiInsert.Parameters.Add(edi_car_clm_hold_id)


            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            CmdMultiInsert.Parameters.Add(ErrMsg)

            CmdMultiInsert.ExecuteNonQuery()
            ConMultiInsert.Close()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value.ToString <> "SUCCESS" Then
                ramClaimHold.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            Else
                SCClaimKey = edi_car_clm_hold_id.Value
            End If

        Catch ex As Exception
            ramClaimHold.Alert(ex.Message.ToString().Replace("""", "'"))
        Finally
            CmdMultiInsert.Dispose()
            ConMultiInsert.Close()
        End Try

        rgClaimHold.Rebind()
    End Sub

    Protected Sub cbShowAll_CheckedChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        cbShowAllChk = TryCast(sender, CheckBox).Checked
        rgClaimHold.Rebind()
    End Sub
    Protected Sub rbGetClaimHold_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetClaimHold.Click
        If rgClaimHold.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            For Each item As GridFilteringItem In rgClaimHold.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Private Sub rbMultiInsert_PreRender(sender As Object, e As EventArgs) Handles rbMultiInsert.PreRender

    End Sub
End Class


