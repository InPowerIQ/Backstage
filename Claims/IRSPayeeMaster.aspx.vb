'========================================================================
' Purpose : IRS Payee-Master List
''=======================================================================
''=======================================================================
'    Who               When                  What
''--------           -------------        ----------------------
'' Anupriya          16-Nov-2015           Initial 
''   
''Vijayalakshmi      24-May-2016           Initial
''
''Vijayalakshmi      12-Jul-2016           Remove AssignedProvidergrid variable in rebindGridClick()
''
''Vijayalakshmi      18-Jul-2016           To Change alignment Second Payee name under the First Payee Name 
''
''Saravanan          22-Jul-2016           Attachment Ajax problem has been Fixed by Ajax Settings Changing.
''
''Vijayalakshmi      27-Jul-2016           Change Attachment icon from AssignedProvider grid into W9 Attachments CommandItemTemplate
''
''Vijayalakshmi      04-Aug-2016           Select the first record in rgAssignedProvider grid
''
''Vijayalakshmi      20-Sep-2016           Added LoadingPanel for View Attachment in W9Attachment grid
''
''Vijayalakshmi      07-Nov-2016           GridBoundColumn changed to GridDateTimeColumn for date filter.
''
''Vijayalakshmi      13-Dec-2016           ucAttachment changed to ucClientAttachment.
''
''M.Ushanandhini     05-Aug-2017           ClientSide Conversion   
''
''Sahimeenal K       30-Mar-2020           To change the datatype of oracleParameter VarChar to Char
''
''Sathish Kumar S    08-Dec-2020           To Fix the issue in rgAssignedProvider BatchEdit.
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class Claims_IRSPayeeMaster
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        ''wsBackstage is called for Attachment 
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    'Binding the controls
    <WebMethod(EnableSession:=True)> _
    Public Shared Function IRSPayees(ByVal irs_payee_id As String) As Hashtable
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As New Hashtable
        Dim drIRSPayee As OracleDataReader

        If HttpContext.Current.Session("username") Is Nothing Then
            result.Add("ErrMsg", "Session Expired")
            Return result
        End If

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " SELECT " & _
                                    " irs.irs_payee_id " & _
                                    " , irs.payee_tin " & _
                                    " , irs.tin_type " & _
                                    " , irs.first_payee_name " & _
                                    " , irs.second_payee_name " & _
                                    " , irs.address " & _
                                    " , irs.ecs_address " & _
                                    " , irs.city " & _
                                    " , irs.state " & _
                                    " , irs.zip " & _
                                    " , irs.phone " & _
                                    " , irs.account_number " & _
                                    " , irs.foreign_corp_flag " & _
                                    " , irs.second_tin_notice " & _
                                    " , irs.generate_flag " & _
                                    " , irs.w9_verified " & _
                                    " , irs.address_verified " & _
                    " FROM " & _
                                    " irs_payees  irs " & _
                    " WHERE " & _
                                    " irs.irs_payee_id = " & irs_payee_id & _
                                    " AND irs.irs_year = 0 " & _
                    " ORDER BY " & _
                                    " irs.payee_tin "
            con.Open()
            cmd = New OracleCommand(query, con)
            drIRSPayee = cmd.ExecuteReader

            If drIRSPayee.HasRows Then
                drIRSPayee.Read()
                result.Add("irs_payee_id", drIRSPayee("irs_payee_id").ToString)
                result.Add("payee_tin", drIRSPayee("payee_tin").ToString)
                result.Add("tin_type", drIRSPayee("tin_type").ToString)
                result.Add("first_payee_name", drIRSPayee("first_payee_name").ToString)
                result.Add("second_payee_name", drIRSPayee("second_payee_name").ToString)
                result.Add("address", drIRSPayee("address").ToString)
                result.Add("ecs_address", drIRSPayee("ecs_address").ToString)
                result.Add("city", drIRSPayee("city").ToString)
                result.Add("state", drIRSPayee("state").ToString)
                result.Add("zip", drIRSPayee("zip").ToString)
                result.Add("phone", drIRSPayee("phone").ToString)
                result.Add("account_number", drIRSPayee("account_number").ToString)
                result.Add("foreign_corp_flag", drIRSPayee("foreign_corp_flag").ToString)
                result.Add("second_tin_notice", drIRSPayee("second_tin_notice").ToString)
                result.Add("generate_flag", drIRSPayee("generate_flag").ToString)
                result.Add("w9_verified", drIRSPayee("w9_verified").ToString)
                result.Add("address_verified", drIRSPayee("address_verified").ToString)
                result.Add("ErrMsg", "SUCCESS")
            Else
                result.Add("irs_payee_id", "")
                result.Add("payee_tin", "")
                result.Add("tin_type", "")
                result.Add("first_payee_name", "")
                result.Add("second_payee_name", "")
                result.Add("address", "")
                result.Add("ecs_address", "")
                result.Add("city", "")
                result.Add("state", "")
                result.Add("zip", "")
                result.Add("phone", "")
                result.Add("account_number", "")
                result.Add("foreign_corp_flag", "")
                result.Add("second_tin_notice", "")
                result.Add("generate_flag", "")
                result.Add("w9_verified", "")
                result.Add("address_verified", "")
                result.Add("ErrMsg", "SUCCESS")
            End If
            drIRSPayee.Dispose()
        Catch ex As Exception
            result.Add("ErrMsg", ex.Message.ToString.Replace("""", "'"))
            Return result
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    'Implementing Named Routine Pre-Update
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-30-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function updateprint(ByVal IRSID As Int32) As String

        Dim ErrMsg As OracleParameter
        Dim l_Connstr As New ConnString
        Dim con As New OracleConnection(l_Connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"

        Try
            con.Open()

            Dim query As String = " DECLARE " & _
                                         " l_str VARCHAR2(20) := NULL; " & _
                                         " l_count NUMBER :=0 ; " & _
                               " BEGIN  " & _
                                        " /* Before Changes the Payee Details, Check if any 1099s printed for this Payee */" & _
                                        " /* IF yes,ask the user to confirm for this payee changes and to reprint 1099s */" & _
                                        " SELECT " & _
                                                " COUNT(*)" & _
                                        " INTO " & _
                                                 " l_count " & _
                                        " FROM " & _
                                                " irs_prints irs " & _
                                        " WHERE " & _
                                                " irs.irs_payee_id= :P_IRS_ID" & _
                                        " ; " & _
                                        " IF l_count > 0 THEN " & _
                                            " :P_MESSAGE := 'For this Payee, the system found ' || l_count || ' Form(s) of 1099 to be Re-Printed ' || 'if the current information changes.  Please change the information using Payee Updation Screen ' ; " & _
                                            " RETURN ; " & _
                                        " END IF ;" & _
                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                                " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := SQLERRM ; " & _
                               " END ; "


            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_IRS_ID", OracleType.Number, 10).Value = IRSID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.InputOutput
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    'Insert and Updating the Controls
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-30-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageIRSPayees(ByVal irs_payee_id As String, ByVal Mode As String, ByVal payee_tin As String,
                                           ByVal tin_type As String, ByVal first_payee_name As String, ByVal second_payee_name As String,
                                           ByVal address As String, ByVal ecs_address As String, ByVal city As String, ByVal state As String,
                                           ByVal zip As String, ByVal phone As String, ByVal account_number As String, ByVal foreign_corp_flag As String,
                                           ByVal second_tin_notice As String, ByVal generate_flag As String, ByVal w9_verified As String,
                                           ByVal address_verified As String, ByVal irs_year As String) As String
        Dim query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_Connstr As New ConnString
        Dim result As String = ""
        Dim l_irs_payee_id As New OracleParameter
        Dim ErrMsg As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = (l_Connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            query = " BEGIN " & _
                        " IF :P_MODE = 'INSERT' THEN " & _
                    " INSERT INTO " & _
                         " irs_payees ( " & _
                               " payee_tin " & _
                               " , tin_type " & _
                               " , first_payee_name " & _
                               " , second_payee_name " & _
                               " , address " & _
                               " , ecs_address " & _
                               " , city " & _
                               " , state " & _
                               " , zip " & _
                               " , phone " & _
                               " , account_number " & _
                               " , foreign_corp_flag " & _
                               " , second_tin_notice " & _
                               " , generate_flag " & _
                               " , w9_verified " & _
                               " , address_verified " & _
                               " , irs_year " & _
                                " ) " & _
                        " VALUES ( " & _
                              " :P_payee_tin " & _
                              " , :P_tin_type " & _
                              " , :P_first_payee_name " & _
                              " , :P_second_payee_name " & _
                              " , :P_address " & _
                              " , :P_ecs_address " & _
                              " , :P_city " & _
                              " , :P_state " & _
                              " , :P_zip " & _
                              " , :P_phone " & _
                              " , :P_account_number " & _
                              " , :P_foreign_corp_flag " & _
                              " , :P_second_tin_notice " & _
                              " , :P_generate_flag " & _
                              " , :P_w9_verified " & _
                              " , :P_address_verified " & _
                              " , :P_irs_year " & _
                          " ) " & _
                      " RETURNING " & _
                              " irs_payee_id " & _
                       " INTO " & _
                              " :P_IRS_PAYEE_ID ; " & _
                  " ELSIF :P_MODE = 'UPDATE' THEN " & _
                        " UPDATE " & _
                             " irs_payees " & _
                           " SET " & _
                              " payee_tin = :P_payee_tin " & _
                              " , tin_type = :P_tin_type " & _
                              " , first_payee_name = :P_first_payee_name " & _
                              " , second_payee_name = :P_second_payee_name " & _
                              " , address = :P_address " & _
                              " , ecs_address = :P_ecs_address " & _
                              " , city = :P_city " & _
                              " , state = :P_state " & _
                              " , zip = :P_zip " & _
                              " , phone = :P_phone " & _
                              " , account_number = :P_account_number " & _
                              " , foreign_corp_flag = :P_foreign_corp_flag " & _
                              " , second_tin_notice = :P_second_tin_notice " & _
                              " , generate_flag = :P_generate_flag " & _
                              " , w9_verified = :P_w9_verified " & _
                              " , address_verified = :P_address_verified " & _
                    " WHERE " & _
                              " irs_payee_id = :P_IRS_PAYEE_ID ; " & _
                  " ELSIF :P_MODE = 'DELETE' THEN " & _
                       " DELETE FROM irs_payees WHERE irs_payee_id = :P_IRS_PAYEE_ID ; " & _
            " END IF ; " & _
                       " :P_MESSAGE := 'SUCCESS' ; " & _
            " EXCEPTION " & _
                 " WHEN OTHERS THEN " & _
                        " :P_MESSAGE := 'ERROR IN IRS_PAYEES - '|| SQLERRM ; " & _
                        " ROLLBACK; " & _
            " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            l_irs_payee_id = New OracleParameter("P_IRS_PAYEE_ID", OracleType.Number, 10)
            l_irs_payee_id.Direction = Data.ParameterDirection.InputOutput
            If irs_payee_id = "" Then
                l_irs_payee_id.Value = DBNull.Value
            Else
                l_irs_payee_id.Value = irs_payee_id
            End If


            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            cmd.Parameters.Add("P_payee_tin", OracleType.VarChar, 9).Value = payee_tin
            cmd.Parameters.Add("P_tin_type", OracleType.VarChar, 1).Value = tin_type
            cmd.Parameters.Add("P_first_payee_name", OracleType.VarChar, 40).Value = first_payee_name
            cmd.Parameters.Add("P_second_payee_name", OracleType.VarChar, 40).Value = IIf(second_payee_name <> "", second_payee_name, DBNull.Value)
            cmd.Parameters.Add("P_address", OracleType.VarChar, 40).Value = address
            cmd.Parameters.Add("P_ecs_address", OracleType.VarChar, 180).Value = IIf(ecs_address <> "", ecs_address, DBNull.Value)
            cmd.Parameters.Add("P_city", OracleType.VarChar, 40).Value = city
            cmd.Parameters.Add("P_state", OracleType.VarChar, 2).Value = state
            cmd.Parameters.Add("P_zip", OracleType.VarChar, 9).Value = zip
            cmd.Parameters.Add("P_phone", OracleType.VarChar, 15).Value = IIf(phone <> "", phone, DBNull.Value)
            cmd.Parameters.Add("P_account_number", OracleType.VarChar, 20).Value = IIf(account_number <> "", account_number, DBNull.Value)
            cmd.Parameters.Add("P_foreign_corp_flag", OracleType.VarChar, 1).Value = foreign_corp_flag
            cmd.Parameters.Add("P_second_tin_notice", OracleType.VarChar, 1).Value = second_tin_notice
            cmd.Parameters.Add("P_generate_flag", OracleType.VarChar, 1).Value = generate_flag
            cmd.Parameters.Add("P_w9_verified", OracleType.VarChar, 1).Value = w9_verified
            cmd.Parameters.Add("P_address_verified", OracleType.VarChar, 1).Value = address_verified
            cmd.Parameters.Add("P_irs_year", OracleType.VarChar, 1).Value = irs_year
            cmd.Parameters.Add(l_irs_payee_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                If Mode = "DELETE" Then
                    l_irs_payee_id.Value = ""
                End If
                result = "SUCCESS|" + l_irs_payee_id.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Parameters.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    'Assigned Provider grid Binding
    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindAssignedProvider(ByVal irs_payee_id As String, ByVal sortExpression As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AssignedProvider)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim daAssignedProvider As New OracleDataAdapter
        Dim dsAssignedProvider As New DataSet
        Dim Query As String = ""
        Dim l_sortExpression As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim l_AssignedProvider As New AssignedProvider
        Dim AssignedProviderList As New System.Collections.Generic.List(Of AssignedProvider)
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            l_AssignedProvider = New AssignedProvider
            l_AssignedProvider.ErrMsg = "Session Expired"
            AssignedProviderList.Add(l_AssignedProvider)
            Return AssignedProviderList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY parties_name,first_name,pty_id desc" & ""
        End If

        For Each expression As GridFilterExpression In filterExplist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                        l_filterExpression = Replace(l_filterExpression, "address", "UPPER(address)")
                    End If
                End If
            End If
        Next

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            'Implementing Named Routine Post-Query to get_address and Select Query for Assigned Provider grid
            Query = " WITH " & _
                        " FUNCTION get_address ( p_pty_id IN NUMBER ) RETURN VARCHAR2 IS " & _
                        " l_str VARCHAR2(100) := NULL; " & _
                        " l_msg VARCHAR2(2000); " & _
                    " BEGIN " & _
                         " FOR rec IN ( " & _
                    " SELECT " & _
                         " SUBSTR(a.address_1, 1, 40) || ', ' || a.city || ', ' || a.state || ' ' || a.zip     address_text " & _
                    " FROM " & _
                         " addresses a " & _
                         " JOIN address_types aat ON aat.add_type_id = a.add_type_id  " & _
                   " WHERE " & _
                         " aat.add_type_code = 'BILLTO' " & _
                         " AND a.pty_id = P_PTY_ID " & _
                         " AND a.effective_date <= NVl(a.termination_date, a.effective_date) " & _
                  " ORDER BY " & _
                         " a.effective_date DESC " & _
                         " , a.active_flag DESC " & _
                  " ) LOOP " & _
                  " l_str :=  rec.address_text; " & _
                  " EXIT; " & _
                " END LOOP rec; " & _
                " RETURN l_str; " & _
             " EXCEPTION " & _
                " WHEN NO_DATA_FOUND THEN " & _
                   " RETURN NULL; " & _
                 " WHEN TOO_MANY_ROWS THEN " & _
                        " l_msg := 'Too Many Billing Addresses found for this Party ID : ' || p_pty_id ; " & _
                 " return null; " & _
             " END; " & _
               " SELECT " & _
                                    " q.* " & _
               " FROM ( " & _
                " SELECT " & _
                    " irs_prov.irs_pay_prov_id " & _
                    " , irs_prov.irs_payee_id " & _
                    " , pty.name       parties_name" & _
                    " , pty.first_name " & _
                    " , irs_prov.pty_id " & _
                    " , get_address (irs_prov.pty_id) address " & _
                 " FROM " & _
                    " irs_payee_providers        irs_prov " & _
                    " JOIN parties  pty          ON (irs_prov.pty_id = pty.pty_id) " & _
                 " WHERE " & _
                    " irs_prov.irs_payee_id = " & irs_payee_id & _
                    l_sortExpression & _
            " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper


            con.Open()
            cmd = New OracleCommand(Query, con)
            daAssignedProvider.SelectCommand = cmd
            daAssignedProvider.Fill(dsAssignedProvider)

            For Each drAssignedProvider As DataRow In dsAssignedProvider.Tables(0).Rows
                l_AssignedProvider = New AssignedProvider
                l_AssignedProvider.irs_pay_prov_id = drAssignedProvider("irs_pay_prov_id").ToString
                l_AssignedProvider.irs_payee_id = drAssignedProvider("irs_payee_id").ToString
                l_AssignedProvider.parties_name = drAssignedProvider("parties_name").ToString
                If drAssignedProvider("first_name").ToString <> "" Then
                    l_AssignedProvider.first_name = drAssignedProvider("first_name").ToString
                Else
                    l_AssignedProvider.first_name = " "
                End If
                l_AssignedProvider.pty_id = drAssignedProvider("pty_id").ToString
                If drAssignedProvider("address").ToString <> "" Then
                    l_AssignedProvider.address = drAssignedProvider("address").ToString
                Else
                    l_AssignedProvider.address = " "
                End If
                l_AssignedProvider.ErrMsg = "SUCCESS"
                AssignedProviderList.Add(l_AssignedProvider)
            Next

        Catch ex As Exception
            l_AssignedProvider = New AssignedProvider
            l_AssignedProvider.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AssignedProviderList.Add(l_AssignedProvider)
        Finally
            dsAssignedProvider.Clear()
            daAssignedProvider.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AssignedProviderList
    End Function

    'Insert operation for Assigned Provider
    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsAssignedProvider(ByVal AssignedProviderXML As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim InsQuery As String = " DECLARE " & _
                                          " l_clob CLOB ; " & _
                                     " BEGIN " & _
                                     " DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ; " & _
                                     " l_clob := :P_IRS_PAY_PRO_XML ; " & _
                                     " FOR rec IN " & _
                                     " ( " & _
                                          " SELECT " & _
                                              " TRIM(EXTRACTVALUE(VALUE(X), '/pay_rec/prov_mode'))          prov_mode " & _
                                              " , TRIM(EXTRACTVALUE(VALUE(X), 'pay_rec/irs_pay_prov_id'))	irs_pay_prov_id " & _
                                              " , TRIM(EXTRACTVALUE(VALUE(X), 'pay_rec/irs_payee_id' ))	    irs_payee_id " & _
                                              " , TRIM(EXTRACTVALUE(VALUE(X), 'pay_rec/pty_id' ))	        pty_id " & _
                                          " FROM " & _
                                              " TABLE(XMLSEQUENCE (XMLTYPE (l_clob) .EXTRACT('irs_pay/pay_rec'))) X " & _
                                    " ) " & _
                                 " LOOP " & _
                                   " IF rec.prov_mode = 'INSERT' THEN " & _
                                      " INSERT INTO " & _
                                         " irs_payee_providers " & _
                                             " ( " & _
                                                 " irs_payee_id " & _
                                                 " , pty_id " & _
                                              " ) " & _
                                     " VALUES (" & _
                                              " rec.irs_payee_id " & _
                                              " , rec.pty_id " & _
                                        " ) ; " & _
                              "ELSIF rec.prov_mode = 'DELETE' THEN " & _
                                     " DELETE FROM irs_payee_providers WHERE irs_pay_prov_id = rec.irs_pay_prov_id ; " & _
                                   " END IF; " & _
                                 " END LOOP ; " & _
                            " :P_MESSAGE :=  'SUCCESS' ; " & _
                         " Exception " & _
                             " WHEN OTHERS THEN " & _
                             " :P_MESSAGE := 'PROBLEM IN IRS_PAYEE_PROVIDERS  - ' || SQLERRM ; " & _
                        " ROLLBACK ; " & _
                        " END ; "
            cmd = New OracleCommand(InsQuery, con)
            cmd.Parameters.Add("P_IRS_PAY_PRO_XML", OracleType.Clob).Value = AssignedProviderXML
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.InputOutput
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindW9Attachments(ByVal fid_ssn As String, ByVal sortExpression As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of W9Attachments)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim daW9Attachments As New OracleDataAdapter
        Dim dsW9Attachments As New DataSet
        Dim query As String = String.Empty
        Dim l_sortExpression As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim l_W9Attachments As New W9Attachments
        Dim W9AttachList As New System.Collections.Generic.List(Of W9Attachments)
        Dim AsyncUploadResult As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            l_W9Attachments = New W9Attachments
            l_W9Attachments.ErrMsg = "Session Expired"
            W9AttachList.Add(l_W9Attachments)
            Return W9AttachList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY att_id desc " & ""
        End If

        For Each expression As GridFilterExpression In filterExplist
            If expression.FieldName = "creation_date" Then
                If expression.FieldValue <> "" Then
                    If expression.FieldValue.IndexOf("-") < 0 Then
                        If expression.FieldValue.Length >= 6 Then
                            expression.FieldValue = expression.FieldValue.Substring(0, 2) + "-" + expression.FieldValue.Substring(2, 2) + "-" + expression.FieldValue.Substring(4)
                        End If
                    End If
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " SELECT " & _
                                    " q.* " & _
                    " FROM ( " & _
                                 " SELECT " & _
                                            " p.pty_id " & _
                                            " , at.description        description " & _
                                            " , at.creation_date      creation_date " & _
                                            " , at.att_id             att_id " & _
                                  " FROM " & _
                                            " attachments             at " & _
                                            " JOIN parties p          ON (p.pty_id = at.pty_id) " & _
                                  " WHERE " & _
                                            " p.fid_ssn = '" & fid_ssn & "'" & _
                                            " AND at.att_typ_id = (SELECT aty.att_typ_id from attachment_types aty where aty.att_typ_code='PROV_W9') " & _
                                        l_sortExpression & _
                            " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper
            con.Open()
            cmd = New OracleCommand(query, con)
            daW9Attachments.SelectCommand = cmd
            daW9Attachments.Fill(dsW9Attachments)

            For Each drW9Attach As DataRow In dsW9Attachments.Tables(0).Rows
                l_W9Attachments = New W9Attachments
                l_W9Attachments.pty_id = drW9Attach("pty_id").ToString
                l_W9Attachments.description = drW9Attach("description").ToString
                If drW9Attach("creation_date").ToString <> "" Then
                    l_W9Attachments.creation_date = Format(drW9Attach("creation_date"), "MM-dd-yyyy")
                End If
                l_W9Attachments.att_id = drW9Attach("att_id").ToString
                l_W9Attachments.ErrMsg = "SUCCESS"
                W9AttachList.Add(l_W9Attachments)
            Next

        Catch ex As Exception
            l_W9Attachments = New W9Attachments
            l_W9Attachments.ErrMsg = ex.Message.ToString.Replace("""", "'")
            W9AttachList.Add(l_W9Attachments)
        Finally
            dsW9Attachments.Clear()
            daW9Attachments.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return W9AttachList
    End Function

    Public Class AssignedProvider
        Private _irs_pay_prov_id As String
        Private _irs_payee_id As String
        Private _parties_name As String
        Private _first_name As String
        Private _pty_id As String
        Private _address As String
        Private _ErrMsg As String
        Public Property irs_pay_prov_id() As String
            Get
                Return Me._irs_pay_prov_id
            End Get
            Set(value As String)
                If Me._irs_pay_prov_id <> value Then
                    Me._irs_pay_prov_id = value
                End If
            End Set
        End Property

        Public Property irs_payee_id() As String
            Get
                Return Me._irs_payee_id
            End Get
            Set(value As String)
                If Me._irs_payee_id <> value Then
                    Me._irs_payee_id = value
                End If
            End Set
        End Property

        Public Property parties_name() As String
            Get
                Return Me._parties_name
            End Get
            Set(value As String)
                If Me._parties_name <> value Then
                    Me._parties_name = value
                End If
            End Set
        End Property

        Public Property first_name() As String
            Get
                Return Me._first_name
            End Get
            Set(value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property address() As String
            Get
                Return Me._address
            End Get
            Set(value As String)
                If Me._address <> value Then
                    Me._address = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class W9Attachments
        Private _pty_id As String
        Private _description As String
        Private _creation_date As String
        Private _att_id As String
        Private _ErrMsg As String

        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get

            Set(value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get

            Set(value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property creation_date() As String
            Get
                Return Me._creation_date
            End Get

            Set(value As String)
                If Me._creation_date <> value Then
                    Me._creation_date = value
                End If
            End Set
        End Property

        Public Property att_id() As String
            Get
                Return Me._att_id
            End Get

            Set(value As String)
                If Me._att_id <> value Then
                    Me._att_id = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get

            Set(value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
