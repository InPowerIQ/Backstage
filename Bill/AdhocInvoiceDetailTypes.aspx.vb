'============================================================================
'' Purpose: To View Adhoc Types
''===========================================================================
''Created By :
''
''      Who                            When                          What
''-----------------                 -----------                     ---------------------------------------
''Muralidharan.N,                   21-Mar-2019                     Initial
''Yohapriyadharshni.S      
''Sangeetha M                       07-Apr-2020                    Change the datatype of oracleparameter from 'varchar' into 'char'. Double the Char size
''                                                                  , to fix the issue - Cut off varchar output oracle parameter in odac 12.2.

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class Account_AdhocTypes
    Inherits System.Web.UI.Page
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        OracleConnection.ClearAllPools()
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRecordAdhocTypes(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AdhocInvTypes)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim filterExpressionVal As String
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim Adhoc_Inv_Types As New System.Collections.Generic.List(Of AdhocInvTypes)
        Dim l_adh_typ As New AdhocInvTypes
        Dim ErrMsg As New OracleParameter
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            l_adh_typ = New AdhocInvTypes
            l_adh_typ.ErrMsg = "Session Expired"
            Adhoc_Inv_Types.Add(l_adh_typ)
            Return Adhoc_Inv_Types
        End If

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpList

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        sortExpressions = "ORDER BY " & If(sortExpressions = String.Empty, "display_flag DESC, disp_seq", sortExpressions)

        Try
            query = " SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                       " FROM ( " &
                                                " SELECT " &
                                                    "  ait.adh_inv_det_typ_id " &
                                                    " , ait.adh_inv_det_typ_code " &
                                                    " , ait.description	" &
                                                    ", ait.disp_seq" &
                                                    ", ait.display_flag" &
                                                " FROM " &
                                                    "  adhoc_invoice_detail_types ait  " &
                                                  " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_adh_typ = New AdhocInvTypes
                l_adh_typ.adh_inv_det_typ_id = dr("ADH_INV_DET_TYP_ID").ToString
                l_adh_typ.adh_inv_det_typ_code = dr("ADH_INV_DET_TYP_CODE").ToString
                l_adh_typ.description = dr("DESCRIPTION").ToString
                l_adh_typ.disp_seq = dr("DISP_SEQ").ToString
                l_adh_typ.display_flag = dr("DISPLAY_FLAG").ToString
                l_adh_typ.RowCount = dr("rows_count")
                l_adh_typ.ErrMsg = "SUCCESS"
                Adhoc_Inv_Types.Add(l_adh_typ)
            Next
        Catch ex As Exception
            l_adh_typ = New AdhocInvTypes
            l_adh_typ.ErrMsg = ex.Message.ToString.Replace("""", "'")
            Adhoc_Inv_Types.Add(l_adh_typ)
        End Try
        Return Adhoc_Inv_Types
    End Function
    Public Class AdhocInvTypes
        Private _adh_inv_det_typ_id As String
        Private _adh_inv_det_typ_code As String
        Private _description As String
        Private _disp_seq As String
        Private _display_flag As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property adh_inv_det_typ_id() As String
            Get
                Return Me._adh_inv_det_typ_id
            End Get
            Set(ByVal value As String)
                If Me.adh_inv_det_typ_id <> value Then
                    Me._adh_inv_det_typ_id = value
                End If
            End Set
        End Property
        Public Property adh_inv_det_typ_code() As String
            Get
                Return Me._adh_inv_det_typ_code
            End Get
            Set(ByVal value As String)
                If Me.adh_inv_det_typ_code <> value Then
                    Me._adh_inv_det_typ_code = value
                End If
            End Set
        End Property
        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me.description <> value Then
                    Me._description = value
                End If
            End Set
        End Property
        Public Property disp_seq() As String
            Get
                Return Me._disp_seq
            End Get
            Set(ByVal value As String)
                If Me.disp_seq <> value Then
                    Me._disp_seq = value
                End If
            End Set
        End Property
        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me.RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me.ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
        Public Property display_flag() As String
            Get
                Return Me._display_flag
            End Get
            Set(ByVal value As String)
                If Me.display_flag <> value Then
                    Me._display_flag = value
                End If
            End Set
        End Property

    End Class
    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageAdhocTypesDetails(ByVal mode As String, ByVal adh_inv_det_typ_code As String, ByVal description As String, ByVal display_flag As String, ByVal disp_seq As String, ByVal adhinvdettypid As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"
        Dim adh_inv_det_typ_id, ErrMsg As New OracleParameter
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("ADHOC_INV_PKG.MNG_ADC_INV_DET_TYP", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_ADH_INV_DET_TYP_CODE", OracleType.VarChar, 10).Value = adh_inv_det_typ_code.ToUpper
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = description.ToUpper
            ''cmd.Parameters.Add("P_CHARGE_TYPE", OracleType.VarChar, 60).Value = charge_type
            cmd.Parameters.Add("P_DISPLAY_FLAG", OracleType.VarChar, 1).Value = display_flag
            If disp_seq = "" Then
                cmd.Parameters.Add("P_DISP_SEQ", OracleType.Number, 3).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_DISP_SEQ", OracleType.Number, 3).Value = disp_seq
            End If
            adh_inv_det_typ_id = New OracleParameter("P_ADH_INV_DET_TYP_ID", OracleType.Number, 10)
            adh_inv_det_typ_id.Direction = ParameterDirection.InputOutput
            adh_inv_det_typ_id.Value = IIf(adhinvdettypid <> "", adhinvdettypid, DBNull.Value)
            cmd.Parameters.Add(adh_inv_det_typ_id)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + adh_inv_det_typ_id.Value.ToString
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
