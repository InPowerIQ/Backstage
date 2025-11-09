'========================================================================
' Purpose : Carrier Payments Setup
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
''   Saranya       18-Aug-14      Initial 
''   
''   Shahithya     06-Oct-2015    Model Name = TreatiesModel
''
''  Malathy       02-Nov-2015     show filter, hide filter 
''                                Filter case sensitive changes   
''
''Poorna.K        13-Sep-2016     Add StyleSheeet

''Vaishnavi       20-Sep-2016     Added view in page_prerender
''
'' Santhi           21-Feb-2016     Added Show All? CheckBox and Changed the Where Condition in edsCarrierPayments EntityDataSource.
''
'' Santhi           23-Feb-2017     Adjust the Grid Height based on the Browser window.
''
'' Santhi           10-Mar-2017     Minimize the column width and hide the Payable Amt column, Payment Schedule Day and Check Drawn From column.
''
'' Santhi           21-Mar-2017     Added Payment Schedule Day column.
''
'' Santhi           21-Mar-2017     Set Show All Checkbox default as Null and change the filter functionality.
''
'' Santhi           29-Mar-2017     Remove Additional Restriction for Groups LOV in GetGroupNum WebService.
''
'' Santhi           04-Apr-2017     Implemented F4 option.
''
'' M.Ushanandhini   18-April -2017  Convert SqlDatasource(rcbPartyNum) to WebMethod 
''
'' M.Ushanandhini   19-April-2017   In rcbPartyNum (Radcombobox) set EmptyMessage as ""
''
'' S.R.Sushmitha,   30-Mar-2018     Make 'daily' as default in paymenttype combobox(rcbPaymentType) & 
''  Nathiya                         Make 'cbpremium' as default in bankaccount combobox(rcbBankAcc).
''
'' G.Deepika,B.Abinaya 26-Jun-2018  Moved Show All option into Grid.
'' J.Bilal
''
'' Ramsekar.K       09-Jan-2019     Restrict F4 for ViewCarrierPaymentSetup.
''
'' Arun Pandian S   23-Jan-2025     Change the default Value "CBPREM_24" in rgCarrierPayment BankAccount Column.
''=======================================================================
Imports Telerik.Web.UI
Imports System.Web
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports System.Web.Services.Protocols

