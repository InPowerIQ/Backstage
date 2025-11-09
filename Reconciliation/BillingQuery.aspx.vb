'' Purpose : To Generate Billing Query
'' -----------------------------------------------------------------------
''      Who                   When                What  
''   ----------             -----------          -------
''   Manimaran.M            05-Nov-2015         Initial

''   Vijaya Vaishnavi.J.M   27-Sep-2016         Revisit

''   Vijaya Vaishnavi.J.M   11-Nov-2016         Changed the Filter function and DateFilter format

''   Vijaya Vaishnavi.J.M   20-Feb-2017         Changed SqlDataSource into ClientSide
'' ------------------------------------------------------------------------

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Collections.Generic
Imports System.Data

Partial Class Reconciliation_BillingQuery
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbGrp As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGrp.Focus()
        rcbGrp.OnClientSelectedIndexChanged = "rcbGrp_SelectedIndexChanged"
        rcbGrp.OnClientDropDownClosed = "rcbGrp_OnclientDropDownClosed"

    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroupDetails(ByVal GroupId As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal filterExpressionSQL As String, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GrpDetail)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daGrpDet As New OracleDataAdapter
        Dim dsGrpDet As New DataSet()
        Dim l_sortExpression As String
        Dim Query, filterExpression As String
        Dim GrpDelList As New System.Collections.Generic.List(Of GrpDetail)
        Dim l_GrpDetail As New GrpDetail
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GrpDetail = New GrpDetail
            l_GrpDetail.ErrMsg = "Session Expired"
            GrpDelList.Add(l_GrpDetail)
            Return GrpDelList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ", grp_ins_id "
        Else
            l_sortExpression = " ORDER BY Grpnum,Partyname || ' ' || Firstname,  grp_ins_id "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "HireDate" Or expression.FieldName = "TerminationDate" Then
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
                                                    " , Count(*) OVER() GrpDetailCnt" & _
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                    " FROM ( " & _
                                                " SELECT " & _
                                                        "  gi.grp_ins_id " & _
                                                        "  , g.grp_num                      Grpnum" & _
                                                        "  , g.name                         Name" & _
                                                        "  , p.name                         Partyname  " & _
                                                        "  , p.first_name                   Firstname" & _
                                                        "  , p.fid_ssn                      FidSSN" & _
                                                        "  , gi.annual_salary               AnnualSalary  " & _
                                                        "  , gi.pty_id  " & _
                                                        "  , gi.hire_date                   HireDate     " & _
                                                        "  , gi.termination_date            TerminationDate  " & _
                                                        "  , gi.grp_id  " & _
                                                        "  , gi.cobra_flag                  CobraFlag   " & _
                                                 " FROM  " & _
                                                        "  groups               g   " & _
                                                        "  JOIN group_insured   gi ON (gi.grp_id = g.grp_id)   " & _
                                                        "  JOIN parties         p ON (p.pty_id= gi.pty_id)   " & _
                                                " WHERE " & _
                                                        "  gi.grp_id =  " & GroupId & _
                                                " ORDER BY  " & _
                                                        " g.grp_num  " & _
                                                        " , p.name || ' ' || p.first_name  " & _
                                            " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(Query, con)
            daGrpDet.SelectCommand = cmd
            daGrpDet.Fill(dsGrpDet)

            For Each drGrpDet As DataRow In dsGrpDet.Tables(0).Rows
                l_GrpDetail = New GrpDetail
                l_GrpDetail.grp_ins_id = drGrpDet("grp_ins_id").ToString
                l_GrpDetail.Grpnum = drGrpDet("Grpnum").ToString
                l_GrpDetail.Name = drGrpDet("Name").ToString
                l_GrpDetail.Partyname = drGrpDet("Partyname").ToString
                l_GrpDetail.Firstname = drGrpDet("Firstname").ToString
                l_GrpDetail.FidSSN = drGrpDet("FidSSN").ToString
                l_GrpDetail.AnnualSalary = String.Format("{0:n2}", drGrpDet("AnnualSalary"))
                l_GrpDetail.pty_id = drGrpDet("pty_id").ToString

                If drGrpDet("HireDate").ToString <> "" Then
                    l_GrpDetail.HireDate = Format(drGrpDet("HireDate"), "MM-dd-yyyy")
                End If

                If drGrpDet("TerminationDate").ToString <> "" Then
                    l_GrpDetail.TerminationDate = Format(drGrpDet("TerminationDate"), "MM-dd-yyyy")
                End If

                l_GrpDetail.grp_id = drGrpDet("grp_id").ToString
                l_GrpDetail.CobraFlag = drGrpDet("CobraFlag").ToString
                l_GrpDetail.RowCount = drGrpDet("GrpDetailCnt").ToString
                l_GrpDetail.ErrMsg = "SUCCESS"
                GrpDelList.Add(l_GrpDetail)
            Next

        Catch ex As Exception
            l_GrpDetail = New GrpDetail
            l_GrpDetail.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GrpDelList.Add(l_GrpDetail)
        Finally
            dsGrpDet.Clear()
            daGrpDet.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return GrpDelList

    End Function

    Public Class GrpDetail
        Private _grp_ins_id As String
        Private _Grpnum As String
        Private _Name As String
        Private _Partyname As String
        Private _Firstname As String
        Private _FidSSN As String
        Private _AnnualSalary As String
        Private _pty_id As String
        Private _HireDate As String
        Private _TerminationDate As String
        Private _grp_id As String
        Private _CobraFlag As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property grp_ins_id() As String
            Get
                Return Me._grp_ins_id
            End Get
            Set(ByVal value As String)
                If Me._grp_ins_id <> value Then
                    Me._grp_ins_id = value
                End If
            End Set
        End Property

        Public Property Grpnum() As String
            Get
                Return Me._Grpnum
            End Get
            Set(ByVal value As String)
                If Me._Grpnum <> value Then
                    Me._Grpnum = value
                End If
            End Set
        End Property

        Public Property Name() As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property

        Public Property Partyname() As String
            Get
                Return Me._Partyname
            End Get
            Set(ByVal value As String)
                If Me._Partyname <> value Then
                    Me._Partyname = value
                End If
            End Set
        End Property

        Public Property Firstname() As String
            Get
                Return Me._Firstname
            End Get
            Set(ByVal value As String)
                If Me._Firstname <> value Then
                    Me._Firstname = value
                End If
            End Set
        End Property

        Public Property FidSSN() As String
            Get
                Return Me._FidSSN
            End Get
            Set(ByVal value As String)
                If Me._FidSSN <> value Then
                    Me._FidSSN = value
                End If
            End Set
        End Property

        Public Property AnnualSalary() As String
            Get
                Return Me._AnnualSalary
            End Get
            Set(ByVal value As String)
                If Me._AnnualSalary <> value Then
                    Me._AnnualSalary = value
                End If
            End Set
        End Property

        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property HireDate() As String
            Get
                Return Me._HireDate
            End Get
            Set(ByVal value As String)
                If Me._HireDate <> value Then
                    Me._HireDate = value
                End If
            End Set
        End Property

        Public Property TerminationDate() As String
            Get
                Return Me._TerminationDate
            End Get
            Set(ByVal value As String)
                If Me._TerminationDate <> value Then
                    Me._TerminationDate = value
                End If
            End Set
        End Property

        Public Property grp_id() As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property CobraFlag() As String
            Get
                Return Me._CobraFlag
            End Get
            Set(ByVal value As String)
                If Me._CobraFlag <> value Then
                    Me._CobraFlag = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBillDetails(ByVal GroupInsId As String, ByVal pageIndex As Int32, ByVal pagesize As Int32, ByVal FilterExpressionSQL As String, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of BillDetail)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daBillDetail As New OracleDataAdapter
        Dim dsBillDetail As New DataSet()
        Dim l_sortExpression As String
        Dim Query, filterExpression As String
        Dim BillDetList As New System.Collections.Generic.List(Of BillDetail)
        Dim l_BillDetail As New BillDetail
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_BillDetail = New BillDetail
            l_BillDetail.ErrMsg = "Session Expired"
            BillDetList.Add(l_BillDetail)
            Return l_BillDetail
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ", bill_no "
        Else
            l_sortExpression = " ORDER BY pty_num,ecs_bill_date,bill_no  "
        End If

        fromRecNo = (pageIndex * pagesize) + 1
        toRecNo = fromRecNo + pagesize - 1

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "ecs_bill_date" Or expression.FieldName = "period_start_dt" Or expression.FieldName = "period_end_dt" Then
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
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                    " FROM ( " & _
                                                " SELECT " & _
                                                            " rpbv.grp_ins_id" & _
                                                            " , rpbv.bil_hdr_id                                                                 bill_no " & _
                                                            " , rpbv.bill_type                                                                  bill_type " & _
                                                            " , rpbv.bill_amount                                                                bill_amount " & _
                                                            " , rpbv.bill_volume                                                                bill_volume " & _
                                                            " , rpbv.ecs_bill_date                                                              ecs_bill_date " & _
                                                            " , rpbv.bill_status                                                                bill_status " & _
                                                            " , rpbv.period_start_dt                                                            period_start_dt  " & _
                                                            " , rpbv.period_end_dt                                                              period_end_dt    " & _
                                                            " , ( SELECT cvg_typ_code FROM coverage_types WHERE cvg_typ_id = rpbv.cvg_typ_id )  cvg_typ_code " & _
                                                            "  , ( SELECT fee_code FROM fee_types WHERE fee_typ_id = rpbv.fee_typ_id )          fee_code " & _
                                                            " , p.pty_num " & _
                                                            " , p.name                                                                          ptyname " & _
                                                    " FROM " & _
                                                            "  rec_person_billing_view       rpbv         " & _
                                                            "  JOIN parties                  p     ON ( p.pty_id = rpbv.carr_pty_id ) " & _
                                                    " WHERE " & _
                                                            "    rpbv.grp_ins_id = " & GroupInsId & _
                                                    " ORDER BY " & _
                                                            " p.pty_num  " & _
                                                            " , rpbv.ecs_bill_date " & _
                                                            " , rpbv.bil_hdr_id " & _
                                        " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(Query, con)
            daBillDetail.SelectCommand = cmd
            daBillDetail.Fill(dsBillDetail)

            For Each drBillDetail As DataRow In dsBillDetail.Tables(0).Rows
                l_BillDetail = New BillDetail
                l_BillDetail.grp_ins_id = drBillDetail("grp_ins_id").ToString
                l_BillDetail.bill_no = drBillDetail("bill_no").ToString
                l_BillDetail.bill_type = drBillDetail("bill_type").ToString
                l_BillDetail.bill_amount = String.Format("{0:n2}", drBillDetail("bill_amount"))
                l_BillDetail.bill_volume = String.Format("{0:n2}", drBillDetail("bill_volume"))

                If drBillDetail("ecs_bill_date").ToString <> "" Then
                    l_BillDetail.ecs_bill_date = Format(drBillDetail("ecs_bill_date"), "MM-dd-yyyy")
                End If

                l_BillDetail.bill_status = drBillDetail("bill_status").ToString

                If drBillDetail("period_start_dt").ToString <> "" Then
                    l_BillDetail.period_start_dt = Format(drBillDetail("period_start_dt"), "MM-dd-yyyy")
                End If

                If drBillDetail("period_end_dt").ToString <> "" Then
                    l_BillDetail.period_end_dt = Format(drBillDetail("period_end_dt"), "MM-dd-yyyy")
                End If

                l_BillDetail.cvg_typ_code = drBillDetail("cvg_typ_code").ToString
                l_BillDetail.fee_code = drBillDetail("fee_code").ToString
                l_BillDetail.pty_num = drBillDetail("pty_num").ToString
                l_BillDetail.ptyname = drBillDetail("ptyname").ToString
                l_BillDetail.RowCount = drBillDetail("BillDetailCnt").ToString
                l_BillDetail.ErrMsg = "SUCCESS"
                BillDetList.Add(l_BillDetail)
            Next
        Catch ex As Exception
            l_BillDetail = New BillDetail
            l_BillDetail.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BillDetList.Add(l_BillDetail)
        Finally
            dsBillDetail.Clear()
            daBillDetail.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return BillDetList
    End Function

    Public Class BillDetail
        Private _grp_ins_id As String
        Private _bill_no As String
        Private _bill_type As String
        Private _bill_amount As String
        Private _bill_volume As String
        Private _ecs_bill_date As String
        Private _bill_status As String
        Private _period_start_dt As String
        Private _period_end_dt As String
        Private _cvg_typ_code As String
        Private _fee_code As String
        Private _pty_num As String
        Private _ptyname As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property grp_ins_id() As String
            Get
                Return Me._grp_ins_id
            End Get
            Set(ByVal value As String)
                If Me._grp_ins_id <> value Then
                    Me._grp_ins_id = value
                End If
            End Set
        End Property
        Public Property bill_no() As String
            Get
                Return Me._bill_no
            End Get
            Set(ByVal value As String)
                If Me._bill_no <> value Then
                    Me._bill_no = value
                End If
            End Set
        End Property

        Public Property bill_type() As String
            Get
                Return Me._bill_type
            End Get
            Set(ByVal value As String)
                If Me._bill_type <> value Then
                    Me._bill_type = value
                End If
            End Set
        End Property

        Public Property bill_amount() As String
            Get
                Return Me._bill_amount
            End Get
            Set(ByVal value As String)
                If Me._bill_amount <> value Then
                    Me._bill_amount = value
                End If
            End Set
        End Property

        Public Property bill_volume() As String
            Get
                Return Me._bill_volume
            End Get
            Set(ByVal value As String)
                If Me._bill_volume <> value Then
                    Me._bill_volume = value
                End If
            End Set
        End Property

        Public Property ecs_bill_date() As String
            Get
                Return Me._ecs_bill_date
            End Get
            Set(ByVal value As String)
                If Me._ecs_bill_date <> value Then
                    Me._ecs_bill_date = value
                End If
            End Set
        End Property

        Public Property bill_status() As String
            Get
                Return Me._bill_status
            End Get
            Set(ByVal value As String)
                If Me._bill_status <> value Then
                    Me._bill_status = value
                End If
            End Set
        End Property

        Public Property period_start_dt() As String
            Get
                Return Me._period_start_dt
            End Get
            Set(ByVal value As String)
                If Me._period_start_dt <> value Then
                    Me._period_start_dt = value
                End If
            End Set
        End Property

        Public Property period_end_dt() As String
            Get
                Return Me._period_end_dt
            End Get
            Set(ByVal value As String)
                If Me._period_end_dt <> value Then
                    Me._period_end_dt = value
                End If
            End Set
        End Property

        Public Property cvg_typ_code() As String
            Get
                Return Me._cvg_typ_code
            End Get
            Set(ByVal value As String)
                If Me._cvg_typ_code <> value Then
                    Me._cvg_typ_code = value
                End If
            End Set
        End Property

        Public Property fee_code() As String
            Get
                Return Me._fee_code
            End Get
            Set(ByVal value As String)
                If Me._fee_code <> value Then
                    Me._fee_code = value
                End If
            End Set
        End Property

        Public Property pty_num() As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
                End If
            End Set
        End Property

        Public Property ptyname() As String
            Get
                Return Me._ptyname
            End Get
            Set(ByVal value As String)
                If Me._ptyname <> value Then
                    Me._ptyname = value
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

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
