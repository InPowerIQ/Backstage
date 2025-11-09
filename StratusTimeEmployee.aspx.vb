''====================================================================
'' Purpose : To Create Stratustime Transactions from Oracle daily Job Program
''====================================================================
''
''   Who         When           Purpose
''--------       -------        --------------------------------------- 
''
'' Dhamu    07-Jan-2015     Initial
''
'' Dhamu    12-Feb-2015     Added ex.ToString into Error Message
''
'' Dhamu    06-May-2014     Added number for employee_status and send mail to Lynnett and Dhamu if not Success
''
'' Nandhini A  17-Jul-2019   Added new field for effective date
''
'' Malathy     18-Jul-2019   Revert the change - 17-Jul-2019 
''
'' Nandhini A   23-jul-2019  Added new field for effective date
'' 
'' Pavithra K   18-Feb-2020  To remove sdamodharan@YourDomain.com 
''
'' Pavithra K   24-Feb-2020  To add softwarealerts@YourDomain.com as Recipient
''----------------------------------------------------------------------

Imports Stratustime
Imports System.Data.OracleClient
Imports System.Data

Partial Class StratusTimeEmployee
    Inherits System.Web.UI.Page

    Dim con As New OracleConnection(ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString)
    Dim cmd As New OracleCommand

    Dim WebKeySearchQuery As String
    Dim l_StratusTimeBatchID As String
    Dim l_WebServicesKey As String
    Dim l_ClientId As String
    Dim l_UserName As String
    Dim l_UserPass As String
    Dim l_StratusTimeTxnID As String
    Dim l_FirstName As String
    Dim l_LastNameSuffix As String
    Dim l_grp_num As String
    Dim l_grp_name As String
    Dim l_ErrorMsg As String
    Dim DBName As String
    Dim dt As New Data.DataTable

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        l_StratusTimeBatchID = Request.Params.Get("PARAM_STR")
        Dim Query As String
        Query = " SELECT " &
                     " ECS_PKG.GET_DATABASE_NAME    Name" &
                " FROM " &
                      " DUAL "
        Try
            con.Open()
            cmd = New OracleCommand(Query, con)
            DBName = cmd.ExecuteScalar
        Catch ex As Exception
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Try

            If con.State = ConnectionState.Closed Then
                con.Open()
            End If

            WebKeySearchQuery = " SELECT cpi.webservice_key " &
                                                                    " , cpi.client_id " &
                                                                    " , cpi.username " &
                                                                    " , cpi.password " &
                                                                    " , st.employee_number  " &
                                                                    " , st.ssn " &
                                                                    " , st.first_name " &
                                                                    " , st.last_name  " &
                                                                    " , st.middle_initial " &
                                                                    " , st.title " &
                                                                    " , st.employee_status " &
                                                                    " , st.hire_date " &
                                                                    " , st.address_1 " &
                                                                    " , st.address_2 " &
                                                                    " , st.city " &
                                                                    " , st.state " &
                                                                    " , st.zip " &
                                                                    " , st.salary_type " &
                                                                    " , st.pay_rate " &
                                                                    " , st.sta_time_txn_id " &
                                                                    " , st.cost_center_code " &
                                                                    " , st.work_site_code " &
                                                                    " , st.department_code " &
                                                                    " , cpi.labour_lvl_cost_cen_stratus " &
                                                                    " , cpi.labour_lvl_depart_stratus " &
                                                                    " , cpi.labour_lvl_worksite_stratus " &
                                                                    " , g.grp_num " &
                                                                    " , g.name " &
                                                                    " , st.pay_rate_effective_date " &
                                                                " FROM " &
                                                                     "  stratustime_txns st " &
                                                                     "  JOIN emp_payroll_info   epi On ( epi.emp_pay_info_id = st.emp_pay_info_id ) " &
                                                                     "  JOIN client_payroll_info cpi On ( cpi.client_pay_info_id = epi.client_pay_info_id ) " &
                                                                     "  JOIN groups g   On  ( g.grp_id = cpi.grp_id ) " &
                                                    " WHERE " &
                                                                     "     st.sta_time_bch_id = " & l_StratusTimeBatchID
            'con.Open()
            cmd = New OracleCommand(WebKeySearchQuery, con)
            dt.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
            cmd.ExecuteNonQuery()

            For rowIndex As Integer = 1 To dt.Rows.Count

                ' These webservice_key, client_id, username and password should be set in Client Payroll Info Page
                l_WebServicesKey = dt.Rows(rowIndex - 1)("webservice_key")
                l_StratusTimeTxnID = dt.Rows(rowIndex - 1)("sta_time_txn_id")
                l_grp_num = dt.Rows(rowIndex - 1)("grp_num")
                l_grp_name = dt.Rows(rowIndex - 1)("name")

                Try

                    If Not IsDBNull(l_WebServicesKey) Then
                        l_ClientId = dt.Rows(rowIndex - 1)("client_id").ToString
                        l_UserName = dt.Rows(rowIndex - 1)("username").ToString
                        l_UserPass = dt.Rows(rowIndex - 1)("password").ToString

                        Dim client As ServiceRouterClient = New ServiceRouterClient()
                        Dim requestObj As New TokenCreate
                        requestObj.CustomerAlias = l_ClientId
                        requestObj.SharedKey = New Guid(l_WebServicesKey)
                        requestObj.UserName = l_UserName
                        requestObj.UserPass = l_UserPass
                        ' Checking Authentication Token for Client
                        Dim authToken As String = client.TokenCreate(requestObj)


                        If (Not IsDBNull(authToken)) Then
                            Dim Emp_Data As New UserInfoModel
                            Emp_Data.AuthToken = authToken
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("employee_number")) Then
                                Emp_Data.EmpIdentifier = dt.Rows(rowIndex - 1)("employee_number")
                            End If
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("first_name")) Then
                                Emp_Data.FirstName = dt.Rows(rowIndex - 1)("first_name")
                                l_FirstName = dt.Rows(rowIndex - 1)("first_name")
                            End If
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("last_name")) Then
                                Emp_Data.LastName = dt.Rows(rowIndex - 1)("last_name")
                                l_LastNameSuffix = dt.Rows(rowIndex - 1)("last_name")
                            End If
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("ssn")) Then
                                Emp_Data.SSN = dt.Rows(rowIndex - 1)("ssn")
                            End If
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("middle_initial")) Then
                                Emp_Data.MiddleName = dt.Rows(rowIndex - 1)("middle_initial")
                            End If
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("title")) Then
                                Emp_Data.Title = dt.Rows(rowIndex - 1)("title")
                            End If
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("employee_status")) Then
                                Dim empStatus As String = dt.Rows(rowIndex - 1)("employee_status")
                                If empStatus = "ACTIVE" Then
                                    Emp_Data.Status = 1
                                ElseIf empStatus = "TERMINATED" Then
                                    Emp_Data.Status = 4
                                ElseIf empStatus = "INACTIVE" Then
                                    Emp_Data.Status = 0
                                ElseIf empStatus = "ON_LEAVE" Then
                                    Emp_Data.Status = 2
                                ElseIf empStatus = "LEAVE_OF_ABSENCE" Then
                                    Emp_Data.Status = 2
                                ElseIf empStatus = "DECEASED" Then
                                    Emp_Data.Status = 4
                                End If
                            End If
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("hire_date")) Then
                                Emp_Data.StartDate = dt.Rows(rowIndex - 1)("hire_date")
                            End If
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("address_1")) Then
                                Emp_Data.Address1 = dt.Rows(rowIndex - 1)("address_1")
                            End If
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("address_2")) Then
                                Emp_Data.Address1 = dt.Rows(rowIndex - 1)("address_2")
                            End If
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("city")) Then
                                Emp_Data.City = dt.Rows(rowIndex - 1)("city")
                            End If
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("state")) Then
                                Emp_Data.State = dt.Rows(rowIndex - 1)("state")
                            End If
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("zip")) Then
                                Emp_Data.PostalCode = dt.Rows(rowIndex - 1)("zip")
                            End If
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("salary_type")) Then
                                Emp_Data.SalaryType = dt.Rows(rowIndex - 1)("salary_type")
                            End If
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("pay_rate")) Then
                                Emp_Data.PayRate = dt.Rows(rowIndex - 1)("pay_rate")
                            End If
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("pay_rate_effective_date")) Then
                                Emp_Data.PayRateEffectiveDate = dt.Rows(rowIndex - 1)("pay_rate_effective_date")
                            End If

                            If Not IsDBNull(dt.Rows(rowIndex - 1)("labour_lvl_cost_cen_stratus")) Then
                                If Not IsDBNull(dt.Rows(rowIndex - 1)("cost_center_code")) Then
                                    LaborLevelDetails(dt.Rows(rowIndex - 1)("labour_lvl_cost_cen_stratus"), Emp_Data, dt.Rows(rowIndex - 1)("cost_center_code"))
                                End If
                            End If
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("labour_lvl_depart_stratus")) Then
                                If Not IsDBNull(dt.Rows(rowIndex - 1)("department_code")) Then
                                    LaborLevelDetails(dt.Rows(rowIndex - 1)("labour_lvl_depart_stratus"), Emp_Data, dt.Rows(rowIndex - 1)("department_code"))
                                End If
                            End If
                            If Not IsDBNull(dt.Rows(rowIndex - 1)("labour_lvl_worksite_stratus")) Then
                                If Not IsDBNull(dt.Rows(rowIndex - 1)("work_site_code")) Then
                                    LaborLevelDetails(dt.Rows(rowIndex - 1)("labour_lvl_worksite_stratus"), Emp_Data, dt.Rows(rowIndex - 1)("work_site_code"))
                                End If
                            End If
                            Dim userInsertStatus As New UserInfoAddParamsOut
                            userInsertStatus = client.UserInfoInsert(Emp_Data)
                            client.Close()
                            l_ErrorMsg = userInsertStatus.Status.ToString.ToUpper
                            If l_ErrorMsg = "FAILED" Then
                                Dim errMsg() As String = userInsertStatus.Message
                                For i = 0 To errMsg.Length - 1
                                    If i = 0 Then
                                        l_ErrorMsg = errMsg(i)
                                    Else
                                        l_ErrorMsg = l_ErrorMsg & "<br/> " & errMsg(i)
                                    End If
                                Next

                            End If
                        Else
                            ' If Client setting failed update staus failed
                            l_ErrorMsg = "Token Issue"
                        End If
                    Else
                        l_ErrorMsg = "WebKey Issue"
                    End If
                Catch ex As Exception
                    l_ErrorMsg = "Data Issue - " & l_ErrorMsg & " Exception - " & ex.ToString
                Finally

                End Try

                '' Update Stratustime Txn status
                Update_stratustime_txn_status(l_StratusTimeTxnID, l_ErrorMsg)

            Next

            cmd.Dispose()
            con.Close()

        Catch ex As Exception
        Finally
            cmd.Dispose()
            con.Close()
        End Try


    End Sub

    Private Sub LaborLevelDetails(ByVal level As Integer, ByVal Emp_Data As Stratustime.UserInfoModel, ByVal value As String)
        If level = 1 Then
            Emp_Data.HomeLaborLevel1 = value
        ElseIf level = 2 Then
            Emp_Data.HomeLaborLevel2 = value
        ElseIf level = 3 Then
            Emp_Data.HomeLaborLevel3 = value
        ElseIf level = 4 Then
            Emp_Data.HomeLaborLevel4 = value
        ElseIf level = 5 Then
            Emp_Data.HomeLaborLevel5 = value
        ElseIf level = 6 Then
            Emp_Data.HomeLaborLevel6 = value
        ElseIf level = 7 Then
            Emp_Data.HomeLaborLevel7 = value
        ElseIf level = 8 Then
            Emp_Data.HomeLaborLevel8 = value
        ElseIf level = 9 Then
            Emp_Data.HomeLaborLevel9 = value
        ElseIf level = 10 Then
            Emp_Data.HomeLaborLevel10 = value
        ElseIf level = 11 Then
            Emp_Data.HomeLaborLevel11 = value
        ElseIf level = 12 Then
            Emp_Data.HomeLaborLevel12 = value
        ElseIf level = 13 Then
            Emp_Data.HomeLaborLevel13 = value
        ElseIf level = 14 Then
            Emp_Data.HomeLaborLevel14 = value
        ElseIf level = 15 Then
            Emp_Data.HomeLaborLevel15 = value
        End If
    End Sub

    Private Sub Update_stratustime_txn_status(ByVal l_StratusTimeTxnID As String, ByVal l_ErrorMsg As String)
        Dim Recipient As String
        If DBName = "ECSP" Then
            Recipient = "YourRepName@YourDomain.com, softwarealerts@YourDomain.com"
        Else
            Recipient = "softwarealerts@YourDomain.com"
        End If
        Dim SQLStmt As String
        Try

            If l_ErrorMsg = "SUCCESS" Then
                If con.State = ConnectionState.Closed Then
                    con.Open()
                End If
                SQLStmt = " UPDATE stratustime_txns Set status ='EXPORTED' WHERE sta_time_txn_id = " & l_StratusTimeTxnID
                cmd = New OracleCommand(SQLStmt, con)
                cmd.ExecuteNonQuery()
                cmd.Dispose()
                con.Close()
            Else
                If con.State = ConnectionState.Closed Then
                    con.Open()
                End If
                If l_ErrorMsg = "PARTIALSUCCESS" Then
                    Dim ErrorMessage = "The error description is as follows for Stratustime: " & l_ErrorMsg &
                   vbNewLine & "Name: " & l_FirstName & " " & l_LastNameSuffix &
                   vbNewLine & "Group Num: " & l_grp_num &
                    vbNewLine & "Group Name: " & l_grp_name &
                     vbNewLine & "Sta_time_txn_id: " & l_StratusTimeTxnID

                    cmd = New OracleCommand("ecs_pkg.ecs_email", con)
                    cmd.CommandType = Data.CommandType.StoredProcedure
                    cmd.Parameters.Add("P_SENDER", OracleType.VarChar, 45).Value = "no_reply@YourDomain.com"
                    cmd.Parameters.Add("P_RECIPIENT", OracleType.VarChar, 90).Value = Recipient
                    cmd.Parameters.Add("P_SUBJECT", OracleType.VarChar, 520).Value = "Stratustime Error - " & l_ErrorMsg & " - " & DBName
                    cmd.Parameters.Add("P_MSG", OracleType.VarChar, 4000).Value = ErrorMessage
                    cmd.ExecuteNonQuery()
                End If

                SQLStmt = " UPDATE stratustime_txns SET status ='FAILED', failed_reason='" & l_ErrorMsg & "' WHERE sta_time_txn_id = " & l_StratusTimeTxnID
                cmd = New OracleCommand(SQLStmt, con)
                cmd.ExecuteNonQuery()
                cmd.Dispose()
                con.Close()
            End If
        Catch ex As Exception
            If con.State = ConnectionState.Closed Then
                con.Open()
            End If
            Dim ErrorMessage = "The error description is as follows for Stratustime: " & l_ErrorMsg &
           vbNewLine & "Name: " & l_FirstName & " " & l_LastNameSuffix &
           vbNewLine & "Group Num: " & l_grp_num &
           vbNewLine & "Group Name: " & l_grp_name &
           vbNewLine & " sta_time_txn_id: " & l_StratusTimeTxnID

            cmd = New OracleCommand("ecs_pkg.ecs_email", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_SENDER", OracleType.VarChar, 45).Value = "no_reply@YourDomain.com"
            cmd.Parameters.Add("P_RECIPIENT", OracleType.VarChar, 90).Value = Recipient
            cmd.Parameters.Add("P_SUBJECT", OracleType.VarChar, 520).Value = "Stratustime Error - " & l_ErrorMsg & " - " & DBName
            cmd.Parameters.Add("P_MSG", OracleType.VarChar, 4000).Value = ex.ToString
            cmd.ExecuteNonQuery()
            SQLStmt = " UPDATE stratustime_txns SET status ='FAILED', failed_reason='" & l_ErrorMsg & "' WHERE sta_time_txn_id = " & l_StratusTimeTxnID
            cmd = New OracleCommand(SQLStmt, con)
            cmd.ExecuteNonQuery()
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub
End Class
