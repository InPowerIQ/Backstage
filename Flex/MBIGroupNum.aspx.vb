'===============================================================================================================================
' Purpose : To Create MBI Group Num for Flex associated Groups

'   Who             When           What
'' --------        -------        -------
''  Uma           21-Dec-15     Intial
''  Uma           25-Jan-16     Alignment Changes
''  Uma           12-Feb-16     Changes made for focus in raddataform & called Getgroups method in wsBackstage
''  Poorna.K      13-Sep-2016   Add StyleSheeet
''  Sahimeenal.K  20-Oct-17     ClientSide Conversion
''  Madan         27-Mar-2020   Changed the datatype from Varchar to char - cloud migration
'' ==============================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic
Partial Class Flex_MBIGroupNum
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetMBIGroup(ByVal grp_id As String, ByVal mbi_grp_num As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "ERROR|session Expired"
        End If
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            query = " BEGIN " & _
                            " IF :P_GRP_ID IS NOT NULL THEN " & _
                                    " UPDATE " & _
                                             " groups " & _
                                    " SET " & _
                                             " mbi_grp_num = :P_MBI_GRP_NUM " & _
                                    " WHERE " & _
                                             " grp_id = :P_GRP_ID ; " & _
                    " END IF ; " & _
                                " :P_MESSAGE := 'SUCCESS' ; " & _
                     " EXCEPTION " & _
                     " WHEN OTHERS THEN " & _
                      " :P_MESSAGE := 'Error in updating groups - ' || SQLERRM ; " & _
                      " ROLLBACK ; " & _
                    " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = grp_id
            cmd.Parameters.Add("P_MBI_GRP_NUM", OracleType.VarChar, 12).Value = mbi_grp_num
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                result = "SUCCESS|" + grp_id
            End If

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    '' for get a MBI group num form search button
    <WebMethod(EnableSession:=True)> _
    Public Shared Function FindMBIGrpNum(ByVal grp_id As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader


        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))


        Try
            con.Open()

            query = " SELECT " & _
                            " grp_id " & _
                            " , mbi_grp_num " & _
                    " FROM " & _
                            " groups " & _
                    " WHERE " & _
                            " grp_id = " & grp_id

            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("grp_id").ToString + "|" + dr("mbi_grp_num").ToString
                dr.Close()
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
