'================================================
''  purpose : To Setup OnboardCarriers
''
''      Who            When            What
''  ----------      ----------      -----------
''  Kavitha N       19-Jul-2018       Initial
''  Kavitha N       18-sep-2018       Removed return false in Unwanted functions,Added RestrictEnterKey for RadTextBox.
''
'' Sridevi K R      07-Apr-2020       Changed Oracle Output Parameter datatype Varchar to Char - cloud migration
''==============================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class PM_SetupOnboardCarriers
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbCarriersCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCarriers(ByVal PageIndex As Int32, ByVal PageSize As Int32, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Carriers)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daCarriers As New OracleDataAdapter
        Dim dsCarriers As New DataSet
        Dim l_Carriers As New Carriers
        Dim CarriersList As New System.Collections.Generic.List(Of Carriers)
        Dim l_connstr As New ConnString
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim filterExp As String
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Carriers = New Carriers
            l_Carriers.ErrMsg = "Session Expired"
            CarriersList.Add(l_Carriers)
            Return CarriersList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "wf_carr_code, wf_carr_id", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionList
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp
            End If
            If l_filterExpression <> "" Then
                l_filterExpression = Replace(l_filterExpression, "wf_carr_name", "UPPER(wf_carr_name)")
            End If
        Next
        fromRecNo = (PageIndex * PageSize) + 1
        toRecNo = fromRecNo + PageSize - 1
        Try
            con.Open()
            query = " SELECT  * FROM " &
                    "   (                                                                                                       " &
                    "     SELECT                                                                                                " &
                    "               q.*                                                                                         " &
                    "               , Count(*) OVER() OnboardCarrierCnt                                                         " &
                    "               , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum                                         " &
                    "               , MAX(ROWNUM) OVER(PARTITION BY 1) rows_count                                               " &
                    "     FROM (                                                                                                " &
                    "              SELECT                                                                                       " &
                    "                     wf_carr_id                                                                            " &
                    "                   , wf_carr_code                                                                          " &
                    "                   , wf_carr_name                                                                          " &
                    "              FROM                                                                                         " &
                    "                   wf_Carriers                                                                             " &
                    "           ) q                                                                                             " &
                    "     WHERE                                                                                                 " &
                    "           1 = 1                                                                                           " &
                                l_filterExpression.ToUpper &
                    "  ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)
            daCarriers.SelectCommand = cmd
            daCarriers.Fill(dsCarriers)

            For Each dr As DataRow In dsCarriers.Tables(0).Rows
                l_Carriers = New Carriers
                l_Carriers.wf_carr_id = dr("wf_carr_id").ToString
                l_Carriers.wf_carr_code = dr("wf_carr_code").ToString
                l_Carriers.wf_carr_name = dr("wf_carr_name").ToString
                l_Carriers.RowCount = dr("OnboardCarrierCnt").ToString
                l_Carriers.ErrMsg = "SUCCESS"
                CarriersList.Add(l_Carriers)
            Next
        Catch ex As Exception
            l_Carriers = New Carriers
            l_Carriers.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CarriersList.Add(l_Carriers)
        Finally
            dsCarriers.Clear()
            daCarriers.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CarriersList
    End Function

    Public Class Carriers
        Private _wf_carr_id As String
        Private _wf_carr_code As String
        Private _wf_carr_name As String
        Private _RowCount As String
        Private _ErrMsg As String


        Public Property wf_carr_id() As String
            Get
                Return Me._wf_carr_id
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_id <> value Then
                    Me._wf_carr_id = value
                End If
            End Set
        End Property

        Public Property wf_carr_code() As String
            Get
                Return Me._wf_carr_code
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_code <> value Then
                    Me._wf_carr_code = value
                End If
            End Set
        End Property

        Public Property wf_carr_name() As String
            Get
                Return Me._wf_carr_name
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_name <> value Then
                    Me._wf_carr_name = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function CarriersSave(ByVal Mode As String, ByVal WfCarrierCode As String, ByVal WfCarrierName As String, ByVal WfCarrierId As String) As String

        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_WfCarrierId As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            con.Open()
            query = " DECLARE                                                                                       " &
                    "   l_err_point	NUMBER := 0 ;                                                                   " &
                    "   l_err_code  NUMBER ;                                                                           " &
                    " BEGIN                                                                                         " &
                    "   IF :P_MODE = 'INSERT' THEN                                                                  " &
                    "       l_err_point := 1 ;                                                                      " &
                    "  	    INSERT INTO                                                                             " &
                    "           wf_carriers (                                                                       " &
                    "               wf_carr_code                                                                    " &
                    "               , wf_carr_name                                                                  " &
                    "           )                                                                                   " &
                    "           VALUES (                                                                            " &
                    "                   :P_WF_CARR_CODE                                                             " &
                    "                   , :P_WF_CARR_NAME                                                           " &
                    " 	                )                                                                           " &
                    "       RETURNING                                                                               " &
                    "           wf_carr_id                                                                          " &
                    "       INTO                                                                                    " &
                    "           :P_WF_CARR_ID ;                                                                     " &
                    "   ELSIF :P_MODE = 'UPDATE' THEN                                                               " &
                    "       l_err_point := 2 ;                                                                      " &
                    "       UPDATE                                                                                  " &
                    "            wf_carriers                                                                        " &
                    "       SET                                                                                     " &
                    "            wf_carr_name  =  :P_WF_CARR_NAME                                                  " &
                    "       WHERE                                                                                   " &
                    "           wf_carr_id = :P_WF_CARR_ID ;                                                        " &
                    "   ELSIF :P_MODE = 'DELETE' THEN                                                               " &
                    "       l_err_point := 3 ;                                                                      " &
                    "       DELETE FROM wf_carriers WHERE wf_carr_id = :P_WF_CARR_ID ;                              " &
                    "   END IF ;                                                                                    " &
                    "   :P_MESSAGE:= 'SUCCESS' ;                                                                    " &
                    " EXCEPTION                                                                                     " &
                    "   WHEN OTHERS THEN                                                                            " &
                     "   l_err_code := SQLCODE ;                                                                     " &
                    "          IF l_err_code = -2292 THEN                                                           " &
                    "            :P_MESSAGE := 'CANNOT_DELETE_CARRIER' ;                                            " &
                    "          ELSIF l_err_code = -1 THEN                                                             " &
                    "              :P_MESSAGE := 'CARRIER_EXISTS' ;                                                 " &
                    "          ELSE                                                                                     " &
                    "       :P_MESSAGE := 'ERROR ' || l_err_point || ' IN SAVING WF CARRIER -  ' || SQLERRM ;       " &
                    "         END IF ;                                                                              " &
                    "       ROLLBACK ;                                                                              " &
                    " END ;   "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_WfCarrierId = New OracleParameter("P_WF_CARR_ID", OracleType.Number, 10)
            l_WfCarrierId.Direction = ParameterDirection.InputOutput
            If WfCarrierId = "" Then
                l_WfCarrierId.Value = DBNull.Value
            Else
                l_WfCarrierId.Value = WfCarrierId
            End If
            cmd.Parameters.Add(l_WfCarrierId)
            cmd.Parameters.Add("P_WF_CARR_CODE", OracleType.VarChar, 10).Value = IIf(WfCarrierCode <> "", WfCarrierCode, DBNull.Value)
            cmd.Parameters.Add("P_WF_CARR_NAME", OracleType.VarChar, 40).Value = IIf(WfCarrierName <> "", WfCarrierName, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = result + "|" + l_WfCarrierId.Value.ToString
                End If
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    Protected Sub Page_Unload(Sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
