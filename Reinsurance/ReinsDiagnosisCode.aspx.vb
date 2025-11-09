'=====================================================================================
'' Purpose : To Create Reinsurance Diagnosis Codes.

''   Who                        When                What  
'' ----------               -----------           -------
''  Yogesh                  06-Nov-2015           Initial

''  Vijaya Vaishnavi.J.M    02-Dec-2016           Revisit
''
''  Saranya. A              21-Apr-2016           Client side conversion
''
''  Madan                   27-Mar-2020           Data type changed from varchar to char - Cloud Migration
'======================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports System.Data.OracleClient
Imports System.IO
Imports System.Collections.Generic

Partial Class Reinsurance_ReinsDiagnosisCode
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindDiagnosisCode(ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of DiagnosisCode)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim DiagnosisCodeList As New System.Collections.Generic.List(Of DiagnosisCode)
        Dim DiagnosisCode As New DiagnosisCode
        Dim l_connstr As New ConnString
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY icd_type DESC "
        End If

        If HttpContext.Current.Session("username") Is Nothing Then
            DiagnosisCode = New DiagnosisCode
            DiagnosisCode.ErrMsg = "Session Expired"
            DiagnosisCodeList.Add(DiagnosisCode)
            Return DiagnosisCodeList
        End If

        con.Open()

        Try
            Dim query As String = " SELECT     " & _
                                                " q.*     " & _
                                                " , Count(*) OVER()                                   HeaderCnt	    " & _
                                                " , ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                        " FROM  " & _
                                                " (   " & _
                                                        " SELECT " & _
                                                                "  icd_type " & _
                                                                ", dx_range_from " & _
                                                                ", dx_range_to " & _
                                                                ", uw_reins_id " & _
                                                        " FROM " & _
                                                                " uw_reins_dx " & _
                                                " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                DiagnosisCode = New DiagnosisCode
                DiagnosisCode.icd_type = dr("icd_type").ToString
                DiagnosisCode.dx_range_from = dr("dx_range_from").ToString
                DiagnosisCode.dx_range_to = dr("dx_range_to").ToString
                DiagnosisCode.uw_reins_id = dr("uw_reins_id").ToString
                DiagnosisCode.RowCount = dr("HeaderCnt").ToString
                DiagnosisCode.ErrMsg = "SUCCESS"
                DiagnosisCodeList.Add(DiagnosisCode)
            Next
        Catch ex As Exception
            DiagnosisCode = New DiagnosisCode
            DiagnosisCode.ErrMsg = ex.Message.Replace("""", "'")
            DiagnosisCodeList.Add(DiagnosisCode)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return DiagnosisCodeList
    End Function

    Public Class DiagnosisCode
        Private _icd_type As String
        Private _dx_range_from As String
        Private _dx_range_to As String
        Private _uw_reins_id As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property icd_type As String
            Get
                Return Me._icd_type
            End Get
            Set(ByVal value As String)
                If Me._icd_type <> value Then
                    Me._icd_type = value
                End If
            End Set
        End Property

        Public Property dx_range_from As String
            Get
                Return Me._dx_range_from
            End Get
            Set(ByVal value As String)
                If Me._dx_range_from <> value Then
                    Me._dx_range_from = value
                End If
            End Set
        End Property

        Public Property dx_range_to As String
            Get
                Return Me._dx_range_to
            End Get
            Set(ByVal value As String)
                If Me._dx_range_to <> value Then
                    Me._dx_range_to = value
                End If
            End Set
        End Property

        Public Property uw_reins_id As String
            Get
                Return Me._uw_reins_id
            End Get
            Set(ByVal value As String)
                If Me._uw_reins_id <> value Then
                    Me._uw_reins_id = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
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

    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsUptDelDiagCode(ByVal DiagnosisCodeXML As String) As String
        Dim l_ConnStr As New ConnString
        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim UWReinId, errMsg As New OracleParameter
        Dim cmd As New OracleCommand
        Dim returnvalue As String = ""
        Dim l_uw_reins_id As OracleParameter
        Dim Query As String

        Try
            con.Open()
            Query = " BEGIN " & _
                            " FOR Diag_rec IN " & _
                                    " ( " & _
                                            " SELECT " & _
                                                    " TRIM(EXTRACTVALUE(VALUE(X),'/Dia_Code/dia_mode'))			                      dia_mode " & _
                                                    " , TRIM(EXTRACTVALUE(VALUE(X),'/Dia_Code/uw_reins_id'))			              uw_reins_id " & _
                                                    " , TRIM(EXTRACTVALUE(VALUE(X),'/Dia_Code/dx_range_to'))			              dx_range_to " & _
                                                    " , TRIM(EXTRACTVALUE(VALUE(X),'/Dia_Code/dx_range_from'))			              dx_range_from " & _
                                                    " , TRIM(EXTRACTVALUE(VALUE(X),'/Dia_Code/icd_type'))			                  icd_type " & _
                                            " FROM " & _
                                                    " TABLE(XMLSequence(XMLTYPE('" & DiagnosisCodeXML & "').extract('/del_diag/Dia_Code'))) X " & _
                                    " ) " & _
                                " LOOP " & _
                                            " IF Diag_rec.dia_mode = 'INSERT' THEN " & _
                                                    " INSERT INTO " & _
                                                            " UW_REINS_DX " & _
                                                                " ( " & _
                                                                    "  icd_type " & _
                                                                    " , dx_range_from  " & _
                                                                    " , dx_range_to  " & _
                                                                " ) " & _
                                                    " VALUES " & _
                                                                " ( " & _
                                                                    " Diag_rec.icd_type" & _
                                                                    "  , Diag_rec.dx_range_from " & _
                                                                    "  , Diag_rec.dx_range_to " & _
                                                                ")  " & _
                                                    " RETURNING " & _
                                                                " uw_reins_id " & _
                                                    " INTO " & _
                                                                " :P_UW_REINS_ID ; " & _
                                            " ELSIF Diag_rec.dia_mode = 'UPDATE' THEN " & _
                                                     " UPDATE " & _
                                                            " uw_reins_dx " & _
                                                     " SET " & _
                                                            " dx_range_from = Diag_rec.dx_range_from " & _
                                                            " , dx_range_to = Diag_rec.dx_range_to " & _
                                                     " WHERE " & _
                                                            " uw_reins_id  = Diag_rec.uw_reins_id ; " & _
                                                            "  :P_UW_REINS_ID := Diag_rec.uw_reins_id ; " & _
                                            " ELSIF Diag_rec.dia_mode = 'DELETE'  THEN " & _
                                                     " DELETE FROM uw_reins_dx WHERE uw_reins_id = Diag_rec.uw_reins_id ; " & _
                                                     "  :P_UW_REINS_ID := NULL ; " & _
                                            " END IF ; " & _
                                " END LOOP ; " & _
                                             " :P_MESSAGE  := 'SUCCESS' ;" & _
                                " EXCEPTION " & _
                                             " WHEN OTHERS THEN " & _
                                             " :P_MESSAGE := SQLERRM ; " & _
                                             " ROLLBACK ; " & _
                    " END ; "

            cmd = New OracleCommand(Query, con)
            l_uw_reins_id = New OracleParameter("P_UW_REINS_ID", OracleType.Number, 10)
            l_uw_reins_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_uw_reins_id)

            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)

            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                returnvalue = "SUCCESS|" + errMsg.Value + " |" + l_uw_reins_id.Value.ToString
            Else
                returnvalue = "ERROR|" + errMsg.Value
            End If

        Catch ex As Exception
            returnvalue = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return returnvalue
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
