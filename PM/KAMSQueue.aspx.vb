
'   Who                  When               What
'' --------              -------            -------
''  Dinesh Kumar M       10-Aug-2023         Made changes for sortexpression in rgKAMSQueue grid.
''

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class PM_KAMSQueue
    Inherits System.Web.UI.Page
    Public Shared icd_type As String = ""
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Dim l_Query As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        l_Query = "SELECT ecs_pkg.get_icd_type_as_of(SYSDATE) FROM DUAL "
        Try
            con.Open()
            cmd = New OracleCommand(l_Query, con)
            icd_type = cmd.ExecuteScalar()
        Catch ex As Exception
            lblError.Text = "Problem in getting ICD Type. Please contact Administrator"
        Finally
            '   Closing the connection if it is open state.
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetQueue(ByVal PageIndex As Int32, ByVal PageSize As Int32, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Queue)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daQueue As New OracleDataAdapter
        Dim dsQueue As New DataSet
        Dim l_Queue As New Queue
        Dim QueueList As New System.Collections.Generic.List(Of Queue)
        Dim l_connstr As New ConnString
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer
        Dim l_sortExpression As String
        Dim filterExpressionVal As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Queue = New Queue
            l_Queue.ErrMsg = "Session Expired"
            QueueList.Add(l_Queue)
            Return QueueList
        End If

        l_sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "assessment_date,SchoolName,StudentName,status", sortExpression) & ",kams_id"

        fromRecNo = (PageIndex * PageSize) + 1
        toRecNo = fromRecNo + PageSize - 1

        For Each expression As GridFilterExpression In filterExpressionList
            expression.FieldValue = expression.FieldValue.Trim
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next
        Try
            con.Open()
            query = " SELECT * FROM ( " &
                            " SELECT " &
                                            " q.* " &
                                            " , Count(*) OVER() VOICount" &
                                                " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                            " FROM ( " &
                                    "SELECT " &
                                        "ka.kams_assessment_id kams_id" &
                                        " , TO_CHAR(ka.assessment_date, 'MM-dd-yyyy')  assessment_date " &
                                        ", g.name               SchoolName    " &
                                        ", ka.status            status  " &
                                        ", vpss.name            StudentName" &
                                        ", vpss.student_id      student_id " &
                                        ", vpss.stu_id          stuid" &
                                        ", vpss.pty_id           ptyid" &
                                        ", g.grp_id             grpId" &
                                        ", ka.att_id             attId" &
                                        ", TO_CHAR(vpss.birth_date,'MM-DD-YYYY')      BirthDate " &
                                        ", ach.amd_clm_hdr_id ClaimId" &
                                        ", hc.hc_id " &
                                        ", hc.hc_name " &
                                    " FROM " &
                                        " kams_assessments ka" &
                                        " JOIN groups g ON (g.grp_id = ka.grp_id)" &
                                        " JOIN  vw_portal_select_stu vpss ON (ka.stu_id = vpss.stu_id)" &
                                        " JOIN health_centers hc ON (hc.grp_id = g.grp_id AND hc.athletic_billing_center_flag = 'Y') " &
                                        " LEFT JOIN amd_treatment_hdrs ath ON ath.kams_assessment_id = ka.kams_assessment_id" &
                                        " LEFT JOIN amd_claim_hdrs ach ON ach.amd_trmt_hdr_id = ath.amd_trmt_hdr_id " &
                                    " WHERE " &
                                        " EXISTS (SELECT 1 FROM injury_incidents WHERE stu_id = ka.stu_id AND incident_type = 'INJURY') " &
                                    " ORDER BY " &
                                        " ka.assessment_date DESC ) q " &
                                " WHERE  1 = 1 " & l_filterExpression.ToUpper &
                        " ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            cmd = New OracleCommand(query, con)
            daQueue.SelectCommand = cmd
            daQueue.Fill(dsQueue)
            QueueList.Clear()
            For Each dr As DataRow In dsQueue.Tables(0).Rows
                l_Queue = New Queue
                l_Queue.kams_id = dr("kams_id").ToString
                l_Queue.SchoolName = dr("SchoolName").ToString
                l_Queue.assessment_date = dr("assessment_date").ToString
                l_Queue.StudentName = dr("StudentName").ToString
                l_Queue.status = dr("status").ToString
                l_Queue.student_id = dr("student_id").ToString
                l_Queue.stuid = dr("stuid").ToString
                l_Queue.ptyid = dr("ptyid").ToString
                l_Queue.grpId = dr("grpId").ToString
                l_Queue.ClaimId = dr("ClaimId").ToString
                l_Queue.BirthDate = dr("BirthDate").ToString
                l_Queue.RowCount = dr("VOICount").ToString
                l_Queue.attid = dr("attid").ToString
                l_Queue.hc_id = dr("hc_id").ToString
                l_Queue.hc_name = dr("hc_name").ToString
                l_Queue.icd_type = icd_type
                l_Queue.ErrMsg = "SUCCESS"

                QueueList.Add(l_Queue)
            Next
        Catch ex As Exception
            l_Queue = New Queue
            l_Queue.ErrMsg = ex.Message.ToString.Replace("""", "'")
            QueueList.Add(l_Queue)
        Finally
            dsQueue.Clear()
            daQueue.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return QueueList
    End Function
    Public Class Queue
        'Private _Kams_Ass_Id As Stringg
        Private _kams_id As String
        Private _assessment_date As String
        Private _SchoolName As String
        Private _StudentName As String
        Private _status As String
        Private _student_id As String
        Private _stuid As String
        Private _ptyid As String
        Private _grpId As String
        Private _ClaimId As String
        Private _BirthDate As String
        Private _RowCount As String
        Private _attid As String
        Private _hc_id As String
        Private _hc_name As String
        Private _icd_type As String
        Private _ErrMsg As String
        Public Property kams_id() As String
            Get
                Return Me._kams_id
            End Get
            Set(ByVal value As String)
                If Me._kams_id <> value Then
                    Me._kams_id = value
                End If
            End Set
        End Property
        Public Property icd_type() As String
            Get
                Return Me._icd_type
            End Get
            Set(ByVal value As String)
                If Me._icd_type <> value Then
                    Me._icd_type = value
                End If
            End Set
        End Property
        Public Property grpId() As String
            Get
                Return Me._grpId
            End Get
            Set(ByVal value As String)
                If Me._grpId <> value Then
                    Me._grpId = value
                End If
            End Set
        End Property
        Public Property assessment_date() As String
            Get
                Return Me._assessment_date
            End Get
            Set(ByVal value As String)
                If Me._assessment_date <> value Then
                    Me._assessment_date = value
                End If
            End Set
        End Property
        Public Property SchoolName() As String
            Get
                Return Me._SchoolName
            End Get
            Set(ByVal value As String)
                If Me._SchoolName <> value Then
                    Me._SchoolName = value
                End If
            End Set
        End Property
        Public Property StudentName() As String
            Get
                Return Me._StudentName
            End Get
            Set(ByVal value As String)
                If Me._StudentName <> value Then
                    Me._StudentName = value
                End If
            End Set
        End Property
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
        Public Property student_id() As String
            Get
                Return Me._student_id
            End Get
            Set(ByVal value As String)
                If Me._student_id <> value Then
                    Me._student_id = value
                End If
            End Set
        End Property
        Public Property stuid() As String
            Get
                Return Me._stuid
            End Get
            Set(ByVal value As String)
                If Me._stuid <> value Then
                    Me._stuid = value
                End If
            End Set
        End Property
        Public Property ClaimId() As String
            Get
                Return Me._ClaimId
            End Get
            Set(ByVal value As String)
                If Me._ClaimId <> value Then
                    Me._ClaimId = value
                End If
            End Set
        End Property
        Public Property BirthDate() As String
            Get
                Return Me._BirthDate
            End Get
            Set(ByVal value As String)
                If Me._BirthDate <> value Then
                    Me._BirthDate = value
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
        Public Property attid() As String
            Get
                Return Me._attid
            End Get
            Set(ByVal value As String)
                If Me._attid <> value Then
                    Me._attid = value
                End If
            End Set
        End Property
        Public Property ptyid() As String
            Get
                Return Me._ptyid
            End Get
            Set(ByVal value As String)
                If Me._ptyid <> value Then
                    Me._ptyid = value
                End If
            End Set
        End Property
        Public Property hc_id() As String
            Get
                Return Me._hc_id
            End Get
            Set(ByVal value As String)
                If Me._hc_id <> value Then
                    Me._hc_id = value
                End If
            End Set
        End Property
        Public Property hc_name() As String
            Get
                Return Me._hc_name
            End Get
            Set(ByVal value As String)
                If Me._hc_name <> value Then
                    Me._hc_name = value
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
End Class
