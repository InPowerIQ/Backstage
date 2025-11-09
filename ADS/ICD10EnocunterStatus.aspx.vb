'================================================================================================================================
' Purpose : To ICD10 - Encounter Status.

'   Who                 When                What
'' --------             -------             -------
''  Bala                15-May-15           Intial
''
''  Revathy             15-Sep-2015         Changed for ComboBox issue.
'' ================================================================================================================================
'  Grid used
'  1. rgEncounterStatus - EntityDataSource - edsEncounterStatus
''
'' Manimaran.M          09-10-2015          To add Upload Function    
''
'' Revathy.p            11-02-15            Changes for Upper Case,Small case characters 
''
'' Revathy.p            11-12-2015          Changes for Show and hide filter.
''
'' Manimaran.M          01-Feb-2015         while adding new record, do not allow row select.To fix Style.
''
'' Surendar.R           13-Feb-2016         To add style sheet 
''
'' Gomathy
'' , Ramsekar.K         05-May-2017         Client Side Conversion
''
'' Sruthi G             27-Mar-2020         Cloud Migration
''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class ADS_ICD10EnocunterStatus
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetEncounterStatus(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of EncounterStatus)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daEncounterStatus As New OracleDataAdapter
        Dim dsEncounterStatus As New DataSet
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim EncounterStatusList As New System.Collections.Generic.List(Of EncounterStatus)
        Dim EncounterStatus As New EncounterStatus
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim ErrMsg As New OracleParameter
        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            EncounterStatus = New EncounterStatus
            EncounterStatus.ErrMsg = "Session Expired"
            EncounterStatusList.Add(EncounterStatus)
            Return EncounterStatusList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ", AddEncStaId "
        Else
            l_sortExpression = " ORDER BY StatusCode, StatusDescription, AddEncStaId" & ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = Replace(l_filterExpression, "STATUSCODE", "UPPER(STATUSCODE)")
            l_filterExpression = Replace(l_filterExpression, "STATUSDESCRIPTION", "UPPER(STATUSDESCRIPTION)")
            l_filterExpression = Replace(l_filterExpression, "STATUSTYPE", "UPPER(STATUSTYPE)")
        End If

        Try
            con.Open()

            query = "SELECT * FROM ( " & _
                                         " SELECT       " & _
                                                " q.*   " & _
                                                " , Count(*) OVER() EncounterStatusRowCount             " & _
                                                " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " & _
                                      " FROM ( " & _
                                                    " SELECT " & _
                                                        " add_enc_sta_id          AddEncStaId           " & _
                                                        " , enc_sta_code          StatusCode            " & _
                                                        " , enc_sta_desc          StatusDescription     " & _
                                                        " , enc_sta_type          StatusType            " & _
                                                     " FROM " & _
                                                        " addl_encounter_statuses                       " & _
                                             " ) q WHERE 1=1 " & l_filterExpression.ToUpper & _
                                     " )  WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daEncounterStatus.SelectCommand = cmd
            daEncounterStatus.Fill(dsEncounterStatus)

            For Each drEncounterStatus As DataRow In dsEncounterStatus.Tables(0).Rows
                EncounterStatus = New EncounterStatus
                EncounterStatus.AddEncStaId = drEncounterStatus("AddEncStaId").ToString
                EncounterStatus.StatusCode = drEncounterStatus("StatusCode").ToString
                EncounterStatus.StatusDescription = drEncounterStatus("StatusDescription").ToString
                EncounterStatus.StatusType = drEncounterStatus("StatusType").ToString
                EncounterStatus.EncounterStatusRowCount = drEncounterStatus("EncounterStatusRowCount").ToString
                EncounterStatus.ErrMsg = "SUCCESS"
                EncounterStatusList.Add(EncounterStatus)
            Next

        Catch ex As Exception
            EncounterStatus = New EncounterStatus
            EncounterStatus.ErrMsg = ex.Message.ToString.Replace("""", "'")
            EncounterStatusList.Add(EncounterStatus)
        Finally
            dsEncounterStatus.Clear()
            daEncounterStatus.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return EncounterStatusList
    End Function

    Public Class EncounterStatus
        Private _AddEncStaId As Int32
        Private _StatusCode As String
        Private _StatusDescription As String
        Private _StatusType As String
        Private _errMsg As String
        Private _EncounterStatusRowCount As Integer

        Public Property AddEncStaId() As Int32
            Get
                Return Me._AddEncStaId
            End Get
            Set(ByVal value As Int32)
                If Me._AddEncStaId <> value Then
                    Me._AddEncStaId = value
                End If
            End Set
        End Property

        Public Property StatusCode() As String
            Get
                Return Me._StatusCode
            End Get
            Set(ByVal value As String)
                If Me._StatusCode <> value Then
                    Me._StatusCode = value
                End If
            End Set
        End Property

        Public Property StatusDescription() As String
            Get
                Return Me._StatusDescription
            End Get
            Set(ByVal value As String)
                If Me._StatusDescription <> value Then
                    Me._StatusDescription = value
                End If
            End Set
        End Property

        Public Property StatusType() As String
            Get
                Return Me._StatusType
            End Get
            Set(ByVal value As String)
                If Me._StatusType <> value Then
                    Me._StatusType = value
                End If
            End Set
        End Property

        Public Property EncounterStatusRowCount() As Integer
            Get
                Return Me._EncounterStatusRowCount
            End Get
            Set(ByVal value As Integer)
                If Me._EncounterStatusRowCount <> value Then
                    Me._EncounterStatusRowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetEncounterInsStatus(ByVal mode As String, ByVal AddEncStaId As String, ByVal StatusCode As String, ByVal StatusDescription As String, ByVal StatusType As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, AddStaID As OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " BEGIN                         " & _
                    "   IF :P_MODE = 'INSERT' THEN  " & _
                    "       INSERT INTO             " & _
                    "           addl_encounter_statuses (   " & _
                    "                    enc_sta_code       " & _
                    "                  , enc_sta_desc       " & _
                    "                  , enc_sta_type       " & _
                    "                  )            " & _
                    "               VALUES (        " & _
                    "                    : P_ENC_STA_CODE   " & _
                    "                    , :P_ENC_STA_DESC  " & _
                    "                    , :P_ENC_STA_TYPE  " & _
                    "                    )          " & _
                    "              RETURNING  add_enc_sta_id  INTO :P_ADD_ENC_STA_ID ; " & _
                    "   ELSIF :P_MODE = 'DELETE' THEN       " & _
                    "       DELETE FROM  addl_encounter_statuses  WHERE add_enc_sta_id = :P_ADD_ENC_STA_ID ; " & _
                    "   END IF ;                  " & _
                    "   :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION     " & _
                    "   WHEN OTHERS THEN        " & _
                    "       :P_MESSAGE := 'ERROR - '  || SQLERRM ; " & _
                    "   ROLLBACK;   " & _
                    " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            AddStaID = New OracleParameter("P_ADD_ENC_STA_ID", OracleType.Number, 10)
            AddStaID.Direction = ParameterDirection.InputOutput
            AddStaID.Value = IIf(AddEncStaId <> "", AddEncStaId, DBNull.Value)
            cmd.Parameters.Add(AddStaID)

            cmd.Parameters.Add("P_ENC_STA_CODE", OracleType.VarChar, 2).Value = StatusCode
            cmd.Parameters.Add("P_ENC_STA_DESC", OracleType.VarChar, 120).Value = StatusDescription
            cmd.Parameters.Add("P_ENC_STA_TYPE", OracleType.VarChar, 10).Value = StatusType
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + AddStaID.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
