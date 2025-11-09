'========================================================================
' Purpose : Copy Portal User Locations
''=======================================================================
''=======================================================================
'    Who             When           What
''  --------        ------        ----------------------
''   Jeyashree       20-Oct-15      Initial 
'' Manimaran         09-Dec-15      Change Dropdown width and To set Header and Item Template
''
'' Kavi              05-31-2016     Revisit done
''
'' Divya Priya      12-Sep-16        To Add Style Sheet
''
'' Shankari         20-Apr-17       To populate the radcombobox when single record found and to convert the page to Client Side.
''
'' Jone Selas N     16-May-17       To delete the word Select in Error Message.
''
'' Suganya R        25-Mar-20       Change the datatype of oracleparameter from 'varchar' into 'char' for OracleMigration 
''==========================================================================

Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports System.Web.Services
Imports Telerik.Web.UI.GridExcelBuilder

Partial Class Support_CopyPortalUserLocations
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        'sdsPlnFeeTypes.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))

        ''If session is Timeout, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rcbSourceUser.Focus()
        rbCopyUserLoc.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetUsername(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = " AND Username LIKE '" + context("matchStr").ToString.ToUpper + "%'"


            query = "SELECT " & _
                        " username          username " & _
                        " , port_user_id    port_user_id " & _
                    " FROM " & _
                        " portal_users " & _
                    " WHERE " & _
                        " internal_user='Y' " & matchStr &
                    " ORDER BY " & _
                        " username "

            Dim l_connStr As New ConnString
            Dim con As New OracleConnection
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daUsername As New OracleDataAdapter(cmd)
            Dim dtUserName As New DataTable()

            Try
                con.Open()
                daUsername.Fill(dtUserName)

                For Each dtrow As DataRow In dtUserName.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtrow("username").ToString
                    itemData.Value = dtrow("port_user_id").ToString
                    result.Add(itemData)
                Next

                comboData.Items = result.ToArray()

            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtUserName.Dispose()
                daUsername.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData

    End Function

    'Protected Sub rbCopyUserLoc_Click(sender As Object, e As System.EventArgs) Handles rbCopyUserLoc.Click
    '    Dim con As New OracleConnection
    '    Dim cmd As New OracleCommand
    '    Dim msg As New OracleParameter

    '    Dim procquery As String = ""
    '    con.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
    '    Try
    '        procquery = " DECLARE " & _
    '                    "     l_source_username       	VARCHAR2(60) ;  " & _
    '                    "     l_dest_username         	VARCHAR2(60) ; " & _
    '                    "     l_user_id               	NUMBER := 0;         " & _
    '                    "     l_message 		        VARCHAR2(4000) ; " & _
    '                    " BEGIN                  " & _
    '                    "    /* -- Get the Values */ " & _
    '                    "     l_source_username := :P_SOURCE_NAME ; " & _
    '                    "     l_dest_username   := :P_DEST_NAME ; " & _
    '                    "     /*-- Check for the data */ " & _
    '                    "     BEGIN " & _
    '                    "         SELECT " & _
    '                    "             port_user_id " & _
    '                    "         INTO " & _
    '                    "             l_user_id " & _
    '                    "         FROM " & _
    '                    "             portal_users " & _
    '                    "         WHERE " & _
    '                    "             username = l_source_username  " & _
    '                    "             AND internal_user = 'Y' ; " & _
    '                    "     EXCEPTION  " & _
    '                    "         WHEN NO_DATA_FOUND THEN " & _
    '                    "            l_message := 'Source Username not found.' ; " & _
    '                    "             RETURN ;         " & _
    '                    "     END ; " & _
    '                    "     BEGIN " & _
    '                    "         SELECT " & _
    '                    "             port_user_id " & _
    '                    "         INTO " & _
    '                    "             l_user_id " & _
    '                    "         FROM " & _
    '                    "             portal_users " & _
    '                    "         WHERE " & _
    '                    "             username = l_dest_username  " & _
    '                    "             AND internal_user = 'Y' ; " & _
    '                    "     EXCEPTION  " & _
    '                    "         WHEN NO_DATA_FOUND THEN " & _
    '                    "             l_message  := 'Destination Username not found.' ; " & _
    '                    "             RETURN  ; " & _
    '                    "     END ; " & _
    '                    "     /*-- Call the procedure */ " & _
    '                    "     BEGIN " & _
    '                    "         misc_pkg.copy_port_user_loc ( " & _
    '                    "                             P_SOURCE_USERNAME => l_source_username " & _
    '                    "                             , P_DEST_USERNAME => l_dest_username " & _
    '                    "                             ) ; " & _
    '                    "     END ; " & _
    '                    "    EXCEPTION " & _
    '                    "       WHEN OTHERS THEN " & _
    '                    "    	    :P_MESSAGE := 'Problem in copying user locations' ; " & _
    '                    "       ROLLBACK ; " & _
    '                    "            RETURN ; " & _
    '                    "    END;  "



    '        con.Open()
    '        cmd = New OracleCommand(procquery, con)
    '        cmd.CommandType = Data.CommandType.Text
    '        cmd.Parameters.Add("P_SOURCE_NAME", OracleType.VarChar).Value = rcbSourceUser.Text
    '        cmd.Parameters.Add("P_DEST_NAME", OracleType.VarChar).Value = rcbDestUserName.Text

    '        msg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
    '        msg.Direction = Data.ParameterDirection.Output
    '        cmd.Parameters.Add(msg)
    '        cmd.ExecuteNonQuery()

    '        If msg.Value <> "" Then
    '            'RadAjaxManager.GetCurrent(Me).Alert(msg.Value.Replace("""", "'"))
    '        Else
    '            rcbDestUserName.ClearSelection()
    '            rcbSourceUser.ClearSelection()
    '            'RadAjaxManager.GetCurrent(Me).Alert("User Location copied successfully".Replace("""", "'"))
    '        End If

    '    Catch ex As Exception
    '        'RadAjaxManager.GetCurrent(Me).Alert("Problem in copying user locations. Please contact administrator")
    '    Finally
    '        cmd.Dispose()
    '        con.Close()
    '    End Try
    'End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function CopyPortalRepLocations(ByVal SourceUsername As String, ByVal DestUsername As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection(l_constr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            Dim query = " DECLARE " & _
                        "     l_source_username       	VARCHAR2(60) ;  " & _
                        "     l_dest_username         	VARCHAR2(60) ; " & _
                        "     l_user_id               	NUMBER := 0;         " & _
                        "     l_message 		        VARCHAR2(4000) ; " & _
                        " BEGIN                  " & _
                        "    /* -- Get the Values */ " & _
                        "     l_source_username := :P_SOURCE_NAME ; " & _
                        "     l_dest_username   := :P_DEST_NAME ; " & _
                        "     /*-- Check for the data */ " & _
                        "     BEGIN " & _
                        "         SELECT " & _
                        "             port_user_id " & _
                        "         INTO " & _
                        "             l_user_id " & _
                        "         FROM " & _
                        "             portal_users " & _
                        "         WHERE " & _
                        "             username = l_source_username  " & _
                        "             AND internal_user = 'Y' ; " & _
                        "     EXCEPTION  " & _
                        "         WHEN NO_DATA_FOUND THEN " & _
                        "            :P_MESSAGE := 'Source Username not found.' ; " & _
                        "             RETURN ;         " & _
                        "     END ; " & _
                        "     BEGIN " & _
                        "         SELECT " & _
                        "             port_user_id " & _
                        "         INTO " & _
                        "             l_user_id " & _
                        "         FROM " & _
                        "             portal_users " & _
                        "         WHERE " & _
                        "             username = l_dest_username  " & _
                        "             AND internal_user = 'Y' ; " & _
                        "     EXCEPTION  " & _
                        "         WHEN NO_DATA_FOUND THEN " & _
                        "             :P_MESSAGE  := 'Destination Username not found.' ; " & _
                        "             RETURN  ; " & _
                        "     END ; " & _
                        "     /*-- Call the procedure */ " & _
                        "     BEGIN " & _
                        "         misc_pkg.copy_port_user_loc ( " & _
                        "                             P_SOURCE_USERNAME => l_source_username " & _
                        "                             , P_DEST_USERNAME => l_dest_username " & _
                        "                             ) ; " & _
                        "     END ; " & _
                        "    :P_MESSAGE := 'SUCCESS' ; " & _
                        "    EXCEPTION " & _
                        "       WHEN OTHERS THEN " & _
                        "    	    :P_MESSAGE := 'Problem in copying user locations' ; " & _
                        "           ROLLBACK ; " & _
                        "           RETURN ; " & _
                        "    END;  "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_SOURCE_NAME", OracleType.VarChar).Value = SourceUsername
            cmd.Parameters.Add("P_DEST_NAME", OracleType.VarChar).Value = DestUsername

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                result = "SUCCESS"
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