Partial Class Admin_CarrierPaymentSetup
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim imgEdit As ImageButton
    Dim cmd As New OracleCommand
    Dim rd As OracleDataReader
    Dim CarPayKey As String
    Dim car_pty_id As String
    Dim carrier_pty_id As String
    Dim grp_id As String
    Dim int_acc_id As String
    Dim bnk_acc_id As String
    Dim grp_num As String
    Dim grp_name As String
    Dim pty_num As String
    Dim gl_acc As String
    Dim bnk_acc_code As String
    Dim eff_date As String
    Dim term_date As String
    Dim process_type As String
    Dim schedule_day As String
    Dim cbShowAllChk As Boolean = False

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsPlanCarriers.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
        edsCarrierPayments.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
        edsBankAccounts.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
        edsInterfaceAccount.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "TreatiesModel")
        hfSaveChanges.Value = ""
    End Sub

    Protected Sub rgCarrierPayment_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCarrierPayment.ItemCommand
        cbShowAllChk = TryCast(rgCarrierPayment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("chkShowAll"), CheckBox).Checked
        If e.CommandName = "PerformInsert" Then
            edsCarrierPayments.InsertParameters("CARRIER_PTY_ID").DefaultValue = hfPayInfoPtyId.Value
        End If

        If e.CommandName = "ShowFilter" Then
            rgCarrierPayment.AllowFilteringByColumn = True
            CarPayClearFilter(rgCarrierPayment)
            TryCast(rgCarrierPayment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarPayShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCarrierPayment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarPayShowFilter"), LinkButton).Text = "RemoveFilter"
            rgCarrierPayment.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCarrierPayment.AllowFilteringByColumn = False
            TryCast(rgCarrierPayment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarPayShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCarrierPayment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarPayShowFilter"), LinkButton).Text = "ShowFilter"
            rgCarrierPayment.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            CarPayClearFilter(rgCarrierPayment)
            rgCarrierPayment.Rebind()
            rgCarrierPayment.AllowFilteringByColumn = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                CarPayKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CAR_PAY_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            CarPayKey = ""
        End If

        If e.CommandName = "Edit" Then
            hfSaveChanges.Value = "Yes"
            rgCarrierPayment.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgCarrierPayment.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "Yes"
        End If
    End Sub

    Protected Sub rgCarrierPayment_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCarrierPayment.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgCarrierPayment.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing
            If rgCarrierPayment.EditIndexes.Count > 0 Or rgCarrierPayment.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("CarrierPaymentsEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("CarrierDelete").Controls(0), ImageButton).Visible = False
                End If
            End If
            ' hide add new record button and show edit carrier payment imagebutton.
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Carrier Payment Setup : " + DataBinder.Eval(e.Item.DataItem, "Groups.GRP_NUM").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkCarPayShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkCarPayClrFilter"), LinkButton).Visible = False
            End If

            ' hide add new record button and show add carrier payment imagebutton.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add Carrier Payment Setup"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkCarPayShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkCarPayClrFilter"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCarrierPayment.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                hfPayInfoPtyId.Value = carrier_pty_id
                TryCast(edititem.FindControl("rcbGrpNum"), RadComboBox).Text = grp_num
                TryCast(edititem.FindControl("rcbGrpNum"), RadComboBox).SelectedValue = grp_id
                hfGrpID.Value = grp_id
                TryCast(edititem.FindControl("rtbName"), RadTextBox).Text = grp_name
                TryCast(edititem.FindControl("rcbPartyNum"), RadComboBox).Text = pty_num
                TryCast(edititem.FindControl("rcbPartyNum"), RadComboBox).SelectedValue = carrier_pty_id
                TryCast(edititem.FindControl("rcbGLNum"), RadComboBox).Text = gl_acc
                TryCast(edititem.FindControl("rcbGLNum"), RadComboBox).SelectedValue = int_acc_id
                TryCast(edititem.FindControl("rcbBankAcc"), RadComboBox).Text = bnk_acc_code
                TryCast(edititem.FindControl("rcbBankAcc"), RadComboBox).SelectedValue = bnk_acc_id
                If eff_date <> "" Then
                    TryCast(edititem.FindControl("rdpEffDate"), RadDatePicker).SelectedDate = eff_date
                End If
                If term_date <> "" Then
                    TryCast(edititem.FindControl("rdpTermDate"), RadDatePicker).SelectedDate = term_date
                End If
                TryCast(edititem.FindControl("rcbPaymentType"), RadComboBox).Text = process_type
                TryCast(edititem.FindControl("rcbPaymentType"), RadComboBox).SelectedValue = process_type
                TryCast(edititem.FindControl("rtbPaymentDay"), RadTextBox).Text = schedule_day

                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 11
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 12
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCarrierPayment.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 11
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 12
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If

    End Sub

    Protected Sub rgCarrierPayment_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCarrierPayment.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCarrierPayment_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCarrierPayment.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCarrierPayment_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCarrierPayment.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroupNum(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim matchstr As String = ""
        Dim query As String = ""
        Dim l_sqlconnstr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            matchstr = context("matchStr").ToString.ToUpper.Replace("'", "''")
        End If

        If matchstr <> "" Then
            query = "Select" &
                             " grp_id " &
                             " ,grp_num " &
                             " , name " &
                    " FROM " &
                             " groups " &
                    " WHERE " &
                             " grp_num LIKE '%" & matchstr & "%' OR name LIKE '%" & matchstr & "%' "


            Dim conPty As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmdPty As New OracleCommand(query, conPty)
            Dim dataAdapter As New OracleDataAdapter(cmdPty)
            Dim dataTable As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of RadComboBoxItem)
                conPty.Open()
                dataAdapter.Fill(dataTable)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dataTable.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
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
                dataTable.Dispose()
                dataAdapter.Dispose()
                cmdPty.Dispose()
                conPty.Close()
            End Try
        End If
        Return comboData

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCarrier(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim matchstr As String = ""
        Dim grpid As String = ""
        Dim query As String = ""
        Dim l_sqlconnstr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            matchstr = context("matchStr").ToString.ToUpper.Replace("'", "''")
        End If

        If context("grpid") <> "" Then
            grpid = context("grpid")
        End If

        query = " SELECT " &
                        " pty_id " &
                        " , pty_num  " &
                        " , name " &
                        " FROM " &
                            " parties  pty " &
                        " WHERE " &
                                   " EXISTS ( " &
                                            " SELECT " &
                                                " 2 " &
                                                    " FROM " &
                                                            " plan_carriers pc ," &
                                                             " plans p " &
                                                                         " WHERE " &
                                                                               " pc.pty_id = pty.pty_id " &
                                                                         " AND " &
                                                                             " p.pln_id=pc.pln_id " &
                                                                             " AND name LIKE '%" & matchstr & "%' AND p.grp_id=" & grpid &
                                            " ) "

        Dim conPty As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdPty As New OracleCommand(query, conPty)
        Dim dataAdapter As New OracleDataAdapter(cmdPty)
        Dim dataTable As New DataTable()

        Try
            Dim lt As New Generic.List(Of RadComboBoxItem)
            Dim items As New Generic.List(Of RadComboBoxItem)
            conPty.Open()
            dataAdapter.Fill(dataTable)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dataTable.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("pty_num").ToString()
                itemData.Value = dtRow("pty_id").ToString()
                itemData.Attributes("name") = dtRow("name").ToString()
                itemData.Attributes("pty_id") = dtRow("pty_id").ToString()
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
            dataTable.Dispose()
            dataAdapter.Dispose()
            cmdPty.Dispose()
            conPty.Close()
        End Try
        Return comboData

    End Function

    Protected Sub rgCarrierPayment_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCarrierPayment.PreRender
        TryCast(rgCarrierPayment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("chkShowAll"), CheckBox).Checked = cbShowAllChk
        If rgCarrierPayment.EditItems.Count <> 0 Then
            rgCarrierPayment.SelectedIndexes.Add(rgCarrierPayment.EditItems.Item(0).ItemIndex)
            rgCarrierPayment.MasterTableView.Items(rgCarrierPayment.EditItems.Item(0).ItemIndex).Selected = True
        End If
        If rgCarrierPayment.EditIndexes.Count > 0 Then
            rgCarrierPayment.EditItems(0).Selected = True
        End If

        If CarPayKey = "" Then
            If rgCarrierPayment.MasterTableView.Items.Count > 0 And rgCarrierPayment.SelectedIndexes.Count = 0 And rgCarrierPayment.EditIndexes.Count = 0 And rgCarrierPayment.MasterTableView.IsItemInserted <> True Then
                If rgCarrierPayment.SelectedIndexes.Count = 0 Then
                    rgCarrierPayment.SelectedIndexes.Add(0)
                    rgCarrierPayment.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgCarrierPayment.MasterTableView.FindItemByKeyValue("CAR_PAY_ID", Convert.ToInt32(CarPayKey)) IsNot Nothing Then
                rgCarrierPayment.MasterTableView.FindItemByKeyValue("CAR_PAY_ID", Convert.ToInt32(CarPayKey)).Selected = True
            End If
        End If
        If rgCarrierPayment.AllowFilteringByColumn Then
            TryCast(rgCarrierPayment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarPayShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCarrierPayment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarPayShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCarrierPayment.AllowFilteringByColumn Then
            TryCast(rgCarrierPayment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarPayShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCarrierPayment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarPayShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCarrierPayment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCarPayClrFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            hfReqContext.Value = Request("Context")
            BindViewPage(rgCarrierPayment, "View Carrier Payment Setup")
        End If
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim InitInsertButton As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
        InitInsertButton.Text = heading
        InitInsertButton.OnClientClick = "return false"
        InitInsertButton.Style.Add("Cursor", "default")
        GridName.MasterTableView.GetColumn("CarrierPaymentsEdit").Visible = False
        GridName.MasterTableView.GetColumn("CarrierDelete").Visible = False
        DirectCast(cmdItem.FindControl("imgHotKeys"), ImageButton).Visible = False
    End Sub

    Protected Sub CarPayClearFilter(ByVal filtergrid As RadGrid)
        For Each CarPayFltrCoulmn As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf CarPayFltrCoulmn Is GridTemplateColumn Then
                Dim CarPayCoulmn As GridTemplateColumn = TryCast(CarPayFltrCoulmn, GridTemplateColumn)
                CarPayCoulmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsCarrierPayments_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCarrierPayments.Inserted
        If e.Exception Is Nothing Then
            CarPayKey = DirectCast(e.Entity, TreatiesModel.CARRIER_PREMIUM_PAYMENTS).CAR_PAY_ID
        End If

    End Sub

    Protected Sub edsCarrierPayments_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCarrierPayments.Selecting
        If rgCarrierPayment.MasterTableView.FilterExpression = "" Then
            e.DataSource.Where += "it.CAR_PAY_ID = 0 "
        Else
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgCarrierPayment, e.DataSource.Where).ToUpper
        End If
        If cbShowAllChk = False Then
            If e.DataSource.Where <> "" Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += " ((it.TERMINATION_DATE IS NOT NULL AND TRUNCATETIME(CurrentDateTime()) BETWEEN it.EFFECTIVE_DATE AND it.TERMINATION_DATE) OR (it.TERMINATION_DATE IS NULL AND TRUNCATETIME(CurrentDateTime()) BETWEEN it.EFFECTIVE_DATE AND TRUNCATETIME(CurrentDateTime())) OR (it.EFFECTIVE_DATE > TRUNCATETIME(CurrentDateTime()))) "
        End If
    End Sub

    Protected Sub edsCarrierPayments_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCarrierPayments.Updated
        If e.Exception Is Nothing Then
            CarPayKey = DirectCast(e.Entity, TreatiesModel.CARRIER_PREMIUM_PAYMENTS).CAR_PAY_ID
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgCarrierPayment.MasterTableView.GetColumn("GROUPS.GRP_NUM").CurrentFilterValue = "" Then
            rgCarrierPayment.MasterTableView.GetColumn("GROUPS.GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgCarrierPayment.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgCarrierPayment.MasterTableView.GetColumn("NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgCarrierPayment.MasterTableView.GetColumn("PARTIES.PTY_NUM").CurrentFilterValue = "" Then
            rgCarrierPayment.MasterTableView.GetColumn("PARTIES.PTY_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgCarrierPayment.MasterTableView.GetColumn("GL_ACCOUNT").CurrentFilterValue = "" Then
            rgCarrierPayment.MasterTableView.GetColumn("GL_ACCOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgCarrierPayment.MasterTableView.GetColumn("BNK_ACC_CODE").CurrentFilterValue = "" Then
            rgCarrierPayment.MasterTableView.GetColumn("BNK_ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgCarrierPayment.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgCarrierPayment.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgCarrierPayment.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgCarrierPayment.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgCarrierPayment.MasterTableView.GetColumn("PAYMENT_PROCESS_TYPE").CurrentFilterValue = "" Then
            rgCarrierPayment.MasterTableView.GetColumn("PAYMENT_PROCESS_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgCarrierPayment.MasterTableView.GetColumn("PAYMENT_SCHEDULE_DAY").CurrentFilterValue = "" Then
            rgCarrierPayment.MasterTableView.GetColumn("PAYMENT_SCHEDULE_DAY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbGetRecord_Click(sender As Object, e As System.EventArgs) Handles rbGetRecord.Click
        If rgCarrierPayment.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            For Each item As GridFilteringItem In rgCarrierPayment.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub

    Protected Sub rbF4Option_Click(sender As Object, e As System.EventArgs) Handles rbF4Option.Click
        Dim selectedItem As GridDataItem = rgCarrierPayment.MasterTableView.GetSelectedItems(0)
        carrier_pty_id = selectedItem.GetDataKeyValue("CARRIER_PTY_ID")
        grp_id = selectedItem.GetDataKeyValue("GRP_ID")
        int_acc_id = selectedItem.GetDataKeyValue("INT_ACC_ID")
        bnk_acc_id = selectedItem.GetDataKeyValue("BNK_ACC_ID")
        grp_num = TryCast(selectedItem.FindControl("lblGrpNum"), Label).Text
        grp_name = TryCast(selectedItem.FindControl("lblName"), Label).Text
        pty_num = TryCast(selectedItem.FindControl("lblPtyNum"), Label).Text
        gl_acc = TryCast(selectedItem.FindControl("lblGl_Acconut"), Label).Text
        bnk_acc_code = TryCast(selectedItem.FindControl("lblBankAcc"), Label).Text
        eff_date = TryCast(selectedItem.FindControl("lblEffDate"), Label).Text
        term_date = TryCast(selectedItem.FindControl("lblTermDate"), Label).Text
        process_type = TryCast(selectedItem.FindControl("lblPaymentType"), Label).Text
        schedule_day = TryCast(selectedItem.FindControl("lblPaymentDay"), Label).Text
        rgCarrierPayment.Items(0).FireCommandEvent("InitInsert", String.Empty)
    End Sub
    Protected Sub rcbBankAcc_PreRender(sender As Object, e As EventArgs)
        Dim rcbBankAcc As RadComboBox = TryCast(sender, RadComboBox)
        rcbBankAcc.Items.FindItemByAttribute("BANKACCOUNT", "CBPREM_24").Selected = True
    End Sub
    Protected Sub rcbBankAcc_ItemDataBound(sender As Object, e As RadComboBoxItemEventArgs)
        If Not e.Item Is Nothing Then
            e.Item.Attributes.Add("BankAccount", TryCast(e.Item.FindControl("lblGlAcc"), Label).Text.ToString)
        End If
    End Sub
End Class