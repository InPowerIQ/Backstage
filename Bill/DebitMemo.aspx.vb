
'================================================================================================================================
' Purpose : Inactivated Students.

' Who             When           What
''--------        -------        -------
''Manimaran.M     27-Oct-15      Intial
''
''Manimaran.M     20-Nov-15      Change the Model 
''
''Saravanan.T     06-Oct-16      Revisit
'',Anandhi                       Added Copy Bill Button
''
''Santhi          12-Jan-17      Changed the Page into Client Side.
''
''Santhi          17-Feb-17      Show the Insert button even if the Bill_Hdrs Status is not New.
''
''Santhi          24-Mar-17      Implemented Next Record and Previous Record functionality.
''
''Santhi          24-Apr-17      Changed the query in GetNextPrevPrecert function.

''M.Ushanandhini, 17-May-17      Implemented Batchedit, F3 ,F4 and F6 Option.  
''K.Jusmitha
''
''K.Jusmitha      27-May-17      Changed the XML formation in rgMemoDetails.
''
''K.Jusmitha      02-Aug-17      Added GetFeeType function for SSN and Feetype Valdiation in rgMemoDetails.
''
''K.Jusmitha      17-Aug-17      Checked Negative Index condition in rgMemoDetails grid.
''
''K.Jusmitha      14-Sep-17      Enabled Add Icon in tblBillHdrs.
''
''S.R.Sushmitha   30-03-2018     Changed SSN sorting order as ascending in rgMemoDetails grid.
''
''Nandhinidevi    27-Apr-18      Added F10 Option for save.
''
''R.MANOHARAN     02-Jul-19      To fix the error in move Next  button after status change.
''
''Keerthana D     07-Feb-20      To fix the error When adding a rates to a debit memo line for age-rated plans.
''
''Santhi          26-Nov-19      Added Member ID column in rgMemoDetails grid.
''
''Santhi          25-Feb-20      In rcbPlnNum_OnClientDropDownClosed event change the condition for Member ID.   
''
''Santhi          27-Feb-20      Remove Filter property in rcbSSN combobox.
''
''Sangeetha M     01-Apr-2020    Change the datatype of oracleparameter from 'varchar' into 'char'. Double the Char size
''                                   , to fix the issue - Cut off varchar output oracle parameter in odac 12.2.
'' Sruthi V        12-Mar-20     Changed Report path calling from New server And added a button For legacy And New technology report calling
'================================================================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic
Imports ReportsWS

