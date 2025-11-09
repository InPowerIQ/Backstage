'=====================================================================================
'' Purpose : To View Fund Allocation Transactions.
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Karthik              19-Oct-2015          Initial
'' 
''  Karthik              04-Nov-2015          Removed case-sensitivity in grid filter.
''
''  Karthik              01-Jul-2016          Revisit.
''
''  Sowndarya AN         25-Aug-2017          Initial-Client Side Conversion
'' , Krishnamoorthy  
''      
''  Sruthi V             08-Jan-2020          Changed Report path calling via new web service in rbReport for BillFundAllocationsReport
'=======================================================================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.IO
Imports System.Data
Imports System.Web.Services.Protocols
Imports System.Collections.Generic
Imports System.Web.Services
Imports ReportsWS

Partial Class Account_ViewFundAllocationTrnsNew
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        TryCast(ucBillHeadersView.FindControl("lblQryBills"), Label).Text = "Bills"
        TryCast(ucBillHeadersView.FindControl("rbReport"), RadButton).OnClientClicking = "rbReport_OnClientClicking"
        TryCast(ucBillHeadersView.FindControl("rbReport"), RadButton).AutoPostBack = False
        TryCast(ucBillHeadersView.FindControl("rbReport"), RadButton).Visible = True
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBillDetails(ByVal bil_hdr_id As String, ByVal sortExp As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of BillDetails)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim BillDetails As New BillDetails
        Dim query As String = String.Empty
        Dim BillDetailsList As New System.Collections.Generic.List(Of BillDetails)
        Dim sortexpression As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            BillDetails = New BillDetails
            BillDetails.ErrMsg = "Session Expired"
            BillDetailsList.Add(BillDetails)
            Return BillDetailsList
        End If

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        sortexpression = "ORDER BY " & If(sortExp = String.Empty, "FEE_CODE", sortExp) & ", bil_dtl_id"

        Try
            con.Open()
            query = " SELECT " & _
                        " q.* " & _
                    " FROM ( " & _
                         "SELECT" & _
                                       "   p.pln_num           PLN_NUM " & _
                                       " , ft.fee_code         FEE_CODE " & _
                                       " , pa.name             NAME " & _
                                       " , pa.first_name       FIRST_NAME " & _
                                       " , bd.bil_amt          BIL_AMT  " & _
                                       " , bd.bil_dtl_id       bil_dtl_id " & _
                        "FROM " & _
                                    " bill_details  bd " & _
                                    " JOIN fee_types ft ON(ft.fee_typ_id=bd.fee_typ_id) " & _
                                    " JOIN plans p ON(p.pln_id=bd.pln_id) " & _
                                    " JOIN plan_participant_coverages ppc ON(ppc.prt_cvg_id=bd.prt_cvg_id) " & _
                                    " JOIN plan_participants pp ON(pp.pln_prt_id=ppc.pln_prt_id) " & _
                                    " JOIN parties pa ON(pa.pty_id=pp.pty_id) " & _
                        " WHERE " & _
                                         " bd.bil_hdr_id = " & bil_hdr_id & _
                                         " AND bd.bil_receivable_flag='Y' " & _
                        " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & sortexpression


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                BillDetails = New BillDetails
                BillDetails.PLN_NUM = dr("PLN_NUM").ToString()
                BillDetails.FEE_CODE = dr("FEE_CODE").ToString()
                BillDetails.NAME = dr("NAME").ToString()
                BillDetails.FIRST_NAME = dr("FIRST_NAME").ToString()
                BillDetails.BIL_AMT = String.Format("{0:n2}", dr("BIL_AMT"))
                BillDetails.bil_dtl_id = dr("bil_dtl_id").ToString()

                BillDetails.ErrMsg = "SUCCESS"
                BillDetailsList.Add(BillDetails)
            Next

        Catch ex As Exception
            BillDetails = New BillDetails
            BillDetails.ErrMsg = ex.Message.Replace("""", "'")
            BillDetailsList.Add(BillDetails)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return BillDetailsList
    End Function

    Public Class BillDetails
        Private _ErrMsg As String
        Private _bil_dtl_id As String
        Private _PLN_NUM As String
        Private _FEE_CODE As String
        Private _NAME As String
        Private _FIRST_NAME As String
        Private _BIL_AMT As String
        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

        Public Property bil_dtl_id As String
            Get
                Return Me._bil_dtl_id
            End Get
            Set(ByVal value As String)
                If Me._bil_dtl_id <> value Then
                    Me._bil_dtl_id = value
                End If
            End Set
        End Property

        Public Property PLN_NUM As String
            Get
                Return Me._PLN_NUM
            End Get
            Set(ByVal value As String)
                If Me._PLN_NUM <> value Then
                    Me._PLN_NUM = value
                End If
            End Set
        End Property

        Public Property FEE_CODE As String
            Get
                Return Me._FEE_CODE
            End Get
            Set(ByVal value As String)
                If Me._FEE_CODE <> value Then
                    Me._FEE_CODE = value
                End If
            End Set
        End Property

        Public Property NAME As String
            Get
                Return Me._NAME
            End Get
            Set(ByVal value As String)
                If Me._NAME <> value Then
                    Me._NAME = value
                End If
            End Set
        End Property

        Public Property FIRST_NAME As String
            Get
                Return Me._FIRST_NAME
            End Get
            Set(ByVal value As String)
                If Me._FIRST_NAME <> value Then
                    Me._FIRST_NAME = value
                End If
            End Set
        End Property

        Public Property BIL_AMT As String
            Get
                Return Me._BIL_AMT
            End Get
            Set(ByVal value As String)
                If Me._BIL_AMT <> value Then
                    Me._BIL_AMT = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFundAlloc(ByVal bil_dtl_id As String, ByVal sortExp As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of FundAlloc)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim FundAlloc As New FundAlloc
        Dim query As String = String.Empty
        Dim FundAllocList As New System.Collections.Generic.List(Of FundAlloc)
        Dim sortexpression As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            FundAlloc = New FundAlloc
            FundAlloc.ErrMsg = "Session Expired"
            FundAllocList.Add(FundAlloc)
            Return FundAllocList
        End If

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        sortexpression = "ORDER BY " & If(sortExp = String.Empty, "PTY_NUM", sortExp)

        Try
            con.Open()
            query = " SELECT " & _
                        " q.* " & _
                    " FROM ( " & _
                         "SELECT" & _
                                       "  p.pty_num            PTY_NUM " & _
                                       " , ia.gl_account       GL_ACCOUNT " & _
                                       " , fat.percentage      PERCENTAGE " & _
                                       " , fat.fnd_trn_id      fnd_trn_id " & _
                                       " , round(fat.fnd_trn_amt, 2)     FND_TRN_AMT " & _
                        "FROM " & _
                                    " fund_allocation_trns  fat " & _
                                    " JOIN interface_accounts ia ON(ia.int_acc_id=fat.int_acc_id) " & _
                                    " JOIN bill_details bd ON(bd.bil_dtl_id=fat.bil_dtl_id) " & _
                                    " JOIN parties p ON(p.pty_id=fat.pty_id) " & _
                        " WHERE " & _
                                         " bd.bil_dtl_id = " & bil_dtl_id & _
                        " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & sortexpression


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                FundAlloc = New FundAlloc
                FundAlloc.PTY_NUM = dr("PTY_NUM").ToString()
                FundAlloc.GL_ACCOUNT = dr("GL_ACCOUNT").ToString()
                FundAlloc.FND_TRN_AMT = dr("FND_TRN_AMT")
                FundAlloc.PERCENTAGE = String.Format("{0:n2}", dr("PERCENTAGE"))
                FundAlloc.fnd_trn_id = dr("fnd_trn_id").ToString()

                FundAlloc.ErrMsg = "SUCCESS"
                FundAllocList.Add(FundAlloc)
            Next

        Catch ex As Exception
            FundAlloc = New FundAlloc
            FundAlloc.ErrMsg = ex.Message.Replace("""", "'")
            FundAllocList.Add(FundAlloc)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return FundAllocList
    End Function

    Public Class FundAlloc
        Private _ErrMsg As String
        Private _fnd_trn_id As String
        Private _PTY_NUM As String
        Private _GL_ACCOUNT As String
        Private _FND_TRN_AMT As String
        Private _PERCENTAGE As String
        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

        Public Property fnd_trn_id As String
            Get
                Return Me._fnd_trn_id
            End Get
            Set(ByVal value As String)
                If Me._fnd_trn_id <> value Then
                    Me._fnd_trn_id = value
                End If
            End Set
        End Property

        Public Property PTY_NUM As String
            Get
                Return Me._PTY_NUM
            End Get
            Set(ByVal value As String)
                If Me._PTY_NUM <> value Then
                    Me._PTY_NUM = value
                End If
            End Set
        End Property

        Public Property GL_ACCOUNT As String
            Get
                Return Me._GL_ACCOUNT
            End Get
            Set(ByVal value As String)
                If Me._GL_ACCOUNT <> value Then
                    Me._GL_ACCOUNT = value
                End If
            End Set
        End Property

        Public Property FND_TRN_AMT As String
            Get
                Return Me._FND_TRN_AMT
            End Get
            Set(ByVal value As String)
                If Me._FND_TRN_AMT <> value Then
                    Me._FND_TRN_AMT = value
                End If
            End Set
        End Property

        Public Property PERCENTAGE As String
            Get
                Return Me._PERCENTAGE
            End Get
            Set(ByVal value As String)
                If Me._PERCENTAGE <> value Then
                    Me._PERCENTAGE = value
                End If
            End Set
        End Property
    End Class

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfReportName.Value)
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunViewFundAllocationTrnsNewReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "BillFundAllocations", param, "PDF")
        Return OutFileName
    End Function
End Class
