'=====================================================================================
'' Purpose : Call Fire
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Prasanna               01-Apr-2015           Initial
''  
''  Vigneshwari            23-Sep-2015           Added CancelAction function
''
''  Vigneshwari            25-Sep-2015           pass hfClaimSource value to ucInsuranceInfo usercontrol
''  Palani                 02-Oct-2015          To fixed performance issue (Added new Model PMAdminModel)
'' 
''  Prasanna               09-Oct-2015          Added Page_Unload Event.
''
'' Vijayalakshmi           02-Nov-2015          Filter Case sensitive changes and ShowFilter width changes
''
'' Vigneshwari             16-Nov-2015           When Add button click hide the filter,Parent child grid validation
''
'' Karthik                 16-Dec-2016          Fixed issue with date filter in rgCallStatus, Added common style.
''
'' Rubina A                04-Oct-2019          Cleared hfSelStuID, hfStudentid in ucSelectedStudentDetails().
''
'' Rubina A                11-Oct-2019          Added MinDate for RadDatePicker. 
'=====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class PM_CallFire
    Inherits System.Web.UI.Page
    Dim conCallFire As OracleConnection
    Dim cmdCallFire As OracleCommand
    Dim l_ConnStr As New ConnString
    Dim calKey As String
    Dim calStatKey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsDemographics.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMAdminModel")
        edsCallFireStatus.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMAdminModel")
        edsCalls.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMAdminModel")
        hfSaveChanges.Value = ""

        TryCast(ucAddress.FindControl("hfAdrContextId"), HiddenField).Value = "PTY_ID"
        TryCast(ucAddress.FindControl("hfAdrContextValue"), HiddenField).Value = hfSelPtyID.Value
        '' Commented by Rubina A on 04-Oct-2019 
        ''TryCast(ucInsuranceCar.FindControl("hfStudentid"), HiddenField).Value = hfSelStuID.Value    
        ''TryCast(ucInsuranceCar.FindControl("hfSelectedGrpID"), HiddenField).Value = hfSelGrpID.Value
        ''TryCast(ucInsuranceCar.FindControl("hfAddInsurance"), HiddenField).Value = "Yes"

        If rtbStudentID.Text <> "" Then
            rpbStudents.Items(0).Text = String.Format("Student - {0} / {1},{2}", rtbStudentID.Text, rtbLastName.Text, rtbFirstName.Text)
        End If

        TryCast(ucSelectStudent.FindControl("hfCellSearch"), HiddenField).Value = "Yes"
        TryCast(ucInsuranceCar.FindControl("hfClaimSource"), HiddenField).Value = "All"  'Added by Vigneshwari on 25-Sep-2015

    End Sub

    Protected Sub rgCallFire_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCallFire.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgCallFire.AllowFilteringByColumn = True
            ClearFilterExpression(rgCallFire)
            rgCallFire.Rebind()
            TryCast(rgCallFire.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterUser"), LinkButton).Text = "Hide Filter"
            TryCast(rgCallFire.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterUser"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgCallFire.AllowFilteringByColumn = False
            rgCallFire.Rebind()
            TryCast(rgCallFire.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterUser"), LinkButton).Text = "Show Filter"
            TryCast(rgCallFire.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterUser"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgCallFire)
        End If

        If e.CommandName = "RowClick" Then
            rgCallStatus.MasterTableView.IsItemInserted = False

            If rgCallStatus.EditItems.Count > 0 Then
                rgCallStatus.EditItems(0).Edit = False
            End If
            calKey = ""
            rgCallStatus.Rebind()
        End If

      

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                calKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("MI_CALL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            calKey = ""
        End If


        If e.CommandName = "InitInsert" Then

            rgCallFire.AllowFilteringByColumn = False
            ClearFilterExpression(rgCallFire)
            rgCallFire.MasterTableView.ClearSelectedItems()
            rgCallStatus.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgCallFire.ClientSettings.Selecting.AllowRowSelect = False
            rgCallFire.ClientSettings.EnablePostBackOnRowClick = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgCallFire.ClientSettings.EnablePostBackOnRowClick = True
            rgCallFire.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgCallFire.Rebind()
        End If
        calStatKey = ""
    End Sub

    Protected Sub rgCallFire_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCallFire.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgCallFire.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgCallFire.EditIndexes.Count > 0 Or rgCallFire.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' Displaying edited role
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
              
                DirectCast(cmdItem.FindControl("lnkAddUser"), LinkButton).Text = String.Format("Edit Call : {0}", DataBinder.Eval(e.Item.DataItem, "REASON").ToString)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilterUser As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilterUser"), LinkButton)
                lnkShowHideFilterUser.Visible = False
                Dim lnkClearFilterUser As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilterUser"), LinkButton)
                lnkClearFilterUser.Visible = False
                DirectCast(cmdItem.FindControl("lnkAddUser"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddUser"), LinkButton).Style.Add("Cursor", "default")

            End If

            If e.Item.OwnerTableView.IsItemInserted Then
              
                DirectCast(cmdItem.FindControl("lnkShowHideFilterUser"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilterUser"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddUser"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddUser"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False

            End If

        End If


        ''To set tabindex when insert
        If TypeOf e.Item Is GridDataItem Then

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCallFire.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbStatus As RadComboBox = TryCast(edititem("STATUS").FindControl("rcbEStatus"), RadComboBox)
                rcbStatus.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''To set tab index when edit
        If TypeOf e.Item Is GridDataItem Then

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCallFire.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbStatus As RadComboBox = TryCast(edititem("STATUS").FindControl("rcbEStatus"), RadComboBox)
                rcbStatus.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If

        If TypeOf e.Item Is GridEditableItem Then

            If rgCallFire.MasterTableView.IsItemInserted And e.Item.IsInEditMode Then
                Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
                TryCast(editItem.FindControl("rntbNoOfAttmpt"), RadNumericTextBox).Text = "0"
            End If
        End If
    End Sub

    Protected Sub rgCallStatus_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCallStatus.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgCallStatus.AllowFilteringByColumn = True
            ClearFilterExpression(rgCallStatus)
            rgCallStatus.Rebind()
            TryCast(rgCallStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterUser"), LinkButton).Text = "Hide Filter"
            TryCast(rgCallStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterUser"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgCallStatus.AllowFilteringByColumn = False
            rgCallStatus.Rebind()
            TryCast(rgCallStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterUser"), LinkButton).Text = "Show Filter"
            TryCast(rgCallStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterUser"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgCallStatus)
        End If

       
        If e.CommandName = "RebindGrid" Then
            rgCallStatus.Rebind()
        End If
        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                calStatKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CALL_FIRE_STATUS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            calStatKey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgCallStatus.ClientSettings.Selecting.AllowRowSelect = False
            rgCallStatus.ClientSettings.EnablePostBackOnRowClick = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then

            rgCallStatus.ClientSettings.Selecting.AllowRowSelect = True
        End If


        If e.CommandName = "InitInsert" Then

            rgCallStatus.AllowFilteringByColumn = False
            ClearFilterExpression(rgCallStatus)
            rgCallStatus.MasterTableView.ClearSelectedItems()

        End If

    End Sub

    Protected Sub rgCallStatus_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCallStatus.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgCallStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgCallStatus.EditIndexes.Count > 0 Or rgCallStatus.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' Displaying edited role
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
               
                DirectCast(cmdItem.FindControl("lnkAddUser"), LinkButton).Text = String.Format("Edit Call Status : {0}", DataBinder.Eval(e.Item.DataItem, "CALL_MEMO").ToString)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilterUser As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilterUser"), LinkButton)
                lnkShowHideFilterUser.Visible = False
                Dim lnkClearFilterUser As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilterUser"), LinkButton)
                lnkClearFilterUser.Visible = False
                DirectCast(cmdItem.FindControl("lnkAddUser"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddUser"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
            
                DirectCast(cmdItem.FindControl("lnkShowHideFilterUser"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilterUser"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddUser"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddUser"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            End If


            ''To set tabindex when insert
            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCallStatus.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbCallMemo As RadTextBox = TryCast(edititem("CALL_MEMO").FindControl("rtbECallMemo"), RadTextBox)
                    rtbCallMemo.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            ''To set tab index when edit
            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCallStatus.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbEditCallMemo As RadTextBox = TryCast(edititem("CALL_MEMO").FindControl("rtbECallMemo"), RadTextBox)
                    rtbEditCallMemo.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If

            End If

        End If

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        '' Modified by Karthik on 12-19-2016
        If rgCallFire.MasterTableView.GetColumn("STATUS").CurrentFilterValue = "" Then
            rgCallFire.MasterTableView.GetColumn("STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgCallFire.MasterTableView.GetColumn("REASON").CurrentFilterValue = "" Then
            rgCallFire.MasterTableView.GetColumn("REASON").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgCallFire.MasterTableView.GetColumn("PHONE_NUMBER").CurrentFilterValue = "" Then
            rgCallFire.MasterTableView.GetColumn("PHONE_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgCallFire.MasterTableView.GetColumn("NO_OF_ATTEMPTS").CurrentFilterValue = "" Then
            rgCallFire.MasterTableView.GetColumn("NO_OF_ATTEMPTS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgCallStatus.MasterTableView.GetColumn("STATUS").CurrentFilterValue = "" Then
            rgCallStatus.MasterTableView.GetColumn("STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgCallStatus.MasterTableView.GetColumn("CALL_MEMO").CurrentFilterValue = "" Then
            rgCallStatus.MasterTableView.GetColumn("CALL_MEMO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgCallStatus.MasterTableView.GetColumn("CALL_TIME").CurrentFilterValue = "" Then
            rgCallStatus.MasterTableView.GetColumn("CALL_TIME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

    End Sub

    Protected Sub btnSelStudent_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSelStudent.Click
        Try
            conCallFire = New OracleConnection(l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            Dim drStudent As OracleDataReader
            Dim query As String = " SELECT " & _
                                         " s.student_id " & _
                                         " , p.first_name " & _
                                         " , p.name     LastName" & _
                                         " , TO_CHAR(p.birth_date, 'MM-dd-yyyy') DOB " & _
                                         " , s.grp_id " & _
                                         " , g.grp_num " & _
                                         " , g.name GrpName " & _
                                         " , portal_pkg.get_pty_cont_info( p.pty_id ,'CELL') Cell " & _
                                         " , p.pty_id " & _
                                " FROM " & _
                                        " students	s " & _
                                        " JOIN groups	g	ON	(g.grp_id = s.grp_id) " & _
                                        " JOIN parties	p	ON	(p.pty_id = s.pty_id) " & _
                                " WHERE " & _
                                        " s.stu_id =" & hfSelStuID.Value

            conCallFire.Open()
            cmdCallFire = New OracleCommand(query, conCallFire)
            drStudent = cmdCallFire.ExecuteReader()

            If drStudent.HasRows Then
                drStudent.Read()
                rtbStudentID.Text = drStudent("student_id").ToString
                rtbFirstName.Text = drStudent("first_name").ToString
                rtbLastName.Text = drStudent("LastName").ToString
                rtbDOB.Text = drStudent("DOB").ToString
                rtbGrpNum.Text = drStudent("grp_num").ToString
                rtbGrpName.Text = drStudent("GrpName").ToString
                hfSelPtyID.Value = drStudent("pty_id").ToString
                hfSelGrpID.Value = drStudent("grp_id").ToString
                rmtCell.TextWithLiterals = drStudent("Cell").ToString
                drStudent.Close()
            End If

            drStudent.Dispose()

            rgCallFire.Rebind()
            rdfDemographics.DataBind()

            TryCast(ucAddress.FindControl("hfAdrContextId"), HiddenField).Value = "PTY_ID"
            TryCast(ucAddress.FindControl("hfAdrContextValue"), HiddenField).Value = hfSelPtyID.Value
            TryCast(ucInsuranceCar.FindControl("hfStudentid"), HiddenField).Value = hfSelStuID.Value
            TryCast(ucInsuranceCar.FindControl("hfSelectedGrpID"), HiddenField).Value = hfSelGrpID.Value
            TryCast(ucInsuranceCar.FindControl("hfAddInsurance"), HiddenField).Value = "Yes"

            TryCast(ucInsuranceCar.FindControl("rgInsurance"), RadGrid).MasterTableView.IsItemInserted = False
            TryCast(ucInsuranceCar.FindControl("rgInsurance"), RadGrid).Rebind()

            If rtbStudentID.Text <> "" Then
                rpbStudents.Items(0).Text = String.Format("Student - {0} / {1},{2}", rtbStudentID.Text, rtbLastName.Text, rtbFirstName.Text)
            End If

        Catch ex As Exception
            lblErrMsg.Text = "Problem in gettting Student Info. Please contact administrator."
        Finally
            cmdCallFire.Dispose()
            conCallFire.Close()
        End Try


    End Sub

    Protected Sub edsCalls_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCalls.Deleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                ramCallFire.Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                ramCallFire.Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub edsCalls_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCalls.Inserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                ramCallFire.Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                ramCallFire.Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            calKey = DirectCast(e.Entity, PMAdmin.MISSING_INFO_CALLS).MI_CALL_ID
        End If
    End Sub

    Protected Sub edsCalls_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCalls.Inserting
        Dim miss_info_calls = TryCast(e.Entity, PMAdmin.MISSING_INFO_CALLS)
        miss_info_calls.STU_ID = hfSelStuID.Value
    End Sub

    Protected Sub edsCalls_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCalls.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        '' Filter Case sensitive changes
        If rgCallFire.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgCallFire, e.DataSource.Where).ToUpper
        End If

        e.DataSource.Where += "it.STU_ID=" & If(hfSelStuID.Value = "", "0", hfSelStuID.Value)
    End Sub

    Protected Sub edsCallFireStatus_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCallFireStatus.Deleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                ramCallFire.Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                ramCallFire.Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub edsCallFireStatus_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCallFireStatus.Inserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                ramCallFire.Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                ramCallFire.Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            calStatKey = DirectCast(e.Entity, PMAdmin.CALL_FIRE_STATUS).CALL_FIRE_STATUS_ID
        End If
    End Sub

    Protected Sub edsCallFireStatus_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCallFireStatus.Inserting
        TryCast(e.Entity, PMAdmin.CALL_FIRE_STATUS).CALL_TIME = Date.Now
        TryCast(e.Entity, PMAdmin.CALL_FIRE_STATUS).STATUS = "TRANSFER"
    End Sub

    Protected Sub edsCallFireStatus_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCallFireStatus.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        '' Filter Case sensitive changes
        If rgCallStatus.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgCallStatus, e.DataSource.Where).ToUpper
        End If

        e.DataSource.Where += "it.MI_CALL_ID=" & If(rgCallFire.SelectedValue Is Nothing, "0", rgCallFire.SelectedValue)
    End Sub

    Protected Sub rgCallFire_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCallFire.PreRender
        If rgCallFire.AllowFilteringByColumn Then
            TryCast(rgCallFire.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterUser"), LinkButton).Text = "Hide Filter"
            TryCast(rgCallFire.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterUser"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCallFire.AllowFilteringByColumn Then
            TryCast(rgCallFire.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterUser"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCallFire.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterUser"), LinkButton).Text = "Show Filter"
            TryCast(rgCallFire.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilterUser"), LinkButton).Visible = False
        End If

        If calKey = "" Then
            If rgCallFire.Items.Count > 0 And rgCallFire.EditIndexes.Count = 0 And Not rgCallFire.MasterTableView.IsItemInserted And rgCallFire.SelectedIndexes.Count = 0 Then
                rgCallFire.Items(0).Selected = True
                rgCallFire.SelectedIndexes.Add(0)
                rgCallFire.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgCallFire.MasterTableView.FindItemByKeyValue("MI_CALL_ID", Convert.ToInt32(calKey)) IsNot Nothing Then
                rgCallFire.MasterTableView.FindItemByKeyValue("MI_CALL_ID", Convert.ToInt32(calKey)).Selected = True
            End If
        End If



        If rgCallFire.EditItems.Count <> 0 Then
            rgCallFire.SelectedIndexes.Add(rgCallFire.EditItems.Item(0).ItemIndex)
            rgCallFire.MasterTableView.Items(rgCallFire.EditItems.Item(0).ItemIndex).Selected = True
            rgCallFire.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If
       

        If rgCallFire.Items.Count = 0 Then
            rgCallStatus.Rebind()
        End If
    End Sub

    Protected Sub rdfDemographics_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfDemographics.PreRender
        If rdfDemographics.Items.Count > 0 Then
            rdfDemographics.Items(0).FireCommandEvent("Edit", "")
            rdfDemographics.Rebind()
        End If
    End Sub

    Protected Sub edsDemographics_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDemographics.Deleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                ramCallFire.Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                ramCallFire.Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsDemographics_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDemographics.Inserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                ramCallFire.Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                ramCallFire.Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub


    Protected Sub edsDemographics_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDemographics.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                ramCallFire.Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                ramCallFire.Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each OrgUserCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf OrgUserCol Is GridTemplateColumn Then
                Dim OrgUserClmn As GridTemplateColumn = TryCast(OrgUserCol, GridTemplateColumn)
                OrgUserClmn.CurrentFilterValue = String.Empty
            End If
            If TypeOf OrgUserCol Is GridDateTimeColumn Then
                Dim OrgUserClmn As GridDateTimeColumn = TryCast(OrgUserCol, GridDateTimeColumn)
                OrgUserClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgCallStatus_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCallStatus.PreRender
        If rgCallStatus.AllowFilteringByColumn Then
            TryCast(rgCallStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterUser"), LinkButton).Text = "Hide Filter"
            TryCast(rgCallStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterUser"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCallStatus.AllowFilteringByColumn Then
            TryCast(rgCallStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterUser"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCallStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilterUser"), LinkButton).Text = "Show Filter"
            TryCast(rgCallStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilterUser"), LinkButton).Visible = False
        End If
        If calStatKey = "" Then
            If rgCallStatus.Items.Count > 0 And rgCallStatus.EditIndexes.Count = 0 And Not rgCallStatus.MasterTableView.IsItemInserted And rgCallStatus.SelectedIndexes.Count = 0 Then
                rgCallStatus.Items(0).Selected = True
                rgCallStatus.SelectedIndexes.Add(0)
                rgCallStatus.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgCallStatus.MasterTableView.FindItemByKeyValue("CALL_FIRE_STATUS_ID", Convert.ToInt32(calStatKey)) IsNot Nothing Then
                rgCallStatus.MasterTableView.FindItemByKeyValue("CALL_FIRE_STATUS_ID", Convert.ToInt32(calStatKey)).Selected = True
            End If
        End If

    End Sub

    Protected Sub edsCallFireStatus_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCallFireStatus.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                ramCallFire.Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                ramCallFire.Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            calStatKey = DirectCast(e.Entity, PMAdmin.CALL_FIRE_STATUS).CALL_FIRE_STATUS_ID
        End If
    End Sub

    Protected Sub edsCalls_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCalls.Updated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                ramCallFire.Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                ramCallFire.Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            calKey = DirectCast(e.Entity, PMAdmin.MISSING_INFO_CALLS).MI_CALL_ID
        End If
    End Sub

    Public Sub CloseAction(ByVal result As String)
        If result = "CLOSE" Then
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
