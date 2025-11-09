'=====================================================================================
'' Purpose : Fee Type Caption

''   Who                    When                What  
'' ----------            -----------           -------
'' Manimaran               05-Oct-15             Initial
''
'' Anupriya                02-Nov-15             Added Page Unload Event and Filter Changes
''
'' Arantxa J               06-Sep-2016           Revisit
''
'' Sahimeenal K            17-Aug-2017           Clientside Conversion
''
'' Sangeetha M             01-Apr-2020           To change oracle parameter datatype from Varchar to Char for Cloud Migration
'=======================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic
Partial Class Bill_FeeTypeCaptions
        Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFeeTypeCaptions(ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of BillFeeTypeCaptions)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query, filterExpressionVal As String
        Dim l_FeeTypeCaptions As BillFeeTypeCaptions
        Dim FeeTypeCaptionsList As New System.Collections.Generic.List(Of BillFeeTypeCaptions)
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_FeeTypeCaptions = New BillFeeTypeCaptions
            l_FeeTypeCaptions.ErrMsg = "Session Expired"
            FeeTypeCaptionsList.Add(l_FeeTypeCaptions)
            Return FeeTypeCaptionsList
        End If


        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBill.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " fee_code ", sortExpression)

        Try
            query = " SELECT " & _
                                "   ft.fee_typ_id " & _
                                " , ft.fee_code " & _
                                " , ft.description " & _
                                " , fc.fee_cap_id " & _
                                " , fc.summary_order " & _
                                " , fc.summary_caption " & _
                                " , fc.breakup_order " & _
                                " , fc.breakup_caption " & _
                                " , fc.volume_order " & _
                                " , fc.volume_caption " & _
                     " FROM " & _
                               " fee_captions     fc " & _
                               " JOIN fee_types   ft ON (fc.fee_typ_id=ft.fee_typ_id) " & _
                     " WHERE " & _
                                " fc.pln_id is NULL " & _
                                " AND fc.pln_cvg_id is NULL " & _
                                 l_filterExpression.ToUpper & _
                                sortExpression

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_FeeTypeCaptions = New BillFeeTypeCaptions
                l_FeeTypeCaptions.fee_code = dr("fee_code").ToString
                l_FeeTypeCaptions.description = dr("description").ToString
                l_FeeTypeCaptions.fee_cap_id = dr("fee_cap_id").ToString
                l_FeeTypeCaptions.summary_order = dr("summary_order").ToString
                l_FeeTypeCaptions.summary_caption = dr("summary_caption").ToString
                l_FeeTypeCaptions.breakup_order = dr("breakup_order").ToString
                l_FeeTypeCaptions.breakup_caption = dr("breakup_caption").ToString
                l_FeeTypeCaptions.volume_order = dr("volume_order").ToString
                l_FeeTypeCaptions.volume_caption = dr("volume_caption").ToString
                l_FeeTypeCaptions.ErrMsg = "SUCCESS"
                FeeTypeCaptionsList.Add(l_FeeTypeCaptions)
            Next
        Catch ex As Exception
            l_FeeTypeCaptions = New BillFeeTypeCaptions
            l_FeeTypeCaptions.ErrMsg = ex.Message.ToString.Replace("""", "'")
            FeeTypeCaptionsList.Add(l_FeeTypeCaptions)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return FeeTypeCaptionsList
    End Function

    Public Class BillFeeTypeCaptions
        Private _fee_typ_id As String
        Private _fee_code As String
        Private _description As String
        Private _fee_cap_id As String
        Private _summary_order As String
        Private _summary_caption As String
        Private _breakup_order As String
        Private _breakup_caption As String
        Private _volume_order As String
        Private _volume_caption As String
        Private _ErrMsg As String
        Public Property fee_typ_id() As String
            Get
                Return Me._fee_typ_id
            End Get
            Set(ByVal value As String)
                If Me._fee_typ_id <> value Then
                    Me._fee_typ_id = value
                End If
            End Set
        End Property

        Public Property fee_code() As String
            Get
                Return Me._fee_code
            End Get
            Set(ByVal value As String)
                If Me._fee_code <> value Then
                    Me._fee_code = value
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

        Public Property fee_cap_id() As String
            Get
                Return Me._fee_cap_id
            End Get
            Set(ByVal value As String)
                If Me._fee_cap_id <> value Then
                    Me._fee_cap_id = value
                End If
            End Set
        End Property

        Public Property summary_order() As String
            Get
                Return Me._summary_order
            End Get
            Set(ByVal value As String)
                If Me._summary_order <> value Then
                    Me._summary_order = value
                End If
            End Set
        End Property

        Public Property summary_caption() As String
            Get
                Return Me._summary_caption
            End Get
            Set(ByVal value As String)
                If Me._summary_caption <> value Then
                    Me._summary_caption = value
                End If
            End Set
        End Property

        Public Property breakup_order() As String
            Get
                Return Me._breakup_order
            End Get
            Set(ByVal value As String)
                If Me._breakup_order <> value Then
                    Me._breakup_order = value
                End If
            End Set
        End Property

        Public Property breakup_caption() As String
            Get
                Return Me._breakup_caption
            End Get
            Set(ByVal value As String)
                If Me._breakup_caption <> value Then
                    Me._breakup_caption = value
                End If
            End Set
        End Property

        Public Property volume_order() As String
            Get
                Return Me._volume_order
            End Get
            Set(ByVal value As String)
                If Me._volume_order <> value Then
                    Me._volume_order = value
                End If
            End Set
        End Property

        Public Property volume_caption() As String
            Get
                Return Me._volume_caption
            End Get
            Set(ByVal value As String)
                If Me._volume_caption <> value Then
                    Me._volume_caption = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFeeTypes(ByVal mode As String, ByVal feecapid As String, ByVal feetypid As String, ByVal summaryorder As String, ByVal summarycaption As String, ByVal breakuporder As String, ByVal breakupcaption As String, ByVal volumeorder As String, ByVal volumecaption As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim fee_cap_id, ErrMsg As New OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()

            query = " BEGIN " & _
                         " IF :P_MODE= 'INSERT' THEN " & _
                            " INSERT INTO " & _
                                  " fee_captions ( " & _
                                             " fee_typ_id " & _
                                             " , summary_order " & _
                                             " , summary_caption " & _
                                             " , breakup_order " & _
                                             " , breakup_caption " & _
                                             " , volume_order " & _
                                             " , volume_caption " & _
                                  " ) " & _
                                  " VALUES ( " & _
                                             " :P_FEE_TYP_ID " & _
                                             " , :P_SUMMARY_ORDER " & _
                                             " , :P_SUMMARY_CAPTION " & _
                                             " , :P_BREAKUP_ORDER " & _
                                             " , :P_BREAKUP_CAPTION " & _
                                             " , :P_VOLUME_ORDER " & _
                                             " , :P_VOLUME_CAPTION " & _
                                          " )  " & _
                                  " RETURNING FEE_CAP_ID INTO :P_FEE_CAP_ID ; " & _
                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                            " UPDATE " & _
                                     " fee_captions " & _
                            " SET " & _
                                     "  summary_order =:P_SUMMARY_ORDER " & _
                                     " , summary_caption =:P_SUMMARY_CAPTION " & _
                                     " , breakup_order =:P_BREAKUP_ORDER " & _
                                     " , breakup_caption =:P_BREAKUP_CAPTION " & _
                                     " , volume_order =:P_VOLUME_ORDER " & _
                                     " , volume_caption =:P_VOLUME_CAPTION " & _
                            " WHERE " & _
                                     " FEE_CAP_ID = :P_FEE_CAP_ID ; " & _
                        " ELSIF :P_MODE = 'DELETE' THEN " & _
                            " DELETE FROM fee_captions WHERE FEE_CAP_ID = :P_FEE_CAP_ID ; " & _
                        " END IF; " & _
                                  " :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION " & _
                            " WHEN OTHERS THEN " & _
                                 " :P_MESSAGE := 'PROBLEM IN MANAGING -' || SQLERRM ; " & _
                                 " ROLLBACK; " & _
                            " END; "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_FEE_TYP_ID", OracleType.Number, 10).Value = IIf(feetypid <> "", feetypid, DBNull.Value)
            cmd.Parameters.Add("P_SUMMARY_ORDER", OracleType.Number, 3).Value = IIf(summaryorder <> "", summaryorder, DBNull.Value)
            cmd.Parameters.Add("P_SUMMARY_CAPTION", OracleType.VarChar, 40).Value = IIf(summarycaption <> "", summarycaption, DBNull.Value)
            cmd.Parameters.Add("P_BREAKUP_ORDER", OracleType.Number, 3).Value = IIf(breakuporder <> "", breakuporder, DBNull.Value)
            cmd.Parameters.Add("P_BREAKUP_CAPTION", OracleType.VarChar, 40).Value = (IIf(breakupcaption <> "", breakupcaption, DBNull.Value))
            cmd.Parameters.Add("P_VOLUME_ORDER", OracleType.Number, 3).Value = IIf(volumeorder <> "", volumeorder, DBNull.Value)
            cmd.Parameters.Add("P_VOLUME_CAPTION", OracleType.VarChar, 40).Value = IIf(volumecaption <> "", volumecaption, DBNull.Value)
            fee_cap_id = New OracleParameter("P_FEE_CAP_ID", OracleType.Number, 10)
            fee_cap_id.Direction = ParameterDirection.InputOutput
            fee_cap_id.Value = IIf(feecapid <> "", feecapid, DBNull.Value)
            cmd.Parameters.Add(fee_cap_id)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + fee_cap_id.Value.ToString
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

        'for bound a data for combobox
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim l_constr As New ConnString


        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        query = " SELECT " & _
                            " fee_typ_id " & _
                            " ,fee_code " & _
                            " ,description " & _
                " FROM   " & _
                            " fee_types " & _
                " ORDER BY " & _
                            " fee_code "

        Dim cmd As New OracleCommand(query, con)
        Dim dacd As New OracleDataAdapter(cmd)
        Dim dtcd As New DataTable()

        Try
            con.Open()
            dacd.Fill(dtcd)
            For Each dtRow As DataRow In dtcd.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("fee_typ_id").ToString()
                itemData.Text = dtRow("fee_code").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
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
            dtcd.Dispose()
            dacd.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    End Class
