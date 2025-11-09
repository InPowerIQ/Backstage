'===================================================================================================
' Purpose : To manage parties and their party types.
''==================================================================================================
''==================================================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
''  Kalaiselvi         12-Dec-2014     Initial 
''   
''  Siddharth          01-Oct-2015     Fixed the drop down issue and ConnectionString Problem
''
''  Vijayalakshmi      06-Oct-2015     Changed the Entity Model 'AdminModel' as  'AdminBillCommissionModel' 
''  Ramsekar.K         02-Nov-2015     Filter Condition - All Cases.
''  Ramsekar.K         27-Jun-2016     Revisit Page  
''  M.Ushanandhini     11-Apr-2017     Added rgParties (Grid) for Persons Search Window instead of using usercontrol
''=================================================================================================
'' Grid Used
'' 1. rgCommissionParties  - EntityDataSource - edsCommissionParties
'' 2. rgPartyUsage         - EntityDataSource - edsPartyUsage
''
''=================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services

Partial Class Admin_CommissionParties
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim l_pty_usage As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsCommissionParties.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdminBillCommissionModel")
        edsPartyUsage.ConnectionString = l_connStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdminBillCommissionModel")
        sdsPartyTypes.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub imgAddParty_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        hfPtyID.Value = ""
        rgPartyUsage.Rebind()
    End Sub

    Protected Sub rgPartyUsage_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPartyUsage.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_pty_usage = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PTY_USG_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_pty_usage = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgPartyUsage.AllowFilteringByColumn = True
            ClearFilterExpression(rgPartyUsage)
            rgPartyUsage.Rebind()
            TryCast(rgPartyUsage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPartyUsage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPartyUsage.AllowFilteringByColumn = False
            rgPartyUsage.Rebind()
            TryCast(rgPartyUsage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPartyUsage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPartyUsage)
        End If

        If e.CommandName = "InitInsert" Then
            rgPartyUsage.AllowFilteringByColumn = False
            ClearFilterExpression(rgPartyUsage)
            rgPartyUsage.MasterTableView.ClearSelectedItems()
        End If

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each PartyCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf PartyCol Is GridTemplateColumn Then
                Dim PartyClmn As GridTemplateColumn = TryCast(PartyCol, GridTemplateColumn)
                PartyClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPartyUsage_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPartyUsage.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPartyUsage.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If Not e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("EditParties").Controls(0), ImageButton).Visible = False
            End If

            If rgPartyUsage.EditIndexes.Count > 0 Or rgPartyUsage.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditParties").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteParties").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPartyUsage.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem("PARTY_TYPES.DESCRIPTION").FindControl("rcbPartyType"), RadComboBox).Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 12
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 13
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub edsCommissionParties_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCommissionParties.Inserted
        If e.Exception Is Nothing Then
            hfPtyID.Value = TryCast(e.Entity, AdminBillCommissionModel.PARTIES).PTY_ID
        End If
    End Sub

    Protected Sub edsCommissionParties_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCommissionParties.Updated
        If e.Exception Is Nothing Then
            hfPtyID.Value = TryCast(e.Entity, AdminBillCommissionModel.PARTIES).PTY_ID
        End If
    End Sub

    Protected Sub rdfCommissionParties_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfCommissionParties.ItemCommand
        Dim rtbPartyNum As RadTextBox = DirectCast(e.DataFormItem.FindControl("rtbPartyNum"), RadTextBox)
        If e.CommandName = "InitInsert" Then
            hfPtyID.Value = ""
        ElseIf e.CommandName = "PerformInsert" Then
            edsCommissionParties.InsertParameters("FID_SSN").DefaultValue = rtbPartyNum.Text
            edsCommissionParties.InsertParameters("PTY_TYPE").DefaultValue = "PTY"
        End If
    End Sub

    Protected Sub rdfCommissionParties_ItemCreated(sender As Object, e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfCommissionParties.ItemCreated
        If TypeOf e.Item Is RadDataFormInsertItem Then
            TryCast(e.Item.FindControl("rtbPartyNum"), RadTextBox).Focus()
        End If
    End Sub

    Protected Sub rdfCommissionParties_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormDeletedEventArgs) Handles rdfCommissionParties.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rdfCommissionParties_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfCommissionParties.ItemInserted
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

    Protected Sub rdfCommissionParties_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfCommissionParties.ItemUpdated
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

    Protected Sub rdfCommissionParties_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfCommissionParties.PreRender
        If rdfCommissionParties.Items.Count > 0 Then
            rdfCommissionParties.Items(0).FireCommandEvent("Edit", "")
            rdfCommissionParties.Rebind()
            rgPartyUsage.Rebind()
        End If
    End Sub

    Protected Sub btnComsnParties_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnComsnParties.Click
        rdfCommissionParties.IsItemInserted = False
        rdfCommissionParties.Rebind()
    End Sub

    Protected Sub edsCommissionParties_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCommissionParties.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.PTY_ID=" & If(hfPtyID.Value = "", "0", hfPtyID.Value)
    End Sub

    Protected Sub rgPartyUsage_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPartyUsage.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPartyUsage_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPartyUsage.ItemInserted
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

    Protected Sub rgPartyUsage_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPartyUsage.PreRender
        If l_pty_usage = "" Then
            If rgPartyUsage.MasterTableView.Items.Count <> 0 And rgPartyUsage.MasterTableView.IsItemInserted <> True Then
                If rgPartyUsage.SelectedIndexes.Count = 0 And rgPartyUsage.EditIndexes.Count = 0 Then
                    rgPartyUsage.SelectedIndexes.Add(0)
                    rgPartyUsage.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgPartyUsage.MasterTableView.FindItemByKeyValue("PTY_USG_ID", Convert.ToInt32(l_pty_usage)) IsNot Nothing Then
                rgPartyUsage.MasterTableView.FindItemByKeyValue("PTY_USG_ID", Convert.ToInt32(l_pty_usage)).Selected = True
            End If
        End If

        If rgPartyUsage.MasterTableView.IsItemInserted Then
            rgPartyUsage.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPartyUsage.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgPartyUsage.AllowFilteringByColumn Then
            TryCast(rgPartyUsage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPartyUsage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPartyUsage.AllowFilteringByColumn Then
            TryCast(rgPartyUsage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPartyUsage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPartyUsage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsPartyUsage_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPartyUsage.Inserted
        If e.Exception Is Nothing Then
            l_pty_usage = TryCast(e.Entity, AdminBillCommissionModel.PARTY_USAGES).PTY_USG_ID
        End If
    End Sub

    Protected Sub edsPartyUsage_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPartyUsage.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.PTY_ID=" & If(hfPtyID.Value = "", "0", hfPtyID.Value)

        If rgPartyUsage.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connStr.GenerateWhereClause(rgPartyUsage, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub Admin_CommissionParties_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgPartyUsage.MasterTableView.GetColumn("PARTY_TYPES.DESCRIPTION").CurrentFilterValue = "" Then
            rgPartyUsage.MasterTableView.GetColumn("PARTY_TYPES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPtyList(ByVal pageIndex As String, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of Party)
        Dim conPty As New OracleConnection
        Dim l_connStr As New ConnString
        conPty.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdPty As New OracleCommand
        Dim daPty As New OracleDataAdapter
        Dim dsPty As New Data.DataSet
        Dim ptyList As New System.Collections.Generic.List(Of Party)
        Dim l_party As New Party
        Dim ErrMsg As String = ""
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " PtyNum, LastName, FirstName", sortExpression)
        fromRecNo = (pageIndex * 50) + 1
        toRecNo = fromRecNo + 49

        Try
            conPty.Open()
            query = " SELECT * FROM ( " & _
                                                    " SELECT " & _
                                                            " q.* " & _
                                                            " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " & _
                                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                                    " FROM ( " & _
                                                            " SELECT " & _
                                                                     " p.name	            LastName " & _
                                                                     " , p.first_name	    FirstName	 " & _
                                                                     " , p.fid_ssn	        SSN " & _
                                                                     " , p.middle_initial   MI " & _
                                                                     " , p.suffix           Suffix " & _
                                                                     " , p.birth_date       DOB " & _
                                                                     " , p.pty_id	        PtyID " & _
                                                                     " , p.pty_num          PtyNum" & _
                                                            " FROM " & _
                                                                     " parties              p " & _
                                                            " ORDER BY " & _
                                                                     " PtyNum, LastName, FirstName " & _
                                                        " ) q  WHERE  1 = 1 " & filterExpression.ToUpper & _
                              " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo



            cmdPty = New OracleCommand(query, conPty)
            daPty.SelectCommand = cmdPty
            daPty.Fill(dsPty)

            cmdPty.Dispose()

            query = " SELECT COUNT(*) FROM ( " & _
                                    " SELECT " & _
                                            " q.* " & _
                                    " FROM ( " & _
                                            " SELECT " & _
                                                     " p.name	            LastName " & _
                                                     " , p.first_name	    FirstName	 " & _
                                                     " , p.fid_ssn	        SSN " & _
                                                     " , p.middle_initial   MI " & _
                                                     " , p.suffix           Suffix " & _
                                                     " , p.birth_date       DOB " & _
                                                     " , p.pty_id	        PtyID " & _
                                                     " , p.pty_num          PtyNum" & _
                                            " FROM " & _
                                                     " parties              p " & _
                                            " ORDER BY " & _
                                                     " PtyNum, LastName, FirstName " & _
                                        " ) q  WHERE  1 = 1 " & filterExpression.ToUpper & _
              " ) "
            cmdPty = New OracleCommand(query, conPty)
            Dim partyCnt As Integer = cmdPty.ExecuteScalar

            For Each drPty As Data.DataRow In dsPty.Tables(0).Rows
                l_party = New Party
                l_party.LastName = drPty("LastName").ToString
                l_party.FirstName = drPty("FirstName").ToString
                l_party.SSN = drPty("SSN").ToString
                l_party.MI = drPty("MI").ToString
                l_party.Suffix = drPty("Suffix").ToString
                If drPty("DOB").ToString <> "" Then
                    l_party.DOB = Format(drPty("DOB"), "MM-dd-yyyy")
                End If
                l_party.PtyID = drPty("PtyID").ToString
                l_party.PtyNum = drPty("PtyNum").ToString
                l_party.RowCount = partyCnt
                l_party.ErrMsg = "SUCCESS"
                ptyList.Add(l_party)
            Next
        Catch ex As Exception
            l_party = New Party
            l_party.ErrMsg = "Problem in retrieving party List. Please contact Administrator"
            ptyList.Add(l_party)
        Finally
            dsPty.Clear()
            daPty.Dispose()
            cmdPty.Dispose()
            conPty.Close()
        End Try

        Return ptyList
    End Function

    Public Class Party
        Private _LastName As String
        Private _FirstName As String
        Private _SSN As String
        Private _MI As String
        Private _Suffix As String
        Private _DOB As String
        Private _ptyID As String
        Private _STU_ID As String
        Private _StudentId As String
        Private _PtyNum As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property LastName() As String
            Get
                Return Me._LastName
            End Get
            Set(ByVal value As String)
                If Me._LastName <> value Then
                    Me._LastName = value
                End If
            End Set
        End Property

        Public Property FirstName() As String
            Get
                Return Me._FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property

        Public Property SSN() As String
            Get
                Return Me._SSN
            End Get
            Set(ByVal value As String)
                If Me._SSN <> value Then
                    Me._SSN = value
                End If
            End Set
        End Property

        Public Property MI() As String
            Get
                Return Me._MI
            End Get
            Set(ByVal value As String)
                If Me._MI <> value Then
                    Me._MI = value
                End If
            End Set
        End Property

        Public Property Suffix() As String
            Get
                Return Me._Suffix
            End Get
            Set(ByVal value As String)
                If Me._Suffix <> value Then
                    Me._Suffix = value
                End If
            End Set
        End Property

        Public Property DOB() As String
            Get
                Return Me._DOB
            End Get
            Set(ByVal value As String)
                If Me._DOB <> value Then
                    Me._DOB = value
                End If
            End Set
        End Property

        Public Property PtyID() As String
            Get
                Return Me._ptyID
            End Get
            Set(ByVal value As String)
                If Me._ptyID <> value Then
                    Me._ptyID = value
                End If
            End Set
        End Property

        Public Property stu_id() As String
            Get
                Return Me._STU_ID
            End Get
            Set(ByVal value As String)
                If Me._STU_ID <> value Then
                    Me._STU_ID = value
                End If
            End Set
        End Property

        Public Property Student_id() As String
            Get
                Return Me._StudentId
            End Get
            Set(ByVal value As String)
                If Me._StudentId <> value Then
                    Me._StudentId = value
                End If
            End Set
        End Property

        Public Property PtyNum() As String
            Get
                Return Me._PtyNum
            End Get
            Set(ByVal value As String)
                If Me._PtyNum <> value Then
                    Me._PtyNum = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    Protected Sub Admin_CommissionParties_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
