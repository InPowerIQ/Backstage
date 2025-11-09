'=======================================================================
'' Purpose :To Copy the ID card from One Group to Another

'' Who                 When                What  
'' ----------          -----------         -------
'' Deepika G           12-31-2019          Initial
'=======================================================================

Imports Telerik.Web.UI
Imports System.Web
Imports System.Web.Services
Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports Oracle.DataAccess.Types
Partial Class Groups_CopyBulkIDCard
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbCopy.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSourceGroup(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connstr As New ConnString
        Dim ComboData As New RadComboBoxData()
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            ComboData.Items = result.ToArray
            Return ComboData
        End If

        If context("matchStr").ToString.ToUpper <> "" Then
            matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

            EnterKeyCond = String.Format(" AND ( g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)

            query = " SELECT " &
                        " g.grp_num " &
                        " , g.name " &
                        " , g.grp_id " &
                    " FROM " &
                        " groups  g " &
                    " WHERE " &
                         " g.corporate_flag='Y' " &
                         EnterKeyCond &
                    " ORDER BY " &
                        " g.name "


            Dim con As New OracleConnection
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGroup As New OracleDataAdapter(cmd)
            Dim dtGroup As New DataTable

            Try
                con.Open()
                daGroup.Fill(dtGroup)
                For Each drGroup As DataRow In dtGroup.Rows
                    itemData = New RadComboBoxItemData
                    itemData.Text = drGroup("grp_num").ToString()
                    itemData.Value = drGroup("grp_id").ToString()
                    itemData.Attributes("grp_num") = drGroup("grp_num").ToString()
                    itemData.Attributes("name") = drGroup("name").ToString()
                    result.Add(itemData)
                Next
                ComboData.Items = result.ToArray
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                ComboData.Items = result.ToArray()
            Finally
                dtGroup.Dispose()
                daGroup.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return ComboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPlans(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connstr As New ConnString
        Dim ComboData As New RadComboBoxData()
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            ComboData.Items = result.ToArray
            Return ComboData
        End If

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" AND ( p.pln_num like '{0}' OR p.description LIKE '{0}') ", matchStr)
        query = " SELECT " &
                        " p.pln_id " &
                        " , p.grp_id " &
                        " , p.pln_num " &
                        " , p.description " &
                        " , p.effective_date " &
                        " , p.termination_date " &
                    " FROM " &
                        " plans  p " &
                    " WHERE " &
                        " p.grp_id = " & context("grp_id") &
                        " AND TRUNC(SYSDATE) BETWEEN TRUNC(p.effective_date) AND TRUNC(p.termination_date)" &
                         EnterKeyCond &
                    " ORDER BY " &
                        " p.pln_num "


        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daPlan As New OracleDataAdapter(cmd)
        Dim dtPlan As New DataTable

        Try
            con.Open()
            daPlan.Fill(dtPlan)
            For Each drPlan As DataRow In dtPlan.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = drPlan("description").ToString()
                itemData.Value = drPlan("pln_id").ToString()
                itemData.Attributes("effective_date") = Convert.ToString(Format(drPlan("effective_date"), "MM-dd-yyyy"))
                itemData.Attributes("termination_date") = Convert.ToString(Format(drPlan("termination_date"), "MM-dd-yyyy"))
                itemData.Attributes("pln_num") = drPlan("pln_num").ToString()
                result.Add(itemData)
            Next
            ComboData.Items = result.ToArray
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            ComboData.Items = result.ToArray()
        Finally
            dtPlan.Dispose()
            daPlan.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return ComboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetEmployees(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connstr As New ConnString
        Dim ComboData As New RadComboBoxData()
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            ComboData.Items = result.ToArray
            Return ComboData
        End If

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" AND ( p.name like '{0}' ) ", matchStr)
        query = " SELECT DISTINCT " &
                        " p.name || ', ' || p.first_name || '  (' ||  p.fid_ssn || ')'  name" &
                        " , pp.grp_ins_id " &
                    " FROM " &
                        " groups                    g " &
                        " JOIN group_insured        gi ON ( g.grp_id = gi.grp_id)" &
                        " JOIN plans                pl ON ( g.grp_id = pl.grp_id ) " &
                        " JOIN plan_participants    pp ON ( pp.pln_id = pl.pln_id AND pp.grp_ins_id = gi.grp_ins_id) " &
                        " JOIN parties              p ON ( pp.pty_id = p.pty_id ) " &
                    " WHERE " &
                        " g.grp_id = " & context("grp_id") &
                        " AND pl.pln_id = " & context("pln_id") &
                        " AND pp.employee_flag = 'Y' " &
                        " AND TRUNC(SYSDATE) BETWEEN TRUNC(gi.hire_date) AND TRUNC(NVL(gi.termination_date, SYSDATE))" &
                        " AND TRUNC(SYSDATE) BETWEEN TRUNC(pp.effective_Date) AND TRUNC(NVL(pp.termination_date, SYSDATE))" &
                         EnterKeyCond &
                    " ORDER BY " &
                        " name "


        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daEmployees As New OracleDataAdapter(cmd)
        Dim dtEmployees As New DataTable

        Try
            con.Open()
            daEmployees.Fill(dtEmployees)
            For Each drEmployee As DataRow In dtEmployees.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = drEmployee("name").ToString()
                itemData.Value = drEmployee("grp_ins_id").ToString()
                itemData.Attributes("grp_ins_id") = drEmployee("grp_ins_id").ToString()
                result.Add(itemData)
            Next
            ComboData.Items = result.ToArray
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            ComboData.Items = result.ToArray()
        Finally
            dtEmployees.Dispose()
            daEmployees.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return ComboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAttachments(ByVal GrpInsID As String, ByVal pageIndex As String, ByVal pageSize As String, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CopySourceIdCard)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daCards As New OracleDataAdapter
        Dim dsCards As New DataSet()
        Dim l_connstr As New ConnString
        Dim l_Cards As New CopySourceIdCard
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String

        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim result As New System.Collections.Generic.List(Of CopySourceIdCard)

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Cards = New CopySourceIdCard
            l_Cards.ErrMsg = "Session Expired"
            result.Add(l_Cards)
        End If

        If filterExpression IsNot Nothing Then
            For Each expression As GridFilterExpression In filterExpression
                filterExpressionVal = wsBackStage.GetFilterExpression(expression)
                If filterExpressionVal <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper

                End If

                If l_filterExpression <> "" Then
                    l_filterExpression = Replace(l_filterExpression, "DESCRIPTION", "UPPER(DESCRIPTION)")
                End If
            Next
        End If

        If sortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpression & ", dig_id_card_txn_id DESC "
        Else
            l_sortExpressions = " ORDER BY description , dig_id_card_txn_id DESC"
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1


        Try
            con.Open()
            query = " SELECT * FROM ( " &
                         " SELECT " &
                                 " q.* " &
                                 " , Count(*) OVER() CardsCnt" &
                                 " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                 " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                         " FROM ( " &
                            "  SELECT " &
                                    "  	dct.description                 description  " &
                                    "  	, dct.dig_id_card_txn_id        dig_id_card_txn_id  " &
                                    "  	, dct.id_card_front             id_card_front  " &
                                    "  	, dct.id_card_back              id_card_back  " &
                                    "  	, dct.pln_typ_id                pln_typ_id " &
                                    "   , dct.grp_ins_id                grp_ins_id" &
                                "  FROM  " &
                                    "  	digital_id_card_txns    dct " &
                                "  WHERE  " &
                                    "  	grp_ins_id = " & GrpInsID &
                                    " ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo &
                                "  ORDER BY  " &
                                    "  	description "


            cmd = New OracleCommand(query, con)
            daCards.SelectCommand = cmd
            daCards.Fill(dsCards)

            For Each drCards As DataRow In dsCards.Tables(0).Rows
                l_Cards = New CopySourceIdCard
                l_Cards.dig_id_card_txn_id = drCards("dig_id_card_txn_id").ToString
                l_Cards.description = drCards("description").ToString

                If drCards("id_card_front").ToString <> "" Then
                    l_Cards.id_card_front = drCards("id_card_front")
                Else
                    l_Cards.id_card_front = {""}
                End If
                If drCards("id_card_back").ToString <> "" Then
                    l_Cards.id_card_back = drCards("id_card_back")
                Else
                    l_Cards.id_card_back = {""}
                End If
                l_Cards.pln_typ_id = drCards("pln_typ_id").ToString
                l_Cards.grp_ins_id = drCards("grp_ins_id").ToString
                l_Cards.RowCount = drCards("CardsCnt").ToString
                l_Cards.ErrMsg = "SUCCESS"
                result.Add(l_Cards)
            Next
        Catch ex As Exception
            l_Cards = New CopySourceIdCard
            l_Cards.ErrMsg = ex.Message.Replace("""", "'")
            result.Add(l_Cards)
        Finally
            dsCards.Clear()
            daCards.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return result

    End Function
    Public Class CopySourceIdCard
        Private _dig_id_card_txn_id As String
        Private _description As String
        Private _id_card_front As Array
        Private _id_card_back As Array
        Private _pln_typ_id As String
        Private _grp_ins_id As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property dig_id_card_txn_id() As String
            Get
                Return Me._dig_id_card_txn_id
            End Get
            Set(ByVal value As String)
                If Me._dig_id_card_txn_id <> value Then
                    Me._dig_id_card_txn_id = value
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
        Public Property id_card_front() As Array
            Get
                Return Me._id_card_front
            End Get
            Set(ByVal value As Array)
                If Me._id_card_front IsNot value Then
                    Me._id_card_front = value
                End If
            End Set
        End Property
        Public Property id_card_back() As Array
            Get
                Return Me._id_card_back
            End Get
            Set(ByVal value As Array)
                If Me._id_card_back IsNot value Then
                    Me._id_card_back = value
                End If

            End Set
        End Property
        Public Property pln_typ_id() As String
            Get
                Return Me._pln_typ_id
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_id <> value Then
                    Me._pln_typ_id = value
                End If
            End Set
        End Property

        Public Property grp_ins_id() As String
            Get
                Return Me._grp_ins_id
            End Get
            Set(ByVal value As String)
                If Me._grp_ins_id <> value Then
                    Me._grp_ins_id = value
                End If
            End Set
        End Property
        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetActivePlanEmployee(ByVal DestPlnId As String, ByVal DestGrpId As String, ByVal SourceGrpInsId As String, ByVal DigIdCardTxnId As String, ByVal pageIndex As Int64, ByVal pageSize As Int64, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CopyEmployees)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daActiveEmp As New OracleDataAdapter
        Dim dsActiveEmp As New DataSet()
        Dim l_connstr As New ConnString
        Dim l_Employees As New CopyEmployees
        Dim query As String = String.Empty
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim result As New System.Collections.Generic.List(Of CopyEmployees)

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Employees = New CopyEmployees
            l_Employees.ErrMsg = "Session Expired"
            result.Add(l_Employees)
        End If

        For Each expression As GridFilterExpression In filterExpression
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " first_name,last_name ", sortExpression)

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            con.Open()
            query = " SELECT * FROM ( " &
                         " SELECT " &
                                 " q.* " &
                                 " , Count(*) OVER() EmployeeCnt " &
                                 " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                 " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                         " FROM ( " &
                                " SELECT DISTINCT" &
                                    " mbl_app_pkg.is_dig_id_crd_exists (:P_DIG_ID_CRD_TXN_ID, pp.grp_ins_id)    id_card_exists" &
                                    " , p.name              last_name " &
                                    " , p.first_name        first_name " &
                                    " , p.pty_id " &
                                    " , pp.grp_ins_id " &
                                " FROM " &
                                    " group_insured             gi " &
                                    " JOIN plan_participants    pp  ON ( pp.grp_ins_id = gi.grp_ins_id) " &
                                    " JOIN parties              p   ON ( pp.pty_id = p.pty_id ) " &
                                " WHERE " &
                                    " gi.grp_id = :P_DEST_GRP_ID" &
                                    " AND pp.pln_id = :P_PLN_ID " &
                                    " AND pp.employee_flag = 'Y' " &
                                    " AND pp.grp_ins_id <> :P_SRC_GRP_INS_ID" &
                                    " AND TRUNC(SYSDATE) BETWEEN TRUNC(gi.hire_date) AND TRUNC(NVL(gi.termination_date, SYSDATE))" &
                                    " AND TRUNC(SYSDATE) BETWEEN TRUNC(pp.effective_Date) AND TRUNC(NVL(pp.termination_date, SYSDATE))" &
                                " ) q  " &
                            " WHERE 1=1 " & l_filterExpression.ToUpper &
                        " ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_SRC_GRP_INS_ID", OracleType.Number, 10).Value = SourceGrpInsId
            cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number, 10).Value = DestGrpId
            cmd.Parameters.Add("P_PLN_ID", OracleType.Number, 10).Value = IIf(String.IsNullOrEmpty(DestPlnId), DBNull.Value, DestPlnId)
            cmd.Parameters.Add("P_DIG_ID_CRD_TXN_ID", OracleType.VarChar).Value = DigIdCardTxnId
            daActiveEmp.SelectCommand = cmd
            daActiveEmp.Fill(dsActiveEmp)

            For Each drActiveEmp As DataRow In dsActiveEmp.Tables(0).Rows
                l_Employees = New CopyEmployees
                l_Employees.last_name = drActiveEmp("last_name").ToString
                l_Employees.first_name = drActiveEmp("first_name").ToString
                l_Employees.grp_ins_id = drActiveEmp("grp_ins_id").ToString
                l_Employees.id_card_exists = drActiveEmp("id_card_exists").ToString
                l_Employees.RowCount = drActiveEmp("EmployeeCnt").ToString
                l_Employees.ErrMsg = "SUCCESS"
                result.Add(l_Employees)
            Next
        Catch ex As Exception
            l_Employees = New CopyEmployees
            l_Employees.ErrMsg = ex.Message.Replace("""", "'")
            result.Add(l_Employees)
        Finally
            dsActiveEmp.Clear()
            daActiveEmp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return result

    End Function
    Public Class CopyEmployees
        Private _grp_ins_id As String
        Private _last_name As String
        Private _first_name As String
        Private _id_card_exists As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property grp_ins_id() As String
            Get
                Return Me._grp_ins_id
            End Get
            Set(ByVal value As String)
                If Me._grp_ins_id <> value Then
                    Me._grp_ins_id = value
                End If
            End Set
        End Property

        Public Property last_name() As String
            Get
                Return Me._last_name
            End Get
            Set(ByVal value As String)
                If Me._last_name <> value Then
                    Me._last_name = value
                End If
            End Set
        End Property

        Public Property first_name() As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property id_card_exists() As String
            Get
                Return Me._id_card_exists
            End Get
            Set(ByVal value As String)
                If Me._id_card_exists <> value Then
                    Me._id_card_exists = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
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
    Private Sub btnFrontHidden_Click(sender As Object, e As EventArgs) Handles btnFrontHidden.Click

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim query As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            query = " SELECT " &
                        " 	 dict.id_card_front    front_image " &
                        " FROM " &
                        " 	digital_id_card_txns	dict " &
                        " WHERE " &
                        " 	dict.dig_id_card_txn_id = " & hfSelectedIdCard.Value

            cmd = New OracleCommand(query, con)
            rbiImage.DataValue = cmd.ExecuteScalar
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub
    Private Sub btnBackHidden_Click(sender As Object, e As EventArgs) Handles btnBackHidden.Click
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim query As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()

            query = " SELECT " &
                            " 	 dict.id_card_back    back_image " &
                            " FROM " &
                            " 	digital_id_card_txns	dict " &
                            " WHERE " &
                            " 	dict.dig_id_card_txn_id = " & hfSelectedIdCard.Value

            cmd = New OracleCommand(query, con)
            rbiImage.DataValue = cmd.ExecuteScalar
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function CopyCardsButton(ByVal selAttachId As String, ByVal DestGrpInsId As String, ByVal plnTypeId As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            query = " DECLARE                                           " &
                    " 	l_err_point		            NUMBER := 0 ;	  	" &
                    " 	l_id_card_type		        VARCHAR2(20);	    " &
                    "   l_pos                       NUMBER := 0 ;       " &
                    "   l_dest_dig_id_crd_txn_id    NUMBER:=0 ;         " &
                    "   l_card_typ_found           VARCHAR2(20);        " &
                    " BEGIN 			                                " &
                    " 	l_err_point	 := 1 ;                             " &
                    " 	For AttRec In (                                 " &
                    " 			SELECT                                  " &
                    " 				dig_id_card_txn_id                  " &
                    " 				, description                       " &
                    " 				, id_card_front                     " &
                    " 				, id_card_back                      " &
                    " 				, from_source                       " &
                    " 				, NVL(dbms_lob.getlength(id_card_front), 0) src_frnt_crd_len " &
                    " 				, NVL(dbms_lob.getlength(id_card_back), 0)  src_back_crd_len " &
                    " 			FROM                        " &
                    " 				digital_id_card_txns    " &
                    " 			WHERE                       " &
                    " 				 INSTR( ',' ||:P_DIG_ID_CARD_TXN_ID_LST ||',' , ',' || dig_id_card_txn_id || ',') > 0 " &
                    " 	)   LOOP                            " &
                    " 		FOR GrpInsRec IN (              " &
                        " 			SELECT                  " &
                        " 				grp_ins_id          " &
                        " 			FROM                    " &
                        " 				group_insured       " &
                        " 			WHERE                   " &
                        " 				INSTR( ',' ||:P_DEST_GRP_INS_ID_LST ||',' , ',' || grp_ins_id || ',') > 0      " &
                    " 		) LOOP                          " &
                    "      			l_err_point	 := 2 ;     " &
                        " 			l_id_card_type	:= mbl_app_pkg.is_dig_id_crd_exists(AttRec.dig_id_card_txn_id, GrpInsRec.grp_ins_id) ; " &
                        " 			l_pos 		:= INSTR(l_id_card_type, '|') ;                             " &
                        " 			l_dest_dig_id_crd_txn_id	:= SUBSTR(l_id_card_type, l_pos + 1) ;      " &
                        " 			l_card_typ_found		:= SUBSTR(l_id_card_type, 1,  l_pos - 1) ;      " &
                        " 			l_err_point	 := 3 ;                                                     " &
                        " 			IF l_card_typ_found = 'BOTH' THEN                                       " &
                        "         	    CONTINUE ;                                                          " &
                        " 			ELSIF l_card_typ_found = 'NOT_BOTH' THEN     			                " &
                        " 				l_err_point	 := 4 ;                                                 " &
                        " 				INSERT INTO 	                                                    " &
                        " 					digital_id_card_txns (                 	                        " &
                        " 						        description 	                                    " &
                        " 					        	, grp_ins_id 	                                    " &
                        " 					        	, id_card_front 	                                " &
                        " 					        	, id_card_back 	                                    " &
                        " 					        	, from_source 	                                    " &
                        " 					    ) 			                                                " &
                        " 					    VALUES (                                                    " &
                        " 						    AttRec.description 	                                    " &
                        " 						    , GrpInsRec.grp_ins_id                                  " &
                        "      					    , AttRec.id_card_front                                  " &
                        " 						    , AttRec.id_card_back                                   " &
                        " 						    , AttRec.from_source                                    " &
                        " 					    ) ;                                                         " &
                        " 			ELSIF l_card_typ_found = 'FRONT'  AND AttRec.src_back_crd_len <> 0 THEN " &
                        " 				UPDATE                                                              " &
                        " 					digital_id_card_txns                                            " &
                        " 				SET                                                                 " &
                        " 					id_card_back = AttRec.id_card_back                              " &
                        " 				WHERE                                                               " &
                        " 					dig_id_card_txn_id = l_dest_dig_id_crd_txn_id ;                 " &
                        " 			END IF;                                                                 " &
                        " 		    COMMIT ;		                                                        " &
                        " 	    END LOOP ;		                                                            " &
                        " 	END LOOP ;		                                                                " &
                        " 	    :P_MESSAGE := 'SUCCESS'	;                                                   " &
                        " EXCEPTION 			                                                            " &
                        " 	WHEN OTHERS THEN 	                                                            " &
                        " 		:P_MESSAGE := 'ERROR ' || l_err_point || ' IN COPYING BULK ATTACHMENTS ' || SQLERRM ; 		" &
                        "       END ;		 "
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_DIG_ID_CARD_TXN_ID_LST", OracleType.VarChar, 4000).Value = selAttachId
            cmd.Parameters.Add("P_DEST_GRP_INS_ID_LST", OracleType.VarChar, 4000).Value = DestGrpInsId
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

End Class
