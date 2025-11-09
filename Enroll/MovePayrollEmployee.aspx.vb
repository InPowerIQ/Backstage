''==========================================================================================
'' Purpose :  Maintaining the Logs for Dotnetcore. 

'' Who                      When            What
'' --------                 ---------       ----------------------------------------------------------------
''
'' Britto,Prema Latha S
'' Mahalakshmi C,           05-Sep-2023     Initial

''Sibiyarasu S             20-March-2024   Add From Payroll Location
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports System.Collections.Generic

Partial Class Enroll_MovePayrollEmployee
    Inherits System.Web.UI.Page
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim l_Connstr As New ConnString
        Dim con As New OracleConnection
    End Sub

    '<WebMethod(EnableSession:=True)>
    'Public Shared Function GetPayDepFrom(ByVal context As RadComboBoxContext) As RadComboBoxData
    '    Dim comboData As New RadComboBoxData()
    '    Dim itemData As RadComboBoxItemData
    '    Dim result As New Generic.List(Of RadComboBoxItemData)
    '    Dim l_ConnStr As New ConnString
    '    Dim query As String
    '    Dim con As New OracleConnection
    '    Dim da As New OracleDataAdapter
    '    Dim dt As New DataTable()
    '    Dim cmd As New OracleCommand
    '    Dim matchStr As String = ""
    '    Dim EnterKeyCond As String = ""

    '    If HttpContext.Current.Session("UserName") Is Nothing Then
    '        itemData = New RadComboBoxItemData()
    '        itemData.Text = "Session Expired"
    '        itemData.Value = "0"
    '        result.Add(itemData)
    '        comboData.Items = result.ToArray()
    '        Return comboData
    '    End If
    '    con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

    '    If context("matchStr").ToString <> "" Then
    '        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
    '        EnterKeyCond = String.Format("AND UPPER(wi.description) LIKE '{0}' ", matchStr)
    '    End If

    '    Try
    '        con.Open()
    '        query = " SELECT                                                                                  " &
    '                   " rl.rep_loc_id                                                                             " &
    '                   " , rl.rep_loc_code                                                                            " &
    '                   "  , rl.parent_rep_loc_id                                                                                    " &
    '                   "  , rl.description                                                                        " &
    '                " FROM                                                                                          " &
    '                   " reporting_locations   rl                                                        " &
    '                   " LEFT JOIN reporting_locations   rl_par ON ( rl.parent_rep_loc_id = rl_par.rep_loc_id )     " &
    '                " WHERE                                                  " &
    '                   " rl.grp_id = :P_GRP_ID                                                                      " &
    '                   " AND rl.client_dept_flag = 'N'                                                                " &
    '                " ORDER BY                                                                                      " &
    '                   " rl.rep_loc_code                                                                            "

    '        cmd = New OracleCommand(query, con)
    '        cmd.Parameters.Add("P_GRP_ID", OracleType.VarChar, 30).Value = context("type").ToString
    '        da.SelectCommand = cmd
    '        da.Fill(dt)
    '        If dt.Rows.Count > 0 Then
    '            For Each dtRow As DataRow In dt.Rows
    '                itemData = New RadComboBoxItemData()
    '                itemData.Text = dtRow("rep_loc_code").ToString()
    '                itemData.Value = dtRow("rep_loc_id").ToString()
    '                itemData.Attributes("description") = dtRow("description").ToString()
    '                itemData.Attributes("parent_rep_loc_id") = dtRow("parent_rep_loc_id").ToString()
    '                result.Add(itemData)
    '            Next
    '        End If
    '        comboData.Items = result.ToArray()
    '    Catch ex As Exception
    '        itemData = New RadComboBoxItemData()
    '        itemData.Text = "Error"
    '        itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
    '        itemData.Value = "0"
    '        result.Add(itemData)
    '        comboData.Items = result.ToArray()
    '    Finally
    '        cmd.Dispose()
    '        dt.Dispose()
    '        da.Dispose()
    '        con.Close()
    '    End Try
    '    Return comboData
    'End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPayReportingLocationFrom(ByVal context As String)
        Dim l_sqlconnstr As New ConnString
        Dim query As String
        Dim obj As New SelfReferencingData()
        Dim list = New List(Of SelfReferencingData)()

        If HttpContext.Current.Session("UserName") Is Nothing Then
            obj = New SelfReferencingData()
            obj.description = "Session Expired"
            obj.rep_loc_id = "0"
            list.Add(obj)
        End If


        query = " SELECT 																							                            " &
                "  	rl.rep_loc_id  			rep_loc_id   															                            " &
                " 	, rl.rep_loc_code		rep_loc_code 															                            " &
                " 	, rl.parent_rep_loc_id	parent_rep_loc_id             											                            " &
                " 	, rl.description || '  (' || (SELECT COUNT(*) FROM emp_payroll_info epi WHERE epi.rep_loc_id = rl.rep_loc_id ) || ')'		description           													                        " &
                " 	, LEVEL             		rep_loc_level															                        " &
                " FROM 																								                            " &
                " 	reporting_locations 	rl 																		                            " &
                " WHERE 																							                            " &
                "	rl.grp_id = :P_GRP_ID																			                            " &
                "   AND rl.client_dept_flag = 'N'                                                                                               " &
                " CONNECT BY PRIOR 																					                            " &
                " 	rl.rep_loc_id = rl.parent_rep_loc_id  															                            " &
                " START WITH 																						                            " &
                "	( rl.parent_rep_loc_id IS NULL AND rl.client_dept_flag = 'N' )  	                                                                                        " &
                " ORDER BY 																							                            " &
                " 	rep_loc_level 																					                            " &
                "	, rl.description																					                            "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = context
        Dim daBenCls As New OracleDataAdapter(cmd)
        Dim dtBenCls As New DataTable()
        list = New List(Of SelfReferencingData)()
        Try

            con.Open()
            daBenCls.Fill(dtBenCls)

            For Each dtRow As DataRow In dtBenCls.Rows
                obj = New SelfReferencingData()
                obj.description = dtRow("description").ToString()
                obj.rep_loc_id = dtRow("rep_loc_id").ToString()
                obj.parent_rep_loc_id = dtRow("parent_rep_loc_id").ToString()
                obj.rep_loc_code = dtRow("rep_loc_code").ToString()
                list.Add(obj)
            Next
        Catch ex As Exception
            obj = New SelfReferencingData()
            obj.description = "ERROR"
            obj.rep_loc_id = "0"
            list.Add(obj)
        Finally
            dtBenCls.Dispose()
            daBenCls.Dispose()
            con.Close()
        End Try
        Return list.ToArray()
    End Function


    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPayReportingpayrollLocation(ByVal context As String)
        Dim l_sqlconnstr As New ConnString
        Dim query As String
        Dim obj As New SelfReferencingData()
        Dim list = New List(Of SelfReferencingData)()

        If HttpContext.Current.Session("UserName") Is Nothing Then
            obj = New SelfReferencingData()
            obj.description = "Session Expired"
            obj.rep_loc_id = "0"
            list.Add(obj)
        End If


        query = " SELECT 																							                            " &
                "  	rl.rep_loc_id  			rep_loc_id   															                            " &
                " 	, rl.rep_loc_code		rep_loc_code 															                            " &
                " 	, rl.parent_rep_loc_id	parent_rep_loc_id             											                            " &
                " 	, rl.description || '  (' || (SELECT COUNT(*) FROM emp_payroll_info epi WHERE epi.rep_loc_id = rl.rep_loc_id ) || ')'		description           													                        " &
                " 	, LEVEL             		rep_loc_level															                        " &
                " FROM 																								                            " &
                " 	reporting_locations 	rl 																		                            " &
                " WHERE 																							                            " &
                "	rl.grp_id = :P_GRP_ID																			                            " &
                "   AND rl.client_dept_flag = 'Y'                                                                                               " &
                " CONNECT BY PRIOR 																					                            " &
                " 	rl.rep_loc_id = rl.parent_rep_loc_id  															                            " &
                " START WITH 																						                            " &
                "	 ( rl.parent_rep_loc_id IS NULL AND rl.client_dept_flag = 'Y' )  	                                                                                        " &
                " ORDER BY 																							                            " &
                " 	rep_loc_level 																					                            " &
                "	, rl.description																					                            "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = context
        Dim daBenCls As New OracleDataAdapter(cmd)
        Dim dtBenCls As New DataTable()
        list = New List(Of SelfReferencingData)()
        Try

            con.Open()
            daBenCls.Fill(dtBenCls)

            For Each dtRow As DataRow In dtBenCls.Rows
                obj = New SelfReferencingData()
                obj.description = dtRow("description").ToString()
                obj.rep_loc_id = dtRow("rep_loc_id").ToString()
                obj.parent_rep_loc_id = dtRow("parent_rep_loc_id").ToString()
                obj.rep_loc_code = dtRow("rep_loc_code").ToString()
                list.Add(obj)
            Next
        Catch ex As Exception
            obj = New SelfReferencingData()
            obj.description = "ERROR"
            obj.rep_loc_id = "0"
            list.Add(obj)
        Finally
            dtBenCls.Dispose()
            daBenCls.Dispose()
            con.Close()
        End Try
        Return list.ToArray()
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPayReportingLocation(ByVal context As String)
        Dim l_sqlconnstr As New ConnString
        Dim query As String
        Dim obj As New SelfReferencingData()
        Dim list = New List(Of SelfReferencingData)()

        If HttpContext.Current.Session("UserName") Is Nothing Then
            obj = New SelfReferencingData()
            obj.description = "Session Expired"
            obj.rep_loc_id = "0"
            list.Add(obj)
        End If


        query = " SELECT 																							                            " &
                "  	rl.rep_loc_id  			rep_loc_id   															                            " &
                " 	, rl.rep_loc_code		rep_loc_code 															                            " &
                " 	, rl.parent_rep_loc_id	parent_rep_loc_id             											                            " &
                " 	, rl.description || '  (' || (SELECT COUNT(*) FROM emp_payroll_info epi WHERE epi.rep_loc_id = rl.rep_loc_id ) || ')'		description           													                        " &
                " 	, LEVEL             		rep_loc_level															                        " &
                " FROM 																								                            " &
                " 	reporting_locations 	rl 																		                            " &
                " 	LEFT JOIN reporting_locations   rl_par ON ( rl.parent_rep_loc_id = rl_par.rep_loc_id )  				                 " &
                " WHERE 																							                            " &
                "	rl.grp_id = :P_GRP_ID																			                            " &
                "   AND rl.client_dept_flag = 'Y'                                                                                               " &
                " CONNECT BY PRIOR 																					                            " &
                " 	rl.rep_loc_id = rl.parent_rep_loc_id  															                            " &
                " START WITH 																						                            " &
                "	( rl.parent_rep_loc_id IS NULL AND rl.client_dept_flag =  'Y'  ) 	                                                        " &
                " ORDER BY 																							                            " &
                " 	rep_loc_level  												                            " &
                "	, rl.description																					                            "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = context
        Dim daBenCls As New OracleDataAdapter(cmd)
        Dim dtBenCls As New DataTable()
        list = New List(Of SelfReferencingData)()
        Try

            con.Open()
            daBenCls.Fill(dtBenCls)

            For Each dtRow As DataRow In dtBenCls.Rows
                obj = New SelfReferencingData()
                obj.description = dtRow("description").ToString()
                obj.rep_loc_id = dtRow("rep_loc_id").ToString()
                obj.parent_rep_loc_id = dtRow("parent_rep_loc_id").ToString()
                obj.rep_loc_code = dtRow("rep_loc_code").ToString()
                list.Add(obj)
            Next
        Catch ex As Exception
            obj = New SelfReferencingData()
            obj.description = "ERROR"
            obj.rep_loc_id = "0"
            list.Add(obj)
        Finally
            dtBenCls.Dispose()
            daBenCls.Dispose()
            con.Close()
        End Try
        Return list.ToArray()
    End Function

    Public Class SelfReferencingData
        Private _Name As String
        Private _Value As String
        Private _ID As String
        Private _ParentID As String
        Public Property description As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property
        Public Property rep_loc_code As String
            Get
                Return _Value
            End Get
            Set(ByVal value As String)
                If Me._Value <> value Then
                    Me._Value = value
                End If
            End Set
        End Property
        Public Property rep_loc_id As String
            Get
                Return _ID
            End Get
            Set(ByVal value As String)
                If Me._ID <> value Then
                    Me._ID = value
                End If
            End Set
        End Property
        Public Property parent_rep_loc_id As String
            Get
                Return _ParentID
            End Get
            Set(ByVal value As String)
                If Me._ParentID <> value Then
                    Me._ParentID = value
                End If
            End Set
        End Property
    End Class

    Protected Sub rddtTargetLocation_NodeDataBound(sender As Object, e As Telerik.Web.UI.DropDownTreeNodeDataBoundEventArguments)
        If e.DropDownTreeNode.Level = 0 Then
            e.DropDownTreeNode.Checkable = False
        End If
    End Sub
    'Protected Sub rddtPayReportingLocationFrom_NodeDataBound(sender As Object, e As Telerik.Web.UI.DropDownTreeNodeDataBoundEventArguments)
    '    If e.DropDownTreeNode.Level = 0 Then
    '        e.DropDownTreeNode.Checkable = False
    '    End If
    'End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function MngPayreportingLocation(ByVal grpID As String, ByVal TreeFrom As String, ByVal TreeTo As String)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daPlnPrt As New OracleDataAdapter
        Dim dsPlnPrt As New DataSet()
        Dim ErrMsg As New OracleParameter
        Dim result As String

        Dim query, filterExpressionVal As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))


        Try
            con.Open()
            Dim delquery As String = " BEGIN " &
                                            " UPDATE  " &
                                                " group_insured  " &
                                            " SET " &
                                                " pay_rep_loc_id = :P_TO_REP_LOC " &
                                                " , rep_loc_id = :P_TO_REP_LOC  " &
                                            " WHERE " &
                                                 " grp_id = :P_GRP_ID " &
                                                " AND grp_ins_id IN (  " &
                                                         " SELECT   " &
                                                             " grp_ins_id  " &
                                                         " FROM   " &
                                                            " emp_payroll_info  " &
                                                         " WHERE   " &
                                                            " rep_loc_id = :P_FROM_REP_LOC  " &
                                                           " ) ;  " &
                                    " UPDATE " &
                                        " emp_payroll_info" &
                                            " SET " &
                                                " rep_loc_id = :P_TO_REP_LOC " &
                                            " WHERE  " &
                                                " rep_loc_id = :P_FROM_REP_LOC ;   " &
                                                " :P_MESSAGE := 'SUCCESS' ; " &
                                             " END ; "
            cmd = New OracleCommand(delquery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = grpID
            cmd.Parameters.Add("P_TO_REP_LOC", OracleType.Number, 10).Value = TreeTo
            cmd.Parameters.Add("P_FROM_REP_LOC", OracleType.Number, 10).Value = TreeFrom
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            'Dim delquery1 As String = " BEGIN " &
            '                        " UPDATE " &
            '                            " emp_payroll_info" &
            '                                " SET " &
            '                                    " rep_loc_id = :P_TO_REP_LOC " &
            '                                " WHERE  " &
            '                                    " rep_loc_id = :P_FROM_REP_LOC ;   " &
            '                        " :P_MESSAGE := 'SUCCESS' ; " &
            '                     " END ; "
            'cmd = New OracleCommand(delquery1, con)
            'cmd.CommandType = Data.CommandType.Text
            'cmd.Parameters.Add("P_TO_REP_LOC", OracleType.Number, 10).Value = TreeTo
            'cmd.Parameters.Add("P_FROM_REP_LOC", OracleType.Number, 10).Value = TreeFrom
            'ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            'ErrMsg.Direction = Data.ParameterDirection.Output
            'cmd.Parameters.Add(ErrMsg)
            'cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            result = ErrMsg.Value
        Catch ex As Exception
            result = ex.Message.Replace("""", "'")

        Finally
            cmd.Dispose()
            con.Close()

        End Try
        Return result
    End Function


    <WebMethod(EnableSession:=True)>
    Public Shared Function ShowLocationEmpcount(ByVal fromString As String)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim count As String
        Dim retVal As String = "SUCCESS"

        query = " SELECT count(*) FROM emp_payroll_info WHERE rep_loc_id =:P_REP_LOC_ID "
        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.VarChar).Value = fromString
            count = cmd.ExecuteScalar

            'If count > 0 Then
            retVal = "SUCCESS|" + count
            'End If
        Catch ex As Exception
            retVal = "FAILURE|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    'Protected Sub rddtFromLocation_NodeDataBound(sender As Object, e As DropDownTreeNodeDataBoundEventArguments)
    '    'If e.DropDownTreeNode.Level = 0 Then
    '    '    e.DropDownTreeNode.Checkable = False
    '    'End If
    'End Sub
End Class
