'==========================================================================
'Purpose : Manage Images
'==========================================================================
'==========================================================================
'    Who             When            What
'----------      -----------     ---------------------
''Malathy          06-MAY-16        Initial 
''   
''Nandhinidevi     13-sep-2016      Added Stylesheet
''
''Vijayalakshmi    21-Nov-2016      Images grid changed to Batchedit and Added Loading panel for Report.
''
''Vijayalakshmi    28-Nov-2016      History grid changed to client side.
''
''Mohanapriya      02-Jun-2017      ClientSide conversion
''
''Malathy          22-Sep-2017      Fixed Special Character problem in comment column
''
''Sahimeenal K     30-Mar-2020      To change the datatype of oracleParameter VarChar to Char
''
''SenthilKumar RS  25-May-2021      Changed Recv Date column  spelling as per support email on (05/25/2021).

Imports System.IO
Imports Telerik.Web.UI
Imports System.Web
Imports System.Web.Services
Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient

Partial Class Claims_ManageImages
    Inherits System.Web.UI.Page
    Dim TelerikReport As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me).Services.Add(New ServiceReference("~/wsClaims.asmx"))
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfReportName.Value)
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetManageImages(ByVal CancelFlag As String, ByVal PageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ManageImages)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim damanageimages As New OracleDataAdapter
        Dim dsmanageimages As New DataSet()
        Dim l_sortExpression As String, l_filterExp As String = ""
        Dim Query As String, filterExpVal As String
        Dim manageimg As New System.Collections.Generic.List(Of ManageImages)
        Dim l_ManageImages As New ManageImages
        Dim fromRecNo, toRecNo As Integer
        Dim l_WhereCond As String

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ManageImages = New ManageImages
            l_ManageImages.ErrMsg = "Session Expired"
            manageimg.Add(l_ManageImages)
            Return manageimg
        End If
        If CancelFlag = "N" Then
            l_WhereCond = " AND att.STAGE_STATUS <> 'CANCEL'"
        Else
            l_WhereCond = " AND att.STAGE_STATUS IS NOT NULL"
        End If
        For Each expression As GridFilterExpression In filterExpression

            If expression.ColumnUniqueName = "received_date" Or expression.ColumnUniqueName = "creation_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpVal = wsBackStage.GetFilterExpression(expression)
            If filterExpVal <> "" Then
                l_filterExp = l_filterExp + " AND " + filterExpVal.ToUpper
            End If
        Next

        l_sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " CASE WHEN stage_status = 'REJECT' THEN 0 WHEN stage_status = 'PRIORITY' THEN 1 ELSE 2 END" & _
                         " , received_date" & _
                         " ,  att_id", sortExpression) & ", att_id DESC "

        fromRecNo = (PageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            Query = " SELECT * FROM ( " & _
                                  " SELECT " & _
                                      " q.* " & _
                                      " , Count(*) OVER() manageimagesCnt" & _
                                      " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " & _
                                      " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                  " FROM ( " & _
                                          "SELECT" & _
                                                " att.att_id " & _
                                                " , att.doc_type " & _
                                                " , att.stage_status " & _
                                                " , att.received_date        received_date " & _
                                                " , arc.att_rej_code " & _
                                                " , g.grp_num " & _
                                                " , att.att_comment	" & _
                                                " , arc.description " & _
                                                " , att.stage_bat_id " & _
                                                " , att.stage_type " & _
                                                " , att.creation_date      	 creation_date " & _
                                                " , att.created_by " & _
                                                " , att.att_rej_id " & _
                                                " , att.rejected_grp_id " & _
                                         " FROM " & _
                                                " attachments                                 att " & _
                                                " LEFT JOIN groups                             g        ON (g.grp_id = att.rejected_grp_id)" & _
                                                " LEFT JOIN attachment_rejection_codes        arc       ON ( arc.att_rej_id = att.att_rej_id)" & _
                                         " WHERE " & _
                                                " att.STAGE_ID Is Not NULL " & _
                                                l_WhereCond & _
                                         " ORDER BY " & _
                                                " CASE WHEN att.STAGE_STATUS = 'REJECT' THEN 0 WHEN att.STAGE_STATUS = 'PRIORITY' THEN 1 ELSE 2 END " & _
                                                " , att.RECEIVED_DATE " & _
                                                " ,  att.ATT_ID " & _
                                         " ) q WHERE  1 = 1 " & l_filterExp.ToUpper & _
                                     " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(Query, con)
            damanageimages.SelectCommand = cmd
            damanageimages.Fill(dsmanageimages)

            For Each drmanageimages As DataRow In dsmanageimages.Tables(0).Rows
                l_ManageImages = New ManageImages
                l_ManageImages.att_id = drmanageimages("att_id").ToString
                l_ManageImages.doc_type = drmanageimages("doc_type").ToString
                l_ManageImages.stage_status = drmanageimages("stage_status").ToString
                If drmanageimages("received_date").ToString <> "" Then
                    l_ManageImages.received_date = Format(drmanageimages("received_date"), "MM-dd-yyyy")
                Else
                    l_ManageImages.received_date = " "
                End If
                If drmanageimages("att_rej_code").ToString <> "" Then
                    l_ManageImages.att_rej_code = drmanageimages("att_rej_code")
                Else
                    l_ManageImages.att_rej_code = " "
                End If
                If drmanageimages("att_rej_id").ToString <> "" Then
                    l_ManageImages.att_rej_id = drmanageimages("att_rej_id").ToString
                Else
                    l_ManageImages.att_rej_id = " "
                End If

                If drmanageimages("grp_num").ToString <> "" Then
                    l_ManageImages.grp_num = drmanageimages("grp_num")
                Else
                    l_ManageImages.grp_num = " "
                End If

                If drmanageimages("rejected_grp_id").ToString <> "" Then
                    l_ManageImages.rejected_grp_id = drmanageimages("rejected_grp_id")
                Else
                    l_ManageImages.rejected_grp_id = " "
                End If
                If drmanageimages("att_comment").ToString <> "" Then
                    l_ManageImages.att_comment = drmanageimages("att_comment")
                Else
                    l_ManageImages.att_comment = " "
                End If
                If drmanageimages("description").ToString <> "" Then
                    l_ManageImages.description = drmanageimages("description")
                Else
                    l_ManageImages.description = " "
                End If
                If drmanageimages("stage_bat_id").ToString <> "" Then
                    l_ManageImages.stage_bat_id = drmanageimages("stage_bat_id").ToString
                Else
                    l_ManageImages.stage_bat_id = " "
                End If
                If drmanageimages("stage_type").ToString <> "" Then
                    l_ManageImages.stage_type = drmanageimages("stage_type").ToString
                Else
                    l_ManageImages.stage_type = " "
                End If
                If drmanageimages("creation_date").ToString <> "" Then
                    l_ManageImages.creation_date = Format(drmanageimages("creation_date"), "MM-dd-yyyy")
                End If
                l_ManageImages.created_by = drmanageimages("created_by").ToString
                l_ManageImages.RowCount = drmanageimages("manageimagesCnt").ToString
                l_ManageImages.ErrMsg = "SUCCESS"
                manageimg.Add(l_ManageImages)
            Next

        Catch ex As Exception
            l_ManageImages = New ManageImages
            l_ManageImages.ErrMsg = ex.Message.ToString.Replace("""", "'")
            manageimg.Add(l_ManageImages)
        Finally
            dsmanageimages.Clear()
            dsmanageimages.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return manageimg
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-30-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function UpdateImages(ByVal ManageimagesXML As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection(l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            con.Open()
            Dim UpdateQuery As String = " BEGIN " & _
                                            " FOR rec IN " & _
                                            " ( " & _
                                            " SELECT " & _
                                                    " EXTRACTVALUE(VALUE(X),'man_rec/mode')                 rec_mode " & _
                                                    " , EXTRACTVALUE(VALUE(X),'man_rec/att_id')             att_id " & _
                                                    " , EXTRACTVALUE(VALUE(X),'man_rec/stage_status')             stage_status " & _
                                                    " , EXTRACTVALUE(VALUE(X),'man_rec/att_rej_id')         att_rej_id " & _
                                                    " , EXTRACTVALUE(VALUE(X),'man_rec/rejected_grp_id')            rejected_grp_id " & _
                                                    " , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X),'man_rec/att_comment')))        att_comment " & _
                                           " FROM " & _
                                                    " TABLE(XMLSEQUENCE(XMLTYPE(:P_MAN_IMG_XML).EXTRACT('man_recs/man_rec'))) X " & _
                                                    " ) " & _
                                            " LOOP " & _
                                                    " IF rec.rec_mode = 'UPDATE' THEN " & _
                                            " UPDATE " & _
                                                    " attachments " & _
                                            " SET " & _
                                                    " stage_status = rec.stage_status " & _
                                                    " , att_rej_id	= rec.att_rej_id " & _
                                                    " , rejected_grp_id	= rec.rejected_grp_id " & _
                                                    " , att_comment	= rec.att_comment " & _
                                            " WHERE " & _
                                                    " att_id = rec.att_id ; " & _
                                                    " END IF; " & _
                                            " END LOOP; " & _
                                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                            " EXCEPTION " & _
                                                " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := 'PROBLEM IN MANAGE_IMAGES - ' || SQLERRM ; " & _
                                                " ROLLBACK ; " & _
                                            " END; "

            cmd = New OracleCommand(UpdateQuery, con)
            cmd.Parameters.Add("P_MAN_IMG_XML", OracleType.Clob).Value = ManageimagesXML
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetHistory(ByVal attID As String, ByVal sortExpressions As String) As System.Collections.Generic.IList(Of ImageHistory)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daHistory As New OracleDataAdapter
        Dim dsHistory As New DataSet
        Dim ImageHistory As New ImageHistory
        Dim query As String = String.Empty
        Dim l_sortExpressions As String
        Dim ImageHistoryList As New System.Collections.Generic.List(Of ImageHistory)
        If HttpContext.Current.Session("username") Is Nothing Then
            ImageHistory = New ImageHistory
            ImageHistory.ErrMsg = "Session Expired"
            ImageHistoryList.Add(ImageHistory)
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = "  ORDER BY timestamp "
        End If

        Try
            query = "SELECT " & _
                                          " * " & _
                              " FROM " & _
                                      " ( " & _
                                          "SELECT " & _
                                                  " q.* " & _
                                                  " , Count(*) OVER() HdrCnt" & _
                                                  " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " & _
                                                  " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                          " FROM " & _
                                            " ( " & _
                                                    " SELECT " & _
                                                                  " ah.action		            action " & _
                                                                  ", ah.stage_status	        stage_status " & _
                                                                  ", ah.created_by		        created_by " & _
                                                                  ", ah.timestamp		        timestamp " & _
                                                                  ", ah.att_comment	            att_comment " & _
                                                                  ", ch.claim_ref		        claim_ref " & _
                                                                  ", g.grp_num		            grp_num " & _
                                                                  ", arc.att_rej_code	        att_rej_code " & _
                                                         " FROM " & _
                                                                  " attachment_histories 		             ah " & _
                                                                  " LEFT JOIN attachment_rejection_codes     arc ON (ah.att_rej_id= arc.att_rej_id) " & _
                                                                  " LEFT JOIN groups 			            g   ON (ah.grp_id= g.grp_id) " & _
                                                                  " LEFT JOIN claim_hdrs 		            ch  ON (ch.clm_hdr_id=ah.clm_hdr_id) " & _
                                                         " WHERE " & _
                                                                 " ah.att_id= " & attID & " " & _
                                                  " ) q " & _
                                                  " ) "

            con.Open()
            cmd = New OracleCommand(query, con)
            daHistory.SelectCommand = cmd
            daHistory.Fill(dsHistory)

            For Each dr As DataRow In dsHistory.Tables(0).Rows
                ImageHistory = New ImageHistory
                ImageHistory.action = dr("action").ToString
                ImageHistory.stage_status = dr("stage_status").ToString
                ImageHistory.created_by = dr("created_by").ToString
                ImageHistory.timestamp = Format(dr("timestamp"), "MM-dd-yyyy HH:mm:ss tt").ToString
                ImageHistory.att_comment = dr("att_comment").ToString
                ImageHistory.claim_ref = dr("claim_ref").ToString
                ImageHistory.grp_num = dr("grp_num").ToString
                ImageHistory.att_rej_code = dr("att_rej_code").ToString
                ImageHistory.ErrMsg = "SUCCESS"
                ImageHistoryList.Add(ImageHistory)
            Next
        Catch ex As Exception
            ImageHistory = New ImageHistory
            ImageHistory.ErrMsg = ex.Message.Replace("""", "'")
            ImageHistoryList.Add(ImageHistory)
        Finally
            dsHistory.Clear()
            daHistory.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ImageHistoryList
    End Function

    Public Class ManageImages
        Private _att_id As String
        Private _doc_type As String
        Private _stage_status As String
        Private _received_date As String
        Private _att_rej_code As String
        Private _att_rej_id As String
        Private _grp_num As String
        Private _rejected_grp_id As String
        Private _att_comment As String
        Private _description As String
        Private _stage_bat_id As String
        Private _stage_type As String
        Private _creation_date As String
        Private _created_by As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property att_id() As String
            Get
                Return Me._att_id
            End Get
            Set(ByVal value As String)
                If Me._att_id <> value Then
                    Me._att_id = value
                End If
            End Set
        End Property

        Public Property doc_type() As String
            Get
                Return Me._doc_type
            End Get
            Set(ByVal value As String)
                If Me._doc_type <> value Then
                    Me._doc_type = value
                End If
            End Set
        End Property

        Public Property stage_status() As String
            Get
                Return Me._stage_status
            End Get
            Set(ByVal value As String)
                If Me._stage_status <> value Then
                    Me._stage_status = value
                End If
            End Set
        End Property

        Public Property received_date() As String
            Get
                Return Me._received_date
            End Get
            Set(ByVal value As String)
                If Me._received_date <> value Then
                    Me._received_date = value
                End If
            End Set
        End Property

        Public Property att_rej_code() As String
            Get
                Return Me._att_rej_code
            End Get
            Set(ByVal value As String)
                If Me._att_rej_code <> value Then
                    Me._att_rej_code = value
                End If
            End Set
        End Property

        Public Property att_rej_id() As String
            Get
                Return Me._att_rej_id
            End Get
            Set(ByVal value As String)
                If Me._att_rej_id <> value Then
                    Me._att_rej_id = value
                End If
            End Set
        End Property

        Public Property grp_num() As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property rejected_grp_id() As String
            Get
                Return Me._rejected_grp_id
            End Get
            Set(ByVal value As String)
                If Me._rejected_grp_id <> value Then
                    Me._rejected_grp_id = value
                End If
            End Set
        End Property

        Public Property att_comment() As String
            Get
                Return Me._att_comment
            End Get
            Set(ByVal value As String)
                If Me._att_comment <> value Then
                    Me._att_comment = value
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

        Public Property stage_bat_id() As String
            Get
                Return Me._stage_bat_id
            End Get
            Set(ByVal value As String)
                If Me._stage_bat_id <> value Then
                    Me._stage_bat_id = value
                End If
            End Set
        End Property

        Public Property stage_type() As String
            Get
                Return Me._stage_type
            End Get
            Set(ByVal value As String)
                If Me._stage_type <> value Then
                    Me._stage_type = value
                End If
            End Set
        End Property

        Public Property creation_date() As String
            Get
                Return Me._creation_date
            End Get
            Set(ByVal value As String)
                If Me._creation_date <> value Then
                    Me._creation_date = value
                End If
            End Set
        End Property

        Public Property created_by() As String
            Get
                Return Me._created_by
            End Get
            Set(ByVal value As String)
                If Me._created_by <> value Then
                    Me._created_by = value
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

    Public Class ImageHistory
        Private _action As String
        Private _stage_status As String
        Private _created_by As String
        Private _timestamp As String
        Private _att_comment As String
        Private _claim_ref As String
        Private _grp_num As String
        Private _att_rej_code As String
        Private _errMsg As String

        Public Property action() As String
            Get
                Return Me._action
            End Get
            Set(ByVal value As String)
                If Me._action <> value Then
                    Me._action = value
                End If
            End Set
        End Property

        Public Property stage_status() As String
            Get
                Return Me._stage_status
            End Get
            Set(ByVal value As String)
                If Me._stage_status <> value Then
                    Me._stage_status = value
                End If
            End Set
        End Property

        Public Property created_by() As String
            Get
                Return Me._created_by
            End Get
            Set(ByVal value As String)
                If Me._created_by <> value Then
                    Me._created_by = value
                End If
            End Set
        End Property

        Public Property timestamp() As String
            Get
                Return Me._timestamp
            End Get
            Set(ByVal value As String)
                If Me._timestamp <> value Then
                    Me._timestamp = value
                End If
            End Set
        End Property

        Public Property att_comment() As String
            Get
                Return Me._att_comment
            End Get
            Set(ByVal value As String)
                If Me._att_comment <> value Then
                    Me._att_comment = value
                End If
            End Set
        End Property

        Public Property claim_ref() As String
            Get
                Return Me._claim_ref
            End Get
            Set(ByVal value As String)
                If Me._claim_ref <> value Then
                    Me._claim_ref = value
                End If
            End Set
        End Property

        Public Property grp_num() As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property att_rej_code() As String
            Get
                Return Me._att_rej_code
            End Get
            Set(ByVal value As String)
                If Me._att_rej_code <> value Then
                    Me._att_rej_code = value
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

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class







