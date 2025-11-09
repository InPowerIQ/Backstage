' Purpose : To get the Group details.
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Palani. R            20-Oct-16        Added PageIndex GetReconcileGroup.
''
'' Ramsekar.K           24-Oct-16        Remove context("matchStr") if condition in GetReconsCarrier function.
''
'' Palani R             07-Nov-16        Given option for Querying option for all status in GetReconcileGroup.

Imports System.Web
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports System.IO
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Collections.Generic

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()> _
<WebService(Namespace:="http://tempuri.org/")> _
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)> _
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()> _
Public Class wsReconciliation
    Inherits System.Web.Services.WebService
    Dim l_sqlConnStr As New ConnString

    '' Added By Ramsekar.K - 15-Dec-2015 - To Bind Group in Drop Down
    <WebMethod(EnableSession:=True)> _
    Public Function GetReconsGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim OrderBy As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("billReconcile").ToString = "Y" And context("Reconcile_action").ToString = "N" Then
            whereCond = "AND EXISTS (SELECT 1 FROM carrier_premium_payments cpp WHERE cpp.grp_id = g.grp_id AND cpp.effective_date <= NVL(cpp.termination_date, cpp.effective_date))"
            OrderBy = "g.name, g.grp_num"
        ElseIf context("billReconcile").ToString = "N" And context("Reconcile_action").ToString = "Y" Then
            whereCond = "AND EXISTS (SELECT 1 FROM carrier_premium_payments cpp WHERE cpp.grp_id = g.grp_id AND cpp.effective_date <= NVL(cpp.termination_date, cpp.effective_date))"
            OrderBy = "g.grp_num"
        Else
            whereCond = "AND g.grp_id IN (SELECT grp_id FROM carrier_premium_payments)"
            OrderBy = "g.grp_num"
        End If

        'If context("billReconcile").ToString = "Y" Then
        '    whereCond = "AND EXISTS (SELECT 1 FROM carrier_premium_payments cpp WHERE cpp.grp_id = g.grp_id AND cpp.effective_date <= NVL(cpp.termination_date, cpp.effective_date))"
        '    OrderBy = "g.name, g.grp_num"
        'End If

        'If context("Reconcile_action").ToString = "Y" Then
        '    whereCond = "AND EXISTS (SELECT 1 FROM carrier_premium_payments cpp WHERE cpp.grp_id = g.grp_id AND cpp.effective_date <= NVL(cpp.termination_date, cpp.effective_date))"
        '    OrderBy = "g.grp_num"
        'Else
        '    whereCond = "AND grp_id IN (SELECT grp_id FROM carrier_premium_payments)"
        '    OrderBy = "g.grp_num"
        'End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}' ) ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " g.grp_id " & _
                             " , g.grp_num " & _
                             " , g.name " & _
                      " FROM " & _
                             " groups g " & _
                     " WHERE " & _
                            EnterKeyCond & _
                              whereCond & _
                  " ORDER BY " & _
                             OrderBy

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                con.Open()
                daStud.Fill(dtStud)

                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("err_msg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Clear()
                daStud.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function
    ''Added By Vijaya Vaishnavi.J.M   12-Sep-2016 - To Bind PlanTypeCode in Drop Down
    <WebMethod(EnableSession:=True)> _
    Public Function GetReconPlnTyp(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        ''   matchStr = context("matchStr").ToString.ToUpper & "%"

        If context("grp_id").ToString <> "" And context("pty_id").ToString <> "" Then

            query = " SELECT " & _
                        " pt.pln_typ_id " & _
                        ", pt.pln_typ_code " & _
                " FROM " & _
                        " plan_types pt " & _
                " WHERE " & _
                        " pt.pln_typ_id IN " & _
                        " (SELECT " & _
                            "pln_typ_id " & _
                        " FROM " & _
                            "  plans p " & _
                            ", plan_carriers pc" & _
                        " WHERE " & _
                            " pc.pty_id = " & context("pty_id") & _
                            " AND p.pln_id = pc.pln_id " & _
                            " AND p.grp_id = " & context("grp_id") & ") " & _
                        " ORDER BY " & _
                            " pt.pln_typ_code "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try

                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pln_typ_code").ToString()
                    itemData.Value = dtRow("pln_typ_id").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("err_msg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Clear()
                daStud.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function
    '' Added By Ramsekar.K - 15-Dec-2015 - To Bind Carrier in Drop Down
    <WebMethod(EnableSession:=True)> _
    Public Function GetReconsCarrier(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim grpId As String = ""
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("grp_id").ToString <> "" Then
            grpId = context("grp_id").ToString
        Else
            grpId = "NULL"
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" AND ( p.pty_num like '{0}' OR p.name LIKE '{0}' ) ", matchStr)

        query = " SELECT " & _
                         " p.pty_num " & _
                         " , p.name " & _
                         " , p.pty_id " & _
                " FROM " & _
                         " parties p " & _
                " WHERE " & _
                         " p.pty_id IN " & _
                         " (SELECT " & _
                                " cpp.carrier_pty_id " & _
                          " FROM " & _
                                " carrier_premium_payments cpp " & _
                          " WHERE " & _
                                " cpp.grp_id = NVL(" & grpId & ",cpp.grp_id)) " & _
                                EnterKeyCond & _
                          " ORDER BY " & _
                                " p.pty_num "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daStud As New OracleDataAdapter(cmd)
        Dim dtStud As New DataTable()

        Try

            con.Open()
            daStud.Fill(dtStud)
            For Each dtRow As DataRow In dtStud.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("pty_num").ToString()
                itemData.Value = dtRow("pty_id").ToString()
                itemData.Attributes("name") = dtRow("name").ToString()
                itemData.Attributes("ptynum") = dtRow("pty_num").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("err_msg") = ex.Message.ToString.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtStud.Clear()
            daStud.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    'Added by Palani on 16-Dec-15 - To bind the group in Grid
    'Added by Palani on 07-Nov-16 - Given option for Querying option for all status
    <WebMethod(EnableSession:=True)> _
    Public Function GetReconcileGroup(ByVal rcbAllStatus As String, ByVal pageIndex As String, ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ReconGroup)
        Dim conGrp As New OracleConnection
        Dim cmdGrp As New OracleCommand
        Dim daGrp As New OracleDataAdapter
        Dim dsGrp As New DataSet()
        Dim GrpList As New System.Collections.Generic.List(Of ReconGroup)
        Dim Group As New ReconGroup
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim whereCond As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            Group = New ReconGroup
            Group.ErrMsg = "Session Expired"
            GrpList.Add(Group)
            Return GrpList
        End If

        conGrp.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next
        '' Added by Palani R for Querying option
        If rcbAllStatus = "All" Then
            whereCond = " brh.status IN ('NEW', 'RECONCILED')"
        Else
            whereCond = "  brh.status = '" & rcbAllStatus & "'"
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY Name, Carrier, ecs_bill_date"
        End If

        fromRecNo = (pageIndex * 50) + 1
        toRecNo = fromRecNo + 49

        Try
            conGrp.Open()
            query = "SELECT * FROM ( " & _
                                        " SELECT " & _
                                                " q.* " & _
                                                " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " & _
                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                        " FROM ( " & _
                                                " SELECT " & _
                                                         " brh.bil_rec_hdr_id                               BillRecHdrID" & _
                                                         " , grp.grp_id                                     GrpID" & _
                                                         " , grp.name                                       Name" & _
                                                         " , TO_CHAR(brh.ecs_bill_date, 'mm-dd-yyyy')       ECSBillDate" & _
                                                         " , brh.ecs_bill_date " & _
                                                         " , brh.status                                     Status" & _
                                                         " , DECODE(audit_flag, 'Y','AUDITED','U/A')        AuditFlag" & _
                                                         " , TO_CHAR(brh.carrier_bill_date, 'mm-dd-yyyy')   CarBillDate" & _
                                                         " , brh.carrier_bill_num                           CarBillNum" & _
                                                         " , brh.carrier_billed_amt                         CarBillAmt" & _
                                                         " , grp.grp_num                                    GrpNum" & _
                                                         " , pty.pty_num                                    Carrier " & _
                                                         " , brh.carrier_pty_id                             CarPtyID" & _
                                                         " , brh.add_id                                     AddID" & _
                                                " FROM " & _
                                                        " bill_reconciliation_hdrs brh " & _
                                                        " JOIN groups grp ON (grp.grp_id = brh.grp_id) " & _
                                                        " JOIN parties pty ON (pty.pty_id = brh.carrier_pty_id)" & _
                                                " WHERE " & _
                                                        whereCond & _
                                                        l_sortExpressions & _
                                            " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                                " )  WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdGrp = New OracleCommand(query, conGrp)
            daGrp.SelectCommand = cmdGrp
            daGrp.Fill(dsGrp)

            query = "SELECT COUNT(*) FROM ( " & _
                                      " SELECT " & _
                                              " q.* " & _
                                      " FROM ( " & _
                                              " SELECT " & _
                                                       " brh.bil_rec_hdr_id                               BillRecHdrID" & _
                                                       " , grp.grp_id                                     GrpID" & _
                                                       " , grp.name                                       Name" & _
                                                       " , TO_CHAR(brh.ecs_bill_date, 'mm-dd-yyyy')       ECSBillDate" & _
                                                       " , brh.ecs_bill_date " & _
                                                       " , brh.status                                     Status" & _
                                                       " , DECODE(audit_flag, 'Y','AUDITED','U/A')        AuditFlag" & _
                                                       " , TO_CHAR(brh.carrier_bill_date, 'mm-dd-yyyy')   CarBillDate" & _
                                                       " , brh.carrier_bill_num                           CarBillNum" & _
                                                       " , brh.carrier_billed_amt                         CarBillAmt" & _
                                                       " , grp.grp_num                                    GrpNum" & _
                                                       " , pty.pty_num                                    Carrier " & _
                                                       " , brh.carrier_pty_id                             CarPtyID" & _
                                                       " , brh.add_id                                     AddID" & _
                                              " FROM " & _
                                                      " bill_reconciliation_hdrs brh " & _
                                                      " JOIN groups grp ON (grp.grp_id = brh.grp_id) " & _
                                                      " JOIN parties pty ON (pty.pty_id = brh.carrier_pty_id)" & _
                                              " WHERE " & _
                                                      whereCond & _
                                          " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                              " )  "
            cmdGrp = New OracleCommand(query, conGrp)
            Dim GrpCount As Integer = cmdGrp.ExecuteScalar

            For Each drGrp As DataRow In dsGrp.Tables(0).Rows
                Group = New ReconGroup
                Group.GrpNum = drGrp("GrpNum").ToString
                Group.Name = drGrp("Name").ToString
                Group.GrpID = drGrp("GrpID").ToString
                Group.ECSBillDate = drGrp("ECSBillDate").ToString
                Group.BillRecHdrID = drGrp("BillRecHdrID").ToString
                Group.Status = drGrp("Status").ToString
                Group.AuditFlag = drGrp("AuditFlag").ToString
                Group.CarBillDate = drGrp("CarBillDate").ToString
                Group.CarBillNum = drGrp("CarBillNum").ToString
                Group.CarBillAmt = drGrp("CarBillAmt").ToString
                Group.Carrier = drGrp("Carrier").ToString
                Group.CarPtyID = drGrp("CarPtyID").ToString
                Group.AddID = drGrp("AddID").ToString
                Group.RowCount = GrpCount
                Group.ErrMsg = "SUCCESS"
                GrpList.Add(Group)
            Next
        Catch ex As Exception
            Group = New ReconGroup
            Group.ErrMsg = "Problem in retrieving Group List. Please contact Administrator"
            GrpList.Add(Group)
        Finally
            dsGrp.Clear()
            daGrp.Dispose()
            cmdGrp.Dispose()
            conGrp.Close()
        End Try

        Return GrpList

    End Function

    <WebMethod()> _
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)

        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.DoesNotContain
                filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.StartsWith
                filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.EndsWith
                filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                Else
                    filterExpressionVal = ""
                End If
                Exit Select
            Case GridKnownFunction.NotEqualTo
                filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.GreaterThan
                filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.LessThan
                filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.GreaterThanOrEqualTo
                filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.LessThanOrEqualTo
                filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.Between
                strExpression = expression.FieldValue.Split(" ")
                filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                Exit Select
            Case GridKnownFunction.NotBetween
                strExpression = expression.FieldValue.Split(" ")
                filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                Exit Select
            Case GridKnownFunction.IsEmpty
                filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.NotIsEmpty
                filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.IsNull
                filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                Exit Select
            Case GridKnownFunction.NotIsNull
                filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                Exit Select
        End Select

        Return New String(filterExpressionVal)
    End Function

    Public Class ReconGroup
        Private _GrpNum As String
        Private _ECSBillDate As String
        Private _Name As String
        Private _GrpID As String
        Private _BillRecHdrID As String
        Private _Status As String
        Private _AuditFlag As String
        Private _CarBillDate As String
        Private _CarBillNum As String
        Private _CarBillAmt As String
        Private _Carrier As String
        Private _CarPtyID As String
        Private _AddID As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property GrpNum() As String
            Get
                Return Me._GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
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

        Public Property ECSBillDate() As String
            Get
                Return Me._ECSBillDate
            End Get
            Set(ByVal value As String)
                If Me._ECSBillDate <> value Then
                    Me._ECSBillDate = value
                End If
            End Set
        End Property

        Public Property GrpID() As String
            Get
                Return Me._GrpID
            End Get
            Set(ByVal value As String)
                If Me._GrpID <> value Then
                    Me._GrpID = value
                End If
            End Set
        End Property

        Public Property BillRecHdrID() As String
            Get
                Return Me._BillRecHdrID
            End Get
            Set(ByVal value As String)
                If Me._BillRecHdrID <> value Then
                    Me._BillRecHdrID = value
                End If
            End Set
        End Property

        Public Property Status() As String
            Get
                Return Me._Status
            End Get
            Set(ByVal value As String)
                If Me._Status <> value Then
                    Me._Status = value
                End If
            End Set
        End Property

        Public Property AuditFlag() As String
            Get
                Return Me._AuditFlag
            End Get
            Set(ByVal value As String)
                If Me._AuditFlag <> value Then
                    Me._AuditFlag = value
                End If
            End Set
        End Property

        Public Property CarBillDate() As String
            Get
                Return Me._CarBillDate
            End Get
            Set(ByVal value As String)
                If Me._CarBillDate <> value Then
                    Me._CarBillDate = value
                End If
            End Set
        End Property

        Public Property CarBillNum() As String
            Get
                Return Me._CarBillNum
            End Get
            Set(ByVal value As String)
                If Me._CarBillNum <> value Then
                    Me._CarBillNum = value
                End If
            End Set
        End Property

        Public Property CarBillAmt() As String
            Get
                Return Me._CarBillAmt
            End Get
            Set(ByVal value As String)
                If Me._CarBillAmt <> value Then
                    Me._CarBillAmt = value
                End If
            End Set
        End Property

        Public Property Carrier() As String
            Get
                Return Me._Carrier
            End Get
            Set(ByVal value As String)
                If Me._Carrier <> value Then
                    Me._Carrier = value
                End If
            End Set
        End Property

        Public Property CarPtyID() As String
            Get
                Return Me._CarPtyID
            End Get
            Set(ByVal value As String)
                If Me._CarPtyID <> value Then
                    Me._CarPtyID = value
                End If
            End Set
        End Property

        Public Property AddID() As String
            Get
                Return Me._AddID
            End Get
            Set(ByVal value As String)
                If Me._AddID <> value Then
                    Me._AddID = value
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

    '' Added by Yogesh
    <WebMethod(EnableSession:=True)> _
    Public Function GetReconParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""
        Dim whereCond As String = ""


        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            query = " SELECT " &
                                    "  p.name  " & _
                                   " , p.pty_id   " & _
                                    " , p.pty_num " & _
                                " FROM  " & _
                                        " parties                  p  " & _
                                " WHERE " & _
                                        String.Format(" EXISTS ( " & _
                                                " SELECT " & _
                                                    " 1 " & _
                                                " FROM " & _
                                                    " party_usages              pu " & _
                                                    " JOIN party_types          pt            ON         ( pt.pty_typ_id = pu.pty_typ_id ) " & _
                                                " WHERE " & _
                                                    " pu.pty_id = p.pty_id " & _
                                                    " AND pt.pty_typ_code = 'CAR' " & _
                                            " ) " & _
                                            " AND ( " & _
                                                " p.pty_num like '{0}' " & _
                                                " OR p.name like '{0}' " & _
                                        " ) ", matchStr)


            Dim l_sqlConnStr As New ConnString
            Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daParty As New OracleDataAdapter(cmd)
            Dim dtParty As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daParty.Fill(dtParty)

                If endOffset > dtParty.Rows.Count Then
                    endOffset = dtParty.Rows.Count
                End If

                If endOffset = dtParty.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()

                    itemData.Text = dtParty.Rows(DataItem)("pty_num").ToString()
                    itemData.Value = dtParty.Rows(DataItem)("pty_id").ToString()
                    itemData.Attributes.Add("name", dtParty.Rows(DataItem)("name").ToString())
                    result.Add(itemData)
                Next


                comboData.Items = result.ToArray()

            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtParty.Dispose()
                daParty.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    'Added by Prem on 12-29-2015
    'Change Date Format (MM-dd-yyyy) - Ramsekar.K 11-04-2016
    <WebMethod(EnableSession:=True)> _
    Public Function GetExportBatch(ByVal sortExpression As String, ByVal filterExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ExportBatchList)
        Dim l_oracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_oracleConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim expBatchList As New System.Collections.Generic.List(Of ExportBatchList)
        Dim l_expBatchList As New ExportBatchList
        Dim daExpBatList As New OracleDataAdapter
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim dsExpBatList As New DataSet()
        Dim l_sortExpressions As String = ""

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + "AND" + filterExpressionVal.ToUpper
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = " WHERE 1=1 " + l_filterExpression
        End If

        If sortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpressions = " ORDER BY CHK_BAT_ID DESC "
        End If

        Try
            con.Open()

            query = " SELECT * FROM ( " & _
                        " SELECT " & _
                            " TO_CHAR(cb.CREATION_DATE, 'MM-dd-yyyy') CREATION_DATE " & _
                            " ,cb.BATCH_NAME    BATCH_NAME " & _
                            " ,cb.CHK_BAT_ID    CHK_BAT_ID " & _
                            " ,cs.CHK_BAT_STATUS " & _
                       " FROM " & _
                            " check_batches cb " & _
                            " Join check_batch_status cs ON (cs.chk_bat_status_id = cb.chk_bat_status_id) " & _
                            " Join check_batch_types ct ON (ct.chk_bat_typ_id = cb.chk_bat_typ_id) " & _
                      " WHERE " & _
                            "cb.RECIPIENT_TYPE ='CARRIER' AND ct.CHK_BAT_TYP_CODE ='CARR_PAY' AND cs.CHK_BAT_STATUS IN ('PROCESSED') " & _
                    " ) " & _
                    l_filterExpression.Replace("[", "").Replace("]", "") & _
                    l_sortExpressions

            cmd = New OracleCommand(query, con)
            daExpBatList.SelectCommand = cmd
            daExpBatList.Fill(dsExpBatList)

            For Each row In dsExpBatList.Tables(0).Rows
                l_expBatchList = New ExportBatchList
                l_expBatchList.CHK_BAT_ID = row("CHK_BAT_ID").ToString
                l_expBatchList.CREATION_DATE = row("CREATION_DATE").ToString
                l_expBatchList.BATCH_NAME = row("BATCH_NAME").ToString
                l_expBatchList.CHK_BAT_STATUS = row("CHK_BAT_STATUS").ToString
                l_expBatchList.ErrMsg = "SUCCESS"
                l_expBatchList.RowCount = dsExpBatList.Tables(0).Rows.Count
                expBatchList.Add(l_expBatchList)
            Next


        Catch ex As Exception
            l_expBatchList = New ExportBatchList
            l_expBatchList.ErrMsg = ex.Message.ToString.Replace("""", "'")
            expBatchList.Add(l_expBatchList)

        Finally
            cmd.Dispose()
            daExpBatList.Dispose()
            dsExpBatList.Clear()
            con.Close()
        End Try

        Return expBatchList
    End Function


    'Added by Prem on 29-12-2015
    Public Class ExportBatchList
        Private _CHK_BAT_ID As Int32
        Private _CREATION_DATE As String
        Private _BATCH_NAME As String
        Private _CHK_BAT_STATUS As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property BATCH_NAME As String
            Get
                Return Me._BATCH_NAME
            End Get
            Set(ByVal value As String)
                If Me._BATCH_NAME <> value Then
                    Me._BATCH_NAME = value
                End If
            End Set
        End Property

        Public Property CREATION_DATE As String
            Get
                Return Me._CREATION_DATE
            End Get
            Set(ByVal value As String)
                If Me._CREATION_DATE <> value Then
                    Me._CREATION_DATE = value
                End If
            End Set
        End Property

        Public Property CHK_BAT_ID As Int32

            Get
                Return Me._CHK_BAT_ID
            End Get
            Set(ByVal value As Int32)
                If Me._CHK_BAT_ID <> value Then
                    Me._CHK_BAT_ID = value
                End If
            End Set
        End Property
        Public Property CHK_BAT_STATUS As String

            Get
                Return Me._CHK_BAT_STATUS
            End Get
            Set(ByVal value As String)
                If Me._CHK_BAT_STATUS <> value Then
                    Me._CHK_BAT_STATUS = value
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

    'Added by Saranya on 24-Dec-15 - To get Groups
    <WebMethod(EnableSession:=True)> _
    Public Function GetReconsReceiptGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim ECSBillDate As String
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        ECSBillDate = context("ReconciliationReceivedDetails").ToString

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}' ) ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " g.grp_id " & _
                             " , g.grp_num " & _
                             " , g.name " & _
                      " FROM " & _
                             " groups g " & _
                      " WHERE " & _
                            EnterKeyCond & _
                               " AND g.grp_id  IN (" & _
                                            " SELECT  " & _
                                                         " cpp.grp_id  " & _
                                           " FROM  " & _
                                                      " carrier_premium_payments cpp " & _
                                           " WHERE " & _
                                                      " '" & ECSBillDate & "'  BETWEEN cpp.effective_date AND NVL(cpp.termination_date, '" & ECSBillDate & "') " & _
                                           "  ) " &
                      " ORDER BY " & _
                                 " g.grp_num "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try

                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Clear()
                daStud.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function
    'Added by Saranya on 24-Dec-15 - To get Carriers
    <WebMethod(EnableSession:=True)> _
    Public Function GetReconsReceiptCarrier(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim grpId As String = ""
        Dim carECSBillDate As String
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        carECSBillDate = context("ReconciliationReceivedDetails").ToString

        If context("grp_id").ToString <> "" Then
            grpId = context("grp_id").ToString
        Else
            grpId = "NULL"
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( p.pty_num like '{0}' OR p.name LIKE '{0}' ) ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " p.pty_num " & _
                             " , p.name " & _
                             " , p.pty_id " & _
                    " FROM " & _
                             " parties p " & _
                    " WHERE " & _
                             EnterKeyCond &
                             " AND EXISTS " & _
                             " ( " & _
                                    " SELECT " & _
                                            " 1 " & _
                                    " FROM " & _
                                            " carrier_premium_payments cpp " & _
                                    " WHERE " & _
                                            " cpp.carrier_pty_id = p.pty_id " & _
                                            " AND cpp.grp_id = NVL (" & grpId & ", cpp.grp_id) " & _
                                            " AND '" & carECSBillDate & "'  BETWEEN cpp.effective_date AND NVL(cpp.termination_date, '" & carECSBillDate & "') " & _
                             " ) " & _
                    " ORDER BY " & _
                             " p.pty_num "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try

                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pty_num").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("ptynum") = dtRow("pty_num").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("err_msg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Clear()
                daStud.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function
End Class