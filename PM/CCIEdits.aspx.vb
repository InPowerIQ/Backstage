'=============================================================================================
'' Purpose : To view CCI Edits
''
''============================================================================================
'' Modification History :
''
''   Who                               When                What  
'' -------------------------------------------------------------------------------------------
'' Vignesh Babu.S.S                    06-Feb-2017         Page Initial
'' Shabitha.S                          10-Feb-2017         Mod 58 Exception Tab Initial.
'' Rubina.A                            03-Jan-2019         Dispaly the error message while adding the same primary code and secondary code in Mod 59 Exceptions tab.  
'' Poorna K                            06-Apr-2020         Change the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                                         To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''====================================================================================================================================================================================                   
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.IO
Imports System.Data
Imports System.Web.Services.Protocols
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class PM_CCIEdits
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    ''===================== PTP Coding Tab - Begin ======================''

    '' To Bind Record in View PTP Pairs Tab First Grid

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRecordPTPEdits(ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PtpEditCoding)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim PtpEditCoding As New System.Collections.Generic.List(Of PtpEditCoding)
        Dim l_PtpCode As New PtpEditCoding
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim query As String = String.Empty, filterExpVal As String
        Dim wsAccount As New wsAccount
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PtpCode.ErrMsg = "Session Expired"
            PtpEditCoding.Add(l_PtpCode)
            Return PtpEditCoding
        End If


        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        For Each expression As GridFilterExpression In filterExpression
            If expression.FieldName = "effDate" Or expression.FieldName = "delDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(DateTime.ParseExact(expression.FieldValue.ToString, "MM-dd-yyyy", Nothing), "yyyyMMdd").ToString
                End If

            End If

            If expression.FieldName = "lastImportDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpVal = wsAccount.GetFilterExpression(expression)
            If filterExpVal <> "" Then
                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal.ToUpper
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If
        Next

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " userActiveFlag  DESC,delDate DESC,code1,code2 ", sortExpression)

        Try
            query = " SELECT * FROM ( " & _
                                    " SELECT " & _
                                                    " q.* " & _
                                                    " , Count(*) OVER() ptpEditsRowCount" & _
                                                    " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " & _
                                    " FROM ( " & _
                                                " SELECT " & _
                                                    " edi_ptp_code_pair_id  codePairID" & _
                                                    " , code_1              code1" & _
                                                    " , code_2              code2" & _
                                                    " , effective_date      effDate" & _
                                                    " , deletion_date       delDate" & _
                                                    " , modifier            modifier" & _
                                                    " , ptp_edit_rationale  ptpEditRationale" & _
                                                    " , user_active_flag    userActiveFlag" & _
                                                    " , user_added_flag     userAddedFlag" & _
                                                    " , TRUNC(last_import_date)    lastImportDate" & _
                                                " FROM " & _
                                                    " edi_ptp_code_pairs " & _
                                        " ) q  WHERE 1=1 " & l_filterExp.ToUpper & _
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_PtpCode = New PtpEditCoding
                l_PtpCode.codePairID = dr("codePairID").ToString
                l_PtpCode.code1 = dr("code1").ToString
                l_PtpCode.code2 = dr("code2").ToString
                l_PtpCode.effDate = Format(DateTime.ParseExact(dr("effDate").ToString, "yyyyMMdd", Nothing), "MM-dd-yyyy").ToString

                If dr("delDate").ToString = "*" Or dr("delDate").ToString = "" Then
                    l_PtpCode.delDate = ""
                Else
                    l_PtpCode.delDate = Format(DateTime.ParseExact(dr("delDate").ToString, "yyyyMMdd", Nothing), "MM-dd-yyyy").ToString
                End If
                If dr("modifier").ToString <> "" Then
                    l_PtpCode.modifier = dr("modifier").ToString
                Else
                    l_PtpCode.modifier = DBNull.Value.ToString
                End If
                l_PtpCode.ptpEditRationale = dr("ptpEditRationale").ToString
                l_PtpCode.userActiveFlag = (dr("userActiveFlag").ToString = "Y")
                l_PtpCode.userAddedFlag = (dr("userAddedFlag").ToString = "Y")
                l_PtpCode.lastImportDate = Format(dr("lastImportDate"), "MM-dd-yyyy")
                l_PtpCode.ptpEditsRowCount = dr("ptpEditsRowCount").ToString
                l_PtpCode.ErrMsg = "SUCCESS"
                PtpEditCoding.Add(l_PtpCode)
            Next

        Catch ex As Exception
            l_PtpCode = New PtpEditCoding
            l_PtpCode.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PtpEditCoding.Add(l_PtpCode)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PtpEditCoding
    End Function

    Public Class PtpEditCoding
        Private _codePairID As Int32
        Private _code1 As String
        Private _code2 As String
        Private _effDate As String
        Private _delDate As String
        Private _modifier As String
        Private _ptpEditRationale As String
        Private _ptpEditsRowCount As Integer
        Private _userActiveFlag As Boolean
        Private _userAddedFlag As Boolean
        Private _lastImportDate As String
        Private _ErrMsg As String


        Public Property codePairID As Int32
            Get
                Return _codePairID
            End Get
            Set(ByVal value As Int32)
                If Me._codePairID <> value Then
                    Me._codePairID = value
                End If
            End Set
        End Property

        Public Property code1 As String
            Get
                Return Me._code1
            End Get
            Set(ByVal value As String)
                If Me._code1 <> value Then
                    Me._code1 = value
                End If
            End Set
        End Property

        Public Property code2 As String
            Get
                Return Me._code2
            End Get
            Set(ByVal value As String)
                If Me._code2 <> value Then
                    Me._code2 = value
                End If
            End Set
        End Property

        Public Property effDate As String
            Get
                Return Me._effDate
            End Get
            Set(ByVal value As String)
                If Me._effDate <> value Then
                    Me._effDate = value
                End If
            End Set
        End Property

        Public Property delDate As String
            Get
                Return Me._delDate
            End Get
            Set(ByVal value As String)
                If Me._delDate <> value Then
                    Me._delDate = value
                End If
            End Set
        End Property


        Public Property modifier As String
            Get
                Return Me._modifier
            End Get
            Set(ByVal value As String)
                If Me._modifier <> value Then
                    Me._modifier = value
                End If
            End Set
        End Property

        Public Property ptpEditRationale As String
            Get
                Return Me._ptpEditRationale
            End Get
            Set(ByVal value As String)
                If Me._ptpEditRationale <> value Then
                    Me._ptpEditRationale = value
                End If
            End Set
        End Property

        Public Property userActiveFlag As Boolean
            Get
                Return Me._userActiveFlag
            End Get
            Set(ByVal value As Boolean)
                If Me._userActiveFlag <> value Then
                    Me._userActiveFlag = value
                End If
            End Set
        End Property

        Public Property userAddedFlag As Boolean
            Get
                Return Me._userAddedFlag
            End Get
            Set(ByVal value As Boolean)
                If Me._userAddedFlag <> value Then
                    Me._userAddedFlag = value
                End If
            End Set
        End Property

        Public Property lastImportDate As String
            Get
                Return Me._lastImportDate
            End Get
            Set(ByVal value As String)
                If Me._lastImportDate <> value Then
                    Me._lastImportDate = value
                End If
            End Set
        End Property

        Public Property ptpEditsRowCount As Integer
            Get
                Return Me._ptpEditsRowCount
            End Get
            Set(ByVal value As Integer)
                If Me._ptpEditsRowCount <> value Then
                    Me._ptpEditsRowCount = value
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

    '' To Update Record in View PTP Pairs Tab First Grid
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageRecordPTPEdits(ByVal mode As String, ByVal codePairID As String, ByVal primaryCPT As String, ByVal secondaryCPT As String, ByVal effDate As String, ByVal delDate As String, ByVal modifier As String, ByVal rationale As String, ByVal activeFlag As String, ByVal userAddedFlag As String, ByVal lastImpDate As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim msg, AddID As New OracleParameter
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            query = " BEGIN " & _
                        " IF :P_MODE = 'INSERT' THEN " & _
                            " INSERT INTO " & _
                                " edi_ptp_code_pairs ( " & _
                                                    " code_1 " & _
                                                    " ,code_2 " & _
                                                    " ,effective_date " & _
                                                    " ,deletion_date " & _
                                                    " ,modifier " & _
                                                    " ,ptp_edit_rationale " & _
                                                    " ,user_active_flag " & _
                                                    " ,user_added_flag " & _
                                                    " ,last_import_date " & _
                                " ) " & _
                                " VALUES ( " & _
                                                    " :P_CODE1 " & _
                                                    " , :P_CODE2 " & _
                                                    " , :P_EFFECTIVE_DATE " & _
                                                    " , :P_DELETION_DATE " & _
                                                    " , :P_MODIFIER " & _
                                                    " , :P_PTP_EDIT_RATIONALE " & _
                                                    " , :P_USER_ACTIVE_FLAG " & _
                                                    " , :P_USER_ADDED_FLAG " & _
                                                    " , :P_LAST_IMPORT_DATE " & _
                                " )  " & _
                                " RETURNING " & _
                                " edi_ptp_code_pair_id " & _
                                " INTO " & _
                                " :P_EDI_PTP_CODE_PAIR_ID ; " & _
                                " :P_MESSAGE := 'SUCCESS' ;" & _
                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                            " UPDATE " & _
                                    " edi_ptp_code_pairs " & _
                            " SET " & _
                                    " user_active_flag = :P_USER_ACTIVE_FLAG" & _
                            " WHERE " & _
                                    " edi_ptp_code_pair_id = :P_EDI_PTP_CODE_PAIR_ID ; " & _
                        " END IF; " & _
                            " :P_MESSAGE := 'SUCCESS' ;" & _
                    " EXCEPTION " & _
                        " WHEN OTHERS THEN " & _
                            " :P_MESSAGE := 'PROBLEM IN MANAGING EDI_PTP_CODE_PAIRS -' || SQLERRM; " & _
                            " ROLLBACK; " & _
                    " END; "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            cmd.Parameters.Add("P_CODE1", OracleType.VarChar, 48).Value = IIf(primaryCPT = "" Or primaryCPT = "null", DBNull.Value, primaryCPT)
            cmd.Parameters.Add("P_CODE2", OracleType.VarChar, 48).Value = IIf(secondaryCPT = "" Or secondaryCPT = "null", DBNull.Value, secondaryCPT)
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.VarChar, 10).Value = IIf(effDate = "" Or effDate = "null", DBNull.Value, effDate)
            cmd.Parameters.Add("P_DELETION_DATE", OracleType.VarChar, 10).Value = IIf(delDate = "" Or delDate = "null", DBNull.Value, delDate)
            cmd.Parameters.Add("P_MODIFIER", OracleType.VarChar, 2).Value = IIf(modifier = "", DBNull.Value, modifier)
            cmd.Parameters.Add("P_PTP_EDIT_RATIONALE", OracleType.VarChar, 80).Value = IIf(rationale = "", DBNull.Value, rationale.ToUpper)
            cmd.Parameters.Add("P_USER_ACTIVE_FLAG", OracleType.VarChar, 1).Value = activeFlag
            cmd.Parameters.Add("P_USER_ADDED_FLAG", OracleType.VarChar, 1).Value = userAddedFlag
            cmd.Parameters.Add("P_LAST_IMPORT_DATE", OracleType.DateTime).Value = IIf(lastImpDate = "", DBNull.Value, lastImpDate)
            AddID = New OracleParameter("P_EDI_PTP_CODE_PAIR_ID", OracleType.Number, 10)
            AddID.Direction = ParameterDirection.InputOutput
            AddID.Value = IIf(codePairID <> "", codePairID, DBNull.Value)
            cmd.Parameters.Add(AddID)
            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()
            If msg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + msg.Value.ToString
            Else
                result = "ERROR|" + msg.Value.ToString
            End If
            result = String.Format("{0}|{1}", msg.Value, AddID.Value)
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    '' To get CPT Code for both primary and secondary
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCPT(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        If context("matchStr").ToString <> "" Then
            matchStr = " prc_code LIKE '" + context("matchStr").ToString.ToUpper & "%'"
            query = " SELECT " &
                                " prc_id " &
                                " ,prc_code " &
                    " FROM " &
                                " procedure_codes " &
                    " WHERE " &
                            " 1=1 AND " & matchStr

            Dim con As New OracleConnection
            Dim l_connStr As New ConnString
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daCPT As New OracleDataAdapter(cmd)
            Dim dtCPT As New DataTable()

            Try
                con.Open()
                daCPT.Fill(dtCPT)

                For Each dtRow As DataRow In dtCPT.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("prc_code").ToString()
                    itemData.Value = dtRow("prc_id").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()

            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtCPT.Dispose()
                daCPT.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    ''===================== PTP Coding Tab - End ======================''

    ''===================== Mod 59 Exceptions Tab - Begin ======================''

    '' To bind Record in MOd 59 Exception Tab Grid ================''

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRecordMod59Exceptions(ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Mod59Exception)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim Mod59Exception As New System.Collections.Generic.List(Of Mod59Exception)
        Dim l_Mod59Exception As New Mod59Exception
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim query As String = String.Empty, filterExpVal As String
        Dim wsAccount As New wsAccount
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Mod59Exception.ErrMsg = "Session Expired"
            Mod59Exception.Add(l_Mod59Exception)
            Return Mod59Exception
        End If

        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + (pageSize - 1)


        For Each expression As GridFilterExpression In filterExpression
            filterExpVal = wsAccount.GetFilterExpression(expression)
            If filterExpVal <> "" Then
                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal.ToUpper
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If
        Next

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "primary_code,secondary_code ", sortExpression)

        Try
            query =
                     " SELECT * " & _
                        "  FROM (  " & _
                                    "  SELECT    q.*  " & _
                                            "  , Count(*) OVER() Mod59RowCount   " & _
                                            "  , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " & _
                                    "  FROM (  " & _
                                                "  SELECT  " & _
                                                        "  edi_cci_mod_59_exc_id " & _
                                                        "  , primary_code " & _
                                                        "  , secondary_code " & _
                                                        "  , modifier " & _
                                                "  FROM  edi_cci_mod_59_exceptions " & _
                                        "  ) " & _
                                    "  q WHERE 1=1  " & l_filterExp.ToUpper & _
                            "  ) " & _
                    " WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_Mod59Exception = New Mod59Exception
                l_Mod59Exception.edi_cci_mod_59_exc_id = dr("edi_cci_mod_59_exc_id").ToString
                l_Mod59Exception.primary_code = dr("primary_code").ToString
                l_Mod59Exception.secondary_code = dr("secondary_code").ToString
                l_Mod59Exception.modifier = dr("modifier").ToString
                l_Mod59Exception.ErrMsg = "SUCCESS"
                l_Mod59Exception.RowCount = dr("Mod59RowCount").ToString
                Mod59Exception.Add(l_Mod59Exception)
            Next

        Catch ex As Exception
            l_Mod59Exception = New Mod59Exception
            l_Mod59Exception.ErrMsg = ex.Message.ToString.Replace("""", "'")
            Mod59Exception.Add(l_Mod59Exception)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return Mod59Exception
    End Function

    Public Class Mod59Exception
        Private _edi_cci_mod_59_exc_id As String
        Private _primary_code As String
        Private _secondary_code As String
        Private _modifier As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property edi_cci_mod_59_exc_id As String
            Get
                Return _edi_cci_mod_59_exc_id
            End Get
            Set(ByVal value As String)
                If Me._edi_cci_mod_59_exc_id <> value Then
                    Me._edi_cci_mod_59_exc_id = value
                End If
            End Set
        End Property

        Public Property primary_code As String
            Get
                Return _primary_code
            End Get
            Set(ByVal value As String)
                If Me._primary_code <> value Then
                    Me._primary_code = value
                End If
            End Set
        End Property

        Public Property secondary_code As String
            Get
                Return _secondary_code
            End Get
            Set(ByVal value As String)
                If Me._secondary_code <> value Then
                    Me._secondary_code = value
                End If
            End Set
        End Property

        Public Property modifier As String
            Get
                Return _modifier
            End Get
            Set(ByVal value As String)
                If Me._modifier <> value Then
                    Me._modifier = value
                End If
            End Set
        End Property

        Public Property RowCount As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageRecordMod59Exceptions(ByVal mode As String, ByVal edi_cci_mod_59_exc_id As String,
                                                       ByVal primary_code As String, ByVal secondary_code As String, ByVal modifier As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_edi_id As New OracleParameter
        Dim ErrMsg, AddID As OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " BEGIN " &
                        " IF :P_MODE = 'INSERT' THEN " &
                            " INSERT INTO " &
                                " edi_cci_mod_59_exceptions ( " &
                                                    " primary_code " &
                                                    " , secondary_code " &
                                                    " , modifier " &
                                " ) " &
                                " VALUES ( " &
                                                    " :P_PRIMARY_CODE " &
                                                    " , :P_SECONDARY_CODE " &
                                                    " , :P_MODIFIER " &
                               " )  " &
                                " RETURNING " &
                                " edi_cci_mod_59_exc_id " &
                                " INTO " &
                                " :P_EDI_CCI_MOD_59_EXC_ID ; " &
                                " :P_MESSAGE := 'SUCCESS' ;" &
                        " ELSIF :P_MODE = 'UPDATE' THEN " &
                            " UPDATE " &
                                    " edi_cci_mod_59_exceptions " &
                            " SET " &
                                    " primary_code  = :P_PRIMARY_CODE " &
                                    " , secondary_code = :P_SECONDARY_CODE " &
                                    " , modifier = :P_MODIFIER " &
                            " WHERE " &
                                    " edi_cci_mod_59_exc_id = :P_EDI_CCI_MOD_59_EXC_ID ; " &
                        " ELSIF :P_MODE = 'DELETE' THEN " &
                            " DELETE FROM edi_cci_mod_59_exceptions WHERE edi_cci_mod_59_exc_id = :P_EDI_CCI_MOD_59_EXC_ID ; " &
                        " END IF ;  " &
                            " :P_MESSAGE := 'SUCCESS' ; " &
                    " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                            " :P_MESSAGE := 'PROBLEM IN MANAGING EDI_CCI_MOD_59_EXCEPTIONS -' || SQLERRM ; " &
                            " ROLLBACK ; " &
                    " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_edi_id = New OracleParameter("P_EDI_CCI_MOD_59_EXC_ID", OracleType.Number, 10)
            l_edi_id.Direction = ParameterDirection.InputOutput
            If edi_cci_mod_59_exc_id = "" Then
                l_edi_id.Value = DBNull.Value
            Else
                l_edi_id.Value = edi_cci_mod_59_exc_id
            End If
            cmd.Parameters.Add(l_edi_id)
            cmd.Parameters.Add("P_PRIMARY_CODE", OracleType.VarChar, 48).Value = primary_code
            cmd.Parameters.Add("P_SECONDARY_CODE", OracleType.VarChar, 48).Value = secondary_code
            cmd.Parameters.Add("P_MODIFIER", OracleType.VarChar, 2).Value = modifier
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            AddID = New OracleParameter("P_EDI_CCI_MOD_59_EXC_ID", OracleType.Number, 10)
            AddID.Direction = ParameterDirection.InputOutput
            AddID.Value = IIf(edi_cci_mod_59_exc_id <> "", edi_cci_mod_59_exc_id, DBNull.Value)
            cmd.Parameters.Add(AddID)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                If mode <> "DELETE" Then
                    result = "SUCCESS|" + l_edi_id.Value.ToString
                End If
            ElseIf ErrMsg.Value.ToString.Contains("unique constraint") Then
                ErrMsg.Value = "ERROR|" + "Cannot create same pair exception."
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
            result = String.Format("{0}|{1}", ErrMsg.Value, AddID.Value)
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")

        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    ''===================== Mod 59 Exceptions Tab - End   ======================''

    ''===================== Import PTP Pairs Tab - Begin  ======================''

    Protected Sub rbImportTextFiles_Click(sender As Object, e As System.EventArgs) Handles rbImportTextFiles.Click
        Dim fileName1 As String = ""
        Dim fileName2 As String = ""
        Dim fileName3 As String = ""
        Dim fileName4 As String = ""
        Dim uploadAttachFile As UploadedFile
        Dim fName As String = ""
        Dim splChar() As String = {"%", "^", "&", "*", "(", ")", "!", "~", "`", "/", ",", ":", "-", "+", " ", ";", "?", "[", "]", "|", ">", "<", "#"}
        Dim l_fileName As String = ""

        Try
            If ruAttachFile1.UploadedFiles.Count > 0 Then
                fName = ruAttachFile1.UploadedFiles.Item(0).FileName
                For splCharIndex = 0 To splChar.Length - 1
                    fName = fName.Replace(splChar(splCharIndex), "_")
                Next

                uploadAttachFile = ruAttachFile1.UploadedFiles.Item(0)
                l_fileName = Session("blob_dir") & fName
                uploadAttachFile.SaveAs(l_fileName, True)
                fileName1 = fName
            End If

            If ruAttachFile2.UploadedFiles.Count > 0 Then
                fName = ruAttachFile2.UploadedFiles.Item(0).FileName
                For splCharIndex = 0 To splChar.Length - 1
                    fName = fName.Replace(splChar(splCharIndex), "_")
                Next

                uploadAttachFile = ruAttachFile2.UploadedFiles.Item(0)
                l_fileName = Session("blob_dir") & fName
                uploadAttachFile.SaveAs(l_fileName, True)
                fileName2 = fName
            End If

            If ruAttachFile3.UploadedFiles.Count > 0 Then
                fName = ruAttachFile3.UploadedFiles.Item(0).FileName
                For splCharIndex = 0 To splChar.Length - 1
                    fName = fName.Replace(splChar(splCharIndex), "_")
                Next

                uploadAttachFile = ruAttachFile3.UploadedFiles.Item(0)
                l_fileName = Session("blob_dir") & fName
                uploadAttachFile.SaveAs(l_fileName, True)
                fileName3 = fName
            End If
            If ruAttachFile4.UploadedFiles.Count > 0 Then
                fName = ruAttachFile4.UploadedFiles.Item(0).FileName
                For splCharIndex = 0 To splChar.Length - 1
                    fName = fName.Replace(splChar(splCharIndex), "_")
                Next

                uploadAttachFile = ruAttachFile4.UploadedFiles.Item(0)
                l_fileName = Session("blob_dir") & fName
                uploadAttachFile.SaveAs(l_fileName, True)
                fileName4 = fName
            End If
            AttachFile(fileName1, fileName2, fileName3, fileName4)
        Catch fileNotFoundExp As FileNotFoundException
            RadAjaxManager.GetCurrent(Me.Page).Alert("File has not attached")
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
        End Try
    End Sub

    Private Sub AttachFile(ByVal file1 As String, ByVal file2 As String, ByVal file3 As String, ByVal file4 As String)
        Dim Attachcon As New OracleConnection
        Dim l_connStr As New ConnString
        Attachcon.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand("edi_pkg.edi_import_ptp_pairs", Attachcon)

        Try
            Attachcon.Open()
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_FILE_NAME_1", OracleType.VarChar, 60).Value = IIf(file1 <> "", file1, "")
            cmd.Parameters.Add("P_FILE_NAME_2", OracleType.VarChar, 60).Value = IIf(file2 <> "", file2, "")
            cmd.Parameters.Add("P_FILE_NAME_3", OracleType.VarChar, 60).Value = IIf(file3 <> "", file3, "")
            cmd.Parameters.Add("P_FILE_NAME_4", OracleType.VarChar, 60).Value = IIf(file4 <> "", file4, "")
            cmd.ExecuteNonQuery()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            Attachcon.Close()
        End Try
    End Sub

    ''===================== Import PTP Pairs Tab - End  ======================''

End Class
