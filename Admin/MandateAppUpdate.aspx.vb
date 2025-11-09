'==============================================================================================================================================================================
'' Purpose : Mandatory App Update

'' Who                  When        What
''--------------------  ---------   --------------------------------------------------------------------------------------------------------------------------------------------
'' Nishanthi D,         25-Mar-2015   Initial
'' Nandhini A 
''
'' Sridevi K R          25-Mar-2020   Changed OracleOutputParameter datatype from Varchar to Char for Cloud migration
''
'' Priyadharshini P     06-Jul-2022   Changed P_APP_NAME size from 20 to 30 in MandateAppUpdate()

'' Rishi Priya V        03-Feb-2025   Added Sequence Number, Mandate Update Flag, Store Submission Timestamp(CST), Store Release Timestamp(CST) and Release Notes columns
'==================================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Collections.Generic
Partial Class Admin_MandateAppUpdate
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim Updkey As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetMandateAppUpdate(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AppVersionUpdates)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query, filterExpressionVal As String
        Dim UpdateList As New System.Collections.Generic.List(Of AppVersionUpdates)
        Dim Updates As AppVersionUpdates
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        If HttpContext.Current.Session("username") Is Nothing Then
            Updates = New AppVersionUpdates
            Updates.ErrMsg = "Session Expired"
            UpdateList.Add(Updates)
            Return UpdateList
        End If
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()

        For Each expression As GridFilterExpression In filterExpList

            If expression.FieldName = "store_submission_timestamp" Or expression.FieldName = "store_release_timestamp" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy hh.mm.ss.ffffff tt")
                End If
                filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            Else
                filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            End If

            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        If String.IsNullOrEmpty(sortExpression) Then
            sortExpression = "app_name, device_type, sequence_number DESC"
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " app_name, device_type, sequence_number desc", sortExpression)

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try

            query = " SELECT * FROM " &
                              " ( " &
                              " SELECT " &
                                " q.* " &
                                " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) RowCount " &
                              " FROM   " &
                                " ( " &
                                   " SELECT " &
                                       " mau.mand_app_upd_id " &
                                       " , ma.bundle_name   app_name " &
                                       " , mau.version_number" &
                                       " , mau.device_type " &
                                       " , mau.sequence_number " &
                                       " , mau.mandate_flag " &
                                       " , mau.store_submission_timestamp " &
                                       " , mau.store_release_timestamp " &
                                       " , mau.release_notes " &
                                       " , CASE WHEN mau.sequence_number = (SELECT MAX(ma.sequence_number) FROM mandate_app_updates ma WHERE ma.app_name = mau.app_name AND ma.device_type = mau.device_type) THEN 'Y' ELSE 'N' END AS highest_sequence_flag " &
                                   " FROM " &
                                       " mandate_app_updates mau" &
                                       " JOIN mobile_applications ma ON ( mau.app_name = ma.bundle_name )" &
                               ") q WHERE 1=1" & l_filterExpression.ToUpper &
              " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                Updates = New AppVersionUpdates
                Updates.app_name = dr("app_name").ToString
                Updates.version_number = dr("version_number").ToString
                Updates.device_type = dr("device_type").ToString
                Updates.mand_app_upd_id = dr("mand_app_upd_id").ToString
                If dr("sequence_number").ToString <> "" Then
                    Updates.sequence_number = dr("sequence_number").ToString
                Else
                    Updates.sequence_number = DBNull.Value.ToString
                End If
                Updates.mandate_flag = dr("mandate_flag").ToString
                If dr("store_submission_timestamp") Is DBNull.Value Then
                    Updates.store_submission_timestamp = dr("store_submission_timestamp").ToString
                Else
                    Updates.store_submission_timestamp = Format(dr("store_submission_timestamp"), "MM-dd-yyyy hh:mm tt").ToString
                End If
                If dr("store_release_timestamp") Is DBNull.Value Then
                    Updates.store_release_timestamp = dr("store_release_timestamp").ToString
                Else
                    Updates.store_release_timestamp = Format(dr("store_release_timestamp"), "MM-dd-yyyy hh:mm tt").ToString
                End If
                If dr("release_notes").ToString <> "" Then
                    Updates.release_notes = dr("release_notes").ToString
                Else
                    Updates.release_notes = DBNull.Value.ToString
                End If
                Updates.highest_sequence_flag = dr("highest_sequence_flag").ToString
                Updates.RowCount = dr("RowCount").ToString
                Updates.ErrMsg = "SUCCESS"
                UpdateList.Add(Updates)
            Next
        Catch ex As Exception
            Updates = New AppVersionUpdates
            Updates.ErrMsg = ex.Message.ToString.Replace("""", "'")
            UpdateList.Add(Updates)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return UpdateList
    End Function

    Public Class AppVersionUpdates
        Private _app_name As String
        Private _version_number As String
        Private _device_type As String
        Private _mand_app_upd_id As Int64
        Private _ErrMsg As String
        Private _sequence_number As String
        Private _mandate_flag As String
        Private _store_submission_timestamp As String
        Private _store_release_timestamp As String
        Private _release_notes As String
        Private _RowCount As String
        Private _highest_sequence_flag As String

        Public Property app_name() As String
            Get
                Return Me._app_name
            End Get
            Set(ByVal value As String)
                If Me._app_name <> value Then
                    Me._app_name = value
                End If
            End Set
        End Property

        Public Property version_number() As String
            Get
                Return Me._version_number
            End Get
            Set(ByVal value As String)
                If Me._version_number <> value Then
                    Me._version_number = value
                End If
            End Set
        End Property

        Public Property device_type() As String
            Get
                Return Me._device_type
            End Get
            Set(ByVal value As String)
                If Me._device_type <> value Then
                    Me._device_type = value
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

        Public Property mand_app_upd_id() As Int64
            Get
                Return Me._mand_app_upd_id
            End Get
            Set(ByVal value As Int64)
                If Me._mand_app_upd_id <> value Then
                    Me._mand_app_upd_id = value
                End If
            End Set
        End Property

        Public Property sequence_number() As String
            Get
                Return Me._sequence_number
            End Get
            Set(ByVal value As String)
                If Me._sequence_number <> value Then
                    Me._sequence_number = value
                End If
            End Set
        End Property

        Public Property mandate_flag() As String
            Get
                Return Me._mandate_flag
            End Get
            Set(ByVal value As String)
                If Me._mandate_flag <> value Then
                    Me._mandate_flag = value
                End If
            End Set
        End Property

        Public Property store_submission_timestamp() As String
            Get
                Return Me._store_submission_timestamp
            End Get
            Set(ByVal value As String)
                If Me._store_submission_timestamp <> value Then
                    Me._store_submission_timestamp = value
                End If
            End Set
        End Property

        Public Property store_release_timestamp() As String
            Get
                Return Me._store_release_timestamp
            End Get
            Set(ByVal value As String)
                If Me._store_release_timestamp <> value Then
                    Me._store_release_timestamp = value
                End If
            End Set
        End Property

        Public Property release_notes() As String
            Get
                Return Me._release_notes
            End Get
            Set(ByVal value As String)
                If Me._release_notes <> value Then
                    Me._release_notes = value
                End If
            End Set
        End Property

        Public Property highest_sequence_flag() As String
            Get
                Return Me._highest_sequence_flag
            End Get
            Set(ByVal value As String)
                If Me._highest_sequence_flag <> value Then
                    Me._highest_sequence_flag = value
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
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function MandateAppUpdate(ByVal Mode As String, ByVal mandAppUpdId As String, ByVal appName As String, ByVal deviceType As String, ByVal versionNumber As String, ByVal sequenceNumber As String, ByVal mandateFlag As String, ByVal storeSubmissionTimestamp As String, ByVal storeReleaseTimestamp As String, ByVal releaseNotes As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim ErrMsg, MandAppUpdtId As OracleParameter


        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()
        Try

            query = "DECLARE " &
                    "    l_err_point         NUMBER := 0 ; " &
                    "BEGIN" &
                    "   IF :P_MODE = 'INSERT' THEN " &
                    "       l_err_point := 1 ; " &
                    "    INSERT INTO " &
                    "       mandate_app_updates(" &
                    "                    app_name " &
                    "                   , device_type " &
                    "                   , version_number " &
                    "                   , sequence_number " &
                    "                   , mandate_flag " &
                    "                   , store_submission_timestamp " &
                    "                   , store_release_timestamp " &
                    "                   , release_notes " &
                    "                    ) " &
                    "       values( " &
                    "               :P_APP_NAME " &
                    "               , :P_DEVICE_TYPE " &
                    "               , :P_VERSION_NUMBER  " &
                    "               , :P_SEQUENCE_NUMBER   " &
                    "               , :P_MANDATE_FLAG " &
                    "               , :P_STORE_SUBMISSION_TIMESTAMP " &
                    "               , :P_STORE_RELEASE_TIMESTAMP " &
                    "               , :P_RELEASE_NOTES " &
                    "                  ) " &
                    "        RETURNING  " &
                    "              mand_app_upd_id  " &
                    "          INTO " &
                    "              :P_MAND_APP_UPD_ID ; " &
                    "   ELSIF :P_MODE = 'UPDATE' THEN " &
                    "       l_err_point := 2 ;" &
                    "    UPDATE " &
                    "        mandate_app_updates " &
                    "    SET  " &
                    "           app_name = :P_APP_NAME  " &
                    "            , device_type = :P_DEVICE_TYPE  " &
                    "            , version_number = :P_VERSION_NUMBER  " &
                    "            , sequence_number = :P_SEQUENCE_NUMBER    " &
                    "            , mandate_flag = :P_MANDATE_FLAG " &
                    "            , store_submission_timestamp = :P_STORE_SUBMISSION_TIMESTAMP " &
                    "            , store_release_timestamp = :P_STORE_RELEASE_TIMESTAMP " &
                    "            , release_notes = :P_RELEASE_NOTES " &
                    "    WHERE " &
                    "          mand_app_upd_id = :P_MAND_APP_UPD_ID ;" &
                    "   ELSIF :P_MODE = 'DELETE' THEN   " &
                    "       DELETE FROM mandate_app_updates WHERE mand_app_upd_id = :P_MAND_APP_UPD_ID ; " &
                    "   END IF ;" &
                    "        :P_MESSAGE := 'SUCCESS' ;" &
                    "    EXCEPTION " &
                    "        WHEN OTHERS THEN " &
                    "        :P_MESSAGE := 'ERROR' || l_err_point || ' IN MANAGE  MANDATES_APP_UPDATES- ' || SQLERRM ;" &
                    "        ROLLBACK ;" &
                    "  END; "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = Mode
            cmd.Parameters.Add("P_APP_NAME", OracleType.VarChar, 30).Value = appName.ToUpper()
            cmd.Parameters.Add("P_DEVICE_TYPE", OracleType.VarChar, 10).Value = deviceType.ToUpper()
            cmd.Parameters.Add("P_VERSION_NUMBER", OracleType.VarChar, 10).Value = versionNumber
            cmd.Parameters.Add("P_SEQUENCE_NUMBER", OracleType.VarChar, 30).Value = sequenceNumber
            cmd.Parameters.Add("P_MANDATE_FLAG", OracleType.VarChar, 1).Value = IIf(mandateFlag <> "", mandateFlag, DBNull.Value)
            If storeSubmissionTimestamp Is Nothing OrElse storeSubmissionTimestamp.ToString = "" Then
                cmd.Parameters.Add("P_STORE_SUBMISSION_TIMESTAMP", OracleType.DateTime).Value = DBNull.Value
            Else
                Dim submissionDate As DateTime = Convert.ToDateTime(storeSubmissionTimestamp)
                cmd.Parameters.Add("P_STORE_SUBMISSION_TIMESTAMP", OracleType.DateTime).Value = Format(submissionDate, "dd-MMM-yyyy hh:mm tt")
            End If
            If storeReleaseTimestamp Is Nothing OrElse storeReleaseTimestamp.ToString = "" Then
                cmd.Parameters.Add("P_STORE_RELEASE_TIMESTAMP", OracleType.DateTime).Value = DBNull.Value
            Else
                Dim releaseDate As DateTime = Convert.ToDateTime(storeReleaseTimestamp)
                cmd.Parameters.Add("P_STORE_RELEASE_TIMESTAMP", OracleType.DateTime).Value = Format(releaseDate, "dd-MMM-yyyy hh:mm tt")
            End If
            cmd.Parameters.Add("P_RELEASE_NOTES", OracleType.VarChar, 4000).Value = releaseNotes.ToUpper()
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            MandAppUpdtId = New OracleParameter("P_MAND_APP_UPD_ID", OracleType.Number, 10)
            MandAppUpdtId.Direction = Data.ParameterDirection.InputOutput
            If mandAppUpdId = "" Then
                MandAppUpdtId.Value = DBNull.Value
            Else
                MandAppUpdtId.Value = mandAppUpdId
            End If
            cmd.Parameters.Add(MandAppUpdtId)
            cmd.ExecuteNonQuery()

            '' Added by Sridevi On 03-25-2020
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                result = result + "|" + MandAppUpdtId.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAppName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim combodata As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daRole As New OracleDataAdapter
        Dim dtRole As New DataTable
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray()
            Return combodata
        End If

        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()

        If context("matchStr").ToString <> "" Then
            matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format("AND UPPER(app_name) LIKE '{0}' OR UPPER(bundle_name) LIKE '{0}'", matchStr)
        End If

        Try
            query = " SELECT                                     " &
                    "   mob_app_id                              " &
                    "   , app_name                              " &
                    "   , bundle_name                          " &
                    " FROM                  " &
                    "   mobile_applications        " &
                    " WHERE                 " &
                    "   1=1 " & EnterKeyCond &
                    " ORDER BY              " &
                    "   app_name      " &
                    "   , bundle_name      "
            cmd = New OracleCommand(query, con)
            daRole = New OracleDataAdapter(cmd)
            daRole.Fill(dtRole)
            For Each dtRow As DataRow In dtRole.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("bundle_name").ToString()
                itemData.Attributes("app_name") = dtRow("app_name").ToString()
                result.Add(itemData)
            Next
            combodata.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "ERROR"
            itemData.Value = "0"
            itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
            result.Add(itemData)
            combodata.Items = result.ToArray()
        Finally
            dtRole.Dispose()
            daRole.Dispose()
            con.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function

End Class
