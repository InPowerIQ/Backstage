'========================================================================
' Purpose : 1094 ACA Status
''=======================================================================
''================================================================================
'    Who               When                  What
''--------           -------------        ----------------------
''Vijayalakshmi      26-Oct-2016             Initial
''========================================================================================

Imports System.Web.Services
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class ACA_ACA1094Status
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsYear.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
    End Sub


    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetACA1094Status(ByVal pageIndex As Int16, ByVal filterExpressionsAsSQL As String, ByVal sortExpressions As String, ByVal year As String) As System.Collections.Generic.IList(Of ACA1094Status)
        Dim query As String = ""
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daACA1094Status As New OracleDataAdapter
        Dim dsACA1094Status As New DataSet
        Dim ACA1094Status As New ACA1094Status
        Dim l_sortExpressions As String
        Dim fromRecNo, toRecNo As Integer
        Dim ACA1094StatusList As New System.Collections.Generic.List(Of ACA1094Status)

        If HttpContext.Current.Session("username") Is Nothing Then
            ACA1094Status = New ACA1094Status
            ACA1094Status.ErrMsg = "Session Expired"
            ACA1094StatusList.Add(ACA1094Status)
            Return ACA1094StatusList
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY fein, employer_name "
        End If

        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9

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
                                                           "  '1094B'                                                                       report " & _
                                                            " , a94.filer_name                                                              employer_name " & _
                                                            " , a94.ein                                                                     fein " & _
                                                            " , a94.no_of_1095b_submitted                                                   no_of_1095 " & _
                                                            " , NVL2(a94.last_aca_upl_irs_bch_id, 'BATCHED', a94.status)                        status " & _
                                                            " , DECODE(a94.status " & _
                                                                   "  , 'APPROVED', a94.approved_date " & _
                                                                   "  , 'FILED', a94.filed_date " & _
                                                                   "  , 'NEW', a94.creation_date " & _
                                                                   "  , 'IRS_ERROR', a94.last_update_date " & _
                                                                   "  , (SELECT au.batch_date FROM aca_upload_irs_batches  au " & _
                                                                      "  WHERE au.aca_upl_irs_bch_id = a94.last_aca_upl_irs_bch_id))        status_date " & _
                                                           " , DECODE(a94.last_updated_by, 'PORTAL', " & _
                                                                " (SELECT pu.username FROM portal_sessions ps " & _
                                                                 " JOIN portal_users pu ON (pu.port_user_id = ps.port_session_id) " & _
                                                                 " WHERE ps.port_session_id = a94.port_session_id), a94.last_updated_by)    status_user " & _
                                                            " , a94.last_aca_upl_irs_bch_id                                                 lastAcaIrsBchID" & _
                                                            " , g.grp_num                                                                   grpNum " & _
                                                            " , g.name                                                                      grpName " & _
                                                  " FROM " & _
                                                            " aca_1094b                  a94 " & _
                                                            " JOIN aca_reporting_info    ari ON (ari.aca_rep_info_id=a94.aca_rep_info_id)" & _
                                                            " JOIN groups                 g  ON (ari.grp_id=g.grp_id)" & _
                                                  " WHERE " & _
                                                            " a94.aca_rep_year_id =" & year & _
                                                  " UNION ALL " & _
                                                  " SELECT " & _
                                                            " '1094C'                                                                       report " & _
                                                            " , a94.ale_member_name                                                         employer_name " & _
                                                           "  , a94.ein                                                                     fein " & _
                                                            " , a94.no_of_1095c_submitted                                                   no_of_1095 " & _
                                                            " , NVL2(a94.last_aca_upl_irs_bch_id, 'BATCHED', a94.status)                        status " & _
                                                            " , DECODE(a94.status " & _
                                                                   "  , 'APPROVED', a94.approved_date " & _
                                                                   "  , 'FILED', a94.filed_date" & _
                                                                   "  , 'NEW', a94.creation_date " & _
                                                                   "  , 'IRS_ERROR',a94.last_update_date " & _
                                                                    " , (SELECT au.batch_date FROM aca_upload_irs_batches  au " & _
                                                                       " WHERE au.aca_upl_irs_bch_id = a94.last_aca_upl_irs_bch_id))        status_date " & _
                                                            " , DECODE(a94.last_updated_by, 'PORTAL', " & _
                                                                " (SELECT pu.username FROM portal_sessions ps " & _
                                                                 " JOIN portal_users pu ON (pu.port_user_id = ps.port_session_id) " & _
                                                                 " WHERE ps.port_session_id = a94.port_session_id), a94.last_updated_by)    status_user " & _
                                                            " , a94.last_aca_upl_irs_bch_id                                                 lastAcaIrsBchID" & _
                                                            " , g.grp_num                                                                   grpNum " & _
                                                            " , g.name                                                                      grpName " & _
                                                 " FROM " & _
                                                           "  aca_1094c_part1_2         a94 " & _
                                                            " JOIN aca_reporting_info    ari ON (ari.aca_rep_info_id=a94.aca_rep_info_id)" & _
                                                            " JOIN groups                 g  ON (ari.grp_id=g.grp_id)" & _
                                                 " WHERE " & _
                                                            " a94.aca_rep_year_id = " & year & _
                                                  " ) q  WHERE  1 = 1 " & filterExpressionsAsSQL.ToUpper & _
                                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)
            daACA1094Status.SelectCommand = cmd
            daACA1094Status.Fill(dsACA1094Status)

            For Each drACA1094Status As DataRow In dsACA1094Status.Tables(0).Rows
                ACA1094Status = New ACA1094Status
                ACA1094Status.report = drACA1094Status("report").ToString
                ACA1094Status.employer_name = drACA1094Status("employer_name").ToString
                ACA1094Status.fein = drACA1094Status("fein").ToString
                ACA1094Status.no_of_1095 = drACA1094Status("no_of_1095").ToString
                If drACA1094Status("status_date").ToString <> "" Then
                    ACA1094Status.status_date = Format(drACA1094Status("status_date"), "MM-dd-yyyy")
                End If
                ACA1094Status.status_user = drACA1094Status("status_user").ToString
                ACA1094Status.status = drACA1094Status("status").ToString
                ACA1094Status.lastAcaIrsBchID = drACA1094Status("lastAcaIrsBchID").ToString
                ACA1094Status.grpName = drACA1094Status("grpName").ToString
                ACA1094Status.grpNum = drACA1094Status("grpNum").ToString
                ACA1094Status.RowCount = drACA1094Status("HdrCnt").ToString
                ACA1094Status.ErrMsg = "SUCCESS"
                ACA1094StatusList.Add(ACA1094Status)
            Next

        Catch ex As Exception
            ACA1094Status = New ACA1094Status
            ACA1094Status.ErrMsg = ex.Message.ToString
            ACA1094StatusList.Add(ACA1094Status)
        Finally
            dsACA1094Status.Clear()
            daACA1094Status.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return ACA1094StatusList
    End Function

    Public Class ACA1094Status
        Private _status As String
        Private _report As String
        Private _employer_name As String
        Private _fein As String
        Private _no_of_1095 As String
        Private _status_date As String
        Private _status_user As String
        Private _lastAcaIrsBchID As String
        Private _grpName As String
        Private _grpNum As String
        Private _RowCount As Integer
        Private _errMsg As String


        Public Property status() As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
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

        Public Property report() As String
            Get
                Return Me._report
            End Get
            Set(ByVal value As String)
                If Me._report <> value Then
                    Me._report = value
                End If
            End Set
        End Property

        Public Property employer_name() As String
            Get
                Return Me._employer_name
            End Get
            Set(ByVal value As String)
                If Me._employer_name <> value Then
                    Me._employer_name = value
                End If
            End Set
        End Property

        Public Property fein() As String
            Get
                Return Me._fein
            End Get
            Set(ByVal value As String)
                If Me._fein <> value Then
                    Me._fein = value
                End If
            End Set
        End Property

        Public Property no_of_1095() As String
            Get
                Return Me._no_of_1095
            End Get
            Set(ByVal value As String)
                If Me._no_of_1095 <> value Then
                    Me._no_of_1095 = value
                End If
            End Set
        End Property

        Public Property status_date() As String
            Get
                Return Me._status_date
            End Get
            Set(ByVal value As String)
                If Me._status_date <> value Then
                    Me._status_date = value
                End If
            End Set
        End Property

        Public Property lastAcaIrsBchID() As String
            Get
                Return Me._lastAcaIrsBchID
            End Get
            Set(ByVal value As String)
                If Me._lastAcaIrsBchID <> value Then
                    Me._lastAcaIrsBchID = value
                End If
            End Set
        End Property

        Public Property grpName() As String
            Get
                Return Me._grpName
            End Get
            Set(ByVal value As String)
                If Me._grpName <> value Then
                    Me._grpName = value
                End If
            End Set
        End Property

        Public Property grpNum() As String
            Get
                Return Me._grpNum
            End Get
            Set(ByVal value As String)
                If Me._grpNum <> value Then
                    Me._grpNum = value
                End If
            End Set
        End Property

        Public Property status_user() As String
            Get
                Return Me._status_user
            End Get
            Set(ByVal value As String)
                If Me._status_user <> value Then
                    Me._status_user = value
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
End Class
