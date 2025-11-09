'================================================================================================================================
' Modification History
'-----------------------------------------------------------------------------------------------------------------------------------
'   Who                      When               What
'' --------                  -------            -------
'' Anuranjana A              26-Jul-2019        Modified 'AND' Condition in  the function GetPayGroups.
'' Vignesh AB                25-Jul-2022        Made changes in JOIN conditions of GetPayGroups, GetPayGrpList functions.
''---------------------------------------------------------------------------------------------------------------------------------
Imports System.Web
Imports Microsoft.VisualBasic
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports Telerik.Web.UI
Imports System.Data
Imports System.Linq
Imports System.Data.OracleClient
Imports System.Collections.Generic
Imports System.IO


' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()> _
<WebService(Namespace:="http://tempuri.org/")> _
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)> _
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()> _
Public Class wsPayroll
    Inherits System.Web.Services.WebService
    Dim l_sqlConnStr As New ConnString
    <WebMethod(EnableSession:=True)> _
    Public Function HelloWorld() As String
        Return "Hello World"
    End Function

    '' Added by Revathi on 23-Mar-15
    <WebMethod(EnableSession:=True)>
    Public Function GetMasterTaxCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim wherecond As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"
        wherecond = String.Format(" UPPER(mtc.tax_code) LIKE '{0}' OR UPPER(mtc.description) LIKE '{0}'  OR UPPER(mtc.short_desc) LIKE '{0}' ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " mtc.master_tax_id" & _
                             " ,mtc.tax_code " & _
                             " ,mtc.short_desc " & _
                             " ,mtc.description " & _
                      " FROM " & _
                             " master_tax_codes mtc " & _
                     " WHERE " & _
                             wherecond &
                  " ORDER BY " & _
                             " mtc.tax_code "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daMasterTaxCode As New OracleDataAdapter(cmd)
            Dim dtMasterTaxCode As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                Dim itemsPerRequest As Integer = 15
                daMasterTaxCode.Fill(dtMasterTaxCode)
                For Each dtRow As DataRow In dtMasterTaxCode.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("master_tax_id").ToString()
                    itemData.Text = dtRow("tax_code").ToString()
                    itemData.Attributes("master_tax_id") = dtRow("master_tax_id").ToString()
                    itemData.Attributes("tax_code") = dtRow("tax_code").ToString()
                    itemData.Attributes("short_desc") = dtRow("short_desc").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtMasterTaxCode.Dispose()
                daMasterTaxCode.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function
    '' Added by Revathi on 15-Apr-15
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

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                filterExpressionVal = filterExpressionVal.Replace("BATCH_DATE =", "TO_CHAR(BATCH_DATE, 'MM-DD-YYYY') =").Replace("EXPORT_DATE =", "TO_CHAR(EXPORT_DATE, 'MM-DD-YYYY') =")
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "BATCH_NAME", sortExpression)

        Try
            con.Open()
            query = " SELECT " & _
                            " mt_exp_bch_id" & _
                            " ,TO_CHAR(BATCH_DATE, 'MM-DD-YYYY') BATCH_DATE" & _
                            " ,BATCH_NAME " & _
                            " ,TO_CHAR(EXPORT_DATE, 'MM-DD-YYYY') EXPORT_DATE" & _
                            " ,FILENAME_WO_EXT " & _
                    " FROM " & _
                            " master_tax_export_batches " & _
                                 " WHERE 1 = 1 " & l_filterExpression


            cmd = New OracleCommand(query, con)
            daExpBatList.SelectCommand = cmd
            daExpBatList.Fill(dsExpBatList)

            For Each row In dsExpBatList.Tables(0).Rows
                l_expBatchList = New ExportBatchList
                l_expBatchList.MT_EXP_BCH_ID = row("MT_EXP_BCH_ID").ToString
                l_expBatchList.BATCH_DATE = row("BATCH_DATE").ToString
                l_expBatchList.BATCH_NAME = row("BATCH_NAME").ToString
                l_expBatchList.EXPORT_DATE = row("EXPORT_DATE").ToString
                l_expBatchList.FILENAME_WO_EXT = row("FILENAME_WO_EXT").ToString
                l_expBatchList.ErrMsg = "SUCCESS"
                expBatchList.Add(l_expBatchList)
            Next
        Catch ex As Exception
            expBatchList.Clear()
            l_expBatchList = New ExportBatchList
            l_expBatchList.ErrMsg = "Problem in retrieving Batches. Please contact Administrator."
            expBatchList.Add(l_expBatchList)
        Finally
            cmd.Dispose()
            daExpBatList.Dispose()
            dsExpBatList.Clear()
            con.Close()
        End Try

        Return expBatchList
    End Function
    Public Class ExportBatchList
        Private _MT_EXP_BCH_ID As Int32
        Private _BATCH_DATE As String
        Private _BATCH_NAME As String
        Private _EXPORT_DATE As String
        Private _FILENAME_WO_EXT As String
        Private _errMsg As String

        Public Property BATCH_DATE As String
            Get
                Return Me._BATCH_DATE
            End Get
            Set(ByVal value As String)
                If Me._BATCH_DATE <> value Then
                    Me._BATCH_DATE = value
                End If
            End Set
        End Property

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

        Public Property EXPORT_DATE As String
            Get
                Return Me._EXPORT_DATE
            End Get
            Set(ByVal value As String)
                If Me._EXPORT_DATE <> value Then
                    Me._EXPORT_DATE = value
                End If
            End Set
        End Property

        Public Property MT_EXP_BCH_ID As Int32

            Get
                Return Me._MT_EXP_BCH_ID
            End Get
            Set(ByVal value As Int32)
                If Me._MT_EXP_BCH_ID <> value Then
                    Me._MT_EXP_BCH_ID = value
                End If
            End Set
        End Property
        Public Property FILENAME_WO_EXT As String

            Get
                Return Me._FILENAME_WO_EXT
            End Get
            Set(ByVal value As String)
                If Me._FILENAME_WO_EXT <> value Then
                    Me._FILENAME_WO_EXT = value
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
    <WebMethod()> _
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        If fieldName = "BATCH_NAME" Then
            fieldName = "UPPER(BATCH_NAME)"
        End If

        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim DateVal As String = ""
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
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
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.NotEqualTo
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.GreaterThan
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.LessThan
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.GreaterThanOrEqualTo
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.LessThanOrEqualTo
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.Between
                strExpression = expression.FieldValue.Split(" ")
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                End If
                Exit Select
            Case GridKnownFunction.NotBetween
                strExpression = expression.FieldValue.Split(" ")
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                End If
                Exit Select
            Case GridKnownFunction.IsEmpty
                filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.NotIsEmpty
                filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.IsNull
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                End If
                Exit Select
            Case GridKnownFunction.NotIsNull
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                End If
                Exit Select
        End Select

        Return New String(filterExpressionVal)
    End Function

    '' Added by Palani on 04-Jun-15
    '' Added by Uma on 19-Nov-2015 - Added PayCliIn for PayrollClientInfo
    <WebMethod(EnableSession:=True)> _
    Public Function GetPayGrpList(ByVal sortExpressions As String, ByVal PayCliIn As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression), ByVal pageIndex As String, ByVal pageSize As Int16) As System.Collections.Generic.IList(Of PayGroup)
        Dim conPayGrp As New OracleConnection
        Dim cmdPayGrp As New OracleCommand
        Dim daPayGrp As New OracleDataAdapter
        Dim dsPayGrp As New DataSet()
        Dim payGrpList As New System.Collections.Generic.List(Of PayGroup)
        Dim payGroup As New PayGroup
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim whereCondition As String = ""
        Dim fromRecNo, toRecNo As Integer

        If PayCliIn = "Y" Then
            whereCondition = String.Format(" AND ( '" & Session("UserName") & "' IN ('TLBICHLER', 'YourRepName', 'ECS') OR g.grp_id NOT IN (SELECT grp_id FROM view_rules ))")
        ElseIf PayCliIn = "N" Then
            whereCondition = " AND 1=1"

        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY name,GrpNum "
        End If

        Try
            conPayGrp.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            conPayGrp.Open()

            query = "SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                        " , Count(*) OVER() PayClientCnt" &
                                                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                                                                 " SELECT" &
                                                                                                " cpi.client_pay_info_id " &
                                                                                                ", g.grp_id " &
                                                                                                ", NVL(cpi.legal_name,g.name)    legalName " &
                                                                                                ", cpi.hold_client_payroll_gen_req   Hold " &
                                                                                                ", g.grp_num         GrpNum " &
                                                                                                ", g.name " &
                                                                                " FROM " &
                                                                                                "groups g " &
                                                                                                "LEFT JOIN client_payroll_info cpi ON (g.grp_id = cpi.grp_id)  " &
                                                                               " WHERE " &
                                                                                        "g.corporate_flag = 'Y' " &
                                                                                        whereCondition &
                                                                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdPayGrp = New OracleCommand(query, conPayGrp)
            daPayGrp.SelectCommand = cmdPayGrp
            daPayGrp.Fill(dsPayGrp)

            For Each drPayGrp As DataRow In dsPayGrp.Tables(0).Rows
                payGroup = New PayGroup
                payGroup.ClientPayInfoID = drPayGrp("client_pay_info_id").ToString
                payGroup.GrpID = drPayGrp("grp_id").ToString
                payGroup.legalName = drPayGrp("legalName").ToString
                payGroup.GrpNum = drPayGrp("GrpNum").ToString
                payGroup.Name = drPayGrp("name").ToString
                payGroup.Hold = drPayGrp("Hold").ToString
                payGroup.RowCount = drPayGrp("PayClientCnt").ToString
                payGroup.ErrMsg = "SUCCESS"
                payGrpList.Add(payGroup)
            Next
        Catch ex As Exception
            payGroup = New PayGroup
            payGroup.ErrMsg = "Problem in retrieving Paroll Group List. Please contact Administrator"
            payGrpList.Add(payGroup)
        Finally
            dsPayGrp.Clear()
            daPayGrp.Dispose()
            cmdPayGrp.Dispose()
            conPayGrp.Close()
        End Try

        Return payGrpList
    End Function
    Public Class PayGroup
        Private _GrpNum As String
        Private _legalName As String
        Private _clientPayInfoID As String
        Private _Name As String
        Private _Hold As String
        Private _GrpID As String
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

        Public Property legalName() As String
            Get
                Return Me._legalName
            End Get
            Set(ByVal value As String)
                If Me._legalName <> value Then
                    Me._legalName = value
                End If
            End Set
        End Property

        Public Property ClientPayInfoID As String
            Get
                Return Me._clientPayInfoID
            End Get
            Set(ByVal value As String)
                If Me._clientPayInfoID <> value Then
                    Me._clientPayInfoID = value
                End If
            End Set
        End Property

        Public Property Hold() As String
            Get
                Return Me._Hold
            End Get
            Set(ByVal value As String)
                If Me._Hold <> value Then
                    Me._Hold = value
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
    '' Added by Uma on 10-Jun-15
    ' Class to get the Combobox Items
    Public Class ComboBoxItem
        Private _text As String
        Private _value As String

        Public Property Text() As String
            Get
                Return _text
            End Get
            Set(ByVal value As String)
                _text = value
            End Set
        End Property

        Public Property Value() As String
            Get
                Return _value
            End Get
            Set(ByVal value As String)
                _value = value
            End Set
        End Property

    End Class

    'Added by Siddharth on 01-sep-2015 - Add the Where condition in Function
    <WebMethod(EnableSession:=True)>
    Public Function GetPayGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim OrderBy As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim Restriction As String = ""
        Dim Tax_year As String = ""
        Dim PayCliInfo As String = ""

        PayCliInfo = context("PayCliInfo").ToString

        matchStr = context("matchStr").ToString.ToUpper & "%"

        Tax_year = context("Tax_year").ToString

        EnterKeyCond = String.Format(" AND ( g.grp_num like '{0}' OR g.name LIKE '{0}' )", matchStr)

        If context("PayCliInfo").ToString = "Y" Then
            EnterKeyCond = String.Format(" AND ( g.grp_num like '{0}' OR g.name LIKE '{0}') " &
                                         " AND " &
                                         "'" & Session("UserName") & "' IN ('TLBICHLER', 'YourRepName', 'ECS') " &
                                         " OR cpi.grp_id NOT IN ( SELECT grp_id FROM view_rules ) ", matchStr)
        End If

        If context("Addtional_res").ToString = "Y" And Tax_year <> "" Then
            Restriction = "  AND NOT EXISTS ( " &
                                         " SELECT " &
                                                  " 1 " &
                                           " FROM " &
                                                  " object_class_instances	oci " &
                                                  " JOIN object_class_values	ocv	ON	( oci.obj_val_id = ocv.obj_val_id ) " &
                                                  " JOIN object_classifications	oc	ON	( ocv.obj_cls_id = oc.obj_cls_id AND oc.name='FINAL_TAX_RETURN_PROCESSING' ) " &
                                          " WHERE " &
                                                  " oci.client_pay_info_id = cpi.client_pay_info_id " &
                                                  " AND TRUNC(SYSDATE) BETWEEN oci.effective_date AND NVL(oci.termination_date, TRUNC(SYSDATE)) " &
                                                  " AND ocv.obj_cls_value IS NOT NULL AND ocv.obj_cls_value < '12/31/" & Tax_year & "') "
            OrderBy = " g.name, "

        End If

        If context("matchStr").ToString <> "" Then

            query = " SELECT" &
                                    " cpi.client_pay_info_id " &
                                    ", g.grp_id " &
                                    ", NVL(cpi.legal_name,g.name) legalName " &
                                    ", g.grp_num " &
                                    ", g.name " &
                        " FROM " &
                                    " groups g " &
                                    " LEFT JOIN client_payroll_info cpi ON (g.grp_id = cpi.grp_id)  " &
                        " WHERE " &
                                    "g.corporate_flag = 'Y' " &
                                        EnterKeyCond &
                                      Restriction &
                        " ORDER BY " &
                                    OrderBy &
                                     " g.grp_num "

            Dim conPayGrp As New OracleConnection
            Dim l_connstr As New ConnString
            conPayGrp.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))


            Dim cmd As New OracleCommand(query, conPayGrp)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                conPayGrp.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("client_pay_info_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                    itemData.Attributes("legalName") = dtRow("legalName").ToString()
                    itemData.Attributes("grp_id") = dtRow("grp_id").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Dispose()
                daStud.Dispose()
                conPayGrp.Close()
            End Try
        End If
        Return comboData
    End Function
    '' Added by Uma on 23-Sep-15 
    '' To get new groups in PayrollClientInfo
    <WebMethod(EnableSession:=True)> _
    Public Function GetNewPayGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim Restriction As String = ""
        Dim Tax_year As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"


        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}' )", matchStr)




        If context("matchStr").ToString <> "" Then

            query = " SELECT" & _
                                    " g.grp_id " & _
                                    ", g.grp_num " & _
                                    ", g.name " & _
                        " FROM " & _
                                    " groups g  " & _
                        " WHERE " & _
                                        "NOT EXISTS(" & _
                                                    "SELECT " & _
                                                                " 1 " & _
                                                    "FROM " & _
                                                                " client_payroll_info cp " & _
                                                    "where " & _
                                                                "cp.grp_id=g.grp_id)" & _
                                                                "AND " & EnterKeyCond & "" & _
                        " ORDER BY " & _
                                     " g.grp_num "

            Dim conPayGrp As New OracleConnection
            Dim l_connstr As New ConnString
            conPayGrp.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))


            Dim cmd As New OracleCommand(query, conPayGrp)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                conPayGrp.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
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
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Dispose()
                daStud.Dispose()
                conPayGrp.Close()
            End Try
        End If
        Return comboData
    End Function

    '' Added by Revathi on 06-July-15
    <WebMethod(EnableSession:=True)> _
    Public Function GetFindGrp(ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of FindGrpList)
        Dim conFindGrp As New OracleConnection
        Dim cmdFindGrp As New OracleCommand
        Dim daFindGrp As New OracleDataAdapter
        Dim dsFindGrp As New DataSet()
        Dim FindGrpList As New System.Collections.Generic.List(Of FindGrpList)
        Dim FindGrp As New FindGrpList
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim whereCondition As String = ""

        For Each expression As GridFilterExpression In filterExpressionlist

            filterExpressionVal = GetFilterExpressionGrp(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY Grp_Num "
        End If

        Try

            Dim l_connstr As New ConnString
            conFindGrp.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            conFindGrp.Open()
            query = " SELECT " & _
                                " cphv.grp_num Grp_Num " & _
                                ", cphv.grp_id GRP_ID " & _
                                ", cphv.pay_hdr_id PAY_HDR_ID " & _
                                ", cphv.pay_txn_id PAY_TXN_ID " & _
                                ", cphv.payroll_type PAYROLL_TYPE " & _
                                ", TO_CHAR(cphv.payroll_date, 'MM-DD-YYYY') PAYROLL_DATE " & _
                                ", TO_CHAR(cphv.check_date, 'MM-DD-YYYY') CHECK_DATE " & _
                                ", cphv.status STATUS " & _
                                ", cphv.group_name GROUP_NAME " & _
                      " FROM " & _
                                 " client_payroll_hdrs_view cphv " & _
                      " WHERE status='NEW' " & l_filterExpression


            cmdFindGrp = New OracleCommand(query, conFindGrp)
            daFindGrp.SelectCommand = cmdFindGrp
            daFindGrp.Fill(dsFindGrp)

            For Each drFindGrp As DataRow In dsFindGrp.Tables(0).Rows
                FindGrp = New FindGrpList
                FindGrp.GRP_NUM = drFindGrp("Grp_Num").ToString
                FindGrp.GRP_ID = drFindGrp("GRP_ID").ToString
                FindGrp.PAY_HDR_ID = drFindGrp("PAY_HDR_ID").ToString
                FindGrp.PAY_TXN_ID = drFindGrp("PAY_TXN_ID").ToString
                FindGrp.PAYROLL_TYPE = drFindGrp("PAYROLL_TYPE").ToString
                FindGrp.PAYROLL_DATE = drFindGrp("PAYROLL_DATE").ToString
                FindGrp.CHECK_DATE = drFindGrp("CHECK_DATE").ToString
                FindGrp.STATUS = drFindGrp("STATUS").ToString
                FindGrp.GROUP_NAME = drFindGrp("GROUP_NAME").ToString
                FindGrp.errmsg = "SUCCESS"
                FindGrpList.Add(FindGrp)
            Next
        Catch ex As Exception
            FindGrp = New FindGrpList
            FindGrp.errmsg = "Problem in Groups. Please contact Administrator"
            FindGrpList.Add(FindGrp)
        Finally
            dsFindGrp.Clear()
            daFindGrp.Dispose()
            cmdFindGrp.Dispose()
            conFindGrp.Close()
        End Try

        Return FindGrpList
    End Function

    Public Class FindGrpList
        Private _Grp_Num As String
        Private _Grp_id As String
        Private _pay_hdr_id As String
        Private _pay_txn_id As String
        Private _payroll_type As String
        Private _payroll_date As String
        Private _check_date As String
        Private _status As String
        Private _group_name As String
        Private _RowCount As Integer
        Private _errmsg As String
        Public Property GRP_NUM As String
            Get
                Return Me._Grp_Num
            End Get
            Set(ByVal value As String)
                If Me._Grp_Num <> value Then
                    Me._Grp_Num = value
                End If
            End Set
        End Property
        Public Property GRP_ID As String
            Get
                Return Me._Grp_id
            End Get
            Set(ByVal value As String)
                If Me._Grp_id <> value Then
                    Me._Grp_id = value
                End If
            End Set
        End Property
        Public Property PAY_HDR_ID As String
            Get
                Return Me._pay_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._pay_hdr_id <> value Then
                    Me._pay_hdr_id = value
                End If
            End Set
        End Property
        Public Property PAY_TXN_ID As String
            Get
                Return Me._pay_txn_id
            End Get
            Set(ByVal value As String)
                If Me._pay_txn_id <> value Then
                    Me._pay_txn_id = value
                End If
            End Set
        End Property
        Public Property PAYROLL_TYPE As String
            Get
                Return Me._payroll_type
            End Get
            Set(ByVal value As String)
                If Me._payroll_type <> value Then
                    Me._payroll_type = value
                End If
            End Set
        End Property
        Public Property PAYROLL_DATE As String
            Get
                Return Me._payroll_date
            End Get
            Set(ByVal value As String)
                If Me._payroll_date <> value Then
                    Me._payroll_date = value
                End If
            End Set
        End Property
        Public Property CHECK_DATE As String
            Get
                Return Me._check_date
            End Get
            Set(ByVal value As String)
                If Me._check_date <> value Then
                    Me._check_date = value
                End If
            End Set
        End Property
        Public Property STATUS As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property
        Public Property GROUP_NAME As String
            Get
                Return Me._group_name
            End Get
            Set(ByVal value As String)
                If Me._group_name <> value Then
                    Me._group_name = value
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
        Public Property errmsg As String
            Get
                Return Me._errmsg
            End Get
            Set(ByVal value As String)
                If Me._errmsg <> value Then
                    Me._errmsg = value
                End If
            End Set
        End Property


    End Class

    <WebMethod()> _
    Private Shared Function GetFilterExpressionGrp(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        If fieldName = "GRP_NUM" Then
            fieldName = "UPPER(GRP_NUM)"
        End If
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim DateVal As String = ""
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
                If fieldName = "PAYROLL_DATE" Or fieldName = "CHECK_DATE" Then
                    Try
                        DateVal = CDate(expression.FieldValue).ToString("dd-MMM-yyyy")
                        filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, DateVal)
                    Catch
                        filterExpressionVal = ""
                    End Try
                Else

                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.NotEqualTo
                If fieldName = "PAYROLL_DATE" Or fieldName = "CHECK_DATE" Then
                    Try
                        DateVal = CDate(expression.FieldValue).ToString("dd-MMM-yyyy")
                        filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, DateVal)
                    Catch
                        filterExpressionVal = ""
                    End Try
                Else
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.GreaterThan
                If fieldName = "PAYROLL_DATE" Or fieldName = "CHECK_DATE" Then
                    Try
                        DateVal = CDate(expression.FieldValue).ToString("MM-dd-yyyy")
                        filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, DateVal)
                    Catch
                        filterExpressionVal = ""
                    End Try
                Else
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.LessThan
                If fieldName = "PAYROLL_DATE" Or fieldName = "CHECK_DATE" Then
                    Try
                        DateVal = CDate(expression.FieldValue).ToString("MM-dd-yyyy")
                        filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, DateVal)
                    Catch
                        filterExpressionVal = ""
                    End Try
                Else
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.GreaterThanOrEqualTo
                If fieldName = "PAYROLL_DATE" Or fieldName = "CHECK_DATE" Then
                    Try
                        DateVal = CDate(expression.FieldValue).ToString("MM-dd-yyyy")
                        filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, DateVal)
                    Catch
                        filterExpressionVal = ""
                    End Try
                Else
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.LessThanOrEqualTo
                If fieldName = "PAYROLL_DATE" Or fieldName = "CHECK_DATE" Then
                    Try
                        DateVal = CDate(expression.FieldValue).ToString("MM-dd-yyyy")
                        filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, DateVal)
                    Catch
                        filterExpressionVal = ""
                    End Try
                Else
                    filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.Between
                strExpression = expression.FieldValue.Split(" ")
                If fieldName = "PAYROLL_DATE" Or fieldName = "CHECK_DATE" Then
                    Try
                        DateVal = CDate(expression.FieldValue).ToString("MM-dd-yyyy")
                        filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, DateVal)
                    Catch
                        filterExpressionVal = ""
                    End Try
                Else
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                End If
                Exit Select
            Case GridKnownFunction.NotBetween
                strExpression = expression.FieldValue.Split(" ")
                If fieldName = "PAYROLL_DATE" Or fieldName = "CHECK_DATE" Then
                    Try
                        DateVal = CDate(expression.FieldValue).ToString("MM-dd-yyyy")
                        filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, DateVal)
                    Catch
                        filterExpressionVal = ""
                    End Try
                Else
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                End If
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

    '' Added by Palani on 25-08-15
    <WebMethod(EnableSession:=True)> _
    Public Function GetPayPartyList(ByVal pageIndex As String, ByVal sortExpression As String, ByVal filterExpression As String, ByVal ShowGrpInuredPty As String) As System.Collections.Generic.IList(Of Party)
        Dim conParty As New OracleConnection
        conParty.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdParty As New OracleCommand
        Dim daParty As New OracleDataAdapter
        Dim dsParty As New DataSet()
        Dim partyList As New System.Collections.Generic.List(Of Party)
        Dim l_party As New Party
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer
        Dim whereCondGrpInsShow As String = String.Empty
        Dim WhereCond As String = String.Empty



        ' Added by siddharth on (12-02-2015) for Employee Payroll info '
        If ShowGrpInuredPty = "Y" Then

            whereCondGrpInsShow = " WHERE " &
                                          " pty_id IN " &
                                                        " (SELECT " &
                                                                  " gi.pty_id " &
                                                           " FROM " &
                                                                  " group_insured gi " &
                                                                  " , groups g " &
                                                                  " , client_payroll_info cpi " &
                                                          " WHERE " &
                                                                  " gi.grp_id = g.grp_id " &
                                                                  " AND cpi.grp_id = g.grp_id " &
                                                                  " AND ( " &
                                                                          " user IN ('YourRepName', 'YourRepName', 'ECS') " &
                                                                     " OR " &
                                                                          " g.grp_id NOT IN (SELECT grp_id FROM view_rules)" &
                                                                      " ) " &
                                                        " ) "
        ElseIf ShowGrpInuredPty = "N" Then

            WhereCond = " WHERE " & _
                                " pty_id IN ( " & _
                                                " SELECT " & _
                                                         " gi.pty_id " & _
                                                  " FROM " & _
                                                         " emp_payroll_info epi " & _
                                                         " JOIN group_insured gi ON (gi.grp_ins_id = epi.grp_ins_id) " & _
                                             " ) "

        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " LastName, FirstName", sortExpression)
        fromRecNo = (pageIndex * 50) + 1
        toRecNo = fromRecNo + 49



        If filterExpression <> "" Then

            Try
                conParty.Open()
                query = " SELECT * FROM ( " & _
                                                        " SELECT " & _
                                                                " q.* " & _
                                                                " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " & _
                                                                " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                                        " FROM ( " & _
                                                                " SELECT DISTINCT " & _
                                                                         " pty_id                   PtyID" & _
                                                                         " , fid_ssn                SSN " & _
                                                                         " , first_name             FirstName " & _
                                                                         " , middle_initial         MI " & _
                                                                         " , last_name                   LastName " & _
                                                                         " , suffix                 Suffix " & _
                                                                         " , birth_date             DOB " & _
                                                                         " , grp_num                GrpNum " & _
                                                                         " , grp_name               Name " & _
                                                                " FROM " & _
                                                                        " vw_party_search " & _
                                                                         whereCondGrpInsShow & _
                                                                         WhereCond & _
                                                                " ORDER BY " & _
                                                                         " name, first_name " & _
                                                            " ) q  WHERE  1 = 1 " & filterExpression.ToUpper & _
                                  " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

                cmdParty = New OracleCommand(query, conParty)
                daParty.SelectCommand = cmdParty
                daParty.Fill(dsParty)

                cmdParty.Dispose()

                query = " SELECT COUNT(*) FROM ( " & _
                                        " SELECT " & _
                                                " q.* " & _
                                        " FROM ( " & _
                                                " SELECT DISTINCT " & _
                                                            " pty_id                   PtyID" & _
                                                            " , fid_ssn                SSN " & _
                                                            " , first_name             FirstName " & _
                                                            " , middle_initial         MI " & _
                                                            " , last_name                   LastName " & _
                                                            " , suffix                 Suffix " & _
                                                            " , birth_date             DOB " & _
                                                            " , grp_num                GrpNum " & _
                                                            " , grp_name               Name " & _
                                                " FROM " & _
                                                        " vw_party_search " & _
                                                        whereCondGrpInsShow & _
                                                        WhereCond & _
                                                " ORDER BY " & _
                                                         " LastName, FirstName " & _
                                            " ) q  WHERE  1 = 1 " & filterExpression.ToUpper & _
                  " ) "
                cmdParty = New OracleCommand(query, conParty)
                Dim partyCnt As Integer = cmdParty.ExecuteScalar

                For Each drParty As DataRow In dsParty.Tables(0).Rows
                    l_party = New Party
                    l_party.LastName = drParty("LastName").ToString
                    l_party.FirstName = drParty("FirstName").ToString
                    l_party.SSN = drParty("SSN").ToString
                    l_party.MI = drParty("MI").ToString
                    l_party.Suffix = drParty("Suffix").ToString
                    If drParty("DOB").ToString <> "" Then
                        l_party.DOB = Format(drParty("DOB"), "MM-dd-yyyy")
                    End If
                    l_party.PtyID = drParty("PtyID").ToString
                    l_party.GrpNum = drParty("GrpNum").ToString
                    l_party.Name = drParty("Name").ToString
                    l_party.RowCount = partyCnt
                    l_party.ErrMsg = "SUCCESS"
                    partyList.Add(l_party)
                Next
            Catch ex As Exception
                l_party = New Party
                l_party.ErrMsg = "Problem in retrieving party List. Please contact Administrator"
                partyList.Add(l_party)
            Finally
                dsParty.Clear()
                daParty.Dispose()
                cmdParty.Dispose()
                conParty.Close()
            End Try
        End If

        Return partyList
    End Function

    Public Class Party
        Private _LastName As String
        Private _FirstName As String
        Private _SSN As String
        Private _MI As String
        Private _Suffix As String
        Private _DOB As String
        Private _ptyID As String
        Private _MaritalStatus As String
        Private _GrpNum As String
        Private _Name As String
        Private _RowCount As Integer
        Private _errMsg As String
        Private _student_flag As String
        Private _Student_id As String
        Private _stu_id As String

        Public Property LastName() As String
            Get
                Return Me._LastName
            End Get
            Set(ByVal value As String)
                If Me._LastName <> value Then
                    Me._LastName = value
                End If
            End Set
        End Property
        Public Property FirstName() As String
            Get
                Return Me._FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property

        Public Property SSN() As String
            Get
                Return Me._SSN
            End Get
            Set(ByVal value As String)
                If Me._SSN <> value Then
                    Me._SSN = value
                End If
            End Set
        End Property

        Public Property MI() As String
            Get
                Return Me._MI
            End Get
            Set(ByVal value As String)
                If Me._MI <> value Then
                    Me._MI = value
                End If
            End Set
        End Property

        Public Property Suffix() As String
            Get
                Return Me._Suffix
            End Get
            Set(ByVal value As String)
                If Me._Suffix <> value Then
                    Me._Suffix = value
                End If
            End Set
        End Property

        Public Property DOB() As String
            Get
                Return Me._DOB
            End Get
            Set(ByVal value As String)
                If Me._DOB <> value Then
                    Me._DOB = value
                End If
            End Set
        End Property

        Public Property PtyID() As String
            Get
                Return Me._ptyID
            End Get
            Set(ByVal value As String)
                If Me._ptyID <> value Then
                    Me._ptyID = value
                End If
            End Set
        End Property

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

        Public Property MaritalStatus() As String
            Get
                Return Me._MaritalStatus
            End Get
            Set(ByVal value As String)
                If Me._MaritalStatus <> value Then
                    Me._MaritalStatus = value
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

        Public Property student_flag As String
            Get
                Return Me._student_flag
            End Get
            Set(ByVal value As String)
                If Me._student_flag <> value Then
                    Me._student_flag = value
                End If
            End Set
        End Property

        Public Property Student_id As String
            Get
                Return Me._Student_id
            End Get
            Set(ByVal value As String)
                If Me._Student_id <> value Then
                    Me._Student_id = value
                End If
            End Set
        End Property

        Public Property stu_id As String
            Get
                Return Me._Student_id
            End Get
            Set(ByVal value As String)
                If Me._stu_id <> value Then
                    Me._stu_id = value
                End If
            End Set
        End Property
    End Class

    ''Added By Ramsekar.K on 28-Mar-2016 - Added for Report Pages Group Dropdown
    <WebMethod(EnableSession:=True)> _
    Public Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" AND ( g.grp_num like '{0}' OR g.name LIKE '{0}' ) ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT" & _
                                    " g.grp_id " & _
                                    " , g.grp_num " & _
                                    " , g.name " & _
                        " FROM " & _
                                    " groups g  " & _
                        " WHERE " & _
                                    " EXISTS " & _
                                    " ( " & _
                                        " SELECT " & _
                                                 " 1 " & _
                                        " FROM " & _
                                                 " client_payroll_info cpi " & _
                                        " WHERE " & _
                                                " cpi.grp_id = g.grp_id " & _
                                    " ) " & _
                                    EnterKeyCond & _
                        " ORDER BY " & _
                                     " g.grp_num "

            Dim conGrp As New OracleConnection
            Dim l_connstr As New ConnString
            conGrp.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

            Dim cmd As New OracleCommand(query, conGrp)
            Dim daGrp As New OracleDataAdapter(cmd)
            Dim dtGrp As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                conGrp.Open()
                daGrp.Fill(dtGrp)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtGrp.Rows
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
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtGrp.Dispose()
                daGrp.Dispose()
                conGrp.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    ''Added by Karthik on 12-19-2016
    <WebMethod(EnableSession:=True)> _
    Public Function GetDeductionCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString
        Dim addlWhere As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" (d.deduction_code like '{0}') ", matchStr)

        If context("addlWhere").ToString <> "" Then
            addlWhere = " AND cd.deduction_id <> " & context("addlWhere").ToString
        End If

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " d.deduction_id " & _
                             " , d.deduction_code " & _
                             " , d.description " & _
                             " , d.deduction_category " & _
                             " , d.deduction_priority " & _
                             " , d.in_out_ded_flag " & _
                             " , d.employee_contrib_flag " & _
                             " , d.employer_contrib_flag " & _
                             " , d.draft_flag " & _
                             " , d.w2_target_box " & _
                             " , d.noncash_earn_flag " & _
                      " FROM " & _
                             " deductions d " & _
                     " WHERE " & _
                            " NOT EXISTS(SELECT 1 FROM client_deductions cd WHERE cd.client_pay_info_id = :P_CLIENT_PAY_INFO_ID " & _
                                                    " AND cd.deduction_id = d.deduction_id " & addlWhere & ")" & _
                            " AND " & EnterKeyCond &
                  " ORDER BY " & _
                             " d.deduction_code "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            cmd.Parameters.Add("P_CLIENT_PAY_INFO_ID", OracleType.Int32, 10).Value = context("client_pay_info_id")
            Dim daDed As New OracleDataAdapter(cmd)
            Dim dtDed As New DataTable()

            Try
                con.Open()
                daDed.Fill(dtDed)
                For Each dtRow As DataRow In dtDed.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("deduction_code").ToString()
                    itemData.Value = dtRow("deduction_id").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    itemData.Attributes("deduction_category") = dtRow("deduction_category").ToString()
                    itemData.Attributes("deduction_priority") = dtRow("deduction_priority").ToString()
                    itemData.Attributes("in_out_ded_flag") = dtRow("in_out_ded_flag").ToString()
                    itemData.Attributes("employee_contrib_flag") = dtRow("employee_contrib_flag").ToString()
                    itemData.Attributes("employer_contrib_flag") = dtRow("employer_contrib_flag").ToString()
                    itemData.Attributes("draft_flag") = dtRow("draft_flag").ToString()
                    itemData.Attributes("w2_target_box") = dtRow("w2_target_box").ToString()
                    itemData.Attributes("noncash_earn_flag") = dtRow("noncash_earn_flag").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtDed.Dispose()
                daDed.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    ''Added by Karthik on 12-19-2016
    <WebMethod(EnableSession:=True)> _
    Public Function GetEarningCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString
        Dim addlWhere As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" (e.earning_code like '{0}') ", matchStr)

        If context("addlWhere").ToString <> "" Then
            addlWhere = " AND ce.earning_id <> " & context("addlWhere").ToString
        End If

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " e.earning_id " & _
                             " , e.earning_code " & _
                             " , e.description " & _
                             " , e.Wage_type " & _
                             " , e.in_out_earn_flag " & _
                             " , e.Tips_flag " & _
                             " , e.Taxable_Flag " & _
                             " , e.Employer_contrib_flag " & _
                             " , e.Employee_contrib_flag " & _
                             " , e.NonCash_earn_flag " & _
                             " , e.w2_target_box " & _
                      " FROM " & _
                             " earnings e " & _
                     " WHERE " & _
                            " NOT EXISTS(SELECT 1 FROM client_earnings ce WHERE ce.client_pay_info_id = :P_CLIENT_PAY_INFO_ID " & _
                                                    " AND ce.earning_id = e.earning_id " & addlWhere & ")" & _
                            " AND " & EnterKeyCond &
                  " ORDER BY " & _
                             " e.earning_code "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            cmd.Parameters.Add("P_CLIENT_PAY_INFO_ID", OracleType.Int32, 10).Value = context("client_pay_info_id")
            Dim daDed As New OracleDataAdapter(cmd)
            Dim dtDed As New DataTable()

            Try
                con.Open()
                daDed.Fill(dtDed)
                For Each dtRow As DataRow In dtDed.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("earning_code").ToString()
                    itemData.Value = dtRow("earning_id").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    itemData.Attributes("Wage_type") = dtRow("Wage_type").ToString()
                    itemData.Attributes("in_out_earn_flag") = dtRow("in_out_earn_flag").ToString()
                    itemData.Attributes("Tips_flag") = dtRow("Tips_flag").ToString()
                    itemData.Attributes("Taxable_Flag") = dtRow("Taxable_Flag").ToString()
                    itemData.Attributes("Employer_contrib_flag") = dtRow("Employer_contrib_flag").ToString()
                    itemData.Attributes("Employee_contrib_flag") = dtRow("Employee_contrib_flag").ToString()
                    itemData.Attributes("NonCash_earn_flag") = dtRow("NonCash_earn_flag").ToString()
                    itemData.Attributes("w2_target_box") = dtRow("w2_target_box").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtDed.Dispose()
                daDed.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function
End Class

