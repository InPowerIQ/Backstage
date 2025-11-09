'=====================================================================================
'' Purpose : View The Payment Details .

''   Who                    When                What  
'' ----------            -----------           -------
'' Vijayalakshmi.R.S     06-May-2016           Initial
''
''Nandhinidevi           13-sep-2016           Added Stylesheet
''
''Sahimeenal K           30-Mar-2020           To change the datatype of oracleParameter VarChar to Char
'======================================================================================
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Imports System.Data

Partial Class Claims_PaymentManualRun
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Not Page.IsPostBack Then
            cbCreatePaymentDetails.Focus()
        End If

        rbtnRunPayment.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    '' To Change the Oracle Parameter datatype VarChar to Char On 03-30-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function RunPayment(ByVal paymentDetails As String, ByVal claimDetails As String) As String
        Dim con As New OracleConnection
        Dim l_SqlConnstr As New ConnString
        con.ConnectionString = l_SqlConnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        Try
            query = " DECLARE " & _
                            " l_batch_rec network_pym_pkg.batch_rec;" & _
                    "BEGIN" & _
                            "/*-- validate_field;*/" & _
                            "  /* l_batch_rec.begin_date      := :control.from_date;*/" & _
                            "   /* l_batch_rec.end_date        := :control.end_date;*/" & _
                            "    l_batch_rec.create_payment_flag := :P_CREATE_PAYMENT_FLAG;" & _
                            "    l_batch_rec.create_claim_flag :=  :P_CREATE_CLAIM_FLAG;  " & _
                            " /*Network payment manual batch run*/" & _
                            " network_pym_pkg.net_pym_batch_run ( l_batch_rec ) ;" & _
                            " :P_MESSAGE := 'Completed';" & _
                   " EXCEPTION " & _
                            " 	WHEN OTHERS THEN " & _
                                    " 	:P_MESSAGE := SQLERRM ; " & _
                    "END;"
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CREATE_PAYMENT_FLAG", OracleType.VarChar, 1).Value = paymentDetails
            cmd.Parameters.Add("P_CREATE_CLAIM_FLAG", OracleType.VarChar, 1).Value = claimDetails
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString.Trim()
            result = String.Format(ErrMsg.Value)
        Catch ex As Exception
            result = ex.Message.ToString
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


