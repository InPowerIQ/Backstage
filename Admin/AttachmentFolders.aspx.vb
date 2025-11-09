''========================================================================
'' Purpose : To add the attachment folder for attachment types.
''
'' Who                          When                      Purpose
'' -------------              ----------             --------------------
'' Nivetha P                 23-Sep-2024             Initial
''==============================================================================================
Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI

Partial Class Admin_AttachmentFolders
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_Attachment As String
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsAttFolders.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAttahcmentFolder(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AttachmentTypeConfig)

        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_appConfig As AttachmentTypeConfig
        Dim attachmentTypeConfigList As New System.Collections.Generic.List(Of AttachmentTypeConfig)
        Dim da As New OracleDataAdapter
        Dim fromRecNo, toRecNo As Integer
        Dim ds As New DataSet()
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_appConfig = New AttachmentTypeConfig
            l_appConfig.ErrMsg = "Session Expired"
            attachmentTypeConfigList.Add(l_appConfig)
            Return attachmentTypeConfigList
        End If

        For Each expression As GridFilterExpression In filterExpList
            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = " WHERE 1=1 " & l_filterExpression
        Else
            l_filterExpression = ""
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "folder_desc,list_type,att_typ_code,att_desc", sortExpressions)
        Try
            query = " SELECT * FROM (                                                                       " &
                    "       SELECT                                                                          " &
                    "           q.*                                                                         " &
                    "           , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum                        " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                            " &
                    " FROM (                                                                                " &
                    "       SELECT                                                                          " &
                    "             ah.att_fol_hdr_id                                                         " &
                    "             , ah.att_fol_desc   folder_desc                                           " &
                    "             , att.att_typ_id                                                          " &
                    "             , att.att_typ_code                                                        " &
                    "             , att.description   att_desc                                              " &
                    "             , ad.list_type                                                            " &
                    "             , ad.last_updated_by                                                      " &
                    "             , ad.employee_view_flag                                                   " &
                    "             , TO_CHAR(ad.last_update_date, 'MM-dd-YYYY')  last_update_date            " &
                    "       FROM                                                                            " &
                    "            att_folder_hdrs       ah                                                   " &
                    "            JOIN att_folder_dtls  ad  ON ( ah.att_fol_hdr_id = ad.att_fol_hdr_id )     " &
                    "            JOIN attachment_types att ON ( ad.att_typ_id = att.att_typ_id )            " &
                    "       ) q " & l_filterExpression.ToUpper &
                    "    ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_appConfig = New AttachmentTypeConfig
                l_appConfig.att_fol_hdr_id = dr("att_fol_hdr_id").ToString
                l_appConfig.folder_desc = dr("folder_desc").ToString
                l_appConfig.att_typ_id = dr("att_typ_id").ToString
                l_appConfig.att_typ_code = dr("att_typ_code").ToString
                l_appConfig.att_desc = dr("att_desc").ToString
                l_appConfig.list_type = dr("list_type").ToString
                l_appConfig.employee_view_flag = (dr("employee_view_flag").ToString = "Y")
                l_appConfig.last_updated_by = dr("last_updated_by").ToString
                l_appConfig.last_update_date = dr("last_update_date").ToString
                l_appConfig.RowCount = dr("rows_count").ToString
                l_appConfig.ErrMsg = "SUCCESS"
                attachmentTypeConfigList.Add(l_appConfig)
            Next
        Catch ex As Exception
            l_appConfig = New AttachmentTypeConfig
            l_appConfig.ErrMsg = ex.Message.ToString.Replace("""", "'")
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return attachmentTypeConfigList
    End Function
    Public Class AttachmentTypeConfig
        Private _att_fol_hdr_id As String
        Private _folder_desc As String
        Private _att_typ_id As String
        Private _att_typ_code As String
        Private _att_desc As String
        Private _list_type As String
        Private _employee_view_flag As Boolean
        Private _last_updated_by As String
        Private _last_update_date As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property att_fol_hdr_id() As String
            Get
                Return Me._att_fol_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._att_fol_hdr_id <> value Then
                    Me._att_fol_hdr_id = value
                End If
            End Set
        End Property
        Public Property folder_desc() As String
            Get
                Return Me._folder_desc
            End Get
            Set(ByVal value As String)
                If Me._folder_desc <> value Then
                    Me._folder_desc = value
                End If
            End Set
        End Property
        Public Property att_typ_id() As String
            Get
                Return Me._att_typ_id
            End Get
            Set(ByVal value As String)
                If Me._att_typ_id <> value Then
                    Me._att_typ_id = value
                End If
            End Set
        End Property

        Public Property att_typ_code() As String
            Get
                Return Me._att_typ_code
            End Get
            Set(ByVal value As String)
                If Me._att_typ_code <> value Then
                    Me._att_typ_code = value
                End If
            End Set
        End Property
        Public Property att_desc() As String
            Get
                Return Me._att_desc
            End Get
            Set(ByVal value As String)
                If Me._att_desc <> value Then
                    Me._att_desc = value
                End If
            End Set
        End Property
        Public Property list_type() As String
            Get
                Return Me._list_type
            End Get
            Set(ByVal value As String)
                If Me._list_type <> value Then
                    Me._list_type = value
                End If
            End Set
        End Property
        Public Property employee_view_flag() As Boolean
            Get
                Return Me._employee_view_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._employee_view_flag <> value Then
                    Me._employee_view_flag = value
                End If
            End Set
        End Property
        Public Property last_updated_by() As String
            Get
                Return Me._last_updated_by
            End Get
            Set(ByVal value As String)
                If Me._last_updated_by <> value Then
                    Me._last_updated_by = value
                End If
            End Set
        End Property
        Public Property last_update_date() As String
            Get
                Return Me._last_update_date
            End Get
            Set(ByVal value As String)
                If Me._last_update_date <> value Then
                    Me._last_update_date = value
                End If
            End Set
        End Property
        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAttTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_ConnStr As New ConnString
        Dim query As String


        query = " SELECT " &
                       " att.att_typ_id         " &
                       " , att.att_typ_code     " &
                       " , att.description      " &
                 " FROM " &
                       " attachment_types  att  " &
                 " WHERE " &
                      "  att.att_typ_id NOT IN ( SELECT att_typ_id FROM att_folder_dtls ) " &
                 "  ORDER BY " &
                    "    att.att_typ_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daGroup As New OracleDataAdapter(cmd)
        Dim dtGroup As New DataTable()
        Try
            Dim items As New Generic.List(Of RadComboBoxItem)()
            con.Open()
            daGroup.Fill(dtGroup)

            For Each dtRow As DataRow In dtGroup.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("att_typ_code").ToString()
                itemData.Value = dtRow("att_typ_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtGroup.Dispose()
            daGroup.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function InsertDelAttachType(ByVal Mode As String, ByVal AttFoldersId As String, ByVal attTypeId As String, ByVal empViewFlag As String) As String

        Dim errMsg, cont_id As New OracleParameter
        Dim con As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim retVal As String = "SUCCESS"

        Try
            con.Open()
            cmd = New OracleCommand("att_folder_dtls_pkg.mng_att_folder_dtls", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_ATT_FOL_HDR_ID", OracleType.VarChar, 20).Value = AttFoldersId
            cmd.Parameters.Add("P_ATT_TYP_ID", OracleType.Number, 10).Value = attTypeId
            If (Mode <> "DELETE") Then
                cmd.Parameters.Add("P_EMPLOYEE_VIEW_FLAG", OracleType.VarChar, 1).Value = IIf(empViewFlag = True, "Y", "N")
            Else
                cmd.Parameters.Add("P_EMPLOYEE_VIEW_FLAG", OracleType.VarChar, 1).Value = DBNull.Value
            End If
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString.Trim = "SUCCESS" Then
                retVal = "SUCCESS"
            Else
                retVal = errMsg.Value
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal
    End Function
End Class
