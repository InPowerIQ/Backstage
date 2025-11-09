'' Purpose : Querying the Consolidated Billing Details. 

''      Who                   When                What  
''   ----------             -----------           -------
''  Palani                  17-Oct-2016           Initial
''  Palani                  26-Oct-2016           Increase the width of rdpBillDate and change the filter option.
''  Surendar                23-Feb-2017           Changed SqlDataSource into ClientSide.
''  Sathish Kumar           04-Dec-2019           Added Member ID Column in rgConsBillQuery grid.
''------------------------------------------------------------------------------------------------------------------
Imports System.Data
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class Enroll_ConsolidatedBillingQuery
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetConsBillQuery(ByVal GrpId As String, ByVal Billdate As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of BillDetails)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daBillDet As New OracleDataAdapter
        Dim dsBillDet As New DataSet()
        Dim Query, filterExpression As String
        Dim BillDetList As New System.Collections.Generic.List(Of BillDetails)
        Dim l_BillDetails As New BillDetails
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_BillDetails = New BillDetails
            l_BillDetails.ErrMsg = "Session Expired"
            BillDetList.Add(l_BillDetails)
            Return BillDetList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " plan_type, last_name, first_name,fid_ssn,bill_num ", sortExpression)

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "bill_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpression = wsBackStage.GetFilterExpression(expression)
            If filterExpression <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpression.ToUpper
            End If
        Next

        Try
            Query = " SELECT * FROM ( " & _
                                        " SELECT " & _
                                            " q.* " & _
                                            " , Count(*) OVER() BillDetailCnt" & _
                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " & _
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                       " FROM ( " & _
                                                " SELECT " & _
                                                    " cbv.plan_type                 plan_type" & _
                                                    " , cbv.carrier                 carrier" & _
                                                    " , cbv.fid_ssn                 fid_ssn" & _
                                                    " , cbv.last_name               last_name" & _
                                                    " , cbv.first_name              first_name" & _
                                                    " , cbv.cobra_flag              cobra_flag" & _
                                                    " , cbv.bill_num                bill_num" & _
                                                    " , cbv.bill_date               bill_date" & _
                                                    " , cbv.coverage                coverage" & _
                                                    " , cbv.division                division" & _
                                                    " , cbv.billed_amt              billed_amt" & _
                                                    " , cbv.received_amt            received_amt" & _
                                                    " , cbv.grp_num                 grp_num" & _
                                                    " , cbv.grp_name                grp_name" & _
                                                    " , cbv.pln_num                 pln_num" & _
                                                    " , cbv.pln_desc                pln_desc" & _
                                                    " , cbv.rate_schedule_type      rate_schedule_type" & _
                                                    " , cbv.policy_number           policy_number" & _
                                                    " , cbv.member_id               member_id" & _
                                                " FROM " & _
                                                    " consolidated_billing_view  cbv " & _
                                                " WHERE " & _
                                                    " grp_id = " & GrpId & _
                                                    " AND bill_date ='" & Billdate & "'" & _
                                                " ORDER BY " & _
                                                        " cbv.plan_type, cbv.last_name, cbv.first_name " & _
                                                " ) q WHERE  1 = 1" & l_filterExpression.ToUpper & _
                                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(Query, con)
            daBillDet.SelectCommand = cmd
            daBillDet.Fill(dsBillDet)

            For Each drBillDet As DataRow In dsBillDet.Tables(0).Rows
                l_BillDetails = New BillDetails
                l_BillDetails.plan_type = drBillDet("plan_type").ToString
                l_BillDetails.carrier = drBillDet("carrier").ToString
                l_BillDetails.last_name = drBillDet("last_name").ToString
                l_BillDetails.first_name = drBillDet("first_name").ToString
                l_BillDetails.billed_amt = String.Format("{0:n2}", drBillDet("billed_amt"))
                l_BillDetails.received_amt = String.Format("{0:n2}", drBillDet("received_amt"))
                l_BillDetails.coverage = drBillDet("coverage").ToString
                l_BillDetails.bill_num = drBillDet("bill_num").ToString
                l_BillDetails.cobra_flag = drBillDet("cobra_flag").ToString
                If drBillDet("bill_date").ToString <> "" Then
                    l_BillDetails.bill_date = Format(drBillDet("bill_date"), "MM-dd-yyyy")
                End If
                l_BillDetails.fid_ssn = drBillDet("fid_ssn").ToString
                l_BillDetails.member_id = drBillDet("member_id").ToString
                l_BillDetails.division = drBillDet("division").ToString
                l_BillDetails.pln_num = drBillDet("pln_num").ToString
                l_BillDetails.pln_desc = drBillDet("pln_desc").ToString
                l_BillDetails.grp_num = drBillDet("grp_num").ToString
                l_BillDetails.grp_name = drBillDet("grp_name").ToString
                l_BillDetails.rate_schedule_type = drBillDet("rate_schedule_type").ToString
                l_BillDetails.policy_number = drBillDet("policy_number").ToString
                l_BillDetails.RowCount = drBillDet("BillDetailCnt").ToString
                l_BillDetails.ErrMsg = "SUCCESS"
                BillDetList.Add(l_BillDetails)
            Next
        Catch ex As Exception
            l_BillDetails = New BillDetails
            l_BillDetails.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BillDetList.Add(l_BillDetails)
        Finally
            dsBillDet.Clear()
            daBillDet.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return BillDetList
    End Function

    Public Class BillDetails
        Private _plan_type As String
        Private _carrier As String
        Private _last_name As String
        Private _first_name As String
        Private _billed_amt As String
        Private _received_amt As String
        Private _coverage As String
        Private _bill_num As String
        Private _cobra_flag As String
        Private _bill_date As String
        Private _fid_ssn As String
        Private _member_id As String
        Private _division As String
        Private _pln_num As String
        Private _pln_desc As String
        Private _grp_num As String
        Private _grp_name As String
        Private _rate_schedule_type As String
        Private _policy_number As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property plan_type() As String
            Get
                Return Me._plan_type
            End Get
            Set(ByVal value As String)
                If Me._plan_type <> value Then
                    Me._plan_type = value
                End If
            End Set
        End Property

        Public Property carrier() As String
            Get
                Return Me._carrier
            End Get
            Set(ByVal value As String)
                If Me._carrier <> value Then
                    Me._carrier = value
                End If
            End Set
        End Property

        Public Property fid_ssn() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property

        Public Property last_name() As String
            Get
                Return Me._last_name
            End Get
            Set(ByVal value As String)
                If Me._last_name <> value Then
                    Me._last_name = value
                End If
            End Set
        End Property

        Public Property first_name() As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property cobra_flag() As String
            Get
                Return Me._cobra_flag
            End Get
            Set(ByVal value As String)
                If Me._cobra_flag <> value Then
                    Me._cobra_flag = value
                End If
            End Set
        End Property

        Public Property bill_num() As String
            Get
                Return Me._bill_num
            End Get
            Set(ByVal value As String)
                If Me._bill_num <> value Then
                    Me._bill_num = value
                End If
            End Set
        End Property

        Public Property bill_date() As String
            Get
                Return Me._bill_date
            End Get
            Set(ByVal value As String)
                If Me._bill_date <> value Then
                    Me._bill_date = value
                End If
            End Set
        End Property

        Public Property coverage() As String
            Get
                Return Me._coverage
            End Get
            Set(ByVal value As String)
                If Me._coverage <> value Then
                    Me._coverage = value
                End If
            End Set
        End Property

        Public Property division() As String
            Get
                Return Me._division
            End Get
            Set(ByVal value As String)
                If Me._division <> value Then
                    Me._division = value
                End If
            End Set
        End Property

        Public Property billed_amt() As String
            Get
                Return Me._billed_amt
            End Get
            Set(ByVal value As String)
                If Me._billed_amt <> value Then
                    Me._billed_amt = value
                End If
            End Set
        End Property

        Public Property received_amt() As String
            Get
                Return Me._received_amt
            End Get
            Set(ByVal value As String)
                If Me._received_amt <> value Then
                    Me._received_amt = value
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

        Public Property grp_name() As String
            Get
                Return Me._grp_name
            End Get
            Set(ByVal value As String)
                If Me._grp_name <> value Then
                    Me._grp_name = value
                End If
            End Set
        End Property

        Public Property pln_num() As String
            Get
                Return Me._pln_num
            End Get
            Set(ByVal value As String)
                If Me._pln_num <> value Then
                    Me._pln_num = value
                End If
            End Set
        End Property

        Public Property pln_desc() As String
            Get
                Return Me._pln_desc
            End Get
            Set(ByVal value As String)
                If Me._pln_desc <> value Then
                    Me._pln_desc = value
                End If
            End Set
        End Property

        Public Property rate_schedule_type() As String
            Get
                Return Me._rate_schedule_type
            End Get
            Set(ByVal value As String)
                If Me._rate_schedule_type <> value Then
                    Me._rate_schedule_type = value
                End If
            End Set
        End Property

        Public Property policy_number() As String
            Get
                Return Me._policy_number
            End Get
            Set(ByVal value As String)
                If Me._policy_number <> value Then
                    Me._policy_number = value
                End If
            End Set
        End Property
        Public Property member_id() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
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

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
