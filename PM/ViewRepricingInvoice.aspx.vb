' Purpose : To View Repricing Invoice.

'  Who                When           What
''--------          -------        -------
'' Rajaganapathy P  27-Sep-18       Intial
'' 
'' Priyanka C.S.    04-Jan-2019     Changed report calling path via new webservice.
''
'' Pavithra D       29-Jan-2019     Changed destination format as xlsx instead of xls
''====================================================================================================

Imports Telerik.Web.UI
Imports System.IO
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Collections.Generic
Imports ReportsWS

Partial Class PM_ViewRepricingInvoice
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Private Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetViewRepricingInvoice(ByVal GrpId As String, ByVal From_Date As String, ByVal To_Date As String, ByVal flag As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ViewRepricingInvoice)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim ViewRepricingInvoice As New ViewRepricingInvoice
        Dim ViewRepricingInvoiceList As New System.Collections.Generic.List(Of ViewRepricingInvoice)
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String
        Dim ErrMsg As New OracleParameter
        Dim sortexpression As String
        Dim whereCond As String = ""
        Dim l_GroupID As String


        If HttpContext.Current.Session("username") Is Nothing Then
            ViewRepricingInvoice = New ViewRepricingInvoice
            ViewRepricingInvoice.ErrMsg = "Session Expired"
            ViewRepricingInvoiceList.Add(ViewRepricingInvoice)
            Return ViewRepricingInvoiceList
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)


        sortexpression = " ORDER BY " & If(sortExp = String.Empty, "INV_ID", sortExp)

        For Each expression As GridFilterExpression In filterExpression

            'If expression.ColumnUniqueName = "INVOICE_DATE" Then
            '    If expression.FieldValue <> "" Then
            '        expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
            '    End If
            'End If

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

        If l_filterExpression <> "" Then
            l_filterExpression = l_filterExpression.Replace("INVOICE_DATE", "TO_CHAR(INVOICE_DATE, 'MM-DD-YYYY')")
        End If

        If GrpId = "" Then
            l_GroupID = "0"

        Else
            l_GroupID = GrpId
        End If

        If flag = "N" Then
            whereCond = " AND ri.status <> 'CANCELLED'"
        Else
            whereCond = ""
        End If

        If GrpId <> "" Then
            If whereCond = "" Then
                whereCond = "AND g.grp_id =	" & l_GroupID
            Else
                whereCond = whereCond + " AND g.grp_id = " & l_GroupID
            End If
        End If


            Try
            con.Open()
            query = " Select * " &
                        "  FROM (  " &
                                    "  Select    q.*  " &
                                                  "  , Count(*) OVER() ViewRepRowCount   " &
                                                  "  , ROW_NUMBER() OVER ( " & sortexpression & " ) rnum " &
                                         " FROM ( " &
                            " Select " &
                                            " g.grp_num                                                                            GRP_NUM " &
                                            " ,g.name                                                                              NAME " &
                                            " ,g.grp_id					                                                           GRP_ID " &
                                            " ,ri.repr_inv_id                                                                      INV_ID " &
                                            " ,ri.inv_date                                                                         INVOICE_DATE " &
                                            " ,ri.status                                                                           INV_STATUS " &
                                            " ,ROUND( ri.total_amount, 2)                                                          INVOICE_AMOUNT " &
                                            " ,NVL( ri.writeoff_amount , 0)                                                        WRITEOFF_AMOUNT " &
                                            " ,ROUND(SUM(NVL(ari.applied_amount, 0)) ,2)                                           APPLIED_AMOUNT " &
                                            " ,ROUND((ri.total_amount - SUM(NVL(ari.applied_amount, 0)) - ri.writeoff_amount),2)   OPEN_AMOUNT " &
                                     " FROM " &
                                            " groups g " &
                                            " JOIN repricing_invoices         ri On (ri.grp_id = g.grp_id) " &
                                            " LEFT JOIN applied_repr_invoices ari On (ri.repr_inv_id = ari.repr_inv_id) " &
                                     " WHERE " &
                                              " TO_CHAR(ri.inv_date, 'MM-DD-YYYY') BETWEEN '" & From_Date & "' AND '" & To_Date & "' " &
                                               whereCond &
                                     " GROUP BY " &
                                             " g.grp_num " &
                                             " ,g.grp_id " &
                                             " ,g.name " &
                                             " ,ri.status " &
                                             " ,ri.repr_inv_id " &
                                             " ,ri.inv_date " &
                                             " ,ri.total_amount " &
                                             " ,ri.writeoff_amount " &
                                             ") q  WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                          "  ) " &
                                       " WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                ViewRepricingInvoice = New ViewRepricingInvoice
                ViewRepricingInvoice.INV_ID = dr("INV_ID").ToString()
                ViewRepricingInvoice.GRP_NUM = dr("GRP_NUM").ToString()
                ViewRepricingInvoice.NAME = dr("NAME").ToString()
                ViewRepricingInvoice.INVOICE_DATE = IIf(dr("INVOICE_DATE").ToString <> "", Format(dr("INVOICE_DATE"), "MM-dd-yyyy").ToUpper, "")
                ViewRepricingInvoice.INV_STATUS = dr("INV_STATUS").ToString()
                ViewRepricingInvoice.INVOICE_AMOUNT = String.Format("{0:n2}", dr("INVOICE_AMOUNT"))
                ViewRepricingInvoice.WRITEOFF_AMOUNT = String.Format("{0:n2}", dr("WRITEOFF_AMOUNT"))
                ViewRepricingInvoice.APPLIED_AMOUNT = String.Format("{0:n2}", dr("APPLIED_AMOUNT"))
                ViewRepricingInvoice.OPEN_AMOUNT = String.Format("{0:n2}", dr("OPEN_AMOUNT"))
                ViewRepricingInvoice.ViewRepRowCount = dr("ViewRepRowCount").ToString()
                ViewRepricingInvoice.ErrMsg = "SUCCESS"
                ViewRepricingInvoiceList.Add(ViewRepricingInvoice)
            Next

        Catch ex As Exception
            ViewRepricingInvoice = New ViewRepricingInvoice
            ViewRepricingInvoice.ErrMsg = ex.Message.Replace("""", "'")
            ViewRepricingInvoiceList.Add(ViewRepricingInvoice)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ViewRepricingInvoiceList
    End Function

    Public Class ViewRepricingInvoice
        Private _INV_ID As String
        Private _GRP_NUM As String
        Private _NAME As String
        Private _INVOICE_DATE As String
        Private _INV_STATUS As String
        Private _INVOICE_AMOUNT As String
        Private _WRITEOFF_AMOUNT As String
        Private _APPLIED_AMOUNT As String
        Private _OPEN_AMOUNT As String
        Private _ViewRepRowCount As String
        Private _ErrMsg As String

        Public Property INV_ID As String
            Get
                Return Me._INV_ID
            End Get
            Set(value As String)
                If Me._INV_ID <> value Then
                    Me._INV_ID = value
                End If
            End Set
        End Property
        Public Property GRP_NUM As String
            Get
                Return Me._GRP_NUM
            End Get
            Set(value As String)
                If Me._GRP_NUM <> value Then
                    Me._GRP_NUM = value
                End If
            End Set
        End Property
        Public Property NAME As String
            Get
                Return Me._NAME
            End Get
            Set(value As String)
                If Me._NAME <> value Then
                    Me._NAME = value
                End If
            End Set
        End Property
        Public Property INVOICE_DATE As String
            Get
                Return Me._INVOICE_DATE
            End Get
            Set(value As String)
                If Me._INVOICE_DATE <> value Then
                    Me._INVOICE_DATE = value
                End If
            End Set
        End Property
        Public Property INV_STATUS As String
            Get
                Return Me._INV_STATUS
            End Get
            Set(value As String)
                If Me._INV_STATUS <> value Then
                    Me._INV_STATUS = value
                End If
            End Set
        End Property
        Public Property INVOICE_AMOUNT As String
            Get
                Return Me._INVOICE_AMOUNT
            End Get
            Set(value As String)
                If Me._INVOICE_AMOUNT <> value Then
                    Me._INVOICE_AMOUNT = value
                End If
            End Set
        End Property
        Public Property WRITEOFF_AMOUNT As String
            Get
                Return Me._WRITEOFF_AMOUNT
            End Get
            Set(value As String)
                If Me._WRITEOFF_AMOUNT <> value Then
                    Me._WRITEOFF_AMOUNT = value
                End If
            End Set
        End Property
        Public Property APPLIED_AMOUNT As String
            Get
                Return Me._APPLIED_AMOUNT
            End Get
            Set(value As String)
                If Me._APPLIED_AMOUNT <> value Then
                    Me._APPLIED_AMOUNT = value
                End If
            End Set
        End Property
        Public Property OPEN_AMOUNT As String
            Get
                Return Me._OPEN_AMOUNT
            End Get
            Set(value As String)
                If Me._OPEN_AMOUNT <> value Then
                    Me._OPEN_AMOUNT = value
                End If
            End Set
        End Property
        Public Property ViewRepRowCount As String
            Get
                Return Me._ViewRepRowCount
            End Get
            Set(value As String)
                If Me._ViewRepRowCount <> value Then
                    Me._ViewRepRowCount = value
                End If
            End Set
        End Property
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
    End Class

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunTelerikReport(ByVal paramlist As String, ByVal destFileFormat As String, ByVal destFileName As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", destFileName, paramlist, destFileFormat)
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
