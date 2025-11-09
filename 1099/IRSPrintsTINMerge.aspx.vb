'=====================================================================================
'' Purpose : To Merge IRS Prints when the TIN changed for a payee.
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Karthik              12-Feb-2016           Initial
''  Vignesh              12-Sep-2016           Added Stylesheet Link.
''  Sangeetha M          08-Apr-2020            Change the datatype of oracleparameter from 'varchar' into 'char'. Double the Char size
''                                              , to fix the issue - Cut off varchar output oracle parameter in odac 12.2.
'=====================================================================================
Imports System.Data.OracleClient
Imports System.Web.Services

Partial Class _1099_IRSPrintsTINMerge
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ValidatePayeeTIN(ByVal payee_tin As String, ByVal irs_year As String) As String
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim rec_count As Int32
        Dim retVal As String = "SUCCESS"

        query = " SELECT " & _
                    " COUNT(*) " & _
                " FROM " & _
                    " irs_prints ip " & _
                    " JOIN irs_payees p ON (p.irs_payee_id = ip.irs_payee_id) " & _
                " WHERE " & _
                    " p.payee_tin = '" & payee_tin & "'" & _
                    " AND p.irs_year = " & irs_year
        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            rec_count = cmd.ExecuteScalar

            If rec_count = 0 Then
                retVal = "There is NO 1099s for this Payee(Recipient) TIN Number '" + payee_tin + "'"
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbMerge1099_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbMerge1099.Click
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim query As String

        Try
            query = " DECLARE " & _
                        " l_old_payee_id NUMBER := NULL; " & _
                        " l_new_payee_id NUMBER := NULL; " & _
                        " l_cnt NUMBER := NULL; " & _
                    " BEGIN " & _
                        " /* --Get the Old Payee Id */ " & _
                        " SELECT " & _
                            " irs_payee_id " & _
                        " INTO " & _
                            " l_old_payee_id " & _
                        " FROM " & _
                            " irs_payees " & _
                        " WHERE " & _
                            " irs_year = :P_YEAR " & _
                            " AND payee_tin = :P_OLD_PAYEE_TIN ; " & _
                        " /* --Get the New Payee Id */ " & _
                        " SELECT " & _
                            " irs_payee_id " & _
                        " INTO " & _
                            " l_new_payee_id " & _
                        " FROM " & _
                            " irs_payees " & _
                        " WHERE " & _
                            " irs_year = :P_YEAR " & _
                            " AND payee_tin = :P_NEW_PAYEE_TIN ; " & _
                        " FOR rec IN " & _
                            " ( " & _
                                " SELECT " & _
                                    " irs_prt_id        old_irs_prt_id " & _
                                    " ,irs_payer_id     old_irs_payer_id " & _
                                    " ,irs_amount       old_irs_amount " & _
                                " FROM " & _
                                    " irs_prints " & _
                                " WHERE " & _
                                    " irs_payee_id = l_old_payee_id " & _
                                    " AND irs_amount > 0 " & _
                            " )LOOP " & _
                            " /* --Check for any existing 1099s for this payer */ " & _
                            " SELECT " & _
                                " count(*) " & _
                            " INTO " & _
                                " l_cnt " & _
                            " FROM " & _
                                " irs_prints " & _
                            " WHERE " & _
                                " irs_payer_id = rec.old_irs_payer_id " & _
                                " AND irs_payee_id = l_new_payee_id " & _
                                " AND irs_amount > 0 ; " & _
                            " IF l_cnt > 0 THEN " & _
                                " UPDATE " & _
                                    " irs_prints " & _
                                " SET " & _
                                    " corrected = 'Y' " & _
                                    " ,printed = 'N' " & _
                                    " ,irs_amount = irs_amount + rec.old_irs_amount " & _
                                " WHERE " & _
                                    " irs_payer_id = rec.old_irs_payer_id " & _
                                    " AND irs_payee_id = l_new_payee_id " & _
                                    " AND irs_amount > 0 ; " & _
                            " ELSE " & _
                                " INSERT INTO " & _
                                    " irs_prints( " & _
                                        " IRS_PRT_ID " & _
                                        " ,IRS_PAYER_ID " & _
                                        " ,IRS_PAYEE_ID " & _
                                        " ,IRS_YEAR " & _
                                        " ,IRS_AMOUNT " & _
                                        " ,VOID " & _
                                        " ,CORRECTED " & _
                                        " ,PRINTED " & _
                                        " ,ORG_ID " & _
                                        " ,PAYEE_TIN " & _
                                        " ,FIRST_PAYEE_NAME " & _
                                        " ,SECOND_PAYEE_NAME " & _
                                        " ,PAYEE_ADDRESS " & _
                                        " ,PAYEE_CITY " & _
                                        " ,PAYEE_STATE " & _
                                        " ,PAYEE_ZIP " & _
                                        " ,PAYEE_PHONE) " & _
                                    " SELECT " & _
                                        " cla_irs_prt_seq.nextval " & _
                                        " ,rec.old_irs_payer_id " & _
                                        " ,l_new_payee_id " & _
                                        " ,IRS_YEAR " & _
                                        " ,rec.old_irs_amount /* --Irs Amount */ " & _
                                        " ,'N' " & _
                                        " ,'N' /* --Corrected */ " & _
                                        " ,'N' /* --Printed */ " & _
                                        " ,ORG_ID " & _
                                        " ,PAYEE_TIN " & _
                                        " ,FIRST_PAYEE_NAME " & _
                                        " ,SECOND_PAYEE_NAME " & _
                                        " ,ADDRESS " & _
                                        " ,CITY " & _
                                        " ,STATE " & _
                                        " ,ZIP " & _
                                        " ,PHONE " & _
                                    " FROM " & _
                                        " irs_payees " & _
                                    " WHERE " & _
                                        " irs_payee_id = l_new_payee_id ; " & _
                            " END IF ; " & _
                            " /* Update the old Payee's 1099s as Corrected with $0 */ " & _
                            " UPDATE " & _
                                " irs_prints " & _
                            " SET " & _
                                " corrected = 'Y' " & _
                                " ,printed = 'N' " & _
                                " ,irs_amount = 0 " & _
                            " WHERE " & _
                                " irs_prt_id = rec.old_irs_prt_id ; " & _
                            " END LOOP rec ; " & _
                            " commit ; " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION " & _
                        " WHEN OTHERS THEN " & _
                            " :P_MESSAGE := 'Contact Administartor : ' || SQLERRM ; " & _
                    " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.Parameters.Add("P_YEAR", OracleType.Number).Value = rntbYear.Value
            cmd.Parameters.Add("P_OLD_PAYEE_TIN", OracleType.VarChar).Value = rtbWrongTIN.Text
            cmd.Parameters.Add("P_NEW_PAYEE_TIN", OracleType.VarChar).Value = rtbCorrectTIN.Text
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                ramIRSPrintsTINMerge.Alert("Merge Complete")
            Else
                ramIRSPrintsTINMerge.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            ramIRSPrintsTINMerge.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
End Class
