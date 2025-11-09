'================================================================================================================================
' Purpose : To Group Customer Service.

'   Who             When           What
'' --------        -------        -------
''  Sethu         23-Jun-2015       Intial
''  Sethu         10-oct-2015       GrpCustServiceModel
''  Anandhi       02-Nov-2015       Modified Customer Service Show Filter in rgGrpCusSerPriority Radgrid
''  Anandhi       14-Jul-2015       changed resolver_comment column itemtemplate into link button based on the length of the field
''  Surendar      09-Dec-2016       Revisit
''  Freeda.S.N    12-Jan-2017       Convert edsdatasource to sqldatasource
''  Dheepa S      01-Sep-2017       ClientSideConversion
''  R.MANOHARAN   06-Apr-2020       Change the datatype of oracle parameter from 'varchar' into 'char'  – Oracle Migration
''===============================================================================================================================
Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Collections.Generic
Partial Class Groups_GroupCustomerServicePriority
    Inherits System.Web.UI.Page
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        TryCast(TryCast(ucHistory.FindControl("rwCustHistroy"), RadWindow).Controls(0).FindControl("rgCustHistroy"), RadGrid).MasterTableView.Columns.FindByUniqueName("Time").HeaderText = "TimeStamp"
        TryCast(TryCast(ucHistory.FindControl("rwCustHistroy"), RadWindow).Controls(0).FindControl("rgCustHistroy"), RadGrid).MasterTableView.Columns.FindByUniqueName("CstStatus").HeaderText = "Status"
        TryCast(TryCast(ucHistory.FindControl("rwCustHistroy"), RadWindow).Controls(0).FindControl("rgCustHistroy"), RadGrid).MasterTableView.Columns.FindByUniqueName("CSRep").Visible = False
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGrpCusSerPriority(ByVal filterExplist As List(Of GridFilterExpression), ByVal sortExpressions As String, ByVal pShowAllFlag As String, ByVal pShowResolvedFlag As String, ByVal pageIndex As Int32, ByVal pageSize As Int32) As System.Collections.Generic.IList(Of GroupCustomerServicePriority)
        Dim l_oracleconstr As New ConnString
        Dim Con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daGroupCustomerServicePriority As New OracleDataAdapter
        Dim Query, filterExpressionVal As String
        Dim dsGroupCustomerServicePriority As New DataSet()
        Dim l_GrpCustServ As GroupCustomerServicePriority
        Dim ErrMsg As New OracleParameter
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim GrpCustServ As New System.Collections.Generic.List(Of GroupCustomerServicePriority)

        Con.ConnectionString = l_oracleconstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_GrpCustServ = New GroupCustomerServicePriority
            l_GrpCustServ.ErrMsg = "Session Expired"
            GrpCustServ.Add(l_GrpCustServ)
            Return GrpCustServ
        End If

        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "cst_call_id", sortExpressions)

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExplist
            If expression.FieldName = "Resolved_On" Or expression.FieldName = "Call_Time" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        Try
            Con.Open()

            Query = " SELECT * FROM ( " & _
                                                        " SELECT " & _
                                                                        " q.* " & _
                                                                        " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " & _
                                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) RowCount " & _
                                                        " FROM " & _
                                                        " ( SELECT " & _
                                                                 "  g.grp_num                  Group_Num " & _
                                                                 " , sct.cst_call_typ_code     Type " & _
                                                                 " , csc.cs_rep_comment        Cust_Serv_Comment " & _
                                                                 " , csc.resolv_org_usr_id     Org_User " & _
                                                                 " , rou.username              Resolver " & _
                                                                 " , csc.resolver_comment      Resolver_Comment " & _
                                                                 " , csc.cst_status            Status " & _
                                                                 " , csc.cst_call_id           cst_call_id" & _
                                                                 " , TRUNC(csc.resolved_date)  Resolved_On " & _
                                                                 " , csc.call_time             Call_Time " & _
                                                                 " , cou.username              Cust_Serv_Name " & _
                                                                 " , g.name                    Group_Name " & _
                                                      " FROM " & _
                            " customer_service_calls       csc " & _
                            " JOIN cust_service_call_types sct ON (csc.cst_call_typ_id = sct.cst_call_typ_id) " & _
                            " JOIN organization_users      cou ON ( csc.cs_org_usr_id = cou.org_usr_id ) " & _
                            " LEFT JOIN groups             g   ON (csc.grp_id = g.grp_id) " & _
                            " LEFT JOIN organization_users rou ON ( csc.resolv_org_usr_id = rou.org_usr_id )" & _
                    " WHERE " & _
                            " csc.needs_resolution_flag = 'Y' " & _
                            " AND csc.cs_type = 'GROUP' " & _
                            " AND " & _
                            " ( " & _
                                        " ( " & _
                                                " :P_SHOW_ALL_FLAG   = 'Y' " & _
                                        " AND " & _
                                            " ( " & _
                                                    " (SELECT count (*) FROM user_role_privs WHERE username = :P_USRENAME AND granted_role IN ('ECS_SUPER_USER', 'ECS_CLAIM_ADMIN','ECS_CLAIM_SUPERVISOR')) > 0 " & _
                                            " OR " & _
                                                    " ( " & _
                                                        " (SELECT count (*) FROM user_role_privs WHERE username = :P_USRENAME AND granted_role IN ('ECS_SUPER_USER', 'ECS_CLAIM_ADMIN','ECS_CLAIM_SUPERVISOR')) = 0 " & _
                                                    " AND " & _
                                                        " csc.resolv_org_usr_id = :P_ORG_USR_ID " & _
                                                    " ) " & _
                                            " ) " & _
                                        " ) " & _
                                " OR " & _
                                        " ( " & _
                                                " :P_SHOW_ALL_FLAG   = 'N' " & _
                                        " AND " & _
                                                " csc.resolv_org_usr_id = :P_ORG_USR_ID " & _
                                        " ) " & _
                            " ) " & _
                            " AND " & _
                                " ( " & _
                                        " ( " & _
                                                " :P_SHOW_RESOLVED_FLAG = 'N' " & _
                                        " AND " & _
                                                " csc.cst_status = 'INITIATED' " & _
                                        " ) " & _
                                " OR " & _
                                        " :P_SHOW_RESOLVED_FLAG = 'Y' " & _
                                " )" & _
                     " )  q WHERE 1 = 1 " & l_filterExpression.ToUpper & _
            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(Query, Con)
            cmd.Parameters.Add("P_SHOW_ALL_FLAG", OracleType.VarChar, 1).Value = pShowAllFlag
            cmd.Parameters.Add("P_SHOW_RESOLVED_FLAG", OracleType.VarChar, 1).Value = pShowResolvedFlag
            cmd.Parameters.Add("P_USRENAME", OracleType.VarChar, 40).Value = HttpContext.Current.Session("username")
            cmd.Parameters.Add("P_ORG_USR_ID", OracleType.Number, 10).Value = HttpContext.Current.Session("org_usr_id")
            daGroupCustomerServicePriority.SelectCommand = cmd
            daGroupCustomerServicePriority.Fill(dsGroupCustomerServicePriority)

            For Each drGroups_GroupCustomerServicePriority As DataRow In dsGroupCustomerServicePriority.Tables(0).Rows
                l_GrpCustServ = New GroupCustomerServicePriority
                l_GrpCustServ.Group_Num = drGroups_GroupCustomerServicePriority("Group_Num").ToString
                l_GrpCustServ.Org_User = drGroups_GroupCustomerServicePriority("Org_User").ToString
                l_GrpCustServ.cst_call_id = drGroups_GroupCustomerServicePriority("cst_call_id").ToString
                l_GrpCustServ.Type = drGroups_GroupCustomerServicePriority("Type").ToString
                l_GrpCustServ.Cust_Serv_Comment = drGroups_GroupCustomerServicePriority("Cust_Serv_Comment").ToString
                If drGroups_GroupCustomerServicePriority("Resolver") Is DBNull.Value Then
                    l_GrpCustServ.Resolver = ""
                Else
                    l_GrpCustServ.Resolver = drGroups_GroupCustomerServicePriority("Resolver").ToString
                End If
                l_GrpCustServ.Resolver_Comment = drGroups_GroupCustomerServicePriority("Resolver_Comment").ToString
                l_GrpCustServ.Status = drGroups_GroupCustomerServicePriority("Status").ToString
                If drGroups_GroupCustomerServicePriority("Resolved_On").ToString <> "" Then
                    l_GrpCustServ.Resolved_On = Format(drGroups_GroupCustomerServicePriority("Resolved_On"), "MM-dd-yyyy")
                Else
                    l_GrpCustServ.Resolved_On = ""
                End If
                If drGroups_GroupCustomerServicePriority("Call_Time").ToString <> "" Then
                    l_GrpCustServ.Call_Time = Format(drGroups_GroupCustomerServicePriority("Call_Time"), "MM-dd-yyyy hh:mm:ss tt")
                End If
                l_GrpCustServ.Cust_Serv_Name = drGroups_GroupCustomerServicePriority("Cust_Serv_Name").ToString
                l_GrpCustServ.Group_Name = drGroups_GroupCustomerServicePriority("Group_Name").ToString
                l_GrpCustServ.RowCount = drGroups_GroupCustomerServicePriority("RowCount").ToString
                l_GrpCustServ.ErrMsg = "SUCCESS"
                GrpCustServ.Add(l_GrpCustServ)
            Next

        Catch ex As Exception
            l_GrpCustServ = New GroupCustomerServicePriority
            l_GrpCustServ.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GrpCustServ.Add(l_GrpCustServ)

        Finally
            dsGroupCustomerServicePriority.Clear()
            daGroupCustomerServicePriority.Dispose()
            cmd.Dispose()
            Con.Close()

        End Try
        Return GrpCustServ
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getGrpCustPrioEdit(ByVal mode As String, ByVal cst_call_id As String, ByVal Resolver As String, ByVal Resolver_Comment As String, ByVal Status As String) As String
        Dim l_oracleconstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_oracleconstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()


            query = " BEGIN " & _
                              " IF :P_MODE = 'UPDATE' THEN " & _
                                  " UPDATE " & _
                                     " customer_service_calls " & _
                                  " SET " & _
                                     " resolver_comment 	= :P_RESOLVER_COMMENT " & _
                                     " , cst_status   		= :P_CST_STATUS " & _
                                     " , resolv_org_usr_id 	= :P_RESOLV_ORG_USR_ID " & _
                                     " , RESOLVED_DATE = CASE " & _
                                                            " WHEN :P_CST_STATUS='RESOLVED' AND :P_RESOLVER_COMMENT IS NOT NULL AND RESOLVED_DATE IS NULL THEN " & _
                                                                    " SYSDATE " & _
                                                            " ELSE " & _
                                                                    " NULL " & _
                                                            " END " & _
                                     " WHERE " & _
                                     " cst_call_id = :P_CST_CALL_ID ; " & _
                                 " END IF ; " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                            " EXCEPTION " & _
                                  " WHEN OTHERS THEN " & _
                                     " :P_MESSAGE := 'ERROR IN UPDATING CUSTOMER_SERVICE_CALLS -'|| SQLERRM ; " & _
                                  " ROLLBACK ; " & _
                                     " END ; "



            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_CST_CALL_ID", OracleType.Number, 10).Value = cst_call_id
            cmd.Parameters.Add("P_RESOLV_ORG_USR_ID", OracleType.Number, 10).Value = IIf(Resolver = "", DBNull.Value, Resolver)
            cmd.Parameters.Add("P_RESOLVER_COMMENT", OracleType.VarChar, 4000).Value = IIf(Resolver_Comment = "", DBNull.Value, Resolver_Comment)
            cmd.Parameters.Add("P_CST_STATUS", OracleType.VarChar, 10).Value = Status
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString() = "SUCCESS" Then
                result = "SUCCESS|" + cst_call_id
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR |" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetResolver(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim ComboData As New RadComboBoxData()
        Dim ItemData As RadComboBoxItemData
        Dim l_connstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Query As String
        Dim l_SortExpression As String


        If HttpContext.Current.Session("UserName") Is Nothing Then
            ItemData = New RadComboBoxItemData()
            ItemData.Text = "Session Expired"
            ItemData.Value = "0"
            result.Add(ItemData)
            ComboData.Items = result.ToArray()
            Return ComboData
        End If

        If context("matchStr") <> "" Then
            l_SortExpression = context("matchStr").ToString.ToUpper & "%"

        Else
            l_SortExpression = "%"
        End If

        Query = " SELECT " & _
                " ou.org_usr_id " & _
                " , ou.username     username " & _
                " , ou.last_name    lastname " & _
                " , ou.first_name  firstname " & _
           " FROM " & _
               " ORGANIZATION_USERS ou " & _
           " WHERE " & _
               " NVL(ou.termination_date,TRUNC(sysdate)) >= TRUNC(sysdate) AND ou.username  LIKE '" & l_SortExpression & "'" & _
           " ORDER BY " & _
               " ou.USERNAME "
        Dim Con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim Cmd As New OracleCommand(Query, Con)
        Dim daTyp As New OracleDataAdapter(Cmd)
        Dim dtTyp As New DataTable()

        Try
            Con.Open()
            daTyp.Fill(dtTyp)
            For Each dtRow As DataRow In dtTyp.Rows
                ItemData = New RadComboBoxItemData()
                ItemData.Text = dtRow("username").ToString()
                ItemData.Value = dtRow("org_usr_id").ToString()
                ItemData.Attributes("lastname") = dtRow("lastname").ToString()
                ItemData.Attributes("firstname") = dtRow("firstname").ToString()
                result.Add(ItemData)
            Next
            ComboData.Items = result.ToArray()
        Catch ex As Exception
            ItemData = New RadComboBoxItemData()
            ItemData.Text = "Error"
            ItemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            ItemData.Value = "0"
            result.Add(ItemData)
            ComboData.Items = result.ToArray()
        Finally
            dtTyp.Dispose()
            daTyp.Dispose()
            Cmd.Dispose()
            Con.Close()
        End Try
        Return ComboData
    End Function

    Public Class GroupCustomerServicePriority
        Private _Group_Num As String
        Private _cst_call_id As String
        Private _Type As String
        Private _Cust_Serv_Comment As String
        Private _Org_User As String
        Private _Resolver As String
        Private _Resolver_Comment As String
        Private _Status As String
        Private _Resolved_On As String
        Private _Call_Time As String
        Private _Cust_Serv_Name As String
        Private _Group_Name As String
        Private _RowCount As String
        Private _Errmsg As String
        Private _pShowAllFlag As String
        Private _pShowResolvedFlag As String

        Public Property Group_Num() As String
            Get
                Return Me._Group_Num
            End Get
            Set(ByVal value As String)
                If Me._Group_Num <> value Then
                    Me._Group_Num = value
                End If
            End Set
        End Property

        Public Property cst_call_id As String
            Get
                Return Me._cst_call_id
            End Get
            Set(ByVal value As String)
                If Me._cst_call_id <> value Then
                    Me._cst_call_id = value
                End If
            End Set
        End Property

        Public Property Type As String
            Get
                Return Me._Type
            End Get
            Set(ByVal value As String)
                If Me._Type <> value Then
                    Me._Type = value
                End If
            End Set
        End Property

        Public Property pShowAllFlag As String
            Get
                Return Me._pShowAllFlag
            End Get
            Set(ByVal value As String)
                If Me._pShowAllFlag <> value Then
                    Me._pShowAllFlag = value
                End If
            End Set
        End Property

        Public Property pShowResolvedFlag As String
            Get
                Return Me._pShowResolvedFlag
            End Get
            Set(ByVal value As String)
                If Me._pShowResolvedFlag <> value Then
                    Me._pShowResolvedFlag = value
                End If
            End Set
        End Property

        Public Property Cust_Serv_Comment As String
            Get
                Return Me._Cust_Serv_Comment
            End Get
            Set(ByVal value As String)
                If Me._Cust_Serv_Comment <> value Then
                    Me._Cust_Serv_Comment = value
                End If
            End Set
        End Property

        Public Property Org_User As String
            Get
                Return Me._Org_User
            End Get
            Set(ByVal value As String)
                If Me._Org_User <> value Then
                    Me._Org_User = value
                End If
            End Set
        End Property

        Public Property Resolver As String
            Get
                Return Me._Resolver
            End Get
            Set(ByVal value As String)
                If Me._Resolver <> value Then
                    Me._Resolver = value
                End If
            End Set
        End Property

        Public Property Resolver_Comment As String
            Get
                Return Me._Resolver_Comment
            End Get
            Set(ByVal value As String)
                If Me._Resolver_Comment <> value Then
                    Me._Resolver_Comment = value
                End If

            End Set
        End Property

        Public Property Status As String
            Get
                Return Me._Status
            End Get
            Set(ByVal value As String)
                If Me._Status <> value Then
                    Me._Status = value
                End If
            End Set
        End Property

        Public Property Resolved_On As String
            Get
                Return Me._Resolved_On
            End Get
            Set(ByVal value As String)
                If Me._Resolved_On <> value Then
                    Me._Resolved_On = value
                End If
            End Set
        End Property

        Public Property Call_Time As String
            Get
                Return Me._Call_Time
            End Get
            Set(ByVal value As String)
                If Me._Call_Time <> value Then
                    Me._Call_Time = value
                End If
            End Set
        End Property

        Public Property Cust_Serv_Name As String
            Get
                Return Me._Cust_Serv_Name
            End Get
            Set(ByVal value As String)
                If Me._Cust_Serv_Name <> value Then
                    Me._Cust_Serv_Name = value
                End If
            End Set
        End Property

        Public Property Group_Name As String
            Get
                Return Me._Group_Name
            End Get
            Set(ByVal value As String)
                If Me._Group_Name <> value Then
                    Me._Group_Name = value
                End If
            End Set
        End Property

        Public Property RowCount As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._Errmsg
            End Get
            Set(ByVal value As String)
                If Me._Errmsg <> value Then
                    Me._Errmsg = value
                End If

            End Set
        End Property
    End Class

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class