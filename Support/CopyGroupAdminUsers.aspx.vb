'============================================================================
'' Purpose: Copy Group Admin Users & Roles
''===========================================================================
''Created By :
''
''      Who                            When                          What
''-----------------                 -----------                     ---------------------------------------
'' Mahalakshmi C                    26-Aug-2024                     Initial
'' ,Thangadurai A 
'' 

Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports System.Web.Services
Imports Telerik.Web.UI.GridExcelBuilder

Partial Class CopyGroupAdminUsers
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        'sdsPlnFeeTypes.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))

        ''If session is Timeout, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        ' rcbSourceUser.Focus()
        'rbCopyUserLoc.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    <WebMethod(EnableSession:=True)>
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
            matchStr = context("matchStr").ToString.Replace("'", "''").ToUpper & "%"


            query = "SELECT " &
                        " pu.username          username " &
                        " , pu.port_user_id    port_user_id " &
                        " , pty.first_name    first_name " &
                        " , pty.name        name " &
                    " FROM " &
                        " portal_users pu " &
                        " LEFT JOIN parties  pty ON  ( pu.pty_id = pty.pty_id ) " &
                    " WHERE " &
                        " pu.internal_user='Y' " &
                        " AND ( pu.username  LIKE '" & matchStr & "'" &
                                " OR pty.first_name  LIKE '" & matchStr & "'" &
                                " OR pty.name  LIKE '" & matchStr & "' ) " &
                    " ORDER BY " &
                        " pu.username " &
                        " , pty.first_name " &
                        " , pty.name "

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
                    itemData.Attributes("name") = dtrow("name").ToString()
                    itemData.Attributes("first_name") = dtrow("first_name").ToString()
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetDestUserName(ByVal context As RadComboBoxContext) As RadComboBoxData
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
            matchStr = context("matchStr").ToString.Replace("'", "''").ToUpper & "%"


            query = "SELECT " &
                        " pu.username          username " &
                        " , pu.port_user_id    port_user_id " &
                        " , pty.first_name    first_name " &
                        " , pty.name        name " &
                    " FROM " &
                        " portal_users pu " &
                        " LEFT JOIN parties  pty ON  ( pu.pty_id = pty.pty_id ) " &
                    " WHERE " &
                        " pu.internal_user='Y' " &
                        " AND ( pu.username  LIKE '" & matchStr & "'" &
                                " OR pty.first_name  LIKE '" & matchStr & "'" &
                                " OR pty.name  LIKE '" & matchStr & "' " &
                            " ) " &
                     " AND pu.port_user_id <> :P_PORT_USER_ID " &
                     " ORDER BY " &
                        " pu.username " &
                        " , pty.first_name " &
                        " , pty.name "

            Dim l_connStr As New ConnString
            Dim con As New OracleConnection
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            cmd.Parameters.Add("P_PORT_USER_ID", OracleType.Number, 10).Value = context("Port_user_id").ToString
            Dim daUsername As New OracleDataAdapter(cmd)
            Dim dtUserName As New DataTable()

            Try
                con.Open()
                daUsername.Fill(dtUserName)

                For Each dtrow As DataRow In dtUserName.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtrow("username").ToString
                    itemData.Value = dtrow("port_user_id").ToString
                    itemData.Attributes("name") = dtrow("name").ToString()
                    itemData.Attributes("first_name") = dtrow("first_name").ToString()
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSourceApplication(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        'If context("Port_user_id").ToString <> "" Then
        query = "SELECT " &
                        " pa.port_app_id         " &
                        ", pa.app_code     " &
                    " FROM " &
                        " portal_applications     pa  " &
                        " JOIN portal_user_apps   pua ON ( pa.port_app_id  = pua.port_app_id )  " &
                    " WHERE " &
                        " pa.app_code NOT IN ('EMPLOYEE', 'STUDENT') " &
                        " AND pua.port_user_id = :P_PORT_USER_ID " &
                    " ORDER BY " &
                        " pa.app_code "

            Dim l_connStr As New ConnString
            Dim con As New OracleConnection
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            cmd.Parameters.Add("P_PORT_USER_ID", OracleType.Number, 10).Value = context("Port_user_id").ToString
            Dim daUsername As New OracleDataAdapter(cmd)
            Dim dtUserName As New DataTable()

            Try
                con.Open()
                daUsername.Fill(dtUserName)

                For Each dtrow As DataRow In dtUserName.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtrow("app_code").ToString
                    itemData.Value = dtrow("port_app_id").ToString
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

            Return comboData
        ' End If

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function CopyGrpAdmUserLocations(ByVal SourceUsername As String, ByVal SourceUserapplication As String, ByVal DestUsername As String) As String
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

            con.Open()
            cmd = New OracleCommand("misc_pkg.COPY_GROUP_ADMIN_USER", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_SOURCE_USER_ID", OracleType.Number).Value = SourceUsername
            cmd.Parameters.Add("P_SOURCE_APP_ID", OracleType.Number).Value = SourceUserapplication
            cmd.Parameters.Add("P_DEST_USER_ID", OracleType.Number).Value = DestUsername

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
End Class