Partial Class Bill_Debitmemo
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If Not Page.IsPostBack Then
            hfRcdExists.Value = ""
        End If

        If Request("Context") = "View" Then
            hfView.Value = "View"
            rbCopyBill.Visible = False
            rbApprove.Enabled = False
            rbCancel.Enabled = False
            rgMemoDetails.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            rgCvgMembers.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        Else
            hfView.Value = ""
        End If

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBilTypId(ByVal bil_hdr_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim value As String = ""
        Dim drDebitMemo As OracleDataReader

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            query = " SELECT " & _
                        " bil_pkg.get_cm_bill_typ_id    cm_bill_typ_id " & _
                        " , bil_pkg.get_dm_bill_typ_id  dm_bill_typ_id " & _
                        " , bil_pkg.user_can_ovr_stmt_dt(USER) name " & _
                    " FROM  DUAL "
            cmd = New OracleCommand(query, con)

            cmd = New OracleCommand(query, con)
            drDebitMemo = cmd.ExecuteReader
            If drDebitMemo.HasRows Then
                drDebitMemo.Read()
                result = "SUCCESS|" + drDebitMemo("cm_bill_typ_id").ToString + "|" + drDebitMemo("dm_bill_typ_id").ToString + "|" + drDebitMemo("name").ToString
            End If
            drDebitMemo.Dispose()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBilCanApprove(ByVal bil_hdr_id As Integer) As String
        Dim l_query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim result As String = ""
        Dim drBilCanApprove As OracleDataReader
        Dim returnvalue As String = ""
        Dim bil_can_approve As String = ""
        Dim ErrMsg As String = ""
        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()
            ErrMsg = "ERROR"
            l_query = " SELECT" & _
                            "  bil_pkg.bil_can_approve (" & bil_hdr_id & ")  bil_can_approve" & _
                      " FROM " &
                            " DUAL "


            cmd = New OracleCommand(l_query, con)
            drBilCanApprove = cmd.ExecuteReader

            If drBilCanApprove.HasRows Then
                drBilCanApprove.Read()
                bil_can_approve = drBilCanApprove("bil_can_approve").ToString
                drBilCanApprove.Close()
            End If
            ErrMsg = "SUCCESS"
            returnvalue = ErrMsg & "|" & bil_can_approve
        Catch ex As Exception
            returnvalue = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return returnvalue
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function Bill_Status_insert(ByVal bil_hdr_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim result As String = "SUCCESS"
        Dim ErrMsg, StatusCode As OracleParameter
        Dim l_query As String = String.Empty
        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            l_query = " BEGIN " & _
                                               " UPDATE bill_hdrs SET BIL_STA_ID = bil_pkg.get_bil_sta_appr_id WHERE BIL_HDR_ID = :P_BIL_HDR_ID ; " & _
                                               " :P_BIL_STATUS_CODE := bil_pkg.get_bil_sta_code (bil_pkg.get_bil_sta_appr_id); " & _
                                               " :P_MESSAGE := 'SUCCESS' ; " & _
                                       " EXCEPTION " & _
                                               " WHEN OTHERS THEN " & _
                                                    ":P_MESSAGE := 'ERROR IN GETTING APPROVE STATUS - '||SQLERRM ;" & _
                                                    "ROLLBACK;" & _
                                       " END ; "

            con.Open()
            cmd = New OracleCommand(l_query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BIL_HDR_ID", OracleType.Number).Value = bil_hdr_id
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            StatusCode = New OracleParameter("P_BIL_STATUS_CODE", OracleType.Char, 2000)
            StatusCode.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(StatusCode)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            StatusCode.Value = StatusCode.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
            Else
                result = "SUCCESS|" + StatusCode.Value
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBillHdrs(ByVal bil_hdr_id As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = "SELECT " & _
                                               " 		bh.bil_hdr_id " & _
                                               "  		, bh.bill_date" & _
                                               "        , bh.bil_period_start_date" & _
                                               "        , bh.bil_period_end_date" & _
                                               "  		, bh.gl_date" & _
                                               "  		, bh.description" & _
                                               "        , bh.void_reason" & _
                                               "  		, rl.rep_loc_code" & _
                                               "  		, g.grp_num" & _
                                               "        , g.grp_id " & _
                                               "        , bh.bill_num" & _
                                               "        , bh.cr_for_bil_hdr_id " & _
                                               "        , bh.bil_sta_id " & _
                                               "        , bh.bil_typ_id " & _
                                               "        , bh.memo" & _
                                               "        , (SELECT bill_status_code  FROM bill_status_types WHERE bil_sta_id = bh.bil_sta_id) status" & _
                                               "        , bh.rep_loc_id " & _
                                               "        , bil_pkg.user_can_ovr_stmt_dt(USER)    user_stmt_date" & _
                                    " FROM" & _
                                               "  	    BILL_HDRS					bh" & _
                                               "  		JOIN reporting_locations	rl ON (rl.rep_loc_id = bh.rep_loc_id)" & _
                                               "  		JOIN  groups				g  ON (g.grp_id = rl.grp_id)" & _
                                               "  		JOIN bill_types				bt ON (bt.bil_typ_id = bh.bil_typ_id)" & _
                                      " WHERE " & _
                                          " bh.bil_typ_id = bil_pkg.get_dm_bill_typ_id  AND  bh.bil_hdr_id = " & bil_hdr_id
            con.Open()
            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("bill_num").ToString + "|" + dr("gl_date").ToString + "|" + dr("status").ToString + "|" + dr("grp_num").ToString + "|" + dr("rep_loc_code").ToString + "|" + dr("bill_date").ToString + "|" + dr("bil_period_start_date").ToString + "|" + dr("bil_period_end_date").ToString + "|" + dr("description").ToString + "|" + dr("memo").ToString + "|" + dr("void_reason").ToString + "|" + dr("grp_id").ToString + "|" + dr("rep_loc_id").ToString + "|" + dr("bil_sta_id").ToString + "|" + dr("user_stmt_date").ToString
                dr.Close()
            End If
            dr.Dispose()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getLocations(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim l_sqlconnstr As New ConnString
        Dim query As String = ""
        Dim matchStr As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
        Else
            matchStr = "%"
        End If

        If context("matchStr") <> "" Then
            query = " SELECT " & _
                        " rl.rep_loc_id " & _
                        " , rl.rep_loc_code " & _
                        " , g.grp_id " & _
                        " , g.grp_num " & _
                        " , rl.description " & _
                    " FROM " & _
                        " reporting_locations rl " & _
                        " JOIN groups g ON (g.grp_id = rl.grp_id) " & _
                    " WHERE " & _
                        " rl.billable_flag = 'Y' " & _
                       "  AND ( g.grp_num LIKE '" & matchStr & "'" & _
                       "    OR rl.rep_loc_code LIKE '" & matchStr & "'" & _
                       "    OR rl.description LIKE '" & matchStr & "'" & _
                      ")" & _
                      " ORDER BY " & _
                       " g.grp_num " & _
                      " , rl.rep_loc_code "

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daLocations As New OracleDataAdapter(cmd)
            Dim dtLocations As New DataTable()
            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                Dim lt As New Generic.List(Of ComboBoxItem)
                con.Open()

                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daLocations.Fill(dtLocations)

                If endOffset > dtLocations.Rows.Count Then
                    endOffset = dtLocations.Rows.Count
                End If

                If endOffset = dtLocations.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtLocations.Rows(DataItem)("rep_loc_id").ToString()
                    itemData.Text = dtLocations.Rows(DataItem)("rep_loc_code").ToString()

                    itemData.Attributes("Locations") = dtLocations.Rows(DataItem)("rep_loc_code").ToString()
                    itemData.Attributes("GrpNum") = dtLocations.Rows(DataItem)("grp_num").ToString()
                    itemData.Attributes("Descriptions") = dtLocations.Rows(DataItem)("description").ToString()
                    itemData.Attributes("GroupId") = dtLocations.Rows(DataItem)("grp_id").ToString()
                    itemData.Attributes("RepLocId") = dtLocations.Rows(DataItem)("rep_loc_id").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtLocations.Dispose()
                daLocations.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Public Class ComboBoxItem
        Private _text As String
        Private _value As String

        Public Property Text() As String
            Get
                Return _text
            End Get
            Set(ByVal value As String)
                _text = value
            End Set
        End Property

        Public Property Value() As String
            Get
                Return _value
            End Get
            Set(ByVal value As String)
                _value = value
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBillEndDate(ByVal Bil_End_Date As String) As String
        Dim l_query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim GetEndDate As New OracleParameter
        Dim ErrMsg As New OracleParameter
        Dim result As String = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            l_query = " BEGIN " & _
                            " IF TO_CHAR(:P_BIL_PERIOD_START_DATE, 'DD') = '01' THEN " & _
                                " :P_BILL_PERIOD_END_DATE := LAST_DAY(:P_BIL_PERIOD_START_DATE); " & _
                            " ELSE " & _
                                " :P_BILL_PERIOD_END_DATE := ADD_MONTHS(:P_BIL_PERIOD_START_DATE,1) - 1; " & _
                            " END IF; " & _
                            " :P_MESSAGE := 'SUCCESS'; " & _
                      " EXCEPTION " & _
                         " WHEN OTHERS THEN " & _
                             " :P_MESSAGE := SQLERRM; " & _
                      " END; "

            cmd = New OracleCommand(l_query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BIL_PERIOD_START_DATE", OracleType.DateTime).Value = Bil_End_Date
            GetEndDate = New OracleParameter("P_BILL_PERIOD_END_DATE", OracleType.DateTime)
            GetEndDate.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(GetEndDate)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
            Else
                result = result + "|" + GetEndDate.Value
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString().Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetStmtDate(ByVal rep_loc_id As String) As String
        Dim l_query As String = String.Empty
        Dim GetSmtDate As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim result As String = ""
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            l_query = " SELECT" & _
                            " MAX(ADD_MONTHS(bh.bill_date, 1)) billdate" & _
                      " FROM " &
                            " bill_hdrs bh " & _
                            " JOIN reporting_locations   rl  ON (rl.rep_loc_id = bh.rep_loc_id)" & _
                            " JOIN bill_types            bt  ON (bt.bil_typ_id = bh.bil_typ_id)" & _
                            " JOIN bill_status_types     bst ON (bst.bil_sta_id = bh.bil_sta_id)" & _
                        " WHERE " & _
                            " rl.rep_loc_id IN " & _
                              "( " & _
                                  " SELECT " & _
                                      " rep_loc_id " & _
                                  " FROM " & _
                                      " reporting_locations " & _
                                  " WHERE " & _
                                      " rep_loc_id = " & rep_loc_id & _
                                  " UNION ALL " & _
                                          " SELECT " & _
                                              " bill_rep_loc_id " & _
                                          " FROM " & _
                                              " reporting_locations " & _
                                          " WHERE " & _
                                              " rep_loc_id = " & rep_loc_id & _
                          " ) " & _
                            " AND bt.bil_typ_code = 'BILL' " & _
                            " AND bst.bill_status_code IN ( 'NEW', 'APPROVED')"

            cmd = New OracleCommand(l_query, con)
            GetSmtDate = "SUCCESS|" + cmd.ExecuteScalar.ToString

        Catch ex As Exception
            GetSmtDate = "ERROR|" + ex.Message.ToString().Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return GetSmtDate
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function Manage_Bill_hdrs(ByVal bil_hdr_id As String, ByVal Mode As String, ByVal start_date As String, ByVal end_date As String, ByVal gl_date As String, ByVal bill_date As String, ByVal description As String, ByVal void_reason As String, ByVal memo As String, ByVal rep_loc_id As String) As String
        Dim l_query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim result As String = ""
        Dim l_billhdrID As New OracleParameter
        Dim ErrMsg As New OracleParameter
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()
            cmd = New OracleCommand("backst_bill_pkg.mng_bill_hdrs", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            l_billhdrID = New OracleParameter("P_BIL_HDR_ID", OracleType.Char, 20)
            l_billhdrID.Direction = Data.ParameterDirection.InputOutput
            If Mode = "INSERT" Then
                l_billhdrID.Value = DBNull.Value
            Else
                l_billhdrID.Value = bil_hdr_id
            End If
            cmd.Parameters.Add("P_BILL_DATE", OracleType.DateTime).Value = bill_date
            cmd.Parameters.Add("P_BIL_PERIOD_START_DATE", OracleType.DateTime).Value = start_date
            cmd.Parameters.Add("P_BIL_PERIOD_END_DATE", OracleType.DateTime).Value = end_date
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 255).Value = description
            cmd.Parameters.Add("P_VOID_REASON", OracleType.VarChar, 255).Value = void_reason
            cmd.Parameters.Add("P_MEMO", OracleType.VarChar, 255).Value = memo
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.VarChar, 10).Value = IIf(rep_loc_id <> "", rep_loc_id, DBNull.Value)
            cmd.Parameters.Add("P_GL_DATE", OracleType.DateTime).Value = gl_date
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_billhdrID)
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            l_billhdrID.Value = l_billhdrID.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                result = "SUCCESS|" + l_billhdrID.Value + "|" + Mode
            Else
                result = "ERROR|" + ErrMsg.Value
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBillDetails(ByVal bil_hdr_id As Int32, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of BillDetails)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim dabildtl As New OracleDataAdapter
        Dim dsbildtl As New DataSet()
        Dim BilDtlList As New System.Collections.Generic.List(Of BillDetails)
        Dim l_BilDtl As New BillDetails
        Dim query As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer


        If HttpContext.Current.Session("username") Is Nothing Then
            l_BilDtl = New BillDetails
            l_BilDtl.ErrMsg = "Session Expired"
            BilDtlList.Add(l_BilDtl)
            Return BilDtlList
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " DECODE (prt_cvg_id, NULL, '', bil_pkg.get_prt_pty_num (prt_cvg_id)) NULLS FIRST, bil_dtl_id ", sortExp)

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1


        For Each expression As GridFilterExpression In filterExplist
            If expression.ColumnUniqueName = "termination_date" Or expression.ColumnUniqueName = "effective_date" Then
                If expression.FieldValue <> "" Then
                    If expression.FieldValue.IndexOf("-") < 0 Then
                        If expression.FieldValue.Length >= 6 Then
                            expression.FieldValue = expression.FieldValue.Substring(0, 2) + "-" + expression.FieldValue.Substring(2, 2) + "-" + expression.FieldValue.Substring(4)
                        End If
                    End If
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                    expression.FieldName = expression.ColumnUniqueName
                End If
            End If

            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            query = " SELECT q2.*, Sum(q2.bil_amt) OVER()      total_amt  FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                        " FROM ( " &
                                            " SELECT " &
                                                    " bd.bil_hdr_id " &
                                                    " , bd.bil_dtl_id " &
                                                    " , bd.bil_amt " &
                                                    " , bd.pln_id " &
                                                    " , bd.fee_typ_id " &
                                                    " , bd.bil_receivable_flag " &
                                                    " , bd.collect_clm_rsv_flag " &
                                                    " , bd.claim_reserve_flag " &
                                                    " , pln.pln_num " &
                                                    " , pln.effective_date " &
                                                    " , pln.termination_date " &
                                                    " , ft.fee_code " &
                                                    " , ft.apply_per " &
                                                    " , p.pty_num " &
                                                    " , p.member_id " &
                                                    " , p.pty_id " &
                                                    " , ct.cvg_typ_code " &
                                                    " , ppc.prt_cvg_id " &
                                                    " , Sum(bd.bil_amt) OVER()      md_total_amt " &
                                            " FROM " &
                                                    " bill_details			            bd " &
                                                    " JOIN plans			            pln	ON	(pln.pln_id = bd.pln_id) " &
                                                    " JOIN fee_types			        ft	ON	(ft.fee_typ_id = bd.fee_typ_id) " &
                                                    " LEFT JOIN (" &
                                                            " plan_participant_coverages	ppc	" &
                                                            " JOIN plan_participants		    pp	ON	(pp.pln_prt_id = ppc.pln_prt_id) " &
                                                            " JOIN parties			            p	ON	(p.pty_id = pp.pty_id) " &
                                                            " JOIN plan_coverage_types		    pct	ON	(pct.pln_cvg_id = ppc.pln_cvg_id) " &
                                                            " JOIN coverage_types		        ct	ON	(ct.cvg_typ_id = pct.cvg_typ_id) " &
                                                            " ) ON	(ppc.prt_cvg_id = bd.prt_cvg_id) " &
                                            " WHERE " &
                                                    " bil_hdr_id=" & bil_hdr_id &
                                            " ORDER BY " &
                                                " bil_dtl_id, DECODE (ppc.prt_cvg_id, NULL, '', bil_pkg.get_prt_pty_num (ppc.prt_cvg_id)) NULLS FIRST " &
                                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                            " ) q2 WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)

            dabildtl.SelectCommand = cmd
            dabildtl.Fill(dsbildtl)

            For Each drbildtl As DataRow In dsbildtl.Tables(0).Rows
                l_BilDtl = New BillDetails
                l_BilDtl.bil_hdr_id = drbildtl("bil_hdr_id").ToString
                l_BilDtl.bil_dtl_id = drbildtl("bil_dtl_id").ToString
                l_BilDtl.bil_receivable_flag = drbildtl("bil_receivable_flag").ToString
                l_BilDtl.collect_clm_rsv_flag = drbildtl("collect_clm_rsv_flag").ToString
                l_BilDtl.claim_reserve_flag = drbildtl("claim_reserve_flag").ToString
                l_BilDtl.bil_amt = String.Format("{0:n2}", drbildtl("bil_amt"))
                l_BilDtl.pln_id = drbildtl("pln_id").ToString
                l_BilDtl.fee_typ_id = drbildtl("fee_typ_id").ToString
                l_BilDtl.pln_num = drbildtl("pln_num").ToString
                l_BilDtl.effective_date = Format(drbildtl("effective_date"), "MM-dd-yyyy")
                l_BilDtl.termination_date = Format(drbildtl("termination_date"), "MM-dd-yyyy")
                l_BilDtl.fee_code = drbildtl("fee_code").ToString
                l_BilDtl.apply_per = drbildtl("apply_per").ToString
                If drbildtl("pty_num") Is DBNull.Value Then
                    l_BilDtl.pty_num = " "
                Else
                    l_BilDtl.pty_num = drbildtl("pty_num").ToString
                End If
                If drbildtl("member_id") Is DBNull.Value Then
                    l_BilDtl.member_id = " "
                Else
                    l_BilDtl.member_id = drbildtl("member_id").ToString
                End If
                If drbildtl("pty_id") Is DBNull.Value Then
                    l_BilDtl.pty_id = ""
                Else
                    l_BilDtl.pty_id = drbildtl("pty_id").ToString
                End If
                If drbildtl("cvg_typ_code") Is DBNull.Value Then
                    l_BilDtl.cvg_typ_code = " "
                Else
                    l_BilDtl.cvg_typ_code = drbildtl("cvg_typ_code").ToString
                End If

                If drbildtl("prt_cvg_id") Is DBNull.Value Then
                    l_BilDtl.prt_cvg_id = " "
                Else
                    l_BilDtl.prt_cvg_id = drbildtl("prt_cvg_id").ToString
                End If
                l_BilDtl.total_amt = String.Format("{0:n2}", drbildtl("total_amt"))
                l_BilDtl.md_total_amt = String.Format("{0:n2}", drbildtl("md_total_amt"))
                l_BilDtl.ErrMsg = "SUCCESS"
                l_BilDtl.RowCount = drbildtl("rows_count").ToString
                BilDtlList.Add(l_BilDtl)
            Next

        Catch ex As Exception
            l_BilDtl = New BillDetails
            l_BilDtl.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BilDtlList.Add(l_BilDtl)
        Finally
            dsbildtl.Clear()
            dabildtl.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return BilDtlList
    End Function

    <WebMethod()> _
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.DoesNotContain
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.StartsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EndsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.Between
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.NotBetween
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.IsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.IsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                    Exit Select
                End If
        End Select
        Return New String(filterExpressionVal)
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanNum(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String = ""
        Dim matchStr As String = ""
        Dim l_connstr As New ConnString
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        If context("matchStr").ToString <> "" Then
            If Not context("matchStr").ToString = "" Then

                query = "SELECT " & _
                                " p.pln_id " & _
                                " , p.pln_num " & _
                                " , p.effective_date " & _
                                " , p.termination_date " & _
                                " , p.description " & _
                        " FROM " & _
                                " plans p " & _
                        " WHERE " & _
                                " p.grp_id = " & context("grp_id") & _
                                " AND ( p.pln_num LIKE '" & matchStr & "'" & _
                                " OR p.effective_date LIKE '" & matchStr & "'" & _
                                " OR p.termination_date LIKE '" & matchStr & "'" & _
                               " OR p.description LIKE '" & matchStr & "'" & _
                      ")" & _
                       " ORDER BY " & _
                                " p.effective_date DESC, p.termination_date DESC, p.pln_num"
            End If
            Dim con As New OracleConnection
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daPlanNum As New OracleDataAdapter(cmd)
            Dim dtPlanNum As New DataTable()

            Try
                Dim items As New Generic.List(Of ComboBoxItem)()
                con.Open()
                daPlanNum.Fill(dtPlanNum)

                For Each dtRow As DataRow In dtPlanNum.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pln_num").ToString()
                    itemData.Value = dtRow("pln_id").ToString()

                    itemData.Attributes("PlanNum") = dtRow("pln_num").ToString()
                    itemData.Attributes("EffDate") = Format(dtRow("effective_date"), "MM-dd-yyyy")
                    itemData.Attributes("TermDate") = Format(dtRow("termination_date"), "MM-dd-yyyy")
                    itemData.Attributes("Description") = dtRow("description").ToString()
                    itemData.Attributes("PlnId") = dtRow("pln_id").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtPlanNum.Dispose()
                daPlanNum.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function SSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String = ""
        Dim matchStr As String = ""
        Dim l_connstr As New ConnString
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        If context("matchStr").ToString <> "" Then
            If Not context("matchStr").ToString = "" Then
                If context("pln_id") <> "" Then
                    query = "SELECT " &
                                " ppcv.fid_ssn " &
                                " , ppcv.pty_id " &
                                " , ppcv.name " &
                                " , ppcv.first_name " &
                                " , ppcv.cvg_typ_code " &
                                " , ppcv.cobra_flag " &
                                " , ppcv.hire_date  hire_date " &
                                " , ppcv.prt_cvg_id " &
                                " , ppcv.member_id " &
                            " FROM " &
                                " plan_part_cvg_view ppcv " &
                            " WHERE " &
                                " ppcv.pln_id = " & context("pln_id") &
                                " AND ( ppcv.fid_ssn LIKE '%" & matchStr & "'" &
                                " OR ppcv.member_id LIKE '%" & matchStr & "'" &
                                " OR ppcv.name LIKE '" & matchStr & "'" &
                                " OR ppcv.first_name LIKE '" & matchStr & "'" &
                                " OR ppcv.cvg_typ_code LIKE '" & matchStr & "'" &
                          ")"
                End If
            End If
            Dim con As New OracleConnection
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daPlanNum As New OracleDataAdapter(cmd)
            Dim dtPlanNum As New DataTable()

            Try
                Dim items As New Generic.List(Of ComboBoxItem)()
                con.Open()
                daPlanNum.Fill(dtPlanNum)

                For Each dtRow As DataRow In dtPlanNum.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("prt_cvg_id").ToString()

                    itemData.Attributes("SSN") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("MemberId") = dtRow("member_id").ToString()
                    itemData.Attributes("Name") = dtRow("name").ToString()
                    itemData.Attributes("FirstName") = dtRow("first_name").ToString()
                    itemData.Attributes("Coverage") = dtRow("cvg_typ_code").ToString()
                    itemData.Attributes("Cobra") = dtRow("cobra_flag").ToString()
                    itemData.Attributes("HireDate") = Format(dtRow("hire_date"), "MM-dd-yyyy")
                    itemData.Attributes("PrtCvgId") = dtRow("prt_cvg_id").ToString()
                    itemData.Attributes("PtyId") = dtRow("pty_id").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtPlanNum.Dispose()
                daPlanNum.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function FeeType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String = ""
        Dim matchStr As String = ""
        Dim l_connstr As New ConnString
        Dim where As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = context("matchStr").ToString.ToUpper & "%"
        If context("prt_cvg_id").ToString <> "" Then
            where = " AND " & _
                                   " EXISTS ( " & _
                                        " SELECT  " & _
                                                " 1 " & _
                                        " FROM " & _
                                             " plan_participant_coverages    ppc " & _
                                             " JOIN plan_rate_summation      prs ON ( ppc.pln_cvg_id = prs.pln_cvg_id ) " & _
                                        " WHERE " & _
                                            " ppc.prt_cvg_id = " & context("prt_cvg_id") & _
                                            " AND prs.fee_typ_id = ft.fee_typ_id " & _
                                         " ) "

        End If

        If context("matchStr").ToString <> "" Then
            If Not context("matchStr").ToString = "" Then

                query = "SELECT " & _
                            " ft.fee_typ_id " & _
                            " , ft.fee_code " & _
                            " , ft.apply_per " & _
                            " , ft.description " & _
                            " , pft.receivable_flag " & _
                            " , pft.collect_clm_rsv_flag " & _
                            " , pft.claim_reserve_flag " & _
                        " FROM " & _
                            " plan_fee_types pft " & _
                            " JOIN fee_types ft ON (ft.fee_typ_id = pft.fee_typ_id) " & _
                        " WHERE " & _
                            " pft.pln_id =  " & context("pln_id") & _
                            where & _
                                " AND ( ft.fee_code LIKE '" & matchStr & "'" & _
                                " OR ft.description LIKE '" & matchStr & "'" & _
                            ")" & _
                        " ORDER BY " & _
                            " ft.fee_code "
            End If
            Dim con As New OracleConnection
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daPlanNum As New OracleDataAdapter(cmd)
            Dim dtPlanNum As New DataTable()

            Try
                Dim items As New Generic.List(Of ComboBoxItem)()
                con.Open()
                daPlanNum.Fill(dtPlanNum)

                For Each dtRow As DataRow In dtPlanNum.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fee_code").ToString()
                    itemData.Value = dtRow("fee_typ_id").ToString()

                    itemData.Attributes("Code") = dtRow("fee_code").ToString()
                    itemData.Attributes("Description") = dtRow("description").ToString()
                    itemData.Attributes("Receivable") = dtRow("receivable_flag").ToString()
                    itemData.Attributes("CollectAndDeposit") = dtRow("collect_clm_rsv_flag").ToString()
                    itemData.Attributes("ClaimReserve") = dtRow("claim_reserve_flag").ToString()
                    itemData.Attributes("FeeTypeId") = dtRow("fee_typ_id").ToString()
                    itemData.Attributes("ApplyPer") = dtRow("apply_per").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtPlanNum.Dispose()
                daPlanNum.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetSSNCount(ByVal pln_id As String, ByVal prt_cvg_id As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            Dim count As String = " SELECT " & _
                                         " count(*) " & _
                                  " FROM  " & _
                                         " plan_part_cvg_view ppcv " & _
                                  " WHERE " & _
                                         " ppcv.pln_id = " & pln_id &
                                         " AND ppcv.prt_cvg_id = " & prt_cvg_id & ""

            con.Open()
            cmd = New OracleCommand(count, con)
            result = "SUCCESS" + "|" + cmd.ExecuteScalar.ToString

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFeeTypeCount(ByVal pln_id As String, ByVal fee_typ_id As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try

            Dim count As String = " SELECT " & _
                                      " count(*) " & _
                                      " FROM " & _
                                      " plan_fee_types pft " & _
                                         " JOIN fee_types ft ON (ft.fee_typ_id = pft.fee_typ_id) " & _
                                   " WHERE " & _
                                         " pft.pln_id = " & pln_id &
                                         " AND pft.fee_typ_id = " & fee_typ_id
            con.Open()
            cmd = New OracleCommand(count, con)
            result = "SUCCESS" + "|" + cmd.ExecuteScalar.ToString

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFeeType(ByVal pln_id As String, ByVal prt_cvg_id As String, ByVal fee_typ_id As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try

            Dim count As String = " SELECT " & _
                                         " count(*) " & _
                                  " FROM  " & _
                                         " plan_part_cvg_view ppcv " & _
                                         " JOIN plan_fee_types pft ON (ppcv.pln_id = pft.pln_id )" & _
                                  " WHERE " & _
                                         " ppcv.pln_id = " & pln_id &
                                         " AND ppcv.prt_cvg_id = " & prt_cvg_id &
                                         " AND pft.fee_typ_id = " & fee_typ_id

            con.Open()
            cmd = New OracleCommand(count, con)
            result = "SUCCESS|" + cmd.ExecuteScalar.ToString

        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageMemoDetailXML(ByVal MemoDetailXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand()
            cmd.Transaction = trans
            cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(MemoDetailXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()
            Dim query As String = " DECLARE" &
                                            " l_clob               CLOB ; " &
                                          " BEGIN " &
                                          "   DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ; " &
                                            "   l_clob := :P_BILL_DETAILS_XML ; " &
                                                     " FOR rec IN " &
                                                     " ( " &
                                                        " SELECT " &
                                                            " TRIM(EXTRACTVALUE(VALUE(X),'bill_details/mode'))				                                 rec_mode" &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'bill_details/bil_dtl_id'))		                                 bil_dtl_id " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'bill_details/bil_amt'))			                                 bil_amt " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'bill_details/bil_adjust_flag'))			                         bil_adjust_flag " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'bill_details/bil_receivable_flag'))			                     bil_receivable_flag " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'bill_details/prt_cvg_id'))			                             prt_cvg_id " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'bill_details/bil_hdr_id'))			                             bil_hdr_id " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'bill_details/fee_typ_id'))			                             fee_typ_id " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'bill_details/pln_id'))			                                 pln_id " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'bill_details/claim_reserve_flag'))			                     claim_reserve_flag " &
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'bill_details/collect_clm_rsv_flag'))			                 collect_clm_rsv_flag " &
                                                        " FROM " &
                                                            " TABLE(XMLSequence(XMLTYPE(l_clob).extract('/memo_detail/bill_details'))) X " &
                                                  " ) " &
                                               " LOOP " &
                                                   " IF rec.rec_mode = 'INSERT' THEN " &
                                                          " INSERT INTO " &
                                                              " bill_details " &
                                                                  " ( " &
                                                                      "  bil_amt " &
                                                                      " , pln_id " &
                                                                      " , bil_adjust_flag " &
                                                                      " , bil_receivable_flag " &
                                                                      " , prt_cvg_id  " &
                                                                      " , bil_hdr_id " &
                                                                      " , fee_typ_id " &
                                                                      " , claim_reserve_flag " &
                                                                      " , collect_clm_rsv_flag " &
                                                                  " ) " &
                                                            " VALUES ( " &
                                                                      "  rec.bil_amt " &
                                                                      " , rec.pln_id " &
                                                                      " , rec.bil_adjust_flag " &
                                                                      " , rec.bil_receivable_flag " &
                                                                      " , rec.prt_cvg_id " &
                                                                      " , rec.bil_hdr_id " &
                                                                      " , rec.fee_typ_id " &
                                                                      " , rec.claim_reserve_flag " &
                                                                      " , rec.collect_clm_rsv_flag " &
                                                                   " ) ; " &
                                           " ELSIF rec.rec_mode = 'UPDATE' THEN " &
                                                          " UPDATE " &
                                                                  " bill_details  " &
                                                          " SET " &
                                                                  "  bil_amt = rec.bil_amt " &
                                                                  " , pln_id = rec.pln_id " &
                                                                  " , bil_adjust_flag = rec.bil_adjust_flag " &
                                                                  " , bil_receivable_flag = rec.bil_receivable_flag " &
                                                                  " , prt_cvg_id = rec.prt_cvg_id " &
                                                                  " , bil_hdr_id = rec.bil_hdr_id " &
                                                                  " , fee_typ_id = rec.fee_typ_id " &
                                                                  " , claim_reserve_flag = rec.claim_reserve_flag " &
                                                                  " , collect_clm_rsv_flag = rec.collect_clm_rsv_flag " &
                                                         " WHERE " &
                                                                " bil_dtl_id = rec.bil_dtl_id ; " &
                                           "ELSIF rec.rec_mode = 'DELETE' THEN " &
                                               " DELETE FROM bill_details WHERE bil_dtl_id = rec.bil_dtl_id ; " &
                                           " END IF ; " &
                                     " END LOOP ; " &
                                 " :P_MESSAGE := 'SUCCESS' ; " &
                             " EXCEPTION " &
                                 " WHEN OTHERS THEN " &
                                 " :P_MESSAGE := 'ERROR IN BILL_DETAILS - '|| SQLERRM ; " &
                             " ROLLBACK ; " &
                             " END ; "


            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BILL_DETAILS_XML", OracleType.Clob).Value = templob
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPopCvgMembers(ByVal bil_dtl_id As String, ByVal PtyId As String, ByVal Period_Start_Date As String) As System.Collections.Generic.IList(Of CvgMembers)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daCvgMem As New OracleDataAdapter
        Dim dsCvgMem As New DataSet()
        Dim CvgMemList As New System.Collections.Generic.List(Of CvgMembers)
        Dim l_CvgMem As New CvgMembers
        Dim query As String

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CvgMem = New CvgMembers
            l_CvgMem.ErrMsg = "Session Expired"
            CvgMemList.Add(l_CvgMem)
            Return CvgMemList
        End If

        Try
            con.Open()
            query = " SELECT " & _
                            " * " & _
                    " FROM " & _
                              " ( " & _
                              " SELECT  " & _
                                       " bdcm.bil_dtl_cvg_mem_id                                         CvgMemID " & _
                                       " , bdcm.pty_id                                                   PtyId " & _
                                       " , bdcm.last_name                                                LastName " & _
                                       " , bdcm.first_name                                               FirstName " & _
                                       " , bdcm.Relationship                                             Relationship " & _
                                       " , bdcm.birth_date                                               BirthDate " & _
                                       " , 1                                                             sort_order " & _
                                       " , bdcm.smoker_flag                                              SmokerFlag " & _
                                       " , bdcm.age                                                      Age " & _
                                       " , bdcm.age_determination_date 				                     AgeDetDate " & _
                                       " , bdcm.Amount                                                   Amount " & _
                              " FROM  " & _
                                       " bill_dtl_cvg_members bdcm  " & _
                              " WHERE " & _
                                       " bdcm.bil_dtl_id = :P_BIL_DTL_ID " & _
                              " UNION ALL " & _
                              " SELECT   CvgMemId, PtyId, LastName, FirstName, Relationship, BirthDate, sort_order, SmokerFlag, Age, Agedetdate, Amount  FROM  " & _
                              " (   " & _
                              " SELECT  " & _
                                       " NULL                                                           CvgMemId " & _
                                       " , pty.pty_id                                                     PtyId " & _
                                       " , pty.name                                                     LastName " & _
                                       " , pty.first_name                                               FirstName " & _
                                       " , 'SELF'                                                       Relationship " & _
                                       " , pty.birth_date                                               BirthDate " & _
                                       " , 2                                                            sort_order " & _
                                       " , 'N'                                                          SmokerFlag " & _
                                       " , bil_pkg.get_age_pty(pty.pty_id, TO_DATE('" & Period_Start_Date & "' ))     Age " & _
                                        " , TO_DATE('" & Period_Start_Date & "' ) 				                    AgeDetDate " & _
                                        " ,0                                                            Amount " & _
                              " FROM  " & _
                                       " parties pty  " & _
                              " WHERE  " & _
                                       " pty.pty_id = :P_PTY_ID " & _
                              " UNION ALL  " & _
                              " SELECT  " & _
                                       " NULL                                                           CvgMemId " & _
                                       " , pty.pty_id                                                     PtyId  " & _
                                       " , pty.name                                                     LastName  " & _
                                       " , pty.first_name                                               FirstName " & _
                                       " , rt.rel_code                                                  Relationship  " & _
                                       " , pty.birth_date                                               BirthDate  " & _
                                       " , 3                                                            sort_order " & _
                                       " , 'N'                                                          SmokerFlag " & _
                                       " , bil_pkg.get_age_pty(pty.pty_id,TO_DATE('" & Period_Start_Date & "' ))     Age  " & _
                                       " , TO_DATE('" & Period_Start_Date & "' )                                      AgeDetDate  " & _
                                       " ,0                                                             Amount " & _
                              " FROM  " & _
                                       " party_relationships            pr  " & _
                                       " JOIN parties                   pty ON (pty.pty_id = pr.related_pty_id)   " & _
                                       " JOIN relationship_types        rt  ON (rt.rel_typ_id = pr.rel_typ_id)  " & _
                              " WHERE  " & _
                                       " pr.principal_pty_id = :P_PTY_ID " & _
                              " ) q " & _
                    " WHERE " & _
                              " q.PtyId NOT IN (SELECT pty_id FROM  bill_dtl_cvg_members WHERE bil_dtl_id = :P_BIL_DTL_ID) " & _
                    " ) " & _
                    " ORDER BY " & _
                              " sort_order, BirthDate "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_BIL_DTL_ID", OracleType.Number, 10).Value = IIf(bil_dtl_id = "", 0, bil_dtl_id)
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = PtyId
            daCvgMem.SelectCommand = cmd
            daCvgMem.Fill(dsCvgMem)

            For Each drCvgMem As DataRow In dsCvgMem.Tables(0).Rows
                l_CvgMem = New CvgMembers
                If drCvgMem("CvgMemId") Is DBNull.Value Then
                    l_CvgMem.CvgMemId = ""
                Else
                    l_CvgMem.CvgMemId = drCvgMem("CvgMemId").ToString
                End If
                l_CvgMem.LastName = drCvgMem("LastName").ToString
                l_CvgMem.FirstName = drCvgMem("FirstName").ToString
                l_CvgMem.Relationship = drCvgMem("Relationship").ToString
                l_CvgMem.BirthDate = Format(drCvgMem("BirthDate"), "MM-dd-yyyy")
                l_CvgMem.Amount = String.Format("{0:n2}", drCvgMem("Amount"))
                l_CvgMem.PtyId = drCvgMem("PtyId").ToString
                l_CvgMem.AgeDetDate = Format(drCvgMem("AgeDetDate"), "MM-dd-yyyy")
                l_CvgMem.Age = drCvgMem("Age").ToString
                l_CvgMem.SmokerFlag = drCvgMem("SmokerFlag").ToString
                l_CvgMem.ErrMsg = "SUCCESS"
                CvgMemList.Add(l_CvgMem)
            Next

        Catch ex As Exception
            l_CvgMem = New CvgMembers
            l_CvgMem.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CvgMemList.Add(l_CvgMem)
        Finally
            dsCvgMem.Clear()
            daCvgMem.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CvgMemList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCvgMembers(ByVal bil_dtl_id As String) As System.Collections.Generic.IList(Of CvgMembers)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daCvgMem As New OracleDataAdapter
        Dim dsCvgMem As New DataSet()
        Dim CvgMemList As New System.Collections.Generic.List(Of CvgMembers)
        Dim l_CvgMem As New CvgMembers
        Dim query As String

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CvgMem = New CvgMembers
            l_CvgMem.ErrMsg = "Session Expired"
            CvgMemList.Add(l_CvgMem)
            Return CvgMemList
        End If

        Try
            con.Open()
            query = " SELECT  " & _
                            " bdcm.bil_dtl_cvg_mem_id               CvgMemId " & _
                            " , bdcm.last_name                      LastName " & _
                            " , bdcm.first_name                     FirstName " & _
                            " , bdcm.relationship                   Relationship " & _
                            " , bdcm.birth_date                     BirthDate " & _
                            " , bdcm.amount                         Amount " & _
                            " , Sum(bdcm.amount) OVER()             CvgTotAmt " & _
                            " , bdcm.pty_id                         PtyId " & _
                            " , bdcm.age_determination_date         AgeDetDate " & _
                            " , bdcm.age                            Age " & _
                            " , bdcm.smoker_flag                    SmokerFlag " & _
                            " , bdcm.bil_dtl_id                     BilDtlId " & _
                    " FROM " & _
                            " bill_dtl_cvg_members  bdcm " & _
                    " WHERE " & _
                            " bdcm.bil_dtl_id = :P_BIL_DTL_ID " & _
                    " ORDER BY " & _
                            " bdcm.birth_date "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_BIL_DTL_ID", OracleType.Number, 10).Value = IIf(bil_dtl_id = "", "0", bil_dtl_id)
            daCvgMem.SelectCommand = cmd
            daCvgMem.Fill(dsCvgMem)

            For Each drCvgMem As DataRow In dsCvgMem.Tables(0).Rows
                l_CvgMem = New CvgMembers
                l_CvgMem.CvgMemId = drCvgMem("CvgMemId").ToString
                l_CvgMem.LastName = drCvgMem("LastName").ToString
                l_CvgMem.FirstName = drCvgMem("FirstName").ToString
                l_CvgMem.Relationship = drCvgMem("Relationship").ToString
                l_CvgMem.BirthDate = Format(drCvgMem("BirthDate"), "MM-dd-yyyy")
                l_CvgMem.Amount = String.Format("{0:n2}", drCvgMem("Amount"))
                l_CvgMem.CvgTotAmt = String.Format("{0:n2}", drCvgMem("CvgTotAmt"))
                l_CvgMem.PtyId = drCvgMem("PtyId").ToString
                l_CvgMem.AgeDetDate = Format(drCvgMem("AgeDetDate"), "MM-dd-yyyy")
                l_CvgMem.Age = drCvgMem("Age").ToString
                l_CvgMem.SmokerFlag = drCvgMem("SmokerFlag").ToString
                l_CvgMem.BilDtlId = drCvgMem("BilDtlId").ToString
                l_CvgMem.ErrMsg = "SUCCESS"
                CvgMemList.Add(l_CvgMem)
            Next

        Catch ex As Exception
            l_CvgMem = New CvgMembers
            l_CvgMem.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CvgMemList.Add(l_CvgMem)
        Finally
            dsCvgMem.Clear()
            daCvgMem.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CvgMemList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAgeFromDeterDate(ByVal pty_id As Integer, ByVal deterdate As String) As String
        Dim l_query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim returnvalue As String = ""
        Dim get_age_pty As String = ""
        If HttpContext.Current.Session("username") Is Nothing Then
            returnvalue = "ERROR|Session Expired"
            Return returnvalue
        End If
        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()
            l_query = " SELECT" & _
                            " bil_pkg.get_age_pty(" & pty_id & ",'" & deterdate.ToUpper & "')     get_age_pty" & _
                      " FROM " &
                            " DUAL "


            cmd = New OracleCommand(l_query, con)
            get_age_pty = cmd.ExecuteScalar()
            returnvalue = "SUCCESS|" + get_age_pty
        Catch ex As Exception
            returnvalue = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return returnvalue
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function Manage_Bill_Dtl_Cvg_Mem(ByVal CvgXml As String, ByVal BilDtlId As String, ByVal CvgMemId As String) As Array
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim result(2) As String
        Dim ErrMsg As New OracleParameter
        If HttpContext.Current.Session("username") Is Nothing Then
            result(0) = "ERROR"
            result(1) = "Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

            Dim query As String = " BEGIN " & _
                                         " IF :P_CVG_XML IS NOT NULL THEN " & _
                                                 " FOR rec IN " & _
                                                              " ( " & _
                                                        " SELECT  " & _
                                                                  "	TRIM(EXTRACTVALUE(VALUE(X),   '/CvgMember/CvgMemId' )) 		    CvgMemId " & _
                                                                  "	, TRIM(EXTRACTVALUE(VALUE(X),   '/CvgMember/FirstName' )) 		FirstName " & _
                                                                  "	, TRIM(EXTRACTVALUE(VALUE(X),   '/CvgMember/LastName' )) 		LastName " & _
                                                                  "	, TRIM(EXTRACTVALUE(VALUE(X),   '/CvgMember/BirthDate' )) 		BirthDate " & _
                                                                  "	, TRIM(EXTRACTVALUE(VALUE(X),   '/CvgMember/Relationship' )) 	Relationship " & _
                                                                  "	, TRIM(EXTRACTVALUE(VALUE(X), '/CvgMember/Amount' ))		    Amount " & _
                                                                  "	, TRIM(EXTRACTVALUE(VALUE(X), '/CvgMember/AgeAsOf'))	   	    AgeAsOf " & _
                                                                  "	, TRIM(EXTRACTVALUE(VALUE(X), '/CvgMember/Age'))		        Age " & _
                                                                  "	, TRIM(EXTRACTVALUE(VALUE(X), '/CvgMember/Smoker'))		        Smoker " & _
                                                                  "	, TRIM(EXTRACTVALUE(VALUE(X), '/CvgMember/PtyId'))		        PtyId " & _
                                                                  "	, TRIM(EXTRACTVALUE(VALUE(X), '/CvgMember/Mode'))		        Cvg_Mode " & _
                                                         "   FROM " & _
                                                                  "	TABLE( XMLSEQUENCE ( XMLTYPE(:P_CVG_XML). extract ('/PopMembers/CvgMember')))	X " & _
                                                                 " ) " & _
                                                    " LOOP " & _
                                              " IF  rec.Cvg_Mode = 'INSERT' THEN " & _
                                                  " INSERT INTO  " & _
                                                           " bill_dtl_cvg_members " & _
                                                           " ( " & _
                                                                 " first_name " & _
                                                                 " , last_name " & _
                                                                 " , birth_date " & _
                                                                 " , relationship " & _
                                                                 " , smoker_flag " & _
                                                                " , age_determination_date " & _
                                                                " , age " & _
                                                                " , amount " & _
                                                                " , pty_id " & _
                                                                " , bil_dtl_id " & _
                                                        " ) " & _
                                                " VALUES ( " & _
                                                                " rec.FirstName " & _
                                                                " , rec.LastName " & _
                                                                " , rec.BirthDate " & _
                                                                " , rec.Relationship " & _
                                                                " , rec.Smoker " & _
                                                                " , rec.AgeAsOf " & _
                                                                " , bil_pkg.get_age_pty(rec.PtyId, rec.AgeAsOf) " & _
                                                                " , rec.Amount " & _
                                                                " , rec.PtyId " & _
                                                                " , :P_BIL_DTL_ID " & _
                                                        " );  " & _
                                             " ELSIF rec.Cvg_Mode = 'UPDATE' THEN " & _
                                                          "  UPDATE  " & _
                                                                      " bill_dtl_cvg_members " & _
                                                            "  SET  " & _
                                                                     " amount                    = rec.Amount " & _
                                                                     " , age_determination_date  = rec.AgeAsOf " & _
                                                                     " , age                     = rec.Age " & _
                                                                     " , smoker_flag 	          = rec.Smoker " & _
                                                            " WHERE " & _
                                                                    "   bil_dtl_cvg_mem_id = rec.CvgMemId  ; " & _
                                             " END IF ; " & _
                                             " END LOOP ;" & _
                                        " ELSIF :P_BIL_DTL_CVG_MEM_ID IS NOT NULL THEN " & _
                                                " DELETE FROM bill_dtl_cvg_members WHERE bil_dtl_cvg_mem_id = :P_BIL_DTL_CVG_MEM_ID ; " & _
                                        " END IF; " & _
                                        " :P_MESSAGE := 'SUCCESS'; " & _
                                    " EXCEPTION " & _
                                              " WHEN OTHERS THEN " & _
                                              " :P_MESSAGE := 'Error in Manage_Bill_Dtl_Cvg_Mem - ' || SQLERRM  ; " & _
                                              " ROLLBACK; " & _
                                    " END; "


            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CVG_XML", OracleType.Clob).Value = IIf(CvgXml = "", DBNull.Value, CvgXml)
            cmd.Parameters.Add("P_BIL_DTL_CVG_MEM_ID", OracleType.Number, 10).Value = IIf(CvgMemId = "", DBNull.Value, CvgMemId)
            cmd.Parameters.Add("P_BIL_DTL_ID", OracleType.Number, 10).Value = IIf(BilDtlId <> "", BilDtlId, DBNull.Value)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                result(0) = "SUCCESS"
            Else
                result(0) = "ERROR"
                result(1) = ErrMsg.Value
            End If
        Catch ex As Exception
            result(0) = "ERROR"
            result(1) = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCancelMemoDetails(ByVal bil_hdr_id As Integer) As String
        Dim l_query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim drCancelMemoDetails As OracleDataReader
        Dim returnvalue As String = ""
        Dim bil_can_cancel As String = ""
        Dim ErrMsg As String = ""
        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()
            ErrMsg = "ERROR"
            l_query = " SELECT" & _
                            "  bil_pkg.bil_can_cancel (" & bil_hdr_id & ")  bil_can_cancel" & _
                      " FROM " &
                            " DUAL "

            cmd = New OracleCommand(l_query, con)
            drCancelMemoDetails = cmd.ExecuteReader

            If drCancelMemoDetails.HasRows Then
                drCancelMemoDetails.Read()
                bil_can_cancel = drCancelMemoDetails("bil_can_cancel").ToString
            End If
            drCancelMemoDetails.Close()
            ErrMsg = "SUCCESS"
            returnvalue = ErrMsg & "|" & bil_can_cancel
        Catch ex As Exception
            returnvalue = ex.Message.Replace("""", "'")
        Finally
            drCancelMemoDetails.Close()
            cmd.Dispose()
            con.Close()
        End Try

        Return returnvalue
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCancel(ByVal p_bil_hdr_id As Integer) As String
        Dim ErrMsg As OracleParameter
        Dim statuscode As OracleParameter
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim returnvalue As String = ""
        Try
            Dim BillStatus As String = " BEGIN " & _
                                           " UPDATE bill_hdrs SET bil_sta_id = bil_pkg.get_bil_sta_canc_id WHERE BIL_HDR_ID = :P_BIL_HDR_ID ; " & _
                                               " :P_BIL_STATUS_CODE := bil_pkg.get_bil_sta_code (bil_pkg.get_bil_sta_canc_id ); " & _
                                               " :P_MESSAGE := 'SUCCESS' ; " & _
                                       " EXCEPTION " & _
                                               " WHEN OTHERS THEN " & _
                                                    ":P_MESSAGE := SQLERRM ;" & _
                                                    "ROLLBACK;" & _
                                       " END ; "



            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()
            cmd = New OracleCommand(BillStatus, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BIL_HDR_ID", OracleType.Number).Value = p_bil_hdr_id

            statuscode = New OracleParameter("P_BIL_STATUS_CODE", OracleType.Char, 2000)
            statuscode.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(statuscode)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            statuscode.Value = statuscode.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                returnvalue = ErrMsg.Value + "|" + statuscode.Value
            End If

        Catch ex As Exception
            returnvalue = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return returnvalue
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Dim report As New wsBackStage
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunDebitMemoReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CrDbMemo", param, "PDF")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetNextPrevPrecert(ByVal Mode As String, ByVal filterExplist As List(Of GridFilterExpression), ByVal StatusType As String, ByVal bil_hdr_id As String, ByVal Sort_Order As String) As String
        Dim l_query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim ErrMsg, bil_sta_id As New OracleParameter
        Dim BilHdrID As New OracleParameter
        Dim SortOrder As New OracleParameter
        Dim result As String = "SUCCESS"
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String
        Dim filterCond As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        For Each expression As GridFilterExpression In filterExplist
            If expression.ColumnUniqueName = "grp_num" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = expression.FieldValue.Replace("\'", "''")
                End If
            End If
            If expression.ColumnUniqueName = "bill_date" Or expression.ColumnUniqueName = "bil_period_start_date" Or expression.ColumnUniqueName = "bil_period_end_date" Or expression.ColumnUniqueName = "gl_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                    expression.FieldName = expression.ColumnUniqueName
                End If
            End If

            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression = "" Then
                    l_filterExpression = filterExpressionVal.ToUpper
                Else
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                End If
            End If
        Next
        If StatusType <> "" Then
            filterCond = " AND bh.bil_sta_id = " + StatusType
        End If

        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            l_query = " DECLARE " & _
                            " l_bil_hdr_id     NUMBER := NULL ;  " & _
                            " l_sort_order      NUMBER := NULL ; " & _
                            " l_max_sort_order  NUMBER := NULL ; " & _
                            " l_bil_sta_id      NUMBER := NULL ; " & _
                        " BEGIN " & _
                            " IF :P_MODE = 'SELECT' THEN " & _
                                " SELECT   " & _
                                    " bil_hdr_id   " & _
                                    " , sort_order   " & _
                                    " , max_sort_order " & _
                                    " , bil_sta_id " & _
                                " INTO   " & _
                                    " l_bil_hdr_id   " & _
                                    " , l_sort_order   " & _
                                    " , l_max_sort_order  " & _
                                    " , l_bil_sta_id " & _
                                " FROM  " & _
                                    " ( " & _
                                        " SELECT " & _
                                            " bil_hdr_id   " & _
                                            " , sort_order   " & _
                                            " , MAX(sort_order) OVER()  max_sort_order " & _
                                            " , bil_sta_id " & _
                                        " FROM   " & _
                                            " (    " & _
                                                " SELECT " & _
                                                    " q.* " & _
                                                    " , ROW_NUMBER() OVER (ORDER BY bil_hdr_id)  sort_order  " & _
                                                " FROM " & _
                                                " ( " & _
                                                " SELECT   " & _
                                                    " bh.bil_hdr_id   " & _
                                                    " , bh.bil_sta_id " & _
                                                    " , bh.description  BillDescription " & _
                                                    " , bh.bill_num " & _
                                                    " , g.grp_num " & _
                                                    " , rl.rep_loc_code " & _
                                                    " , bh.bill_date " & _
                                                    " , bh.bil_period_start_date    " & _
                                                    " , bh.bil_period_end_date " & _
                                                    " , bh.gl_date " & _
                                                " FROM   " & _
                                                    " bill_hdrs                     bh " & _
                                                    " JOIN reporting_locations	    rl ON (rl.rep_loc_id = bh.rep_loc_id) " & _
                                                    " JOIN groups					g  ON (g.grp_id = rl.grp_id)	" & _
                                                " WHERE   " & _
                                                    " bh.bil_typ_id = bil_pkg.get_dm_bill_typ_id  " & _
                                                     filterCond & _
                                                " ) q  " & _
                                            " WHERE " & _
                                                l_filterExpression.ToUpper & _
                                            " )   " & _
                                    " ) " & _
                                " WHERE  " & _
                                    " bil_hdr_id = :P_BIL_HDR_ID ; " & _
                            " ELSE " & _
                                " IF :P_MODE = 'NEXT' THEN " & _
                                    " :P_SORT_ORDER := :P_SORT_ORDER + 1 ; " & _
                                " ELSE " & _
                                    " :P_SORT_ORDER := :P_SORT_ORDER - 1 ; " & _
                                " END IF ; " & _
                                " SELECT   " & _
                                    " bil_hdr_id   " & _
                                    " , sort_order   " & _
                                    " , max_sort_order " & _
                                    " , bil_sta_id " & _
                                " INTO   " & _
                                    " l_bil_hdr_id   " & _
                                    " , l_sort_order   " & _
                                    " , l_max_sort_order  " & _
                                    " , l_bil_sta_id " & _
                                " FROM  " & _
                                    " ( " & _
                                        " SELECT " & _
                                            " bil_hdr_id   " & _
                                            " , sort_order   " & _
                                            " , MAX(sort_order) OVER()  max_sort_order " & _
                                            " , bil_sta_id " & _
                                        " FROM   " & _
                                            " (    " & _
                                                " SELECT " & _
                                                    " q.* " & _
                                                    " , ROW_NUMBER() OVER (ORDER BY bil_hdr_id)  sort_order  " & _
                                                " FROM " & _
                                                " ( " & _
                                                " SELECT   " & _
                                                    " bh.bil_hdr_id   " & _
                                                    " , bh.bil_sta_id " & _
                                                    " , bh.description  BillDescription " & _
                                                    " , bh.bill_num " & _
                                                    " , g.grp_num " & _
                                                    " , rl.rep_loc_code " & _
                                                    " , bh.bill_date " & _
                                                    " , bh.bil_period_start_date    " & _
                                                    " , bh.bil_period_end_date " & _
                                                    " , bh.gl_date " & _
                                                " FROM   " & _
                                                    " bill_hdrs                     bh " & _
                                                    " JOIN reporting_locations	    rl ON (rl.rep_loc_id = bh.rep_loc_id) " & _
                                                    " JOIN groups					g  ON (g.grp_id = rl.grp_id)	" & _
                                                " WHERE   " & _
                                                    " bh.bil_typ_id = bil_pkg.get_dm_bill_typ_id  " & _
                                                    filterCond & _
                                                  " ) q  " & _
                                            " WHERE " & _
                                                l_filterExpression.ToUpper & _
                                            " )   " & _
                                    " ) " & _
                                " WHERE  " & _
                                    " sort_order = :P_SORT_ORDER ; " & _
                            " END IF ; " & _
                            " :P_BIL_HDR_ID := l_bil_hdr_id ; " & _
                            " :P_SORT_ORDER  := l_sort_order ; " & _
                            " :P_BIL_STA_ID := l_bil_sta_id ; " & _
                            " IF l_sort_order = 1 AND l_sort_order = l_max_sort_order THEN " & _
                                " :P_MESSAGE := 'SINGLE_RECORD' ; " & _
                            " ELSIF l_sort_order = l_max_sort_order THEN " & _
                                " :P_MESSAGE := 'LAST_RECORD' ; " & _
                            " ELSIF l_sort_order = 1 THEN " & _
                                " :P_MESSAGE := 'FIRST_RECORD' ; " & _
                            " ELSE " & _
                                " :P_MESSAGE := 'SUCCESS' ; " & _
                            " END IF ;" & _
                        " EXCEPTION " & _
                            " WHEN NO_DATA_FOUND THEN " & _
                                " :P_MESSAGE := 'NO_RECORD_FOUND' ; " & _
                            " WHEN OTHERS THEN " & _
                                " :P_MESSAGE := 'ERROR - ' || SQLERRM ; " &
                        " END ; "

            cmd = New OracleCommand(l_query, con)
            cmd.CommandType = Data.CommandType.Text
            BilHdrID = New OracleParameter("P_BIL_HDR_ID", OracleType.Number, 10)
            BilHdrID.Direction = ParameterDirection.InputOutput

            If bil_hdr_id = "" Then
                BilHdrID.Value = DBNull.Value
            Else
                BilHdrID.Value = bil_hdr_id
            End If
            cmd.Parameters.Add(BilHdrID)
            SortOrder = New OracleParameter("P_SORT_ORDER", OracleType.Number, 10)
            SortOrder.Direction = ParameterDirection.InputOutput

            If Sort_Order = "" Then
                SortOrder.Value = DBNull.Value
            Else
                SortOrder.Value = Sort_Order
            End If
            cmd.Parameters.Add(SortOrder)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            bil_sta_id = New OracleParameter("P_BIL_STA_ID", OracleType.Number, 10)
            bil_sta_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(bil_sta_id)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "ERROR" Then
                result = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
            ElseIf ErrMsg.Value = "LAST_RECORD" Or ErrMsg.Value = "FIRST_RECORD" Then
                result = ErrMsg.Value.ToString + "|" + BilHdrID.Value.ToString + "|" + SortOrder.Value.ToString + "|" + bil_sta_id.Value.ToString
            ElseIf ErrMsg.Value = "SINGLE_RECORD" Then
                result = ErrMsg.Value.ToString + "|" + BilHdrID.Value.ToString + "|" + bil_sta_id.Value.ToString
            Else
                result = "SUCCESS|" + BilHdrID.Value.ToString + "|" + SortOrder.Value.ToString + "|" + bil_sta_id.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString().Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function
End Class

Public Class BillDetails
    Private _bil_hdr_id As Int32
    Private _bil_dtl_id As Int32
    Private _bil_amt As String
    Private _pln_id As Int32
    Private _fee_typ_id As Int32
    Private _pln_num As String
    Private _effective_date As String
    Private _termination_date As String
    Private _fee_code As String
    Private _apply_per As String
    Private _pty_num As String
    Private _member_id As String
    Private _pty_id As String
    Private _cvg_typ_code As String
    Private _prt_cvg_id As String
    Private _total_amt As String
    Private _bil_receivable_flag As String
    Private _claim_reserve_flag As String
    Private _collect_clm_rsv_flag As String
    Private _ErrMsg As String
    Private _rows_count As String
    Private _md_total_amt As String


    Public Property bil_receivable_flag() As String
        Get
            Return Me._bil_receivable_flag
        End Get
        Set(ByVal value As String)
            If Me._bil_receivable_flag <> value Then
                Me._bil_receivable_flag = value
            End If
        End Set
    End Property

    Public Property claim_reserve_flag() As String
        Get
            Return Me._claim_reserve_flag
        End Get
        Set(ByVal value As String)
            If Me._claim_reserve_flag <> value Then
                Me._claim_reserve_flag = value
            End If
        End Set
    End Property

    Public Property collect_clm_rsv_flag() As String
        Get
            Return Me._collect_clm_rsv_flag
        End Get
        Set(ByVal value As String)
            If Me._collect_clm_rsv_flag <> value Then
                Me._collect_clm_rsv_flag = value
            End If
        End Set
    End Property

    Public Property bil_hdr_id() As Int32
        Get
            Return Me._bil_hdr_id
        End Get
        Set(ByVal value As Int32)
            If Me._bil_hdr_id <> value Then
                Me._bil_hdr_id = value
            End If
        End Set
    End Property

    Public Property bil_dtl_id() As Int32
        Get
            Return Me._bil_dtl_id
        End Get
        Set(ByVal value As Int32)
            If Me._bil_dtl_id <> value Then
                Me._bil_dtl_id = value
            End If
        End Set
    End Property

    Public Property bil_amt() As String
        Get
            Return Me._bil_amt
        End Get
        Set(ByVal value As String)
            If Me._bil_amt <> value Then
                Me._bil_amt = value
            End If
        End Set
    End Property

    Public Property pln_id() As Int32
        Get
            Return Me._pln_id
        End Get
        Set(ByVal value As Int32)
            If Me._pln_id <> value Then
                Me._pln_id = value
            End If
        End Set
    End Property

    Public Property fee_typ_id() As Int32
        Get
            Return Me._fee_typ_id
        End Get
        Set(ByVal value As Int32)
            If Me._fee_typ_id <> value Then
                Me._fee_typ_id = value
            End If
        End Set
    End Property

    Public Property pln_num() As String
        Get
            Return Me._pln_num
        End Get
        Set(ByVal value As String)
            If Me._pln_num <> value Then
                Me._pln_num = value
            End If
        End Set
    End Property

    Public Property effective_date() As String
        Get
            Return Me._effective_date
        End Get
        Set(ByVal value As String)
            If Me._effective_date <> value Then
                Me._effective_date = value
            End If
        End Set
    End Property

    Public Property termination_date() As String
        Get
            Return Me._termination_date
        End Get
        Set(ByVal value As String)
            If Me._termination_date <> value Then
                Me._termination_date = value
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

    Public Property apply_per() As String
        Get
            Return Me._apply_per
        End Get
        Set(ByVal value As String)
            If Me._apply_per <> value Then
                Me._apply_per = value
            End If
        End Set
    End Property

    Public Property pty_num() As String
        Get
            Return Me._pty_num
        End Get
        Set(ByVal value As String)
            If Me._pty_num <> value Then
                Me._pty_num = value
            End If
        End Set
    End Property

    Public Property member_id() As String
        Get
            Return Me._member_id
        End Get
        Set(ByVal value As String)
            If Me._member_id <> value Then
                Me._member_id = value
            End If
        End Set
    End Property


    Public Property pty_id() As String
        Get
            Return Me._pty_id
        End Get
        Set(ByVal value As String)
            If Me._pty_id <> value Then
                Me._pty_id = value
            End If
        End Set
    End Property

    Public Property cvg_typ_code() As String
        Get
            Return Me._cvg_typ_code
        End Get
        Set(ByVal value As String)
            If Me._cvg_typ_code <> value Then
                Me._cvg_typ_code = value
            End If
        End Set
    End Property

    Public Property prt_cvg_id() As String
        Get
            Return Me._prt_cvg_id
        End Get
        Set(ByVal value As String)
            If Me._prt_cvg_id <> value Then
                Me._prt_cvg_id = value
            End If
        End Set
    End Property

    Public Property total_amt() As String
        Get
            Return Me._total_amt
        End Get
        Set(ByVal value As String)
            If Me._total_amt <> value Then
                Me._total_amt = value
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
    Public Property RowCount() As String
        Get
            Return Me._rows_count
        End Get
        Set(ByVal value As String)
            If Me._rows_count <> value Then
                Me._rows_count = value
            End If
        End Set
    End Property
    Public Property md_total_amt() As String
        Get
            Return Me._md_total_amt
        End Get
        Set(ByVal value As String)
            If Me._md_total_amt <> value Then
                Me._md_total_amt = value
            End If
        End Set
    End Property
End Class

Public Class CvgMembers
    Private _CvgMemId As String
    Private _LastName As String
    Private _FirstName As String
    Private _Relationship As String
    Private _BirthDate As String
    Private _Amount As String
    Private _CvgTotAmt As String
    Private _PtyId As Int32
    Private _AgeDetDate As String
    Private _Age As String
    Private _SmokerFlag As String
    Private _BilDtlId As Int32
    Private _ErrMsg As String

    Public Property CvgMemId() As String
        Get
            Return Me._CvgMemId
        End Get
        Set(ByVal value As String)
            If Me._CvgMemId <> value Then
                Me._CvgMemId = value
            End If
        End Set
    End Property

    Public Property LastName() As String
        Get
            Return Me._LastName
        End Get
        Set(ByVal value As String)
            If Me._LastName <> value Then
                Me._LastName = value
            End If
        End Set
    End Property

    Public Property FirstName() As String
        Get
            Return Me._FirstName
        End Get
        Set(ByVal value As String)
            If Me._FirstName <> value Then
                Me._FirstName = value
            End If
        End Set
    End Property

    Public Property Relationship() As String
        Get
            Return Me._Relationship
        End Get
        Set(ByVal value As String)
            If Me._Relationship <> value Then
                Me._Relationship = value
            End If
        End Set
    End Property

    Public Property BirthDate() As String
        Get
            Return Me._BirthDate
        End Get
        Set(ByVal value As String)
            If Me._BirthDate <> value Then
                Me._BirthDate = value
            End If
        End Set
    End Property

    Public Property Amount() As String
        Get
            Return Me._Amount
        End Get
        Set(ByVal value As String)
            If Me._Amount <> value Then
                Me._Amount = value
            End If
        End Set
    End Property

    Public Property CvgTotAmt() As String
        Get
            Return Me._CvgTotAmt
        End Get
        Set(ByVal value As String)
            If Me._CvgTotAmt <> value Then
                Me._CvgTotAmt = value
            End If
        End Set
    End Property

    Public Property PtyId() As Int32
        Get
            Return Me._PtyId
        End Get
        Set(ByVal value As Int32)
            If Me._PtyId <> value Then
                Me._PtyId = value
            End If
        End Set
    End Property

    Public Property AgeDetDate() As String
        Get
            Return Me._AgeDetDate
        End Get
        Set(ByVal value As String)
            If Me._AgeDetDate <> value Then
                Me._AgeDetDate = value
            End If
        End Set
    End Property

    Public Property Age() As String
        Get
            Return Me._Age
        End Get
        Set(ByVal value As String)
            If Me._Age <> value Then
                Me._Age = value
            End If
        End Set
    End Property

    Public Property SmokerFlag() As String
        Get
            Return Me._SmokerFlag
        End Get
        Set(ByVal value As String)
            If Me._SmokerFlag <> value Then
                Me._SmokerFlag = value
            End If
        End Set
    End Property

    Public Property BilDtlId() As Int32
        Get
            Return Me._BilDtlId
        End Get
        Set(ByVal value As Int32)
            If Me._BilDtlId <> value Then
                Me._BilDtlId = value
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
