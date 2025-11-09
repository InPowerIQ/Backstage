'=========================================================
'' Purpose : To Setup GuardianClasses
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Anuranjana A         29-Jun-2018           Initial
''
''  Vijaya Vaishnavi J M 09-Jul-2018           Changed mode as Global Variable and Checked with if condition in guardClassSaveSuccess
''
''  Azhagu Subramaniyan  17-Oct-2019           Changed max length to 4 for rtbClassCode
''
''  Azhagu Subramaniyan  18-Oct-2019           Removed Page_BlockSubmit=false in rbGuardClassSave_OnClientClicking
''
'' R.MANOHARAN           07-Apr-2020           Change the datatype of oracle parameter from 'varchar' into 'char'  – Oracle Migration
''
''========================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class Groups_GuardianClasses
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rbGuardCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        Dim rcbGrp As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGrp.Focus()
        rcbGrp.OnClientSelectedIndexChanged = "rcbGrp_SelectedIndexChanged"
        rcbGrp.OnClientDropDownClosed = "rcbGrp_OnClientDropDownClosed"

    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGuardianClass(ByVal GrpID As String, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GuardClass)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daGuardClass As New OracleDataAdapter
        Dim dsGuardClass As New DataSet
        Dim l_GuardClass As New GuardClass
        Dim GuardClassList As New System.Collections.Generic.List(Of GuardClass)
        Dim l_connstr As New ConnString
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim filterExp As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GuardClass = New GuardClass
            l_GuardClass.ErrMsg = "Session Expired"
            GuardClassList.Add(l_GuardClass)
            Return GuardClassList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " class_code ", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionList
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp
            End If
            If l_filterExpression <> "" Then
                l_filterExpression = Replace(l_filterExpression, "description", "UPPER(description)")
            End If
        Next

        Try
            con.Open()
            query = " SELECT                                                " & _
                    "       q.*                                             " & _
                    "       , ROW_NUMBER() OVER ( " & sortExpression & " )  " & _
                    " FROM (                                                " & _
                    "       SELECT                                          " & _
                    "           guar_cls_id                                 " & _
                    "           , class_code                                " & _
                    "           , description                               " & _
                    "       FROM                                            " & _
                    "           guardian_classes                            " & _
                    "       WHERE                                           " & _
                    "           grp_id = " & GrpID &
                    "       ORDER BY                                        " & _
                    "           class_code                                  " & _
                    "      ) q  " & _
                    " WHERE " & _
                    "   1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            daGuardClass.SelectCommand = cmd
            daGuardClass.Fill(dsGuardClass)

            For Each dr As DataRow In dsGuardClass.Tables(0).Rows
                l_GuardClass = New GuardClass
                l_GuardClass.guar_cls_id = dr("guar_cls_id").ToString
                l_GuardClass.class_code = dr("class_code").ToString
                l_GuardClass.description = dr("description").ToString
                l_GuardClass.ErrMsg = "SUCCESS"
                GuardClassList.Add(l_GuardClass)
            Next
        Catch ex As Exception
            l_GuardClass = New GuardClass
            l_GuardClass.ErrMsg = ex.Message.Replace("""", "'")
            GuardClassList.Add(l_GuardClass)
        Finally
            dsGuardClass.Clear()
            daGuardClass.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return GuardClassList
    End Function

    Public Class GuardClass
        Private _guar_cls_id As String
        Private _class_code As String
        Private _description As String
        Private _ErrMsg As String

        Public Property guar_cls_id() As String
            Get
                Return Me._guar_cls_id
            End Get
            Set(ByVal value As String)
                If Me._guar_cls_id <> value Then
                    Me._guar_cls_id = value
                End If
            End Set
        End Property

        Public Property class_code() As String
            Get
                Return Me._class_code
            End Get
            Set(ByVal value As String)
                If Me._class_code <> value Then
                    Me._class_code = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GuardianClassSave(ByVal Mode As String, ByVal Code As String, ByVal Description As String, ByVal GuardClsId As String, ByVal hfGrpId As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_GuardianClass As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            query = " DECLARE                                                                                       " & _
                    "   l_err_point	NUMBER := 0 ;                                                                   " & _
                    " BEGIN                                                                                         " & _
                    "   IF :P_MODE = 'INSERT' THEN                                                                  " & _
                    "       l_err_point := 1 ;                                                                      " & _
                    "  	    INSERT INTO                                                                             " & _
                    "           guardian_classes (                                                                  " & _
                    "               grp_id                                                                          " & _
                    "               , class_code                                                                    " & _
                    "               , description                                                                   " & _
                    "                            )                                                                  " & _
                    "           VALUES (                                                                            " & _
                    "                   :P_GRP_ID                                                                   " & _
                    "                   , :P_CLASS_CODE                                                             " & _
                    "                   , :P_DESCRIPTION                                                            " & _
                    " 	                )                                                                           " & _
                    "       RETURNING                                                                               " & _
                    "           guar_cls_id                                                                         " & _
                    "       INTO                                                                                    " & _
                    "           :P_GUAR_CLS_ID ;                                                                    " & _
                    "   ELSIF :P_MODE = 'UPDATE' THEN                                                               " & _
                    "       l_err_point := 2 ;                                                                      " & _
                    "       UPDATE                                                                                  " & _
                    "            guardian_classes                                                                   " & _
                    "       SET                                                                                     " & _
                    "           class_code	= :P_CLASS_CODE                                                         " & _
                    "           , description = :P_DESCRIPTION                                                      " & _
                    "       WHERE                                                                                   " & _
                    "           guar_cls_id = :P_GUAR_CLS_ID ;                                                      " & _
                    "   ELSIF :P_MODE = 'DELETE' THEN                                                               " & _
                    "       l_err_point := 3 ;                                                                      " & _
                    "       DELETE FROM guardian_classes WHERE guar_cls_id = :P_GUAR_CLS_ID ;                       " & _
                    "   END IF ;                                                                                    " & _
                    "   :P_MESSAGE:= 'SUCCESS' ;                                                                    " & _
                    " EXCEPTION                                                                                     " & _
                    "   WHEN OTHERS THEN                                                                            " & _
                    "       :P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE GUARDIAN_CLASSES -  ' || SQLERRM ; " & _
                    "       ROLLBACK ;                                                                              " & _
                    " END ;                                                                                         "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_GuardianClass = New OracleParameter("P_GUAR_CLS_ID", OracleType.Number, 10)
            l_GuardianClass.Direction = ParameterDirection.InputOutput
            If GuardClsId = "" Then
                l_GuardianClass.Value = DBNull.Value
            Else
                l_GuardianClass.Value = GuardClsId
            End If
            cmd.Parameters.Add(l_GuardianClass)

            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(hfGrpId <> "", hfGrpId, DBNull.Value)
            cmd.Parameters.Add("P_CLASS_CODE", OracleType.VarChar, 4).Value = IIf(Code <> "", Code, DBNull.Value)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = IIf(Description <> "", Description, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = result + "|" + l_GuardianClass.Value.ToString
                End If
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class


