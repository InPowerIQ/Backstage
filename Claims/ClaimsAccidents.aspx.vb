'=====================================================================================
'' Purpose :Add and Find The Complete Accident Details .

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   17-Mar-2015          Initial
''
''  Saravanan Thangaraj   02-Nov-2015          implemented Show filter and Filter insensitive Implemented
''
''  Nandhinidevi          13-sep-2016          Added Stylesheet
''
''  Vijayalakshmi.R.S     28-Dec-2016          Added DOB and gender column in Patient combobox.
''
'' Vijayalakshmi.R.S      24-Jan-2017          Added RestrictEnterKey() for RadDatePicker.
''
'' Mohanapriya K J        17-July-2017          ClientSide Conversion
''
'' Sahimeenal K           24-May-2018          To increase the size of rtbDesc in rwAccidents.
''
'' Sahimeenal K           25-May-2018          To increase the Column size of rtbDesc in rwAccidents.
''
'' Sruthi G, B.Renuka     08-Jan-2020          Implemented member id
''
'' Sahimeenal K           25-Mar-2020          To change the datatype of oracleParameter VarChar to Char 
'======================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic


Partial Class Claims_ClaimsAccidents
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbCancelAccidents.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rbCancelDiagnosis.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        TryCast(ucPartyTypeSearch.FindControl("hfPtyType"), HiddenField).Value = "INS"
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRecordAccidents(ByVal pty_id As String, ByVal PageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ClaimsAccidents)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daAccidents As New OracleDataAdapter
        Dim dsAccidents As New DataSet()
        Dim Query As String
        Dim AccidentsList As New System.Collections.Generic.List(Of ClaimsAccidents)
        Dim l_Accidents As New ClaimsAccidents
        Dim ErrMsg As New OracleParameter
        Dim l_sortExpression As String, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Accidents = New ClaimsAccidents
            l_Accidents.ErrMsg = "Session Expired"
            AccidentsList.Add(l_Accidents)
            Return AccidentsList
        End If

        For Each expression As GridFilterExpression In filterExpression
            If expression.ColumnUniqueName = "acdt_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        l_sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " acdt_date DESC", sortExpression) & ", acdt_id DESC "

        fromRecNo = (PageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        Try
            con.Open()

            Query = " SELECT * FROM ( " & _
                        " SELECT " & _
                                 " q.* " & _
                                 " , Count(*) OVER()                                   HeaderCnt " & _
                                 " , ROW_NUMBER() OVER ( " & l_sortExpression & " )    rnum " & _
                                 " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                        " FROM " & _
                         " ( " & _
                                " SELECT " & _
                                         " acc.acdt_id " & _
                                         " , acc.pty_id " & _
                                         " , acc.acdt_code " & _
                                         " , acc.acdt_date " & _
                                         " , acc.description " & _
                                 " FROM " & _
                                          " accidents         acc " & _
                                 " WHERE " & _
                                           " acc.pty_id = " & pty_id & _
                                 " ORDER BY " & _
                                           " acdt_date DESC " & _
                         " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper & _
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(Query, con)
            daAccidents.SelectCommand = cmd
            daAccidents.Fill(dsAccidents)

            For Each drAccidents As DataRow In dsAccidents.Tables(0).Rows
                l_Accidents = New ClaimsAccidents
                l_Accidents.acdt_id = drAccidents("acdt_id").ToString
                l_Accidents.pty_id = drAccidents("pty_id").ToString
                l_Accidents.acdt_code = drAccidents("acdt_code").ToString
                If drAccidents("acdt_date").ToString <> "" Then
                    l_Accidents.acdt_date = Format(drAccidents("acdt_date"), "MM-dd-yyyy")
                End If
                l_Accidents.description = drAccidents("description").ToString
                l_Accidents.RowCount = drAccidents("HeaderCnt").ToString
                l_Accidents.ErrMsg = "SUCCESS"
                AccidentsList.Add(l_Accidents)
            Next

        Catch ex As Exception
            l_Accidents = New ClaimsAccidents
            l_Accidents.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AccidentsList.Add(l_Accidents)
        Finally
            dsAccidents.Clear()
            dsAccidents.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AccidentsList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetDiagnosis(ByVal acdt_id As String, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ClaimsDiagnosis)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daDiagnosis As New OracleDataAdapter
        Dim dsDiagnosis As New DataSet()
        Dim l_connstr As New ConnString
        Dim l_Diagnosis As New ClaimsDiagnosis
        Dim query As String = String.Empty
        Dim result As New System.Collections.Generic.List(Of ClaimsDiagnosis)
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Diagnosis = New ClaimsDiagnosis
            l_Diagnosis.ErrMsg = "Session Expired"
            result.Add(l_Diagnosis)
        End If

        For Each expression As GridFilterExpression In filterExpression
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpression & " , acc_dx_id DESC "
        Else
            l_sortExpressions = " ORDER BY description , acc_dx_id DESC "
        End If

        Try

            query = " SELECT " & _
                            " q.* " & _
                            " , Count(*) OVER()                                   HeaderCnt " & _
                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum " & _
                    " FROM " & _
                            " ( " & _
                            " SELECT " & _
                                     " ad.acc_dx_id " & _
                                     " , dc.icd_type " & _
                                     " , dc.dx_id " & _
                                     " , dc.dx_code " & _
                                     " , dc.description " & _
                            " FROM " & _
                                     " diagnosis_codes              dc " & _
                                     " JOIN accident_diagnosis      ad      ON(ad.dx_id = dc.dx_id) " & _
                            " WHERE " & _
                                    " ad.acdt_id = " & acdt_id & _
                            " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            con.Open()
            cmd = New OracleCommand(query, con)
            daDiagnosis.SelectCommand = cmd
            daDiagnosis.Fill(dsDiagnosis)

            For Each drDiagnosis As DataRow In dsDiagnosis.Tables(0).Rows
                l_Diagnosis = New ClaimsDiagnosis
                l_Diagnosis.acc_dx_id = drDiagnosis("acc_dx_id").ToString
                l_Diagnosis.icd_type = drDiagnosis("icd_type").ToString
                l_Diagnosis.dx_id = drDiagnosis("dx_id").ToString
                l_Diagnosis.dx_code = drDiagnosis("dx_code").ToString
                l_Diagnosis.description = drDiagnosis("description").ToString
                l_Diagnosis.ErrMsg = "SUCCESS"
                result.Add(l_Diagnosis)
            Next
        Catch ex As Exception
            l_Diagnosis = New ClaimsDiagnosis
            l_Diagnosis.ErrMsg = ex.Message.Replace("""", "'")
            result.Add(l_Diagnosis)
        Finally
            dsDiagnosis.Clear()
            daDiagnosis.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-25-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function AccidentsInsUpDel(ByVal mode As String, ByVal PtyId As String, ByVal AcdtId As String, ByVal AcdtDate As String, ByVal description As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim ErrMsg, AcdtRecID As OracleParameter
        Dim InsUpDelList As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            InsUpDelList = "Session Expired"
            Return InsUpDelList
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()

            query = " DECLARE " & _
                        " l_acdt_code VARCHAR2(10) ; " & _
                    " BEGIN " & _
                        " IF :P_MODE='INSERT' THEN " & _
                            " SELECT NVL(MAX(TO_NUMBER(acdt_code)), 0) + 1 INTO l_acdt_code FROM ACCIDENTS WHERE PTY_ID = :P_PTY_ID ; " & _
                            " INSERT INTO accidents ( " & _
                                " acdt_code " & _
                                " , pty_id " & _
                                " , acdt_date " & _
                                " , description " & _
                                " ) " & _
                            " VALUES ( " & _
                                " l_acdt_code " & _
                                " , :P_PTY_ID " & _
                                " , :P_ACDT_DATE " & _
                                " , :P_DESCRIPTION " & _
                                " ) " & _
                                " RETURNING acdt_id INTO :P_ACDT_ID ; " & _
                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                            " UPDATE " & _
                                " accidents " & _
                            " SET " & _
                                " acdt_date = :P_ACDT_DATE " & _
                                " , description = :P_DESCRIPTION " & _
                            " WHERE " & _
                                " acdt_id = :P_ACDT_ID ; " & _
                        " ELSIF :P_MODE = 'DELETE' THEN " & _
                            " DELETE FROM accidents WHERE acdt_id = :P_ACDT_ID ; " & _
                        " END IF; " & _
                        " :P_MESSAGE := 'SUCCESS'; " & _
                    " EXCEPTION " & _
                        " WHEN OTHERS THEN " & _
                            " :P_MESSAGE := 'ERROR IN MNG_ACCIDENTS - ' || SQLERRM ; " & _
                            " ROLLBACK; " & _
                    " END; "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_ACDT_DATE", OracleType.DateTime).Value = IIf(AcdtDate = "", DBNull.Value, AcdtDate)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 512).Value = description
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = IIf(PtyId = "", DBNull.Value, PtyId)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            AcdtRecID = New OracleParameter("P_ACDT_ID", OracleType.Number, 10)
            AcdtRecID.Direction = Data.ParameterDirection.InputOutput
            AcdtRecID.Value = IIf(AcdtId = "", DBNull.Value, AcdtId)
            cmd.Parameters.Add(AcdtRecID)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                InsUpDelList = "SUCCESS|" + AcdtRecID.Value.ToString
            Else
                InsUpDelList = "ERROR|" + ErrMsg.Value
            End If
        Catch ex As Exception
            InsUpDelList = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return InsUpDelList
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-25-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function DiagnosisInsUpDel(ByVal mode As String, ByVal AcdtID As String, ByVal DxID As String, ByVal AccdxId As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim Query As String = ""
        Dim ErrMsg, RetAccDxId As OracleParameter
        Dim resultList As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            resultList = "Session Expired"
            Return resultList
        End If
        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()

            Query = " BEGIN " & _
                        " IF :P_MODE='INSERT' THEN " & _
                                " INSERT INTO accident_diagnosis ( " & _
                                    " acdt_id " & _
                                    " , dx_id " & _
                                " ) " & _
                                " VALUES ( " & _
                                    " :P_ACDT_ID " & _
                                    " , :P_DX_ID " & _
                                " ) " & _
                                " RETURNING acc_dx_id INTO :P_ACC_DX_ID ; " & _
                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                            " UPDATE " & _
                                    " accident_diagnosis " & _
                            " SET " & _
                                    " dx_id = :P_DX_ID " & _
                            " WHERE " & _
                                 " acc_dx_id = :P_ACC_DX_ID ; " & _
                        " ELSIF :P_MODE ='DELETE' THEN " & _
                             " DELETE FROM accident_diagnosis WHERE acc_dx_id = :P_ACC_DX_ID; " & _
                        " END IF; " & _
                        " :P_MESSAGE := 'SUCCESS'; " & _
                        " EXCEPTION " & _
                            " WHEN OTHERS THEN " & _
                                " :P_MESSAGE := 'ERROR IN SAVING ACCIDENT DIAGNOSIS - ' || SQLERRM ; " & _
                                " ROLLBACK; " & _
                        " END; "

            cmd = New OracleCommand(Query, con)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_ACDT_ID", OracleType.Number, 10).Value = IIf(AcdtID = "", DBNull.Value, AcdtID)
            cmd.Parameters.Add("P_DX_ID", OracleType.Number, 10).Value = IIf(DxID = "", DBNull.Value, DxID)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            RetAccDxId = New OracleParameter("P_ACC_DX_ID", OracleType.Number, 10)
            RetAccDxId.Direction = Data.ParameterDirection.InputOutput
            RetAccDxId.Value = IIf(AccdxId = "", DBNull.Value, AccdxId)
            cmd.Parameters.Add(RetAccDxId)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                resultList = "SUCCESS|" + RetAccDxId.Value.ToString
            Else
                resultList = "ERROR|" + ErrMsg.Value
            End If

        Catch ex As Exception
            resultList = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return resultList
    End Function

    Public Class ClaimsDiagnosis
        Private _acc_dx_id As String
        Private _icd_type As String
        Private _dx_id As String
        Private _dx_code As String
        Private _description As String
        Private _ErrMsg As String

        Public Property acc_dx_id As String
            Get
                Return _acc_dx_id
            End Get
            Set(ByVal value As String)
                If Me._acc_dx_id <> value Then
                    Me._acc_dx_id = value
                End If
            End Set
        End Property

        Public Property icd_type As String
            Get
                Return _icd_type
            End Get
            Set(ByVal value As String)
                If Me._icd_type <> value Then
                    Me._icd_type = value
                End If
            End Set
        End Property

        Public Property dx_id As String
            Get
                Return _dx_id
            End Get
            Set(ByVal value As String)
                If Me._dx_id <> value Then
                    Me._dx_id = value
                End If
            End Set
        End Property
        Public Property dx_code As String
            Get
                Return _dx_code
            End Get
            Set(ByVal value As String)
                If Me._dx_code <> value Then
                    Me._dx_code = value
                End If
            End Set
        End Property
        Public Property description As String
            Get
                Return _description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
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

    Public Class ClaimsAccidents
        Private _acdt_id As String
        Private _pty_id As String
        Private _acdt_code As String
        Private _acdt_date As String
        Private _description As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property acdt_id As String
            Get
                Return _acdt_id
            End Get
            Set(ByVal value As String)
                If Me._acdt_id <> value Then
                    Me._acdt_id = value
                End If
            End Set
        End Property

        Public Property pty_id As String
            Get
                Return _pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property acdt_code As String
            Get
                Return _acdt_code
            End Get
            Set(ByVal value As String)
                If Me._acdt_code <> value Then
                    Me._acdt_code = value
                End If
            End Set
        End Property

        Public Property acdt_date As String
            Get
                Return _acdt_date
            End Get
            Set(ByVal value As String)
                If Me._acdt_date <> value Then
                    Me._acdt_date = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return _description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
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

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
