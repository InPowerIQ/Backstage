'' Purpose : To  Claims/Usual and Customary Rates

''      Who                   When                What  
''   ----------             -----------           -------
''  Palani                  10-05-2016           Initial
''  Palani                  14-07-2016           Page changed into client side.
''  Palani                  25-08-2016           Added Modifier for more than one record in relative value select modifier.
''  Palani                  31-08-2016           Clear Price U&C block based on Module, zip, Procedure code changed.
''  Sahimeenal K            31-Mar-2020          To change the datatype of oracleParameter VarChar to Char

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services

Partial Class Claims_UsualAndCustomeryRates
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        sdsUCSources.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        Dim dataTable As DataTable = CreateUnitType()
        rcbUnitType.DataSource = dataTable
        rcbUnitType.DataBind()

    End Sub
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetZipCode(ByVal ucModule As String, ByVal ucs_id As String, ByVal zipCode As String, ByVal ProcCode As String, ByVal RVModifier As String) As String
        Dim Result As String = ""
        Dim l_err_msg As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrorMsg As OracleParameter
        Dim ZipStart As OracleParameter
        Dim ZipEnd As OracleParameter
        Dim GeoZipCode As OracleParameter
        Dim ZipDesc As OracleParameter
        Dim ZipRVSID As OracleParameter
        Dim RelativeVal As OracleParameter

        If zipCode.ToString <> "" Then
            Try
                Dim zipQuery As String = " /* -- Validate_Zip_Code */ " & _
                                        " BEGIN " & _
                                             " /* -- Clear_Zip_Items */ " & _
                                             " :P_ZIP_START    := NULL; " & _
                                             " :P_ZIP_END      := NULL; " & _
                                             " :P_GEO_ZIP_CODE := NULL; " & _
                                             " :P_ZIP_DESC     := NULL; " & _
                                             " :P_ZIP_RVS_ID   := NULL; " & _
                                             " :P_RELATIVE_VALUE := NULL; " & _
                                             " BEGIN " & _
                                                 " select ZIP_START " & _
                                                       " , ZIP_END " & _
                                                       " , GEO_ZIP_CODE " & _
                                                       " , DESCRIPTION " & _
                                                       " , RVS_ID " & _
                                                 " INTO   :P_ZIP_START " & _
                                                       " , :P_ZIP_END " & _
                                                       " , :P_GEO_ZIP_CODE " & _
                                                       " , :P_ZIP_DESC " & _
                                                       " , :P_ZIP_RVS_ID " & _
                                                 " FROM  U_C_ZIP_CODES " & _
                                                 " WHERE U_C_MODULE = :P_U_C_MODULE " & _
                                                    " AND :P_ZIP_CODE BETWEEN ZIP_START and ZIP_END " & _
                                                    " AND UCS_ID = :P_UCS_ID " & _
                                                  " ; " & _
                                             " EXCEPTION " & _
                                                 " WHEN NO_DATA_FOUND " & _
                                                 " THEN " & _
                                                      " :P_MESSAGE := 'ZIP Code not found for this Ingenix Module.  Please Re-Enter.'; " & _
                                                      " RETURN ; " & _
                                                 " WHEN TOO_MANY_ROWS " & _
                                                 " THEN " & _
                                                      " /* -- Clear_Zip_Items */ " & _
                                               " :P_ZIP_START    := NULL; " & _
                                               " :P_ZIP_END      := NULL; " & _
                                               " :P_GEO_ZIP_CODE := NULL; " & _
                                               " :P_ZIP_DESC     := NULL; " & _
                                               " :P_ZIP_RVS_ID   := NULL; " & _
                                               " :P_RELATIVE_VALUE := NULL; " & _
                                                      " :P_MESSAGE := 'More than one ZIP Code found for this Ingenix Module.  Please contact Support.'; " & _
                                                      " RETURN ; " & _
                                             " END; " & _
                                             " /* -- Get_Relative_Value */ " & _
                                         " BEGIN " & _
                                              " BEGIN " & _
                                                  " IF :P_PROCEDURE_CODE is not null " & _
                                                       " and :P_ZIP_RVS_ID is not null " & _
                                                       " and :P_U_C_MODULE is not null " & _
                                                  " THEN " & _
                                                       " Select relative_value " & _
                                                       " into   :P_RELATIVE_VALUE " & _
                                                       " from   u_c_relative_values " & _
                                                       " where  procedure_code = :P_PROCEDURE_CODE " & _
                                                          " and  rvs_id = :P_ZIP_RVS_ID " & _
                                                          " and  u_c_module = :P_U_C_MODULE " & _
                                                          " and  ucs_id = :P_UCS_ID " & _
                                                          " AND NVL(modifier, '~') = NVL(:P_RV_MODIFIER, NVL(modifier, '~')); " & _
                                                  " ELSE " & _
                                                       " :P_RELATIVE_VALUE := 0; " & _
                                                  " END IF; " & _
                                                 " EXCEPTION " & _
                                                  " WHEN NO_DATA_FOUND " & _
                                                  " THEN " & _
                                                       " :P_MESSAGE := 'Relative Value could not be found.  Contact Support.' ; " & _
                                                       " RETURN ; " & _
                                                  " WHEN TOO_MANY_ROWS " & _
                                                  " THEN " & _
                                                       " :P_MESSAGE := 'Too many rows found.  Contact Support.' ; " & _
                                                       " RETURN ; " & _
                                              " END; " & _
                                         " EXCEPTION " & _
                                              " WHEN OTHERS THEN " & _
                                                      " :P_MESSAGE := 'Error Occured... Contact System Admin' || SQLERRM ; " & _
                                                      " RETURN ; " & _
                                         " END; " & _
                                         " :P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                             " WHEN OTHERS THEN " & _
                                                     " :P_MESSAGE := 'Error Occured... Contact System Admin' || SQLERRM ; " & _
                                        " END; "
                con.Open()
                cmd = New OracleCommand(zipQuery, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_U_C_MODULE", OracleType.VarChar, 10).Value = ucModule
                cmd.Parameters.Add("P_ZIP_CODE", OracleType.VarChar, 3).Value = zipCode
                cmd.Parameters.Add("P_UCS_ID", OracleType.Number).Value = ucs_id
                If ProcCode <> "" Then
                    cmd.Parameters.Add("P_PROCEDURE_CODE", OracleType.VarChar, 5).Value = ProcCode
                Else
                    cmd.Parameters.Add("P_PROCEDURE_CODE", OracleType.VarChar, 5).Value = DBNull.Value.ToString
                End If

                If RVModifier <> "" Then
                    cmd.Parameters.Add("P_RV_MODIFIER", OracleType.VarChar, 10).Value = RVModifier
                Else
                    cmd.Parameters.Add("P_RV_MODIFIER", OracleType.VarChar, 10).Value = DBNull.Value
                End If

                ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrorMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrorMsg)

                ZipStart = New OracleParameter("P_ZIP_START", OracleType.Char, 6)
                ZipStart.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ZipStart)

                ZipEnd = New OracleParameter("P_ZIP_END", OracleType.Char, 6)
                ZipEnd.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ZipEnd)

                GeoZipCode = New OracleParameter("P_GEO_ZIP_CODE", OracleType.Char, 6)
                GeoZipCode.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(GeoZipCode)

                ZipDesc = New OracleParameter("P_ZIP_DESC", OracleType.Char, 80)
                ZipDesc.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ZipDesc)

                ZipRVSID = New OracleParameter("P_ZIP_RVS_ID", OracleType.Number)
                ZipRVSID.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ZipRVSID)

                RelativeVal = New OracleParameter("P_RELATIVE_VALUE", OracleType.Number)
                RelativeVal.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(RelativeVal)

                cmd.ExecuteNonQuery()
                ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
                ZipStart.Value = ZipStart.Value.ToString().Trim()
                ZipEnd.Value = ZipEnd.Value.ToString().Trim()
                GeoZipCode.Value = GeoZipCode.Value.ToString().Trim()
                ZipDesc.Value = ZipDesc.Value.ToString().Trim()
                If ErrorMsg.Value <> "SUCCESS" Then
                    Result = ErrorMsg.Value
                Else
                    l_err_msg = "SUCCESS"
                    Result = l_err_msg + "|" + ZipStart.Value.ToString + "|" + ZipEnd.Value.ToString + "|" + GeoZipCode.Value.ToString + "|" + ZipDesc.Value.ToString + "|" + ZipRVSID.Value.ToString + "|" + RelativeVal.Value.ToString
                End If

            Catch ex As Exception
                Result = ex.Message.ToString.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return Result
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ValidateProcedureCode(ByVal UCModule As String, ByVal ProcedureCode As String, ByVal UCSID As String, ByVal ZipRVSId As String, ByVal RVModifier As String) As String
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrorMsg As OracleParameter
        Dim ProcDesc As OracleParameter
        Dim ProcSubCode As OracleParameter
        Dim RelVal As OracleParameter

        Try
            Dim valProcQuery As String = " DECLARE " & _
                                        " 	l_count NUMBER ;  " & _
                                        " BEGIN  " & _
                                        " 	:P_RELATIVE_VALUE := '' ;  " & _
                                        " 	:P_DESCRIPTION := '' ;  " & _
                                        " 	:P_SUB_CODE := '' ; " & _
                                        "   :P_RV_MODIFIER := '' ; " & _
                                        " 	BEGIN  " & _
                                        " 		SELECT  " & _
                                        " 			description  " & _
                                        " 			, subcode  " & _
                                        " 		INTO  " & _
                                        " 			:P_DESCRIPTION  " & _
                                        " 			, :P_SUB_CODE  " & _
                                        " 		FROM  " & _
                                        " 			u_c_procedure_codes  " & _
                                        " 		WHERE  " & _
                                        " 			u_c_module = :P_U_C_MODULE  " & _
                                        " 			AND procedure_code = :P_PROCEDURE_CODE  " & _
                                        " 			AND ucs_id = :P_UCS_ID ;  " & _
                                        " 	EXCEPTION  " & _
                                        " 		WHEN NO_DATA_FOUND THEN  " & _
                                        " 			:P_MESSAGE := 'Procedure Code not found for this Ingenix Module.  Please Re-Enter.' ;  " & _
                                        " 			RETURN ;  " & _
                                        " 		WHEN TOO_MANY_ROWS THEN  " & _
                                        " 			:P_MESSAGE := 'More than one Procedure Code found for this Ingenix Module.  Please contact Support.' ;  " & _
                                        " 			RETURN ;  " & _
                                        " 	END ; " & _
                                        " 	BEGIN " & _
                                        " 		SELECT " & _
                                        " 			COUNT(*) " & _
                                        " 		INTO " & _
                                        " 			l_count " & _
                                        " 		FROM " & _
                                        " 			u_c_relative_values " & _
                                        " 		WHERE " & _
                                        " 			procedure_code = :P_PROCEDURE_CODE " & _
                                        " 			AND rvs_id = :P_ZIP_RVS_ID " & _
                                        " 			AND u_c_module = :P_U_C_MODULE " & _
                                        " 			AND ucs_id = :P_UCS_ID ; " & _
                                        "  " & _
                                        " 		IF l_count > 1 AND :P_RV_MODIFIER IS NULL THEN " & _
                                        " 			:P_MESSAGE := 'There are more than one relative value present.  Please select Modifier' ; " & _
                                        " 			RETURN ; " & _
                                        " 		ELSIF l_count = 1 THEN " & _
                                        " 			:P_RV_MODIFIER := NULL ; " & _
                                        " 		END IF ; " & _
                                        "  " & _
                                        " 		IF l_count = 1 OR ( l_count > 1 AND :P_RV_MODIFIER IS NOT NULL) THEN " & _
                                        " 			/* -- Get the Relative Value */  " & _
                                        " 			IF :P_PROCEDURE_CODE IS NOT NULL AND :P_ZIP_RVS_ID IS NOT NULL AND :P_U_C_MODULE IS NOT NULL THEN  " & _
                                        " 				BEGIN  " & _
                                        " 					SELECT  " & _
                                        " 						relative_value  " & _
                                        " 					INTO  " & _
                                        " 						:P_RELATIVE_VALUE  " & _
                                        " 					FROM  " & _
                                        " 						u_c_relative_values  " & _
                                        " 					WHERE  " & _
                                        " 						procedure_code = :P_PROCEDURE_CODE  " & _
                                        " 						AND rvs_id = :P_ZIP_RVS_ID  " & _
                                        " 						AND u_c_module = :P_U_C_MODULE  " & _
                                        " 						AND ucs_id = :P_UCS_ID   " & _
                                        "                       AND NVL(modifier, '~') = NVL(:P_RV_MODIFIER, NVL(modifier, '~')); " & _
                                        " 				EXCEPTION  " & _
                                        " 					WHEN NO_DATA_FOUND THEN  " & _
                                        " 						:P_MESSAGE := 'Relative Value could not be found.  Contact Support.' ;  " & _
                                        " 						RETURN ;  " & _
                                        " 					WHEN TOO_MANY_ROWS THEN  " & _
                                        " 						:P_MESSAGE := 'Too many rows found.  Contact Support.' ;  " & _
                                        " 						RETURN ;  " & _
                                        " 				END ;  " & _
                                        " 			ELSE  " & _
                                        " 				:P_RELATIVE_VALUE := 0 ;  " & _
                                        " 			END IF ; " & _
                                        " 		END IF ; " & _
                                        " 		:P_MESSAGE := 'SUCCESS' ;  " & _
                                        " 	EXCEPTION  " & _
                                        " 		WHEN OTHERS THEN  " & _
                                        " 			:P_MESSAGE := SQLERRM ;  " & _
                                        " 	END ; " & _
                                        " END ;  "
            'Dim valProcQuery As String = " BEGIN " & _
            '                                    "	:P_RELATIVE_VALUE := '' ; " & _
            '                                    "	:P_DESCRIPTION := '' ; " & _
            '                                    "	:P_SUB_CODE := '' ; " & _
            '                                    " " & _
            '                                    " 	BEGIN " & _
            '                                    " 		SELECT " & _
            '                                    " 			description " & _
            '                                    " 			, subcode " & _
            '                                    " 		INTO " & _
            '                                    " 			:P_DESCRIPTION " & _
            '                                    " 			, :P_SUB_CODE " & _
            '                                    " 		FROM " & _
            '                                    " 			u_c_procedure_codes " & _
            '                                    " 		WHERE " & _
            '                                    " 			u_c_module = :P_U_C_MODULE " & _
            '                                    " 			AND procedure_code = :P_PROCEDURE_CODE " & _
            '                                    " 			AND ucs_id = :P_UCS_ID ; " & _
            '                                    " 	EXCEPTION " & _
            '                                    "		WHEN NO_DATA_FOUND THEN " & _
            '                                    " 			:P_MESSAGE := 'Procedure Code not found for this Ingenix Module.  Please Re-Enter.' ; " & _
            '                                    " 			RETURN ; " & _
            '                                    " 		WHEN TOO_MANY_ROWS THEN " & _
            '                                    " 			:P_MESSAGE := 'More than one Procedure Code found for this Ingenix Module.  Please contact Support.' ; " & _
            '                                    " 			RETURN ; " & _
            '                                    " 	END ; " & _
            '                                    "  " & _
            '                                    " 	/* -- Get the Relative Value */ " & _
            '                                    " 	IF :P_PROCEDURE_CODE IS NOT NULL AND :P_ZIP_RVS_ID IS NOT NULL AND :P_U_C_MODULE IS NOT NULL THEN " & _
            '                                    " 		BEGIN " & _
            '                                    " 			SELECT " & _
            '                                    " 				relative_value " & _
            '                                    " 			INTO " & _
            '                                    " 				:P_RELATIVE_VALUE " & _
            '                                    " 			FROM " & _
            '                                    " 				u_c_relative_values " & _
            '                                    " 			WHERE " & _
            '                                    " 				procedure_code = :P_PROCEDURE_CODE " & _
            '                                    " 				AND rvs_id = :P_ZIP_RVS_ID " & _
            '                                    " 				AND u_c_module = :P_U_C_MODULE " & _
            '                                    " 				AND ucs_id = :P_UCS_ID ; " & _
            '                                    " 		EXCEPTION " & _
            '                                    " 			WHEN NO_DATA_FOUND THEN " & _
            '                                    " 				:P_MESSAGE := 'Relative Value could not be found.  Contact Support.' ; " & _
            '                                    " 				RETURN ; " & _
            '                                    " 			WHEN TOO_MANY_ROWS THEN " & _
            '                                    " 				:P_MESSAGE := 'Relative Value could not be found.  Contact Support.' ; " & _
            '                                    " 				RETURN ; " & _
            '                                    " 		END ; " & _
            '                                    " 	ELSE " & _
            '                                    " 		:P_RELATIVE_VALUE := 0 ; " & _
            '                                    " 	END IF ; " & _
            '                                    "  " & _
            '                                    " 	:P_MESSAGE := 'SUCCESS' ; " & _
            '                                    " EXCEPTION " & _
            '                                    " 	WHEN OTHERS THEN " & _
            '                                    " 		:P_MESSAGE := SQLERRM ; " & _
            '                            " END ; "

            con.Open()
            cmd = New OracleCommand(valProcQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_U_C_MODULE", OracleType.VarChar, 10).Value = UCModule
            If ProcedureCode <> "" Then
                cmd.Parameters.Add("P_PROCEDURE_CODE", OracleType.VarChar, 5).Value = ProcedureCode
            Else
                cmd.Parameters.Add("P_PROCEDURE_CODE", OracleType.VarChar, 5).Value = DBNull.Value.ToString
            End If
            cmd.Parameters.Add("P_UCS_ID", OracleType.Number).Value = UCSID

            If ZipRVSId <> "" Then
                cmd.Parameters.Add("P_ZIP_RVS_ID", OracleType.Number).Value = ZipRVSId
            Else
                cmd.Parameters.Add("P_ZIP_RVS_ID", OracleType.Number).Value = DBNull.Value
            End If

            If RVModifier <> "" Then
                cmd.Parameters.Add("P_RV_MODIFIER", OracleType.VarChar, 2).Value = RVModifier
            Else
                cmd.Parameters.Add("P_RV_MODIFIER", OracleType.VarChar, 2).Value = DBNull.Value.ToString
            End If

            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)

            ProcDesc = New OracleParameter("P_DESCRIPTION", OracleType.Char, 100)
            ProcDesc.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ProcDesc)

            ProcSubCode = New OracleParameter("P_SUB_CODE", OracleType.Char, 20)
            ProcSubCode.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ProcSubCode)

            RelVal = New OracleParameter("P_RELATIVE_VALUE", OracleType.Number)
            RelVal.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(RelVal)

            cmd.ExecuteNonQuery()
            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
            ProcDesc.Value = ProcDesc.Value.ToString().Trim()
            ProcSubCode.Value = ProcSubCode.Value.ToString().Trim()
            If ErrorMsg.Value <> "SUCCESS" Then
                Result = ErrorMsg.Value + "|" + ProcDesc.Value.ToString + "|" + ProcSubCode.Value.ToString + "|" + RelVal.Value.ToString
            Else
                Result = ErrorMsg.Value + "|" + ProcDesc.Value.ToString + "|" + ProcSubCode.Value.ToString + "|" + RelVal.Value.ToString
            End If

        Catch ex As Exception
            Result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return Result

    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRelativeValue(ByVal ucModule As String, ByVal procedureCode As String, ByVal ucsID As String, ByVal zipRVSID As String, ByVal rvModifier As String) As String
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrorMsg As OracleParameter
        Dim RelValue As OracleParameter


        Try
            Dim RelvalQuery As String = " /* -- Get the Relative Value */ " & _
                                        " BEGIN " & _
                                        " IF :P_PROCEDURE_CODE IS NOT NULL AND :P_ZIP_RVS_ID IS NOT NULL AND :P_U_C_MODULE IS NOT NULL THEN " & _
                                            " BEGIN " & _
                                                " SELECT " & _
                                                    " relative_value " & _
                                                " INTO " & _
                                                    " :P_RELATIVE_VALUE " & _
                                                " FROM " & _
                                                    " u_c_relative_values " & _
                                                " WHERE " & _
                                                    " procedure_code = :P_PROCEDURE_CODE " & _
                                                    " AND rvs_id = :P_ZIP_RVS_ID " & _
                                                    " AND u_c_module = :P_U_C_MODULE " & _
                                                    " AND ucs_id = :P_UCS_ID " & _
                                                    " AND NVL(modifier, '~') = NVL(:P_RV_MODIFIER, NVL(modifier, '~')); " & _
                                            " EXCEPTION " & _
                                                " WHEN NO_DATA_FOUND THEN " & _
                                                    " :P_MESSAGE := 'Relative Value could not be found.  Contact Support.' ; " & _
                                                    " RETURN ; " & _
                                                " WHEN TOO_MANY_ROWS THEN " & _
                                                    " :P_MESSAGE := 'Too many rows found.  Contact Support.' ; " & _
                                                    " RETURN ; " & _
                                            " END ; " & _
                                        " ELSE " & _
                                            " :P_RELATIVE_VALUE := 0 ; " & _
                                        " END IF ; " & _
                                            " :P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := SQLERRM ; " & _
                                        " END ; "
            con.Open()
            cmd = New OracleCommand(RelvalQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_U_C_MODULE", OracleType.VarChar, 10).Value = ucModule

            If procedureCode <> "" Then
                cmd.Parameters.Add("P_PROCEDURE_CODE", OracleType.VarChar, 5).Value = procedureCode
            Else
                cmd.Parameters.Add("P_PROCEDURE_CODE", OracleType.VarChar, 5).Value = DBNull.Value.ToString
            End If

            cmd.Parameters.Add("P_UCS_ID", OracleType.Number).Value = ucsID

            If zipRVSID <> "" Then
                cmd.Parameters.Add("P_ZIP_RVS_ID", OracleType.Number).Value = zipRVSID
            Else
                cmd.Parameters.Add("P_ZIP_RVS_ID", OracleType.Number).Value = DBNull.Value.ToString
            End If

            If rvModifier <> "" Then
                cmd.Parameters.Add("P_RV_MODIFIER", OracleType.VarChar, 2).Value = rvModifier
            Else
                cmd.Parameters.Add("P_RV_MODIFIER", OracleType.VarChar, 2).Value = DBNull.Value.ToString
            End If

            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)

            RelValue = New OracleParameter("P_RELATIVE_VALUE", OracleType.Number)
            RelValue.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(RelValue)

            cmd.ExecuteNonQuery()
            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
            If ErrorMsg.Value <> "SUCCESS" Then
                Result = ErrorMsg.Value
            Else
                Result = ErrorMsg.Value + "|" + RelValue.Value.ToString
            End If

        Catch ex As Exception
            Result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return Result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function RelValCount(ByVal procVal As String, ByVal ZipRVSID As String, ByVal moduleval As String, ByVal UCSID As String, ByVal RVModifier As String) As String
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrorMsg As OracleParameter
        Dim RelativeValueCount As String

        Try
            con.Open()
            Dim RelValQuery As String = " SELECT " & _
                                                " count(*) " & _
                                        " FROM " & _
                                                " u_c_relative_values " & _
                                        " WHERE " & _
                                                " procedure_code = '" & procVal & "'" & _
                                                " AND rvs_id = " & ZipRVSID & _
                                                " AND u_c_module = '" & moduleval & "'" & _
                                                " AND ucs_id = " & UCSID & _
                                                " AND NVL(modifier, '~') = NVL('" & RVModifier & "', NVL(modifier, '~'))  "

            cmd = con.CreateCommand
            cmd = New OracleCommand(RelValQuery, con)

            RelativeValueCount = cmd.ExecuteOracleScalar.ToString

            If RelativeValueCount <> "" Then
                Result = RelativeValueCount
            End If

        Catch ex As Exception
            Result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return Result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GeoFactorCount(ByVal UCSID As String, ByVal geoZip As String, ByVal moduleval As String, ByVal procVal As String) As String
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrorMsg As OracleParameter
        Dim geoGraphicCount As String

        Try
            con.Open()
            Dim geoGrpQuery As String = " SELECT " & _
                                                " count(*) " & _
                                        " FROM " & _
                                                " U_C_GEOGRAPHIC_FACTORS " & _
                                        " WHERE " & _
                                                " ucs_id = " & UCSID & _
                                                " and geo_zip_code = " & geoZip & _
                                                " and '" & procVal & "' between procedure_code_start and procedure_code_end " & _
                                                " and u_c_module = '" & moduleval & "'"
            cmd = con.CreateCommand
            cmd = New OracleCommand(geoGrpQuery, con)
            geoGraphicCount = cmd.ExecuteScalar().ToString

            If geoGraphicCount <> "" Then
                Result = geoGraphicCount
            End If

        Catch ex As Exception
            Result = ex.Message.Replace("""", "'").ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return Result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ShowGeoFactor(ByVal UCSID As String, ByVal geoZip As String, ByVal procVal As String, ByVal moduleval As String, ByVal RelativeVal As String) As System.Collections.Generic.IList(Of ShowFactorInfo)
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim daFactor As New OracleDataAdapter
        Dim dsFactor As New DataSet
        Dim ShowFactorInfoList As New System.Collections.Generic.List(Of ShowFactorInfo)
        Dim l_ShowFactorInfo As New ShowFactorInfo
        Dim ErrMsg As String
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ShowFactorInfo = New ShowFactorInfo
            l_ShowFactorInfo.ErrMsg = "Session Expired"
            ShowFactorInfoList.Add(l_ShowFactorInfo)
        End If

        Try
            Dim GeoFacQuery As String = " SELECT " & _
                                                " ucgf.ugf_id " & _
                                                " , ucgf.conversion_factor_id " & _
                                                " , ucgf.procedure_code_start " & _
                                                " , ucgf.procedure_code_end " & _
                                                " , (ucgf.pctl_95) * (:P_RELATIVE_VALUE) pctl95 " & _
                                                " , (ucgf.pctl_90) * (:P_RELATIVE_VALUE) pctl90 " & _
                                                " , (ucgf.pctl_85) * (:P_RELATIVE_VALUE) pctl85 " & _
                                                " , (ucgf.pctl_80) * (:P_RELATIVE_VALUE) pctl80 " & _
                                                " , (ucgf.pctl_75) * (:P_RELATIVE_VALUE) pctl75 " & _
                                                " , (ucgf.pctl_60) * (:P_RELATIVE_VALUE) pctl60 " & _
                                                " , (ucgf.pctl_50) * (:P_RELATIVE_VALUE) pctl50 " & _
                                        " FROM " & _
                                                " u_c_geographic_factors ucgf " & _
                                        " WHERE " & _
                                                " ucgf.ucs_id = :P_UCSOURCES_UCS_ID " & _
                                                " AND geo_zip_code = :P_CONTROL_GEO_ZIP_CODE " & _
                                                " AND :P_CONTROL_PROCEDURE_CODE between procedure_code_start and procedure_code_end " & _
                                                " AND u_c_module = :P_CONTROL_UCMODULE " & _
                                        " ORDER BY " & _
                                                " ucgf.conversion_factor_id " & _
                                                " , ucgf.procedure_code_start " & _
                                                " , ucgf.procedure_code_end "
            con.Open()
            cmd = New OracleCommand(GeoFacQuery, con)
            cmd.Parameters.Add("P_UCSOURCES_UCS_ID", OracleType.Number, 10).Value = UCSID
            cmd.Parameters.Add("P_CONTROL_GEO_ZIP_CODE", OracleType.VarChar, 3).Value = geoZip
            cmd.Parameters.Add("P_CONTROL_PROCEDURE_CODE", OracleType.VarChar, 10).Value = procVal
            cmd.Parameters.Add("P_CONTROL_UCMODULE", OracleType.VarChar, 10).Value = moduleval
            cmd.Parameters.Add("P_RELATIVE_VALUE", OracleType.VarChar, 10).Value = RelativeVal

            daFactor.SelectCommand = cmd
            daFactor.Fill(dsFactor)


            For Each drGeoFac As DataRow In dsFactor.Tables(0).Rows
                l_ShowFactorInfo = New ShowFactorInfo
                l_ShowFactorInfo.con_fac_id = String.Format("{0:n}", drGeoFac("conversion_factor_id"))
                l_ShowFactorInfo.procedure_code_start = drGeoFac("procedure_code_start").ToString
                l_ShowFactorInfo.procedure_code_end = drGeoFac("procedure_code_end").ToString
                l_ShowFactorInfo.pctl95 = String.Format("{0:n3}", drGeoFac("pctl95"))
                l_ShowFactorInfo.pctl90 = String.Format("{0:n3}", drGeoFac("pctl90"))
                l_ShowFactorInfo.pctl85 = String.Format("{0:n3}", drGeoFac("pctl85"))
                l_ShowFactorInfo.pctl80 = String.Format("{0:n3}", drGeoFac("pctl80"))
                l_ShowFactorInfo.pctl75 = String.Format("{0:n3}", drGeoFac("pctl75"))
                l_ShowFactorInfo.pctl60 = String.Format("{0:n3}", drGeoFac("pctl60"))
                l_ShowFactorInfo.pctl50 = String.Format("{0:n3}", drGeoFac("pctl50"))
                l_ShowFactorInfo.ErrMsg = "SUCCESS"
                ShowFactorInfoList.Add(l_ShowFactorInfo)
            Next

        Catch ex As Exception
            l_ShowFactorInfo = New ShowFactorInfo
            l_ShowFactorInfo.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ShowFactorInfoList.Add(l_ShowFactorInfo)
        Finally
            dsFactor.Clear()
            daFactor.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return ShowFactorInfoList
    End Function

    Public Class ShowFactorInfo
        Private _con_fac_id As String
        Private _procedure_code_start As String
        Private _procedure_code_end As String
        Private _pctl95 As String
        Private _pctl90 As String
        Private _pctl85 As String
        Private _pctl80 As String
        Private _pctl75 As String
        Private _pctl60 As String
        Private _pctl50 As String
        Private _errMsg As String

        Public Property con_fac_id() As String
            Get
                Return Me._con_fac_id
            End Get
            Set(ByVal value As String)
                If Me._con_fac_id <> value Then
                    Me._con_fac_id = value
                End If
            End Set
        End Property

        Public Property procedure_code_start() As String
            Get
                Return Me._procedure_code_start
            End Get
            Set(ByVal value As String)
                If Me._procedure_code_start <> value Then
                    Me._procedure_code_start = value
                End If
            End Set
        End Property

        Public Property procedure_code_end() As String
            Get
                Return Me._procedure_code_end
            End Get
            Set(ByVal value As String)
                If Me._procedure_code_end <> value Then
                    Me._procedure_code_end = value
                End If
            End Set
        End Property

        Public Property pctl95() As String
            Get
                Return Me._pctl95
            End Get
            Set(ByVal value As String)
                If Me._pctl95 <> value Then
                    Me._pctl95 = value
                End If
            End Set
        End Property

        Public Property pctl90() As String
            Get
                Return Me._pctl90
            End Get
            Set(ByVal value As String)
                If Me._pctl90 <> value Then
                    Me._pctl90 = value
                End If
            End Set
        End Property

        Public Property pctl85() As String
            Get
                Return Me._pctl85
            End Get
            Set(ByVal value As String)
                If Me._pctl85 <> value Then
                    Me._pctl85 = value
                End If
            End Set
        End Property

        Public Property pctl80() As String
            Get
                Return Me._pctl80
            End Get
            Set(ByVal value As String)
                If Me._pctl80 <> value Then
                    Me._pctl80 = value
                End If
            End Set
        End Property

        Public Property pctl75() As String
            Get
                Return Me._pctl75
            End Get
            Set(ByVal value As String)
                If Me._pctl75 <> value Then
                    Me._pctl75 = value
                End If
            End Set
        End Property

        Public Property pctl60() As String
            Get
                Return Me._pctl60
            End Get
            Set(ByVal value As String)
                If Me._pctl60 <> value Then
                    Me._pctl60 = value
                End If
            End Set
        End Property

        Public Property pctl50() As String
            Get
                Return Me._pctl50
            End Get
            Set(ByVal value As String)
                If Me._pctl50 <> value Then
                    Me._pctl50 = value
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
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetUCValue(ByVal TosCode As String, ByVal ProcCode As String, ByVal ModCode As String, ByVal ZipCode As String, ByVal Percen As String, ByVal UnitVal As String, ByVal UnitType As String, ByVal UCSID As String) As String
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim drGetUC As OracleDataReader
        Dim ErrorMsg As OracleParameter
        Dim uc As OracleParameter

        Try
            Dim UCQuery As String = " BEGIN " & _
                                              " :P_RET := u_c_pkg.u_c_price ( :P_TOS_CODE " & _
                                                                            " , :P_PROCEDURE_CODE  " & _
                                                                            " , :P_MOD_CODE " & _
                                                                            " , :P_ZIP_CODE " & _
                                                                            " , :P_PERCENTILE " & _
                                                                            " , :P_UNITS " & _
                                                                            " , :P_UNIT_TYPE " & _
                                                                            " , :P_UCS_ID " & _
                                                                            " ); " & _
                                             " :P_MESSAGE :='SUCCESS'; " & _
                                     " EXCEPTION " & _
                                         " WHEN OTHERS THEN " & _
                                               " :P_MESSAGE := 'Error Occured... Contact Administartor : ' || SQLERRM ; " & _
                                               " ROLLBACK; " & _
                                     " END; "

            con.Open()
            cmd = New OracleCommand(UCQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_TOS_CODE", OracleType.VarChar, 10).Value = TosCode
            cmd.Parameters.Add("P_PROCEDURE_CODE", OracleType.VarChar, 10).Value = ProcCode
            If ModCode <> "" Then
                cmd.Parameters.Add("P_MOD_CODE", OracleType.VarChar, 10).Value = ModCode
            Else
                cmd.Parameters.Add("P_MOD_CODE", OracleType.VarChar, 10).Value = DBNull.Value
            End If



            cmd.Parameters.Add("P_ZIP_CODE", OracleType.VarChar, 30).Value = ZipCode
            cmd.Parameters.Add("P_PERCENTILE", OracleType.VarChar, 10).Value = Percen
            If UnitVal <> "" Then
                cmd.Parameters.Add("P_UNITS", OracleType.Number).Value = UnitVal
            Else
                cmd.Parameters.Add("P_UNITS", OracleType.Number).Value = DBNull.Value
            End If

            If UnitType <> "" Then
                cmd.Parameters.Add("P_UNIT_TYPE", OracleType.VarChar, 10).Value = UnitType
            Else
                cmd.Parameters.Add("P_UNIT_TYPE", OracleType.VarChar, 10).Value = DBNull.Value
            End If

            cmd.Parameters.Add("P_UCS_ID", OracleType.Number).Value = UCSID

            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)

            uc = New OracleParameter("P_RET", OracleType.Char, 2000)
            uc.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(uc)

            cmd.ExecuteNonQuery()
            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
            uc.Value = uc.Value.ToString().Trim()
            If ErrorMsg.Value = "SUCCESS" Then
                Result = "SUCCESS" + "|" + uc.Value.ToString
            Else
                Result = "ERROR" + "|" + ErrorMsg.Value.ToString
            End If

        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return Result
    End Function

    Private Function CreateUnitType() As DataTable
        Dim dtUnitType As New DataTable()
        dtUnitType.Columns.Add("ID")
        dtUnitType.Columns.Add("Name")
        dtUnitType.Columns.Add("Attribute1")

        Dim row1 As DataRow = dtUnitType.NewRow()
        row1("ID") = "U"
        row1("Name") = "Units"
        row1("Attribute1") = "UNITS"
        dtUnitType.Rows.Add(row1)

        Dim row2 As DataRow = dtUnitType.NewRow()
        row2("ID") = "D"
        row2("Name") = "Days"
        row2("Attribute1") = "DAYS"
        dtUnitType.Rows.Add(row2)

        Return dtUnitType
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetrcbProcedure(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("UcsId").ToString <> "" And context("matchStr").ToString <> "" Then
            query = " SELECT " & _
                                " ipc.upc_id " & _
                                " , ipc.procedure_code " & _
                                " , ipc.description " & _
                                " , ipc.subcode " & _
                        " FROM " & _
                                " u_c_procedure_codes ipc " & _
                        " WHERE " & _
                                " ipc.u_c_module = '" & context("Module").ToString & "'" & _
                                " AND ipc.ucs_id = " & context("UcsId").ToString & _
                                " AND UPPER(ipc.procedure_code) LIKE '" & context("matchStr").ToString.ToUpper & "%'" & _
                        " ORDER BY " & _
                                " ipc.procedure_code "

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daSSN As New OracleDataAdapter(cmd)
            Dim dtSSN As New DataTable()

            Try
                con.Open()
                daSSN.Fill(dtSSN)
                For Each dtRow As DataRow In dtSSN.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("procedure_code").ToString()
                    itemData.Value = dtRow("procedure_code").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    itemData.Attributes("subcode") = dtRow("subcode").ToString()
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
                dtSSN.Dispose()
                daSSN.Dispose()
                con.Close()
            End Try
        End If
        Return comboData

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetTypeofService(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        query = " SELECT " & _
                        " tos.tos_id " & _
                        " , tos.tos_code " & _
                        " , tos.description " & _
                " FROM " & _
                        " type_of_services tos " & _
                " ORDER BY " & _
                        " tos.tos_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daTOS As New OracleDataAdapter(cmd)
        Dim dtTOS As New DataTable()

        Try
            con.Open()
            daTOS.Fill(dtTOS)
            For Each dtRow As DataRow In dtTOS.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("tos_code").ToString()
                itemData.Value = dtRow("tos_code").ToString()
                itemData.Attributes("tos_code") = dtRow("tos_code").ToString()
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
            dtTOS.Dispose()
            daTOS.Dispose()
            con.Close()
        End Try

        Return comboData

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetModifiers(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        query = " SELECT " & _
                        " mod.mod_id " & _
                        " , mod.mod_code " & _
                        " , mod.description " & _
                " FROM " & _
                        " modifiers mod " & _
                " ORDER BY " & _
                        " mod.mod_code "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daModifiers As New OracleDataAdapter(cmd)
        Dim dtModifiers As New DataTable()

        Try
            con.Open()
            daModifiers.Fill(dtModifiers)
            For Each dtRow As DataRow In dtModifiers.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("mod_code").ToString()
                itemData.Value = dtRow("mod_code").ToString()
                itemData.Attributes("mod_code") = dtRow("mod_code").ToString()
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
            dtModifiers.Dispose()
            daModifiers.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRelModifier(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        query = " SELECT " & _
                        " ucrv.urv_id " & _
                        " , ucrv.modifier " & _
                " FROM " & _
                        " U_C_RELATIVE_VALUES ucrv " & _
                " WHERE " & _
                        " ucrv.procedure_code = '" & context("Proccode").ToString & "'" & _
                        " AND ucrv.rvs_id = '" & context("Ziprvsid").ToString & "'" & _
                        " AND ucrv.u_c_module = '" & context("Module").ToString & "'" & _
                        " AND ucrv.ucs_id = '" & context("UcsID").ToString & "'"

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daModifiers As New OracleDataAdapter(cmd)
        Dim dtModifiers As New DataTable()

        Try
            con.Open()
            daModifiers.Fill(dtModifiers)
            For Each dtRow As DataRow In dtModifiers.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("modifier").ToString()
                itemData.Value = dtRow("urv_id").ToString()
                itemData.Attributes("modifier") = dtRow("modifier").ToString()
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
            dtModifiers.Dispose()
            daModifiers.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class

