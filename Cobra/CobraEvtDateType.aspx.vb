' ======================================================================================
''  Who                    When                  What  
'' ------------          -------------           -------
'' PRIYANKA.C.S.         05-July-2017            Initial
'' 
''  Remalin               02-Apr-2020          Change the datatype for oracle parameter from varchar to char for oracle migration
'=======================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.IO
Imports System.Data
Imports System.Web.Services.Protocols
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class CobraEvtDateType
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal Sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCobraEvtTypes(ByVal PageIndex As Int16, ByVal pageSize As Int16, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of CobraEvtTypes)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim CobraEvtTypes As New System.Collections.Generic.List(Of CobraEvtTypes)
        Dim l_CobraEvtTypes As New CobraEvtTypes
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim query As String = String.Empty, filterExpVal As String

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CobraEvtTypes = New CobraEvtTypes
            l_CobraEvtTypes.ErrMsg = "Session Expired"
            CobraEvtTypes.Add(l_CobraEvtTypes)
            Return CobraEvtTypes
        End If

        fromRecNo = (PageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "CBR_EVT_DT_CODE", sortExpression) & ",  CBR_EVT_DT_TYP_ID "

        Try
            query = " SELECT * " & _
                        "  FROM (  " & _
                                    "  SELECT a.* " & _
                                            "  , Count(*) OVER() CobraEvtDateClientRowCount   " & _
                                            "  , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " & _
                                    "  FROM (  " & _
                                                "  SELECT  " & _
                                                        " CBR_EVT_DT_TYP_ID " & _
                                                        " , CBR_EVT_DT_CODE " & _
                                                        "  , DESCRIPTION " & _
                                                        "  , SYSTEM_FLAG " & _
                                                "  FROM  " & _
                                                         "COBRA_EVENT_DATE_TYPES" & _
                                    "  ) " & _
                                    "a WHERE 1=1  " & filterExpression.ToUpper & _
                            "  ) " & _
                    " WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_CobraEvtTypes = New CobraEvtTypes
                l_CobraEvtTypes.CBR_EVT_DT_TYP_ID = dr("CBR_EVT_DT_TYP_ID").ToString
                l_CobraEvtTypes.CBR_EVT_DT_CODE = dr("CBR_EVT_DT_CODE").ToString
                l_CobraEvtTypes.DESCRIPTION = dr("DESCRIPTION").ToString
                l_CobraEvtTypes.SYSTEM_FLAG = dr("SYSTEM_FLAG").ToString
                l_CobraEvtTypes.CobraEvtDateClientRowCount = dr("CobraEvtDateClientRowCount").ToString
                l_CobraEvtTypes.ErrMsg = "SUCCESS"
                CobraEvtTypes.Add(l_CobraEvtTypes)
            Next


        Catch ex As Exception
            l_CobraEvtTypes = New CobraEvtTypes
            l_CobraEvtTypes.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CobraEvtTypes.Add(l_CobraEvtTypes)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CobraEvtTypes
    End Function

    Public Class CobraEvtTypes
        Private _CBR_EVT_DT_TYP_ID As String
        Private _CBR_EVT_DT_CODE As String
        Private _DESCRIPTION As String
        Private _SYSTEM_FLAG As String
        Private _ErrMsg As String
        Private _CobraEvtDateClientRowCount As Integer

        Public Property CBR_EVT_DT_TYP_ID As String
            Get
                Return _CBR_EVT_DT_TYP_ID
            End Get
            Set(ByVal value As String)
                If Me._CBR_EVT_DT_TYP_ID <> value Then
                    Me._CBR_EVT_DT_TYP_ID = value
                End If
            End Set
        End Property

        Public Property CBR_EVT_DT_CODE As String
            Get
                Return _CBR_EVT_DT_CODE
            End Get
            Set(ByVal value As String)
                If Me._CBR_EVT_DT_CODE <> value Then
                    Me._CBR_EVT_DT_CODE = value
                End If
            End Set
        End Property

        Public Property DESCRIPTION As String
            Get
                Return _DESCRIPTION
            End Get
            Set(ByVal value As String)
                If Me._DESCRIPTION <> value Then
                    Me._DESCRIPTION = value
                End If
            End Set
        End Property

        Public Property SYSTEM_FLAG As String
            Get
                Return _SYSTEM_FLAG
            End Get
            Set(ByVal value As String)
                If Me._SYSTEM_FLAG <> value Then
                    Me._SYSTEM_FLAG = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

        Public Property CobraEvtDateClientRowCount() As Integer
            Get
                Return Me._CobraEvtDateClientRowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._CobraEvtDateClientRowCount <> value) Then
                    Me._CobraEvtDateClientRowCount = value
                End If
            End Set
        End Property

    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageCobraEvtDateTypesXML(ByVal CobraEvtDateTypesXML As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim Evt_Id As New OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            query = " BEGIN " & _
                         " FOR date_rec IN " & _
                                       " ( " & _
                                               " SELECT " & _
                                                    " TRIM(EXTRACTVALUE(VALUE(X),'/CBR_EVENT_DATES/CBR_EVT_DT_TYP_ID'))	                 cbr_evt_dt_typ_id " & _
                                                    " ,TRIM(EXTRACTVALUE(VALUE(X),'/CBR_EVENT_DATES/CBR_EVT_DT_CODE'))	                 cbr_evt_dt_code " & _
                                                    " ,backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X),'/CBR_EVENT_DATES/DESCRIPTION')))	                     description " & _
                                                    " ,TRIM(EXTRACTVALUE(VALUE(X),'/CBR_EVENT_DATES/OPMODE'))		                     opmode " & _
                                                       " FROM " & _
                                                    " TABLE(XMLSEQUENCE(XMLTYPE(:P_CBR_DATES_XML).EXTRACT('/COBRA_EVENTS/CBR_EVENT_DATES'))) X " & _
                                              " ) " & _
                                             " LOOP " & _
                                                  " IF date_rec.opmode  =  'INSERT' THEN " & _
                                                           " INSERT INTO " & _
                                                                   " cobra_event_date_types " & _
                                                                        " ( " & _
                                                                            " cbr_evt_dt_code " & _
                                                                            " , description " & _
                                                                         " ) " & _
                                                                    " VALUES " & _
                                                                            " ( " & _
                                                                                " date_rec.cbr_evt_dt_code " & _
                                                                                " , date_rec.description " & _
                                                                            " )  " & _
                                                                    " RETURNING" & _
                                                                                 "   cbr_evt_dt_typ_id " & _
                                                                    " INTO " & _
                                                                                    " :P_CBR_EVT_DT_TYP_ID ; " & _
                                                                    " ELSIF date_rec.opmode = 'UPDATE' THEN " & _
                                                                    " UPDATE " & _
                                                                                            " cobra_event_date_types " & _
                                                                      " SET " & _
                                                                                            " description         = date_rec.description " & _
                                                                                    " WHERE " & _
                                                                                               " cbr_evt_dt_typ_id = date_rec.cbr_evt_dt_typ_id ; " & _
                                                                                               " :P_CBR_EVT_DT_TYP_ID := date_rec.cbr_evt_dt_typ_id ; " & _
                                                                                     " ELSIF date_rec.opmode = 'DELETE' THEN " & _
                                                                                           " DELETE FROM cobra_event_date_types WHERE  cbr_evt_dt_typ_id = date_rec.cbr_evt_dt_typ_id ; " & _
                                                                                           " :P_CBR_EVT_DT_TYP_ID := NULL ; " & _
                                                                                      " END IF ; " & _
                                                                                         " END LOOP ; " & _
                                                                                            " :P_MESSAGE := 'SUCCESS' ; " & _
                                                                                        " EXCEPTION " & _
                                                                                                " WHEN OTHERS THEN " & _
                                                                                                " :P_MESSAGE := 'ERROR IN MNG_COBRA_EVENT_DATE_TYPES - ' || SQLERRM ; " & _
                                                                                                " :P_CBR_EVT_DT_TYP_ID := NULL ; " & _
                                                                                                " ROLLBACK ; " & _
                                                                                        " END; "
            con.Open()

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CBR_DATES_XML", OracleType.Clob).Value = IIf(CobraEvtDateTypesXML = "", DBNull.Value, CobraEvtDateTypesXML)
            Evt_Id = New OracleParameter("P_CBR_EVT_DT_TYP_ID", OracleType.Number, 10)
            Evt_Id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Evt_Id)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()

        End Try
        Return result
    End Function
End Class
