'=============================================================================================
'' Purpose :    To Manage Initial Athletic Trainer Evaluation Codes
''
''============================================================================================
'' Modification History :
''
''   Who                                When                What  
'' -------------------------------------------------------------------------------------------
''  Shankari                            06-Apr-2017         Initial
'' 
''  Saranya R                           13-Apr-2017         To expose charge amount in the grid.
''
''  Muralidharan N                      07-Jun-2019         Removed the procedure code and charge amount columns in rgInitialATEvalCodes 
''                                                          and added new grid(rgInitialEvalTypes)
''
''  Poorna K                            09-Apr-2020         Changed the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                                          To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''=======================================================================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.IO
Imports System.Data
Imports System.Web.Services.Protocols
Imports System.Collections.Generic
Imports System.Web.Services


Partial Class PM_InitialATEvalCodes
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRecordInitATEvalCodes(ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of InitalATEvalCodes)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim InitialATEvalCode As New System.Collections.Generic.List(Of InitalATEvalCodes)
        Dim l_initATEvalCode As New InitalATEvalCodes
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim query As String = String.Empty, filterExpVal As String
        Dim wsAccount As New wsAccount
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_initATEvalCode.ErrMsg = "Session Expired"
            InitialATEvalCode.Add(l_initATEvalCode)
            Return InitialATEvalCode
        End If

        fromRecNo = (pageIndex * pageSize) + 1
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

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " DisplayFlag  DESC, DisplaySeq", sortExpression)

        Try
            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                                    " q.* " &
                                                    " , COUNT(*) OVER() InitialATEvalCodeRowCount" &
                                                    " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                    " FROM ( " &
                                                " SELECT " &
                                                "       atiec.ath_train_init_eval_id    AthTrainInitEvalID " &
                                                "       , atiec.init_eval_code          InitEvalCode " &
                                                "       , atiec.description             InitEvalDesc " &
                                                "       , atiec.display_flag            DisplayFlag " &
                                                "       , atiec.default_flag            DefaultFlag " &
                                                "       , atiec.display_seq             DisplaySeq " &
                                                " FROM " &
                                                "       ath_trainer_init_eval_codes atiec " &
                                        " ) q  WHERE 1=1 " & l_filterExp.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_initATEvalCode = New InitalATEvalCodes
                l_initATEvalCode.AthTrainInitEvalID = dr("AthTrainInitEvalID").ToString
                l_initATEvalCode.InitEvalCode = dr("InitEvalCode").ToString
                l_initATEvalCode.InitEvalDesc = dr("InitEvalDesc").ToString
                l_initATEvalCode.DisplayFlag = (dr("DisplayFlag").ToString = "Y")
                l_initATEvalCode.DefaultFlag = (dr("DefaultFlag").ToString = "Y")
                l_initATEvalCode.DisplaySeq = dr("DisplaySeq").ToString
                l_initATEvalCode.InitialATEvalCodeRowCount = dr("InitialATEvalCodeRowCount").ToString
                l_initATEvalCode.ErrMsg = "SUCCESS"
                InitialATEvalCode.Add(l_initATEvalCode)
            Next

        Catch ex As Exception
            l_initATEvalCode = New InitalATEvalCodes
            l_initATEvalCode.ErrMsg = ex.Message.ToString.Replace("""", "'")
            InitialATEvalCode.Add(l_initATEvalCode)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return InitialATEvalCode
    End Function

    Public Class InitalATEvalCodes
        Private _AthTrainInitEvalID As Int32
        Private _InitEvalCode As String
        Private _InitEvalDesc As String
        Private _DisplayFlag As Boolean
        Private _DefaultFlag As Boolean
        Private _DisplaySeq As Int32
        Private _ErrMsg As String
        Private _InitialATEvalCodeRowCount As Integer

        Public Property AthTrainInitEvalID As Int32
            Get
                Return _AthTrainInitEvalID
            End Get
            Set(ByVal value As Int32)
                If Me._AthTrainInitEvalID <> value Then
                    Me._AthTrainInitEvalID = value
                End If
            End Set
        End Property

        Public Property InitEvalCode As String
            Get
                Return Me._InitEvalCode
            End Get
            Set(ByVal value As String)
                If Me._InitEvalCode <> value Then
                    Me._InitEvalCode = value
                End If
            End Set
        End Property

        Public Property InitEvalDesc As String
            Get
                Return Me._InitEvalDesc
            End Get
            Set(ByVal value As String)
                If Me._InitEvalDesc <> value Then
                    Me._InitEvalDesc = value
                End If
            End Set
        End Property

        Public Property DisplayFlag As Boolean
            Get
                Return Me._DisplayFlag
            End Get
            Set(ByVal value As Boolean)
                If Me._DisplayFlag <> value Then
                    Me._DisplayFlag = value
                End If
            End Set
        End Property

        Public Property DefaultFlag As Boolean
            Get
                Return Me._DefaultFlag
            End Get
            Set(ByVal value As Boolean)
                If Me._DefaultFlag <> value Then
                    Me._DefaultFlag = value
                End If
            End Set
        End Property

        Public Property DisplaySeq As Int32
            Get
                Return _DisplaySeq
            End Get
            Set(ByVal value As Int32)
                If Me._DisplaySeq <> value Then
                    Me._DisplaySeq = value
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

        Public Property InitialATEvalCodeRowCount As Integer
            Get
                Return Me._InitialATEvalCodeRowCount
            End Get
            Set(ByVal value As Integer)
                If Me._InitialATEvalCodeRowCount <> value Then
                    Me._InitialATEvalCodeRowCount = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPrcCode(ByVal context As RadComboBoxContext) As RadComboBoxData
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
                                " , prc_code " &
                                " , description prc_desc " &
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
                    itemData.Attributes("prc_desc") = dtRow("prc_desc").ToString()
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageATEvalCodes(ByVal mode As String, ByVal ATInitEvalID As String, ByVal EvalCode As String, ByVal EvalDesc As String, ByVal DispFlg As String, ByVal DefFlag As String, ByVal DispSeq As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, ATEvalID As OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " DECLARE " &
                    "	l_err_point	NUMBER := 0 ;  " &
                    " BEGIN " &
                    " 	IF :P_MODE = 'INSERT' THEN " &
                    " 		INSERT INTO " &
                    " 			ath_trainer_init_eval_codes ( " &
                    " 				init_eval_code " &
                    " 				, description " &
                    " 				, display_flag " &
                    " 				, display_seq " &
                    "               , default_flag " &
                    " 				) " &
                    " 			VALUES ( " &
                    " 				:P_INIT_EVAL_CODE " &
                    " 				, :P_DESCRIPTION " &
                    " 				, :P_DISPLAY_FLAG " &
                    " 				, :P_DISPLAY_SEQ " &
                    "               , :P_DEFAULT_FLAG " &
                    " 				) " &
                    " 			RETURNING ath_train_init_eval_id INTO :P_ATH_TRAIN_INIT_EVAL_ID ; " &
                    " 	ELSIF :P_MODE = 'UPDATE' THEN " &
                    " 		UPDATE " &
                    " 			ath_trainer_init_eval_codes  " &
                    " 		SET  " &
                    " 			init_eval_code = :P_INIT_EVAL_CODE " &
                    " 			, description = :P_DESCRIPTION " &
                    " 			, display_flag = :P_DISPLAY_FLAG " &
                    " 			, display_seq = :P_DISPLAY_SEQ " &
                    "           , default_flag = :P_DEFAULT_FLAG " &
                    " 		WHERE " &
                    " 			ath_train_init_eval_id = :P_ATH_TRAIN_INIT_EVAL_ID ; " &
                    " 	ELSIF :P_MODE = 'DELETE' THEN " &
                    " 		DELETE FROM ath_trainer_init_eval_codes WHERE ath_train_init_eval_id = :P_ATH_TRAIN_INIT_EVAL_ID ; " &
                    " 	END IF ; " &
                    "   :P_MESSAGE := 'SUCCESS' ; " &
                    " EXCEPTION  " &
                    "	WHEN OTHERS THEN " &
                    "		:P_MESSAGE := 'ERROR - ' || l_err_point || ' IN EVAL CODES ' || SQLERRM ; " &
                    " ROLLBACK ; " &
                    " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            ATEvalID = New OracleParameter("P_ATH_TRAIN_INIT_EVAL_ID", OracleType.Number, 10)
            ATEvalID.Direction = ParameterDirection.InputOutput
            ATEvalID.Value = IIf(ATInitEvalID <> "", ATInitEvalID, DBNull.Value)
            cmd.Parameters.Add(ATEvalID)
            cmd.Parameters.Add("P_INIT_EVAL_CODE", OracleType.VarChar, 20).Value = EvalCode
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = EvalDesc
            cmd.Parameters.Add("P_DISPLAY_FLAG", OracleType.VarChar, 1).Value = DispFlg
            cmd.Parameters.Add("P_DEFAULT_FLAG", OracleType.VarChar, 1).Value = DefFlag
            cmd.Parameters.Add("P_DISPLAY_SEQ", OracleType.Number, 3).Value = IIf(DispSeq = "", DBNull.Value, DispSeq)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + ATEvalID.Value.ToString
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRecordInitEvalTypes(ByVal AthTrainInitEvalID As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of InitEvalTypes)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim InitEvalTypes As New System.Collections.Generic.List(Of InitEvalTypes)
        Dim l_initEvalTypes As New InitEvalTypes
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim query As String = String.Empty, filterExpVal As String
        Dim wsAccount As New wsAccount

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_initEvalTypes.ErrMsg = "Session Expired"
            InitEvalTypes.Add(l_initEvalTypes)
            Return InitEvalTypes
        End If

        fromRecNo = (pageIndex * pageSize) + 1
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

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " InitEvalType, PrcCode ", sortExpression)

        Try
            query = " SELECT * FROM ( " &
                              " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                            " , MAX(ROWNUM) OVER() InitEvalTypesRowCount " &
                              " FROM ( " &
                                       " SELECT " &
                                             " atect.ath_train_init_eval_id   AthTrainInitEvalID " &
                                             " , atect.init_eval_type_id      InitEvalTypeID " &
                                             " , atect.init_eval_type         InitEvalType " &
                                             " , atect.prc_id                 PrcID " &
                                             " , pc.prc_code                  PrcCode " &
                                             " , pc.description               PrcDesc " &
                                             " , atect.charge_amount          ChargeAmt " &
                                       " FROM " &
                                          " ath_train_eval_code_types  atect " &
                                          " JOIN procedure_codes     pc ON ( pc.prc_id = atect.prc_id ) " &
                                       " WHERE " &
                                           " atect.ath_train_init_eval_id = :P_ATH_TRAIN_INIT_EVAL_ID " &
                                       " ) q  WHERE 1=1 " & l_filterExp.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_ATH_TRAIN_INIT_EVAL_ID", OracleType.Number, 10).Value = AthTrainInitEvalID
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_initEvalTypes = New InitEvalTypes
                l_initEvalTypes.InitEvalTypeID = dr("InitEvalTypeID").ToString
                l_initEvalTypes.InitEvalType = dr("InitEvalType").ToString
                l_initEvalTypes.PrcID = dr("PrcID").ToString
                l_initEvalTypes.PrcCode = dr("PrcCode").ToString
                l_initEvalTypes.PrcDesc = dr("PrcDesc").ToString
                l_initEvalTypes.AthtrainInitEvalId = dr("AthTrainInitEvalID").ToString
                l_initEvalTypes.ChargeAmt = String.Format("{0:n2}", dr("ChargeAmt"))
                l_initEvalTypes.InitEvalTypesRowCount = dr("InitEvalTypesRowCount")
                l_initEvalTypes.ErrMsg = "SUCCESS"
                InitEvalTypes.Add(l_initEvalTypes)
            Next

        Catch ex As Exception
            l_initEvalTypes = New InitEvalTypes
            l_initEvalTypes.ErrMsg = ex.Message.ToString.Replace("""", "'")
            InitEvalTypes.Add(l_initEvalTypes)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return InitEvalTypes
    End Function

    Public Class InitEvalTypes
        Private _InitEvalTypeID As Int32
        Private _InitEvalType As String
        Private _PrcID As Int32
        Private _PrcCode As String
        Private _PrcDesc As String
        Private _ChargeAmt As String
        Private _ErrMsg As String
        Private _InitEvalTypesRowCount As String
        Private _AthtrainInitEvalId As Int32

        Public Property InitEvalTypeID As Int32
            Get
                Return _InitEvalTypeID
            End Get
            Set(ByVal value As Int32)
                If Me._InitEvalTypeID <> value Then
                    Me._InitEvalTypeID = value
                End If
            End Set
        End Property
        Public Property AthtrainInitEvalId As Int32
            Get
                Return _AthtrainInitEvalId
            End Get
            Set(ByVal value As Int32)
                If Me._AthtrainInitEvalId <> value Then
                    Me._AthtrainInitEvalId = value
                End If
            End Set
        End Property

        Public Property InitEvalType As String
            Get
                Return Me._InitEvalType
            End Get
            Set(ByVal value As String)
                If Me._InitEvalType <> value Then
                    Me._InitEvalType = value
                End If
            End Set
        End Property

        Public Property PrcID As Int32
            Get
                Return _PrcID
            End Get
            Set(ByVal value As Int32)
                If Me._PrcID <> value Then
                    Me._PrcID = value
                End If
            End Set
        End Property

        Public Property PrcCode As String
            Get
                Return Me._PrcCode
            End Get
            Set(ByVal value As String)
                If Me._PrcCode <> value Then
                    Me._PrcCode = value
                End If
            End Set
        End Property

        Public Property PrcDesc As String
            Get
                Return Me._PrcDesc
            End Get
            Set(ByVal value As String)
                If Me._PrcDesc <> value Then
                    Me._PrcDesc = value
                End If
            End Set
        End Property

        Public Property ChargeAmt As String
            Get
                Return Me._ChargeAmt
            End Get
            Set(ByVal value As String)
                If Me._ChargeAmt <> value Then
                    Me._ChargeAmt = value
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

        Public Property InitEvalTypesRowCount As String
            Get
                Return Me._InitEvalTypesRowCount
            End Get
            Set(ByVal value As String)
                If Me._InitEvalTypesRowCount <> value Then
                    Me._InitEvalTypesRowCount = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageEvalTypes(ByVal mode As String, ByVal AthTrainInitEvalID As String, ByVal InitEvalTypeID As String, ByVal EvalType As String, ByVal PrcID As String, ByVal ChargeAmt As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand

        Dim ErrMsg, EvalTypeID As OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " DECLARE " &
                          " l_err_point NUMBER := 0 ; " &
                       " BEGIN " &
                             " IF :P_MODE = 'INSERT' THEN " &
                         " l_err_point := 1 ; " &
                             " INSERT INTO " &
                                 " ath_train_eval_code_types ( " &
                                 " ath_train_init_eval_id " &
                                 " , init_eval_type " &
                                 " , prc_id " &
                                 " , charge_amount " &
                                 " ) " &
                             " VALUES( " &
                                 " :P_ATH_TRAIN_INIT_EVAL_ID" &
                                 " , :P_INIT_EVAL_TYPE " &
                                 " , :P_PRC_ID " &
                                 " , :P_CHARGE_AMOUNT " &
                                 " ) " &
                            " RETURNING " &
                                  " init_eval_type_id " &
                                  " INTO " &
                                  " :P_INIT_EVAL_TYPE_ID; " &
                             " ELSIF :P_MODE = 'UPDATE'  THEN " &
                        " l_err_point := 2 ; " &
                         " UPDATE " &
                                " ath_train_eval_code_types " &
                         " SET " &
                               " init_eval_type = :P_INIT_EVAL_TYPE " &
                               " , prc_id  = :P_PRC_ID " &
                               " , charge_amount= :P_CHARGE_AMOUNT " &
                         " WHERE " &
                               " init_eval_type_id = :P_INIT_EVAL_TYPE_ID ;" &
                         " ELSIF :P_MODE =  'DELETE'  THEN " &
                       " l_err_point := 3 ; " &
                         " DELETE FROM ath_train_eval_code_types WHERE init_eval_type_id = :P_INIT_EVAL_TYPE_ID; " &
                       " END IF ; " &
                        " :P_MESSAGE :=  'SUCCESS' ; " &
                     " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                          " :P_MESSAGE :=  'ERROR ' || l_err_point || ' IN EVAL CODE TYPES - ' || SQLERRM ; " &
                          " ROLLBACK ; " &
                     " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text


            EvalTypeID = New OracleParameter("P_INIT_EVAL_TYPE_ID", OracleType.Number, 10)
            EvalTypeID.Direction = ParameterDirection.InputOutput
            EvalTypeID.Value = IIf(InitEvalTypeID <> "", InitEvalTypeID, DBNull.Value)
            cmd.Parameters.Add(EvalTypeID)
            cmd.Parameters.Add("P_ATH_TRAIN_INIT_EVAL_ID", OracleType.Number, 10).Value = IIf(AthTrainInitEvalID = "", DBNull.Value, AthTrainInitEvalID)
            cmd.Parameters.Add("P_INIT_EVAL_TYPE", OracleType.VarChar, 10).Value = EvalType
            cmd.Parameters.Add("P_PRC_ID", OracleType.Number, 10).Value = IIf(PrcID = "", DBNull.Value, PrcID)
            cmd.Parameters.Add("P_CHARGE_AMOUNT", OracleType.Number, 15).Value = IIf(ChargeAmt = "", DBNull.Value, ChargeAmt)

            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + EvalTypeID.Value.ToString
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
End Class

