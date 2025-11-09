'' Purpose:To Assign AR transaction(s)
''
''
''   Who                    When                What  
'' ----------            -----------           -------
'' Jaiyanthi             14-Jan-2016           Initial
''
'' Jaiyanthi             22-Jan-2016           Removed Paging and added ECS and AssignTo in User DropDown
''
'' Jaiyanthi             27-Jan-2016           Added Paging
''
'' Jeyashree             28-Jan-2016           Changed Query:sdsARQueueReassign,and added alert if user and Assign to are same
''
'' Jaiyanthi             09-Feb-2016           Changed Query - added Where Condition:sys_defined_flag='N'
''
'' Jeyashree             02-Feb-2016           ar balance is taken from pm_ar_queue_claims
''
'' Jeyashree             15-Feb-2016           To change query for getting open claims in a transactions
''
'' Kavikumar             25-Feb-2016           To Change Query for grtting AR Balance in Transaction 
''
'' Jeyashree             01-Mar-2016           To change query to restrict closed transactions
''
'' Anandhi               06-May-2016           To change FilterCondition in Page PreRender event
''
'' Jeyashree             10-May-2016           Fixed filter issue 
''
'' Jeyashree             10-May-2016           To change paging
''
'' Kavikumar             11-May-2016           To Added Claim Count Column and Total AR Amount and Total Claim Count
'' 
'' Vijaya Vaishnavi.J.M  13-Sep-2016           Add StyleSheet 
''
'' Shabitha S            10-Nov-2016           Changes made in date format for filters.
''
'' Poorna K              31-Mar-2020           Change the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                             To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''======================================================================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient

Partial Class PM_ARQueueReassign
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsUserFilter.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        sdsARQueueReassign.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        sdsAssignUserFilter.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Not Page.IsPostBack Then
            'sdsUserFilter.SelectParameters("P_USER_NAME").DefaultValue = "0"
            rcbUsers.DataBind()
            'rcbUsers.SelectedValue = Session("org_usr_id")
            sdsARQueueReassign.SelectParameters("P_USER_ID").DefaultValue = "0"
            rgARQueueReassign.Rebind()
        End If

    End Sub

    Protected Sub rbMultiTransaction_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbMultiTransaction.Click
        Dim query As String = ""
        Dim ErrMsg As OracleParameter
        Dim ConUpdate As New OracleConnection(l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim CmdUpdate As New OracleCommand(query, ConUpdate)

        Try
            query = " BEGIN " & _
                    " /*               Update the Org Usr ID to Target Usr ID         */  " & _
                    "           UPDATE " & _
                    "                       pm_ar_queue_txns " & _
                    "           SET " & _
                    "                       org_usr_id = :P_TARGET_ORG_USR_ID  " & _
                    "           WHERE " & _
                    "                       pm_ar_queue_txn_id IN ( " & hfSelectedTransaction.Value & " ) ; " & _
                    "           :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION " & _
                    "           WHEN OTHERS THEN " & _
                    "                       :P_MESSAGE := 'ERROR IN DISTRIBUTION - ' || SQLERRM ; " & _
                    "                       ROLLBACK ; " & _
                    " END ; "

            ConUpdate.Open()
            CmdUpdate = New OracleCommand(query, ConUpdate)
            CmdUpdate.CommandType = Data.CommandType.Text
            CmdUpdate.Parameters.Add("P_TARGET_ORG_USR_ID", OracleType.Double).Value = rcbAssignUser.SelectedValue

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            CmdUpdate.Parameters.Add(ErrMsg)
            CmdUpdate.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                ramARQueueReassign.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            ramARQueueReassign.Alert(ex.Message.ToString().Replace("""", "'"))
        Finally
            CmdUpdate.Dispose()
            ConUpdate.Close()
        End Try

        rgARQueueReassign.Rebind()
    End Sub

    Protected Sub rgARQueueReassign_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgARQueueReassign.PreRender

        If rgARQueueReassign.MasterTableView.GetColumn("application_name").CurrentFilterValue = "" Then
            rgARQueueReassign.MasterTableView.GetColumn("application_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgARQueueReassign.MasterTableView.GetColumn("Category").CurrentFilterValue = "" Then
            rgARQueueReassign.MasterTableView.GetColumn("Category").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgARQueueReassign.MasterTableView.GetColumn("AR_Balance").CurrentFilterValue = "" Then
            rgARQueueReassign.MasterTableView.GetColumn("AR_Balance").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgARQueueReassign.MasterTableView.GetColumn("ClaimCount").CurrentFilterValue = "" Then
            rgARQueueReassign.MasterTableView.GetColumn("ClaimCount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgARQueueReassign.MasterTableView.GetColumn("studentname").CurrentFilterValue = "" Then
            rgARQueueReassign.MasterTableView.GetColumn("studentname").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgARQueueReassign.MasterTableView.GetColumn("pricarriername").CurrentFilterValue = "" Then
            rgARQueueReassign.MasterTableView.GetColumn("pricarriername").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgARQueueReassign.MasterTableView.GetColumn("schoolname").CurrentFilterValue = "" Then
            rgARQueueReassign.MasterTableView.GetColumn("schoolname").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgARQueueReassign.MasterTableView.GetColumn("Followup_date").CurrentFilterValue = "" Then
            rgARQueueReassign.MasterTableView.GetColumn("Followup_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgARQueueReassign.MasterTableView.GetColumn("usercompleteFlag").CurrentFilterValue = "" Then
            rgARQueueReassign.MasterTableView.GetColumn("usercompleteFlag").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgARQueueReassign.MasterTableView.GetColumn("pm_ar_queue_txn_id").CurrentFilterValue = "" Then
            rgARQueueReassign.MasterTableView.GetColumn("pm_ar_queue_txn_id").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

    End Sub

    Protected Sub rcbUsers_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbUsers.SelectedIndexChanged
        'hfOrganisationUser.Value = e.Value
        sdsAssignUserFilter.SelectParameters("P_USER_ID").DefaultValue = rcbUsers.SelectedValue
        rgARQueueReassign.Rebind()
    End Sub

    Protected Sub rbClearFilter_Click(sender As Object, e As System.EventArgs) Handles rbClearFilter.Click
        For Each column As GridColumn In rgARQueueReassign.MasterTableView.Columns
            column.CurrentFilterFunction = GridKnownFunction.NoFilter
            column.CurrentFilterValue = String.Empty
        Next
        rgARQueueReassign.MasterTableView.FilterExpression = Nothing
        rgARQueueReassign.Rebind()
    End Sub
End Class
