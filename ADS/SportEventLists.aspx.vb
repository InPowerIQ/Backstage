'================================================================================================================================
' Purpose : To set up sport event types, surface, season, venues, equipment

''  Who                  When                What
'' --------             -------             -------
'' Jeyashree            30-Mar-15           Intial

''================================================================================================================================
' Grid used
' rgSportEventTypes - EntityDataSource - edsSportEventTypes
' rgSportSeasons    - EntityDataSource - edsEventSportSeason
' rgEventVenues     - EntityDataSource - edsEventVenues
' rgEventSurface    - EntityDataSource - edsEventSurfaces
' rgEventEquip      - EntityDataSource - edsEventEquip
' 
''
'' Manimaran.M          09-10-2015          To add Upload Function    
''
'' Revathy.p            11-02-15            Changes for Upper Case,Small case characters        
''
'' Manimaran.M          12-NOV-15           To fix EventEquipment tab(Edit Problem)
''
'' Manimaran.M          02-Feb-16           While inserting the record,do not allow row select.Check Exception in EntityInserted
''
'' Surendar.R           13-Sep-16           To add style sheet 
''
'' Ramsekar.K, Meenakshi.P          12-May-17           Client Side Conversion.   
''
'' Sruthi G             27-Mar-2020                 Cloud migration
''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class ADS_SportEventLists
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    '' ----- Event Types Tab - Begin -----
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetEventTypes(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of EventTypes)
        Dim conEvntTyp As New OracleConnection
        Dim l_connstr As New ConnString
        conEvntTyp.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdEvntTyp As New OracleCommand
        Dim daEvntTyp As New OracleDataAdapter
        Dim dsEvntTyp As New DataSet
        Dim EventTyps As New EventTypes
        Dim queryEvntTyp As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim EvntTypList As New System.Collections.Generic.List(Of EventTypes)
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            EventTyps = New EventTypes
            EventTyps.ErrMsg = "Session Expired"
            EvntTypList.Add(EventTyps)
            Return EvntTypList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = Replace(l_filterExpression, "DESCRIPTION", "UPPER(DESCRIPTION)")
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY display_seq "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            conEvntTyp.Open()

            queryEvntTyp = " SELECT " & _
                                    " *     " & _
                           " FROM   " & _
                                    " (      " & _
                                        " SELECT " & _
                                            " 	q.*     " & _
                                            " 	, Count(*) OVER()                                   HeaderCnt	    " & _
                                            " 	, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum      	    " & _
                                            " 	, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count	    " & _
                                        " FROM  	" & _
                                            " 	(	    " & _
                                                    " SELECT    " & _
                                                        " 	sport_event_typ_id          " & _
                                                        " 	, display_seq               " & _
                                                        " 	, description               " & _
                                                        " 	, datalys_event_type_code   " & _
                                                        " 	, datalys_reporting_flag    " & _
                                                    " FROM      " & _
                                                        " 	sport_event_types	        " & _
                                                    " ORDER BY  " & _
                                                        " 	display_seq	                " & _
                                            " 	) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdEvntTyp = New OracleCommand(queryEvntTyp, conEvntTyp)
            daEvntTyp.SelectCommand = cmdEvntTyp
            daEvntTyp.Fill(dsEvntTyp)

            For Each drEvntTyp As DataRow In dsEvntTyp.Tables(0).Rows
                EventTyps = New EventTypes
                EventTyps.sport_event_typ_id = drEvntTyp("sport_event_typ_id").ToString
                EventTyps.display_seq = drEvntTyp("display_seq").ToString
                EventTyps.description = drEvntTyp("description").ToString
                EventTyps.datalys_event_type_code = drEvntTyp("datalys_event_type_code").ToString
                EventTyps.datalys_reporting_flag = drEvntTyp("datalys_reporting_flag").ToString
                EventTyps.RowCount = drEvntTyp("HeaderCnt").ToString
                EventTyps.ErrMsg = "SUCCESS"
                EvntTypList.Add(EventTyps)
            Next

        Catch ex As Exception
            EventTyps = New EventTypes
            EventTyps.ErrMsg = ex.Message.ToString.Replace("""", "'")
            EvntTypList.Add(EventTyps)
        Finally
            dsEvntTyp.Clear()
            daEvntTyp.Dispose()
            cmdEvntTyp.Dispose()
            conEvntTyp.Close()
        End Try
        Return EvntTypList
    End Function

    Public Class EventTypes
        Private _sport_event_typ_id As String
        Private _display_seq As String
        Private _description As String
        Private _datalys_event_type_code As String
        Private _datalys_reporting_flag As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property sport_event_typ_id() As String
            Get
                Return Me._sport_event_typ_id
            End Get
            Set(ByVal value As String)
                If Me._sport_event_typ_id <> value Then
                    Me._sport_event_typ_id = value
                End If
            End Set
        End Property

        Public Property display_seq() As String
            Get
                Return Me._display_seq
            End Get
            Set(ByVal value As String)
                If Me._display_seq <> value Then
                    Me._display_seq = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property datalys_event_type_code() As String
            Get
                Return Me._datalys_event_type_code
            End Get
            Set(ByVal value As String)
                If Me._datalys_event_type_code <> value Then
                    Me._datalys_event_type_code = value
                End If
            End Set
        End Property

        Public Property datalys_reporting_flag() As String
            Get
                Return Me._datalys_reporting_flag
            End Get
            Set(ByVal value As String)
                If Me._datalys_reporting_flag <> value Then
                    Me._datalys_reporting_flag = value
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

    '' ----- Event Types Tab - End -----

    '' ----- Event Seasons Tab - Begin -----

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetEventSeasons(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of EventSeasons)
        Dim conEvntSeason As New OracleConnection
        Dim l_connstr As New ConnString
        conEvntSeason.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdEvntSeason As New OracleCommand
        Dim daEvntSeason As New OracleDataAdapter
        Dim dsEvntSeason As New DataSet
        Dim EventSeason As New EventSeasons
        Dim queryEvntSeason As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim EvntSeasonList As New System.Collections.Generic.List(Of EventSeasons)
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            EventSeason = New EventSeasons
            EventSeason.ErrMsg = "Session Expired"
            EvntSeasonList.Add(EventSeason)
            Return EvntSeasonList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = Replace(l_filterExpression, "DESCRIPTION", "UPPER(DESCRIPTION)")
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY display_seq "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            conEvntSeason.Open()

            queryEvntSeason = " SELECT " & _
                                    " *     " & _
                           " FROM   " & _
                                    " (      " & _
                                        " SELECT " & _
                                            " 	q.*     " & _
                                            " 	, Count(*) OVER()                                   HeaderCnt	    " & _
                                            " 	, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum      	    " & _
                                            " 	, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count	    " & _
                                        " FROM  	" & _
                                            " 	(	    " & _
                                                    " SELECT    " & _
                                                        " 	sport_event_season_id       " & _
                                                        " 	, display_seq               " & _
                                                        " 	, description               " & _
                                                        " 	, datalys_season_code       " & _
                                                        " 	, datalys_reporting_flag    " & _
                                                    " FROM      " & _
                                                        " 	sport_event_seasons	        " & _
                                                    " ORDER BY  " & _
                                                        " 	display_seq	                " & _
                                            " 	) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdEvntSeason = New OracleCommand(queryEvntSeason, conEvntSeason)
            daEvntSeason.SelectCommand = cmdEvntSeason
            daEvntSeason.Fill(dsEvntSeason)

            For Each drEvntSeason As DataRow In dsEvntSeason.Tables(0).Rows
                EventSeason = New EventSeasons
                EventSeason.sport_event_season_id = drEvntSeason("sport_event_season_id").ToString
                EventSeason.display_seq = drEvntSeason("display_seq").ToString
                EventSeason.description = drEvntSeason("description").ToString
                EventSeason.datalys_season_code = drEvntSeason("datalys_season_code").ToString
                EventSeason.datalys_reporting_flag = drEvntSeason("datalys_reporting_flag").ToString
                EventSeason.RowCount = drEvntSeason("HeaderCnt").ToString
                EventSeason.ErrMsg = "SUCCESS"
                EvntSeasonList.Add(EventSeason)
            Next

        Catch ex As Exception
            EventSeason = New EventSeasons
            EventSeason.ErrMsg = ex.Message.ToString.Replace("""", "'")
            EvntSeasonList.Add(EventSeason)
        Finally
            dsEvntSeason.Clear()
            daEvntSeason.Dispose()
            cmdEvntSeason.Dispose()
            conEvntSeason.Close()
        End Try
        Return EvntSeasonList
    End Function

    Public Class EventSeasons
        Private _sport_event_season_id As String
        Private _display_seq As String
        Private _description As String
        Private _datalys_season_code As String
        Private _datalys_reporting_flag As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property sport_event_season_id() As String
            Get
                Return Me._sport_event_season_id
            End Get
            Set(ByVal value As String)
                If Me._sport_event_season_id <> value Then
                    Me._sport_event_season_id = value
                End If
            End Set
        End Property

        Public Property display_seq() As String
            Get
                Return Me._display_seq
            End Get
            Set(ByVal value As String)
                If Me._display_seq <> value Then
                    Me._display_seq = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property datalys_season_code() As String
            Get
                Return Me._datalys_season_code
            End Get
            Set(ByVal value As String)
                If Me._datalys_season_code <> value Then
                    Me._datalys_season_code = value
                End If
            End Set
        End Property

        Public Property datalys_reporting_flag() As String
            Get
                Return Me._datalys_reporting_flag
            End Get
            Set(ByVal value As String)
                If Me._datalys_reporting_flag <> value Then
                    Me._datalys_reporting_flag = value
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
    '' ----- Event Seasons Tab - End -----

    '' ----- Event Venues Tab - Begin -----
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetEventVenues(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of EventVenues)
        Dim conEvntVen As New OracleConnection
        Dim l_connstr As New ConnString
        conEvntVen.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdEvntVen As New OracleCommand
        Dim daEvntVen As New OracleDataAdapter
        Dim dsEvntVen As New DataSet
        Dim EventVen As New EventVenues
        Dim queryEvntVen As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim EvntVenList As New System.Collections.Generic.List(Of EventVenues)
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            EventVen = New EventVenues
            EventVen.ErrMsg = "Session Expired"
            EvntVenList.Add(EventVen)
            Return EvntVenList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = Replace(l_filterExpression, "DESCRIPTION", "UPPER(DESCRIPTION)")
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY display_seq "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            conEvntVen.Open()

            queryEvntVen = " SELECT " & _
                                    " *     " & _
                           " FROM   " & _
                                    " (      " & _
                                        " SELECT " & _
                                            " 	q.*     " & _
                                            " 	, Count(*) OVER()                                   HeaderCnt	    " & _
                                            " 	, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum      	    " & _
                                            " 	, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count	    " & _
                                        " FROM  	" & _
                                            " 	(	    " & _
                                                    " SELECT    " & _
                                                        " 	sport_event_ven_id          " & _
                                                        " 	, display_seq               " & _
                                                        " 	, description               " & _
                                                    " FROM      " & _
                                                        " 	sport_event_venues	        " & _
                                                    " ORDER BY  " & _
                                                        " 	display_seq	                " & _
                                            " 	) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdEvntVen = New OracleCommand(queryEvntVen, conEvntVen)
            daEvntVen.SelectCommand = cmdEvntVen
            daEvntVen.Fill(dsEvntVen)

            For Each drEvntVen As DataRow In dsEvntVen.Tables(0).Rows
                EventVen = New EventVenues
                EventVen.sport_event_ven_id = drEvntVen("sport_event_ven_id").ToString
                EventVen.display_seq = drEvntVen("display_seq").ToString
                EventVen.description = drEvntVen("description").ToString
                EventVen.RowCount = drEvntVen("HeaderCnt").ToString
                EventVen.ErrMsg = "SUCCESS"
                EvntVenList.Add(EventVen)
            Next

        Catch ex As Exception
            EventVen = New EventVenues
            EventVen.ErrMsg = ex.Message.ToString.Replace("""", "'")
            EvntVenList.Add(EventVen)
        Finally
            dsEvntVen.Clear()
            daEvntVen.Dispose()
            cmdEvntVen.Dispose()
            conEvntVen.Close()
        End Try
        Return EvntVenList
    End Function

    Public Class EventVenues
        Private _sport_event_ven_id As String
        Private _display_seq As String
        Private _description As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property sport_event_ven_id() As String
            Get
                Return Me._sport_event_ven_id
            End Get
            Set(ByVal value As String)
                If Me._sport_event_ven_id <> value Then
                    Me._sport_event_ven_id = value
                End If
            End Set
        End Property

        Public Property display_seq() As String
            Get
                Return Me._display_seq
            End Get
            Set(ByVal value As String)
                If Me._display_seq <> value Then
                    Me._display_seq = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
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
    '' ----- Event Venues Tab - End -----

    '' ----- Event Surfaces Tab - Begin -----
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetEventSurfaces(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of EventSurfaces)
        Dim conEvntSurf As New OracleConnection
        Dim l_connstr As New ConnString
        conEvntSurf.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdEvntSurf As New OracleCommand
        Dim daEvntSurf As New OracleDataAdapter
        Dim dsEvntSurf As New DataSet
        Dim EventSurf As New EventSurfaces
        Dim queryEvntSurf As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim EvntSurfList As New System.Collections.Generic.List(Of EventSurfaces)
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            EventSurf = New EventSurfaces
            EventSurf.ErrMsg = "Session Expired"
            EvntSurfList.Add(EventSurf)
            Return EvntSurfList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = Replace(l_filterExpression, "DESCRIPTION", "UPPER(DESCRIPTION)")
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY display_seq "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            conEvntSurf.Open()

            queryEvntSurf = " SELECT " & _
                                    " *     " & _
                           " FROM   " & _
                                    " (      " & _
                                        " SELECT " & _
                                            " 	q.*     " & _
                                            " 	, Count(*) OVER()                                   HeaderCnt	    " & _
                                            " 	, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum      	    " & _
                                            " 	, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count	    " & _
                                        " FROM  	" & _
                                            " 	(	    " & _
                                                    " SELECT    " & _
                                                        " 	sport_event_sur_id          " & _
                                                        " 	, display_seq               " & _
                                                        " 	, description               " & _
                                                        " 	, datalys_surface_code      " & _
                                                        " 	, datalys_reporting_flag    " & _
                                                    " FROM      " & _
                                                        " 	sport_event_surfaces	    " & _
                                                    " ORDER BY  " & _
                                                        " 	display_seq	                " & _
                                            " 	) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdEvntSurf = New OracleCommand(queryEvntSurf, conEvntSurf)
            daEvntSurf.SelectCommand = cmdEvntSurf
            daEvntSurf.Fill(dsEvntSurf)

            For Each drEvntSurf As DataRow In dsEvntSurf.Tables(0).Rows
                EventSurf = New EventSurfaces
                EventSurf.sport_event_sur_id = drEvntSurf("sport_event_sur_id").ToString
                EventSurf.display_seq = drEvntSurf("display_seq").ToString
                EventSurf.description = drEvntSurf("description").ToString
                EventSurf.datalys_surface_code = drEvntSurf("datalys_surface_code").ToString
                EventSurf.datalys_reporting_flag = drEvntSurf("datalys_reporting_flag").ToString
                EventSurf.RowCount = drEvntSurf("HeaderCnt").ToString
                EventSurf.ErrMsg = "SUCCESS"
                EvntSurfList.Add(EventSurf)
            Next

        Catch ex As Exception
            EventSurf = New EventSurfaces
            EventSurf.ErrMsg = ex.Message.ToString.Replace("""", "'")
            EvntSurfList.Add(EventSurf)
        Finally
            dsEvntSurf.Clear()
            daEvntSurf.Dispose()
            cmdEvntSurf.Dispose()
            conEvntSurf.Close()
        End Try
        Return EvntSurfList
    End Function

    Public Class EventSurfaces
        Private _sport_event_sur_id As String
        Private _display_seq As String
        Private _description As String
        Private _datalys_surface_code As String
        Private _datalys_reporting_flag As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property sport_event_sur_id() As String
            Get
                Return Me._sport_event_sur_id
            End Get
            Set(ByVal value As String)
                If Me._sport_event_sur_id <> value Then
                    Me._sport_event_sur_id = value
                End If
            End Set
        End Property

        Public Property display_seq() As String
            Get
                Return Me._display_seq
            End Get
            Set(ByVal value As String)
                If Me._display_seq <> value Then
                    Me._display_seq = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property datalys_surface_code() As String
            Get
                Return Me._datalys_surface_code
            End Get
            Set(ByVal value As String)
                If Me._datalys_surface_code <> value Then
                    Me._datalys_surface_code = value
                End If
            End Set
        End Property

        Public Property datalys_reporting_flag() As String
            Get
                Return Me._datalys_reporting_flag
            End Get
            Set(ByVal value As String)
                If Me._datalys_reporting_flag <> value Then
                    Me._datalys_reporting_flag = value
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
    '' ----- Event Surfaces Tab - End -----

    '' ----- Event Equipment Tab - Begin -----
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetEventEquipment(ByVal pageIndex As String, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of EventEquipment)
        Dim conEvntEquip As New OracleConnection
        Dim l_connstr As New ConnString
        conEvntEquip.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdEvntEquip As New OracleCommand
        Dim daEvntEquip As New OracleDataAdapter
        Dim dsEvntEquip As New DataSet
        Dim EventEquip As New EventEquipment
        Dim queryEvntEquip As String = ""
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim EvntEquipList As New System.Collections.Generic.List(Of EventEquipment)
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            EventEquip = New EventEquipment
            EventEquip.ErrMsg = "Session Expired"
            EvntEquipList.Add(EventEquip)
            Return EvntEquipList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = Replace(l_filterExpression, "DESCRIPTION", "UPPER(DESCRIPTION)")
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & " , display_seq"
        Else
            l_sortExpressions = " ORDER BY display_seq " & ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            conEvntEquip.Open()

            queryEvntEquip = " SELECT " & _
                                    " *     " & _
                           " FROM   " & _
                                    " (      " & _
                                        " SELECT " & _
                                            " 	q.*     " & _
                                            " 	, Count(*) OVER()                                   HeaderCnt	    " & _
                                            " 	, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum      	    " & _
                                            " 	, MAX(ROWNUM) OVER ( PARTITION BY 1 )               rows_count	    " & _
                                        " FROM  	" & _
                                            " 	(	    " & _
                                                    " SELECT    " & _
                                                        " 	sport_event_equip_id        " & _
                                                        " 	, display_seq               " & _
                                                        " 	, description               " & _
                                                    " FROM      " & _
                                                        " 	sport_event_equipment	    " & l_sortExpressions & _
                                            " 	) q WHERE 1 = 1 " & l_filterExpression.ToUpper & _
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdEvntEquip = New OracleCommand(queryEvntEquip, conEvntEquip)
            daEvntEquip.SelectCommand = cmdEvntEquip
            daEvntEquip.Fill(dsEvntEquip)

            For Each drEvntEquip As DataRow In dsEvntEquip.Tables(0).Rows
                EventEquip = New EventEquipment
                EventEquip.sport_event_equip_id = drEvntEquip("sport_event_equip_id").ToString
                EventEquip.display_seq = drEvntEquip("display_seq").ToString
                EventEquip.description = drEvntEquip("description").ToString
                EventEquip.RowCount = drEvntEquip("HeaderCnt").ToString
                EventEquip.ErrMsg = "SUCCESS"
                EvntEquipList.Add(EventEquip)
            Next

        Catch ex As Exception
            EventEquip = New EventEquipment
            EventEquip.ErrMsg = ex.Message.ToString.Replace("""", "'")
            EvntEquipList.Add(EventEquip)
        Finally
            dsEvntEquip.Clear()
            daEvntEquip.Dispose()
            cmdEvntEquip.Dispose()
            conEvntEquip.Close()
        End Try
        Return EvntEquipList
    End Function

    Public Class EventEquipment
        Private _sport_event_equip_id As String
        Private _display_seq As String
        Private _description As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property sport_event_equip_id() As String
            Get
                Return Me._sport_event_equip_id
            End Get
            Set(ByVal value As String)
                If Me._sport_event_equip_id <> value Then
                    Me._sport_event_equip_id = value
                End If
            End Set
        End Property

        Public Property display_seq() As String
            Get
                Return Me._display_seq
            End Get
            Set(ByVal value As String)
                If Me._display_seq <> value Then
                    Me._display_seq = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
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
    '' ----- Event Equipment Tab - End -----
    '' ----- Event Types Tab - Begin -----

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageEventTypes(ByVal EventTypeMode As String, ByVal SportEventTypesID As String, ByVal Disp_Seq_Type As String, ByVal DescType As String, ByVal Datalys_Rept_Flag_Type As String, ByVal Datalys_Type_Code As String) As String
        Dim l_ConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim Errmsg, SportEveID As OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCESS"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " DECLARE " & _
                    "     l_msg	VARCHAR2(4000) ;  " & _
                    " BEGIN " & _
                    "     IF :P_EVENTTYPEMODE = 'INSERT' THEN  " & _
                    "         INSERT INTO " & _
                    "             sport_event_types ( " & _
                    "             display_seq " & _
                    "             , description " & _
                    "             , datalys_event_type_code " & _
                    "             , datalys_reporting_flag " & _
                    "             )" & _
                    "          VALUES ( " & _
                    "               :P_DISPLAY_seq " & _
                    "                , :P_DESCRIPTION " & _
                    "                , :P_DATALYS_EVENT_TYPE_CODE " & _
                    "                , :P_DATALYS_REPORTING_FLAG " & _
                    "                )" & _
                    "           RETURNING " & _
                                    " SPORT_EVENT_TYP_ID " & _
                    "           INTO" & _
                    "               :P_SPORT_EVENT_TYP_ID ; " & _
                    "   ELSIF :P_EVENTTYPEMODE = 'UPDATE' THEN " & _
                    "      UPDATE  " & _
                    "          sport_event_types  " & _
                    "       SET " & _
                    "            display_seq = :P_DISPLAY_seq " & _
                    "             , description = :P_DESCRIPTION " & _
                    "             , datalys_event_type_code = :P_DATALYS_EVENT_TYPE_CODE " & _
                    "             , datalys_reporting_flag = :P_DATALYS_REPORTING_FLAG" & _
                    "       WHERE  " & _
                    "           SPORT_EVENT_TYP_ID = :P_SPORT_EVENT_TYP_ID ; " & _
                    "  ELSIF :P_EVENTTYPEMODE = 'DELETE' THEN " & _
                    "        DELETE FROM sport_event_types WHERE SPORT_EVENT_TYP_ID = :P_SPORT_EVENT_TYP_ID ; " & _
                    " END IF ; " & _
                    "   :P_MESSAGE := 'SUCCESS' ; " & _
                    "  Exception  " & _
                    "   WHEN OTHERS THEN " & _
                    "       :P_MESSAGE := 'ERROR - ' || SQLERRM ; " & _
                    "         ROLLBACK ; " & _
                        "  END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            SportEveID = New OracleParameter("P_SPORT_EVENT_TYP_ID", OracleType.Number, 10)
            SportEveID.Direction = ParameterDirection.InputOutput
            SportEveID.Value = IIf(SportEventTypesID <> "", SportEventTypesID, DBNull.Value)
            cmd.Parameters.Add(SportEveID)
            cmd.Parameters.Add("P_DISPLAY_SEQ", OracleType.Number, 3).Value = IIf(Disp_Seq_Type <> "", Disp_Seq_Type, DBNull.Value)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = DescType
            cmd.Parameters.Add("P_DATALYS_EVENT_TYPE_CODE", OracleType.VarChar, 10).Value = Datalys_Type_Code
            cmd.Parameters.Add("P_DATALYS_REPORTING_FLAG", OracleType.VarChar, 1).Value = Datalys_Rept_Flag_Type
            cmd.Parameters.Add("P_EVENTTYPEMODE", OracleType.VarChar, 20).Value = EventTypeMode
            Errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            Errmsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Errmsg)

            cmd.ExecuteNonQuery()
            Errmsg.Value = Errmsg.Value.ToString().Trim()
            If Errmsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + SportEveID.Value.ToString
            Else
                result = "ERROR|" + Errmsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    '' ----- Event Types Tab - End -----
    '' ----- Event Season Tab - Begin -----

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageEventSeasons(ByVal EventSeasonMode As String, ByVal SportEventSeasonID As String, ByVal Disp_Seq_Season As String, DescSeason As String, ByVal Datalys_Rept_Flag_Season As String, ByVal Datalys_Season_Code As String) As String
        Dim l_ConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, SportSeaID As OracleParameter
        Dim query As String
        Dim result As String = "SUCCESS|"


        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " DECLARE " & _
                        "     l_msg	VARCHAR2(4000) ;  " & _
                        " BEGIN " & _
                        "     IF :P_EVENT_SEASON_MODE = 'INSERT' THEN  " & _
                        "         INSERT INTO " & _
                        "             sport_event_seasons ( " & _
                        "              display_seq" & _
                        "             , description " & _
                        "             , datalys_season_code " & _
                        "             , datalys_reporting_flag " & _
                        "             )" & _
                        "          VALUES ( " & _
                        "               :P_DISPLAY_SEQ " & _
                        "                , :P_DESCRIPTION " & _
                        "                , :P_DATALYS_SEASON_CODE " & _
                        "                , :P_DATALYS_REPORTING_FLAG " & _
                        "                )" & _
                        "           RETURNING " & _
                                        " SPORT_EVENT_SEASON_ID" & _
                        "           INTO" & _
                        "               :P_SPORT_EVENT_SEASON_ID; " & _
                        "   ELSIF :P_EVENT_SEASON_MODE = 'UPDATE' THEN " & _
                        "      UPDATE  " & _
                        "          sport_event_seasons " & _
                        "       SET " & _
                        "            display_seq =  :P_DISPLAY_SEQ " & _
                        "             , description =   :P_DESCRIPTION " & _
                        "             , datalys_season_code = :P_DATALYS_SEASON_CODE " & _
                        "             , datalys_reporting_flag = :P_DATALYS_REPORTING_FLAG " & _
                        "       WHERE  " & _
                        "           SPORT_EVENT_SEASON_ID = :P_SPORT_EVENT_SEASON_ID ; " & _
                        "  ELSIF :P_EVENT_SEASON_MODE = 'DELETE' THEN " & _
                        "        DELETE FROM sport_event_seasons  WHERE SPORT_EVENT_SEASON_ID = :P_SPORT_EVENT_SEASON_ID ; " & _
                        " END IF ; " & _
                        "   :P_MESSAGE := 'SUCCESS' ; " & _
                        "  Exception  " & _
                        "   WHEN OTHERS THEN " & _
                        "       :P_MESSAGE := 'ERROR - ' || SQLERRM ; " & _
                        "         ROLLBACK ; " & _
                            "  END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            SportSeaID = New OracleParameter("P_SPORT_EVENT_SEASON_ID", OracleType.Number, 10)
            SportSeaID.Direction = ParameterDirection.InputOutput
            SportSeaID.Value = IIf(SportEventSeasonID <> "", SportEventSeasonID, DBNull.Value)
            cmd.Parameters.Add(SportSeaID)
            cmd.Parameters.Add("P_DISPLAY_SEQ", OracleType.Number, 3).Value = IIf(Disp_Seq_Season <> "", Disp_Seq_Season, DBNull.Value)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = DescSeason
            cmd.Parameters.Add("P_DATALYS_SEASON_CODE", OracleType.VarChar, 10).Value = Datalys_Season_Code
            cmd.Parameters.Add("P_DATALYS_REPORTING_FLAG", OracleType.VarChar, 1).Value = Datalys_Rept_Flag_Season
            cmd.Parameters.Add("P_EVENT_SEASON_MODE", OracleType.VarChar, 20).Value = EventSeasonMode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + SportSeaID.Value.ToString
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
    '' ----- Event Season Tab - End -----
    '' ----- Event Venue Tab - Begin -----

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageEventVenues(ByVal EventVenueMode As String, ByVal SportEventVenID As String, ByVal Disp_Seq_Venue As String, ByVal DescVenue As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, SportVenID As OracleParameter
        Dim query As String
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " DECLARE " & _
                    "     l_msg	VARCHAR2(4000) ;  " & _
                    " BEGIN " & _
                    "     IF :P_EVENT_VENUE_MODE = 'INSERT' THEN  " & _
                    "         INSERT INTO " & _
                    "             sport_event_venues ( " & _
                    "              display_seq" & _
                    "             , description " & _
                    "             )" & _
                    "          VALUES ( " & _
                    "               :P_DISPLAY_SEQ " & _
                    "                , :P_DESCRIPTION " & _
                    "                )" & _
                    "           RETURNING " & _
                                    " SPORT_EVENT_VEN_ID" & _
                    "           INTO" & _
                    "               :P_SPORT_EVENT_VEN_ID; " & _
                    "   ELSIF :P_EVENT_VENUE_MODE = 'UPDATE' THEN " & _
                    "      UPDATE  " & _
                    "          sport_event_venues " & _
                    "       SET " & _
                    "            display_seq =  :P_DISPLAY_SEQ " & _
                    "             , description =  :P_DESCRIPTION" & _
                    "       WHERE  " & _
                    "           SPORT_EVENT_VEN_ID = :P_SPORT_EVENT_VEN_ID ; " & _
                    "  ELSIF :P_EVENT_VENUE_MODE= 'DELETE' THEN " & _
                    "        DELETE FROM sport_event_venues  WHERE SPORT_EVENT_VEN_ID = :P_SPORT_EVENT_VEN_ID ; " & _
                    " END IF ; " & _
                    "   :P_MESSAGE := 'SUCCESS' ; " & _
                    "  Exception  " & _
                    "   WHEN OTHERS THEN " & _
                    "       :P_MESSAGE := 'ERROR - ' || SQLERRM ; " & _
                    "         ROLLBACK ; " & _
                        "  END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            SportVenID = New OracleParameter("P_SPORT_EVENT_VEN_ID", OracleType.Number, 10)
            SportVenID.Direction = ParameterDirection.InputOutput
            SportVenID.Value = IIf(SportEventVenID <> "", SportEventVenID, DBNull.Value)
            cmd.Parameters.Add(SportVenID)
            cmd.Parameters.Add("P_DISPLAY_SEQ", OracleType.Number, 3).Value = IIf(Disp_Seq_Venue <> "", Disp_Seq_Venue, DBNull.Value)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = DescVenue
            cmd.Parameters.Add("P_EVENT_VENUE_MODE", OracleType.VarChar, 20).Value = EventVenueMode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + SportVenID.Value.ToString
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
    '' ----- Event Venue Tab - End -----
    '' ----- Event Surface Tab - Begin -----

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageEventSurfaces(ByVal EventSurfaceMode As String, ByVal SportEventSurID As String, ByVal Disp_Seq_Surf As String, ByVal DescSurf As String, ByVal Datalys_Rept_Flag_surf As String, ByVal Datalys_surf_Code As String) As String
        Dim l_ConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, SportSurID As OracleParameter
        Dim query As String
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " DECLARE " & _
                    "     l_msg	VARCHAR2(4000) ;  " & _
                    " BEGIN " & _
                    "     IF :P_EVENT_SURFACE_MODE = 'INSERT' THEN  " & _
                    "         INSERT INTO " & _
                    "             sport_event_surfaces ( " & _
                    "              display_seq" & _
                    "             , description " & _
                    "             , datalys_surface_code " & _
                    "             , datalys_reporting_flag " & _
                    "             )" & _
                    "          VALUES ( " & _
                    "               :P_DISPLAY_SEQ " & _
                    "                , :P_DESCRIPTION " & _
                    "                , :P_DATALYS_SURFACE_CODE " & _
                    "                , :P_DATALYS_REPORTING_FLAG " & _
                    "                )" & _
                    "           RETURNING " & _
                                    " SPORT_EVENT_SUR_ID" & _
                    "           INTO" & _
                    "               :P_SPORT_EVENT_SUR_ID; " & _
                    "   ELSIF :P_EVENT_SURFACE_MODE = 'UPDATE' THEN " & _
                    "      UPDATE  " & _
                    "          sport_event_surfaces " & _
                    "       SET " & _
                    "            display_seq =  :P_DISPLAY_SEQ " & _
                    "             , description =  :P_DESCRIPTION " & _
                    "             , datalys_surface_code = :P_DATALYS_SURFACE_CODE " & _
                    "             , datalys_reporting_flag = :P_DATALYS_REPORTING_FLAG " & _
                    "       WHERE  " & _
                    "           SPORT_EVENT_SUR_ID = :P_SPORT_EVENT_SUR_ID ; " & _
                    "  ELSIF :P_EVENT_SURFACE_MODE= 'DELETE' THEN " & _
                    "        DELETE FROM sport_event_surfaces  WHERE SPORT_EVENT_SUR_ID = :P_SPORT_EVENT_SUR_ID ; " & _
                    " END IF ; " & _
                    "   :P_MESSAGE := 'SUCCESS' ; " & _
                    "  Exception  " & _
                    "   WHEN OTHERS THEN " & _
                    "       :P_MESSAGE := 'ERROR - ' || SQLERRM ; " & _
                    "         ROLLBACK ; " & _
                        "  END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            SportSurID = New OracleParameter("P_SPORT_EVENT_SUR_ID", OracleType.Number, 10)
            SportSurID.Direction = ParameterDirection.InputOutput
            SportSurID.Value = IIf(SportEventSurID <> "", SportEventSurID, DBNull.Value)
            cmd.Parameters.Add(SportSurID)
            cmd.Parameters.Add("P_DISPLAY_SEQ", OracleType.Number, 3).Value = IIf(Disp_Seq_Surf <> "", Disp_Seq_Surf, DBNull.Value)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = DescSurf
            cmd.Parameters.Add("P_DATALYS_SURFACE_CODE", OracleType.VarChar, 10).Value = Datalys_surf_Code
            cmd.Parameters.Add("P_DATALYS_REPORTING_FLAG", OracleType.VarChar, 1).Value = Datalys_Rept_Flag_surf
            cmd.Parameters.Add("P_EVENT_SURFACE_MODE", OracleType.VarChar, 20).Value = EventSurfaceMode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + SportSurID.Value.ToString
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
    '' ----- Event surface Tab - End -----
    '' ----- Event Equipment Tab - Begin -----

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageEventEquip(ByVal EventEquipMode As String, ByVal SportEventEquipID As String, ByVal Disp_Seq_Equip As String, ByVal DescEquip As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, SportEquipID As OracleParameter
        Dim query As String
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " DECLARE " & _
                    "     l_msg	VARCHAR2(4000) ;  " & _
                    " BEGIN " & _
                    "     IF :P_EVENT_EQUIP_MODE = 'INSERT' THEN  " & _
                    "         INSERT INTO " & _
                    "             sport_event_equipment ( " & _
                    "              display_seq" & _
                    "             , description " & _
                    "             )" & _
                    "          VALUES ( " & _
                    "               :P_DISPLAY_SEQ " & _
                    "                , :P_DESCRIPTION " & _
                    "                )" & _
                    "           RETURNING " & _
                                    " SPORT_EVENT_EQUIP_ID" & _
                    "           INTO" & _
                    "               :P_SPORT_EVENT_EQUIP_ID; " & _
                    "   ELSIF :P_EVENT_EQUIP_MODE = 'UPDATE' THEN " & _
                    "      UPDATE  " & _
                    "          sport_event_equipment " & _
                    "       SET " & _
                    "            display_seq =  :P_DISPLAY_SEQ " & _
                    "             , description =   : P_DESCRIPTION " & _
                    "       WHERE  " & _
                    "           SPORT_EVENT_EQUIP_ID = :P_SPORT_EVENT_EQUIP_ID ; " & _
                    "  ELSIF :P_EVENT_EQUIP_MODE= 'DELETE' THEN " & _
                    "        DELETE FROM sport_event_equipment  WHERE SPORT_EVENT_EQUIP_ID = :P_SPORT_EVENT_EQUIP_ID ; " & _
                    " END IF ; " & _
                    "   :P_MESSAGE := 'SUCCESS' ; " & _
                    "  Exception  " & _
                    "   WHEN OTHERS THEN " & _
                    "       :P_MESSAGE := 'ERROR - ' || SQLERRM ; " & _
                    "         ROLLBACK ; " & _
                        "  END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            SportEquipID = New OracleParameter("P_SPORT_EVENT_EQUIP_ID", OracleType.Number, 10)
            SportEquipID.Direction = ParameterDirection.InputOutput
            SportEquipID.Value = IIf(SportEventEquipID <> "", SportEventEquipID, DBNull.Value)
            cmd.Parameters.Add(SportEquipID)
            cmd.Parameters.Add("P_DISPLAY_SEQ", OracleType.Number, 3).Value = IIf(Disp_Seq_Equip <> "", Disp_Seq_Equip, DBNull.Value)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = DescEquip
            cmd.Parameters.Add("P_EVENT_EQUIP_MODE", OracleType.VarChar, 20).Value = EventEquipMode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + SportEquipID.Value.ToString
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
'' ----- Event Equipment Tab - End -----
