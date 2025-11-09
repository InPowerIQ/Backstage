'================================================================================================================================
''  Purpose : CIGNAC4/DED600 Error Handling Screen
''
''   Who              When            What  
'' --------------     -----------      ---------------------------
'' Veeralakshmi S     06-Oct-2020      Initial
'' ,Pavithra K
'' Veeralakshmi S     09-Oct-2020      Added EnterKeyRestrict() in rwParties.
'' ,Pavithra K
'' Veeralakshmi S     09-Oct-2020      To change the view name in GetPlan(). 
'' ,Pavithra K
'' Veeralakshmi S     18-Nov-2020       Added a column Void in rgCignaC4DED600.
'' ,Pavithra K
'' Veeralakshmi S     01-Dec-2020       To change name routine.
'' Veeralakshmi S     02-Dec-2020       To Change GetCignaC4DED600 - Record_Status as ERROR.
'' Veeralakshmi S     09-Dec-2020       Added View Button in Member Name Column.
'' ,Pavithra K
'' Pavithra K         14-Dec-2020       Allow to change the Member SSN and Group Num fields in GetParties().
'' ,Veeralakshmi S
'' Veeralakshmi S     17-Dec-2020       Added cobra_flag,hire_date,termination_date columns in rwParties.
'' Pavithra K
''
'' Manoj Britto A     11-Oct-2021       Added New Column as Vendor and Cerpass Conditon Added
''
'' Uma Maheswari K    11-Mar-2022       Made changes in GetPlan() and rcbPlanNum_OnClientItemsRequesting().
''================================================================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services
Partial Class Support_CignaC4DED600
    Inherits System.Web.UI.Page
    Dim l_constr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCignaC4DED600(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CignaC4DED600)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_CignaC4DED600 As CignaC4DED600
        Dim query As String = String.Empty
        Dim CignaC4DED600List As New System.Collections.Generic.List(Of CignaC4DED600)
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim filterExp As String
        Dim fromRecNo, toRecNo As Integer
        Dim l_where As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CignaC4DED600 = New CignaC4DED600
            l_CignaC4DED600.ErrMsg = "Session Expired"
            CignaC4DED600List.Add(l_CignaC4DED600)
            Return CignaC4DED600List
        End If
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " grp_num, grp_name , dos, member_ssn, member_dob, ded_ind_amount, oop_ind_amount,patient_name,record_string,err_mesg", sortExpression)

        For Each expression As GridFilterExpression In filterExpList
            filterExp = wsBackStage.GetFilterExpression(expression)

            If expression.FieldName = "vendor" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(vendor)"
                End If
            End If
            If expression.FieldName = "grp_num" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(grp_num)"
                End If
            End If

            If expression.FieldName = "grp_name" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(grp_name)"
                End If
            End If


            If expression.FieldName = "dos" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(dos)"
                End If
            End If

            If expression.FieldName = "member_ssn" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(member_ssn)"
                End If
            End If
            If expression.FieldName = "member_dob" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(member_dob)"
                End If
            End If

            If expression.FieldName = "ded_ind_amount" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(ded_ind_amount)"
                End If
            End If

            If expression.FieldName = "oop_ind_amount" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(oop_ind_amount)"
                End If
            End If

            If expression.FieldName = "patient_name" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(patient_name)"
                End If
            End If

            If expression.FieldName = "record_string" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(record_string)"
                End If
            End If

            If expression.FieldName = "err_mesg" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(err_mesg)"
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " And " + filterExpressionVal
                Else
                    l_filterExpression = " And " + filterExpressionVal
                End If
            End If
        Next
        Try
            con.Open()

            query = " SELECT * FROM (                                                                                         " &
                        " SELECT                                                                                              " &
                            " q.*                                                                                             " &
                            " , COUNT(*) OVER() RowCount                                                                      " &
                            " , ROW_NUMBER() OVER (" & sortExpression & ") rnum                                               " &
                        " FROM (                                                                                              " &
                                " SELECT                                                                                      " &
                                "                c.cig_rx_clm_det_id                                cig_rx_clm_det_id         " &
                                "               , NULL                                              cer_rx_clm_id             " &
                                "               , 'CIGNA'                                           vendor                    " &
                                "               , c.grp_id                                                                    " &
                                "               , g.grp_num                                                                   " &
                                "               , c.record_type                                                               " &
                                "               , TO_CHAR(c.dos,'MM-dd-yyyy')                       dos                       " &
                                "               , c.member_ssn                                                                " &
                                "               , TO_CHAR(c.member_dob,'MM-dd-yyyy')                member_dob                " &
                                "               , c.ded_ind_amount                                                            " &
                                "               , c.oop_ind_amount                                                            " &
                                "               , c.err_mesg                                                                  " &
                                "               , g.name                                            grp_name                  " &
                                "               , pty.first_name || ' ' || pty.name                 patient_name              " &
                                "               , c.record_string                                                             " &
                                "               , c.pty_id                                                                    " &
                                "               , c.notes                                           notes                     " &
                                "               , c.record_status                                   record_status             " &
                                "               , c.void_reason                                     void_reason               " &
                                "               , pty.name                                          name                      " &
                                "               , pty.first_name                                    first_name                " &
                                "     FROM                                                                                    " &
                                "               cigna_rx_claims               c                                               " &
                                "               JOIN groups                   g         ON         ( c.grp_id = g.grp_id   )  " &
                                "               LEFT JOIN parties             pty       ON         ( c.pty_id = pty.pty_id )  " &
                                "     WHERE                                                                                   " &
                                "               c.record_status = 'ERROR'                                                     " &
                                "               OR ( c.record_status = 'NEW' AND c.err_mesg IS NOT NULL )                     " &
                                " UNION ALL " &
                                " SELECT " &
                                "               NULL                                                cig_rx_clm_det_id         " &
                                "               , c.cer_rx_clm_id                                   cer_rx_clm_id             " &
                                "               , 'CERPASS'                                         vendor                    " &
                                "               , c.grp_id                                                                    " &
                                "               , g.grp_num                                                                   " &
                                "               , c.record_type                                                               " &
                                "               , TO_CHAR(c.dos,'MM-dd-yyyy')                       dos                       " &
                                "               , c.member_ssn                                                                " &
                                "               , TO_CHAR(c.member_dob,'MM-dd-yyyy')                member_dob                " &
                                "               , c.ded_ind_amount                                                            " &
                                "               , c.oop_ind_amount                                                            " &
                                "               , c.err_mesg                                                                  " &
                                "               , g.name                                            grp_name                  " &
                                "               , pty.first_name || ' ' || pty.name                 patient_name              " &
                                "               , c.record_string                                                             " &
                                "               , c.pty_id                                                                    " &
                                "               , c.notes                                           notes                     " &
                                "               , c.record_status                                   record_status             " &
                                "               , c.void_reason                                     void_reason               " &
                                "               , pty.name                                          name                      " &
                                "               , pty.first_name                                    first_name                " &
                                "     FROM                                                                                    " &
                                "               cerpass_rx_claims               c                                             " &
                                "               JOIN groups                   g         ON         ( c.grp_id = g.grp_id   )  " &
                                "               LEFT JOIN parties             pty       ON         ( c.pty_id = pty.pty_id )  " &
                                "     WHERE                                                                                   " &
                                "               c.record_status = 'ERROR'                                                     " &
                                "               OR ( c.record_status = 'NEW' AND c.err_mesg IS NOT NULL )                     " &
                                "           ) q                                                                               " &
                                "     WHERE                                                                                   " &
                                "           1 = 1                                                                             " &
                                        l_filterExpression.ToUpper &
                                "  ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_CignaC4DED600 = New CignaC4DED600
                l_CignaC4DED600.cig_rx_clm_det_id = dr("cig_rx_clm_det_id").ToString
                l_CignaC4DED600.cer_rx_clm_id = dr("cer_rx_clm_id").ToString
                l_CignaC4DED600.vendor = dr("vendor").ToString
                l_CignaC4DED600.grp_id = dr("grp_id").ToString
                l_CignaC4DED600.grp_name = dr("grp_name").ToString
                l_CignaC4DED600.grp_num = dr("grp_num").ToString
                l_CignaC4DED600.dos = dr("dos").ToString
                l_CignaC4DED600.member_ssn = dr("member_ssn").ToString
                l_CignaC4DED600.member_dob = dr("member_dob").ToString
                l_CignaC4DED600.ded_ind_amount = String.Format("{0:n2}", dr("ded_ind_amount"))
                l_CignaC4DED600.oop_ind_amount = String.Format("{0:n2}", dr("oop_ind_amount"))
                l_CignaC4DED600.patient_name = dr("patient_name").ToString
                l_CignaC4DED600.RowCount = dr("RowCount").ToString
                l_CignaC4DED600.pty_id = dr("pty_id").ToString
                l_CignaC4DED600.record_string = dr("record_string").ToString
                l_CignaC4DED600.err_mesg = dr("err_mesg").ToString
                l_CignaC4DED600.notes = dr("notes").ToString
                l_CignaC4DED600.void_reason = dr("void_reason").ToString
                l_CignaC4DED600.record_status = dr("record_status").ToString
                l_CignaC4DED600.name = dr("name").ToString
                l_CignaC4DED600.first_name = dr("first_name").ToString
                l_CignaC4DED600.ErrMsg = "SUCCESS"
                CignaC4DED600List.Add(l_CignaC4DED600)
            Next
        Catch ex As Exception
            l_CignaC4DED600 = New CignaC4DED600
            l_CignaC4DED600.ErrMsg = ex.Message.Replace("""", "'")
            CignaC4DED600List.Add(l_CignaC4DED600)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CignaC4DED600List
    End Function
    Public Class CignaC4DED600
        Private _grp_id As String
        Private _vendor As String
        Private _grp_name As String
        Private _grp_num As String
        Private _dos As String
        Private _member_ssn As String
        Private _member_dob As String
        Private _ded_ind_amount As String
        Private _oop_ind_amount As String
        Private _patient_name As String
        Private _RowCount As String
        Private _err_mesg As String
        Private _pty_id As String
        Private _record_string As String
        Private _cig_rx_clm_det_id As String
        Private _cer_rx_clm_id As String
        Private _notes As String
        Private _ErrMsg As String
        Private _void_reason As String
        Private _record_status As String
        Private _name As String
        Private _first_name As String
        Public Property grp_id() As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property vendor() As String
            Get
                Return Me._vendor
            End Get
            Set(ByVal value As String)
                If Me._vendor <> value Then
                    Me._vendor = value
                End If
            End Set
        End Property
        Public Property grp_name() As String
            Get
                Return Me._grp_name
            End Get
            Set(ByVal value As String)
                If Me._grp_name <> value Then
                    Me._grp_name = value
                End If
            End Set
        End Property
        Public Property grp_num() As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property dos() As String
            Get
                Return Me._dos
            End Get
            Set(ByVal value As String)
                If Me._dos <> value Then
                    Me._dos = value
                End If
            End Set
        End Property
        Public Property member_ssn() As String
            Get
                Return Me._member_ssn
            End Get
            Set(ByVal value As String)
                If Me._member_ssn <> value Then
                    Me._member_ssn = value
                End If
            End Set
        End Property
        Public Property member_dob() As String
            Get
                Return Me._member_dob
            End Get
            Set(ByVal value As String)
                If Me._member_dob <> value Then
                    Me._member_dob = value
                End If
            End Set
        End Property
        Public Property ded_ind_amount() As String
            Get
                Return Me._ded_ind_amount
            End Get
            Set(ByVal value As String)
                If Me._ded_ind_amount <> value Then
                    Me._ded_ind_amount = value
                End If
            End Set
        End Property
        Public Property oop_ind_amount() As String
            Get
                Return Me._oop_ind_amount
            End Get
            Set(ByVal value As String)
                If Me._oop_ind_amount <> value Then
                    Me._oop_ind_amount = value
                End If
            End Set
        End Property
        Public Property patient_name() As String
            Get
                Return Me._patient_name
            End Get
            Set(ByVal value As String)
                If Me._patient_name <> value Then
                    Me._patient_name = value
                End If
            End Set
        End Property

        Public Property RowCount As String
            Get
                Return _RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property record_string As String
            Get
                Return _record_string
            End Get
            Set(ByVal value As String)
                If Me._record_string <> value Then
                    Me._record_string = value
                End If
            End Set
        End Property
        Public Property err_mesg() As String
            Get
                Return Me._err_mesg
            End Get
            Set(ByVal value As String)
                If Me._err_mesg <> value Then
                    Me._err_mesg = value
                End If
            End Set
        End Property
        Public Property cig_rx_clm_det_id() As String
            Get
                Return Me._cig_rx_clm_det_id
            End Get
            Set(ByVal value As String)
                If Me._cig_rx_clm_det_id <> value Then
                    Me._cig_rx_clm_det_id = value
                End If
            End Set
        End Property
        Public Property cer_rx_clm_id() As String
            Get
                Return Me._cer_rx_clm_id
            End Get
            Set(ByVal value As String)
                If Me._cer_rx_clm_id <> value Then
                    Me._cer_rx_clm_id = value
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
        Public Property notes() As String
            Get
                Return Me._notes
            End Get
            Set(ByVal value As String)
                If Me._notes <> value Then
                    Me._notes = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
        Public Property record_status As String
            Get
                Return _record_status
            End Get
            Set(ByVal value As String)
                If Me._record_status <> value Then
                    Me._record_status = value
                End If
            End Set
        End Property
        Public Property void_reason As String
            Get
                Return _void_reason
            End Get
            Set(ByVal value As String)
                If Me._void_reason <> value Then
                    Me._void_reason = value
                End If
            End Set
        End Property
        Public Property name() As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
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
    End Class
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPlan(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim GrpId, PtyId, DOS, Vendor As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        GrpId = context("grp_id").ToString
        PtyId = context("pty_id").ToString
        DOS = context("dos").ToString
        Vendor = context("vendor").ToString
        query = " SELECT                                                                                                                                                            " &
                         " pp.pln_prt_id                                                                                                                                            " &
                         " , p.pln_num                                                                                                                                              " &
                         " , TO_CHAR(pp.effective_date, 'MM-DD-RRRR')  effective_date                                                                                               " &
                         " , TO_CHAR(pp.termination_date, 'MM-DD-RRRR') termination_date                                                                                            " &
                         " , TO_CHAR(p.effective_date, 'MM-DD-RRRR')   Planeffdate                                                                                                  " &
                         " , TO_CHAR(p.termination_date, 'MM-DD-RRRR') Plantermdate                                                                                                 " &
                " FROM                                                                                                                                                              " &
                         " hdhp_groups_vw             hgv                                                                                                                           " &
                         " JOIN plans                 p   ON  ( hgv.grp_id = p.grp_id And hgv.pln_num = p.pln_num And :P_DOS BETWEEN p.effective_date And p.termination_date )      " &
                         " JOIN plan_participants     pp  ON  ( p.pln_id = pp.pln_id And pp.pty_id =:P_PTY_ID )                                                                     " &
                "  WHERE                                                                                                                                                            " &
                         " hgv.grp_id =:P_GRP_ID                                                                                                                                    " &
                         " AND :P_DOS BETWEEN hgv.eff_date And NVL(hgv.term_date,:P_DOS ) " &
                         " AND hgv.vendor =:P_VENDOR" &
         " UNION ALL " &
                 " SELECT " &
                         " pp.pln_prt_id                                                                                                                                            " &
                         " , p.pln_num                                                                                                                                              " &
                         " , TO_CHAR(pp.effective_date, 'MM-DD-RRRR')  effective_date                                                                                               " &
                         " , TO_CHAR(pp.termination_date, 'MM-DD-RRRR') termination_date                                                                                            " &
                         " , TO_CHAR(p.effective_date, 'MM-DD-RRRR')   Planeffdate                                                                                                  " &
                         " , TO_CHAR(p.termination_date, 'MM-DD-RRRR') Plantermdate                                                                                                 " &
                " FROM                                                                                                                                                              " &
                         " hdhp_cerpass_groups_vw     hcgv                                                                                                                  " &
                         " JOIN plans                 p   ON  ( hcgv.grp_id = p.grp_id And hcgv.pln_num = p.pln_num And :P_DOS BETWEEN p.effective_date And p.termination_date )    " &
                         " JOIN plan_participants     pp  ON  ( p.pln_id = pp.pln_id And pp.pty_id =:P_PTY_ID )                                                                     " &
                "  WHERE                                                                                                                                                            " &
                         " hcgv.grp_id =:P_GRP_ID                                                                                                                                   " &
                         " AND :P_DOS BETWEEN hcgv.eff_date And NVL(hcgv.term_date,:P_DOS ) " &
                         " AND hcgv.vendor =:P_VENDOR"

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = GrpId
        cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = PtyId
        cmd.Parameters.Add("P_VENDOR", OracleType.VarChar, 10).Value = Vendor
        cmd.Parameters.Add("P_DOS", OracleType.DateTime, 10).Value = Convert.ToDateTime(DOS)
        Dim daPlan As New OracleDataAdapter(cmd)
        Dim dtPlan As New DataTable()

        Try
            con.Open()
            daPlan.Fill(dtPlan)
            For Each dtRow As DataRow In dtPlan.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("pln_prt_id").ToString()
                itemData.Text = dtRow("pln_num").ToString()
                itemData.Attributes("effective_date") = dtRow("effective_date").ToString()
                itemData.Attributes("termination_date") = dtRow("termination_date").ToString()
                itemData.Attributes("Planeffdate") = dtRow("Planeffdate").ToString()
                itemData.Attributes("Plantermdate") = dtRow("Plantermdate").ToString()

                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtPlan.Dispose()
            daPlan.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function PlanSave(ByVal Cigrx_Clm_Det_id As String, ByVal Pln_Prt_id As String, ByVal Notes As String, ByVal vendor As String, ByVal Cerpass_clm_id As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim cignaRxclmId As OracleParameter
        Dim result As String = "SUCCESS"
        Dim Query As String
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If
        If Pln_Prt_id <> "" And Cigrx_Clm_Det_id <> "" Then
            Try
                con.Open()
                cmd = New OracleCommand("cigna_pkg.pop_cigna_claims_ded", con)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_CIG_RX_CLM_DET_ID", OracleType.Number, 10).Value = Cigrx_Clm_Det_id
                cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Number, 10).Value = IIf(Pln_Prt_id <> "", Pln_Prt_id, DBNull.Value)
                cmd.ExecuteNonQuery()
            Catch ex As Exception
                result = ex.Message.ToString.Replace("""", "'")
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If
        If Pln_Prt_id <> "" And Cerpass_clm_id <> "" Then
            Try
                con.Open()
                cmd = New OracleCommand("cerpass_pkg.pop_cerpass_clm_ded", con)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_CER_RX_CLM_ID", OracleType.Number, 10).Value = Cerpass_clm_id
                cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Number, 10).Value = IIf(Pln_Prt_id <> "", Pln_Prt_id, DBNull.Value)
                cmd.ExecuteNonQuery()
            Catch ex As Exception
                result = ex.Message.ToString.Replace("""", "'")
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Try
            con.Open()
            If vendor = "CIGNA" Then
                Query = " BEGIN                                                             " &
                            " UPDATE                                                        " &
                                " cigna_rx_claims                                           " &
                            " SET                                                           " &
                                " notes = :P_NOTES                                          " &
                            " WHERE                                                         " &
                                " cig_rx_clm_det_id = :P_CIGNA_RX_CLAIM_ID  ;               " &
                            " :P_MESSAGE := 'SUCCESS' ;                                     " &
                        " EXCEPTION                                                         " &
                            " WHEN OTHERS THEN                                              " &
                            " :P_MESSAGE := 'ERROR IN UPDATING NOTES - ' || SQLERRM ;       " &
                            " ROLLBACK ;                                                    " &
                        " END;  "
            ElseIf vendor = "CERPASS" Then
                Query = " BEGIN                                                             " &
                            " UPDATE                                                        " &
                                " cerpass_rx_claims                                         " &
                            " SET                                                           " &
                                " notes = :P_NOTES                                          " &
                            " WHERE                                                         " &
                                " cer_rx_clm_id = :P_CERPASS_RX_CLAIM_ID  ;                 " &
                            " :P_MESSAGE := 'SUCCESS' ;                                     " &
                        " EXCEPTION                                                         " &
                            " WHEN OTHERS THEN                                              " &
                            " :P_MESSAGE := 'ERROR IN UPDATING NOTES - ' || SQLERRM ;       " &
                            " ROLLBACK ;                                                    " &
                        " END; "
            End If
            cmd = New OracleCommand(Query, con)
            cmd.Parameters.Add("P_NOTES", OracleType.VarChar, 4000).Value = Notes
            If vendor = "CIGNA" Then
                cmd.Parameters.Add("P_CIGNA_RX_CLAIM_ID", OracleType.Number, 10).Value = Cigrx_Clm_Det_id
            ElseIf vendor = "CERPASS" Then
                cmd.Parameters.Add("P_CERPASS_RX_CLAIM_ID", OracleType.Number, 10).Value = Cerpass_clm_id
            End If
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                result = ErrMsg.Value.ToString
            Else
                result = ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function VoidSave(ByVal Cigrx_Clm_Det_id As String, ByVal VoidReason As String, ByVal Vendor As String, ByVal cerrx_clm_id As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim cignaRxclmId As OracleParameter
        Dim cerpassRxclmId As OracleParameter
        Dim result As String = "SUCCESS"
        Dim Query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If
        Try
            con.Open()
            If Vendor = "CIGNA" Then
                Query = " BEGIN                                                         " &
                            " UPDATE                                                    " &
                                " cigna_rx_claims                                       " &
                            " SET                                                       " &
                                " record_status = 'VOIDED'                              " &
                                " , void_reason = :P_VOID_REASON                        " &
                            " WHERE                                                     " &
                                " cig_rx_clm_det_id = :P_CIGNA_RX_CLAIM_ID ;            " &
                            " :P_MESSAGE := 'SUCCESS' ;                                 " &
                        " EXCEPTION                                                     " &
                            " WHEN OTHERS THEN                                          " &
                            " :P_MESSAGE := 'ERROR IN VOIDING CLAIMS - ' || SQLERRM ;   " &
                            " ROLLBACK ;                                                " &
                        " END; "


            ElseIf Vendor = "CERPASS" Then
                Query = " BEGIN                                                         " &
                            " UPDATE                                                    " &
                                " cerpass_rx_claims                                     " &
                            " SET                                                       " &
                                " record_status = 'VOIDED'                              " &
                                " , void_reason = :P_VOID_REASON                        " &
                            " WHERE                                                     " &
                                " cer_rx_clm_id = :P_CERPASS_RX_CLAIM_ID ;              " &
                                " :P_MESSAGE := 'SUCCESS' ;                             " &
                        " EXCEPTION                                                     " &
                            " WHEN OTHERS THEN                                          " &
                            " :P_MESSAGE := 'ERROR IN VOIDING CLAIMS - ' || SQLERRM ;   " &
                            " ROLLBACK ;                                                " &
                        " END; "
            End If
            cmd = New OracleCommand(Query, con)
            cmd.Parameters.Add("P_VOID_REASON", OracleType.VarChar, 4000).Value = VoidReason
            If Vendor = "CIGNA" Then
                cmd.Parameters.Add("P_CIGNA_RX_CLAIM_ID", OracleType.Number, 10).Value = Cigrx_Clm_Det_id
            ElseIf Vendor = "CERPASS" Then
                cmd.Parameters.Add("P_CERPASS_RX_CLAIM_ID", OracleType.Number, 10).Value = cerrx_clm_id
            End If
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                result = ErrMsg.Value.ToString
            Else
                result = ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", " '")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPtyList(ByVal pageIndex As String, ByVal sortExpression As String, ByVal filterExpression As String, ByVal grpID As String) As System.Collections.Generic.IList(Of Party)
        Dim conPty As New OracleConnection
        Dim l_connStr As New ConnString
        conPty.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdPty As New OracleCommand
        Dim daPty As New OracleDataAdapter
        Dim dsPty As New Data.DataSet
        Dim ptyList As New System.Collections.Generic.List(Of Party)
        Dim l_party As New Party
        Dim ErrMsg As String = ""
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " PtyNum, LastName, FirstName", sortExpression)
        fromRecNo = (pageIndex * 50) + 1
        toRecNo = fromRecNo + 49

        Try
            conPty.Open()
            query = " SELECT * FROM (                                                                                       " &
                                          " SELECT                                                                          " &
                                                " q.*                                                                       " &
                                                " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum                      " &
                                                " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count                        " &
                                          " FROM (                                                                          " &
                                                   " SELECT                                                                 " &
                                                        " p.name	                                       LastName         " &
                                                        " , p.first_name	                               FirstName	    " &
                                                        " , p.fid_ssn	                                   SSN              " &
                                                        " , p.middle_initial                               MI               " &
                                                        " , p.suffix                                       Suffix           " &
                                                        " , p.birth_date                                   DOB              " &
                                                        " , p.pty_id	                                   PtyID            " &
                                                        " , p.pty_num                                      PtyNum           " &
                                                        " , p.member_id                                    MemberID         " &
                                                        " , g.grp_num                                      GroupNum         " &
                                                        " , g.grp_id                                       GrpID            " &
                                                        " , gi.cobra_flag                                  cobra_flag       " &
                                                        " , TO_CHAR(gi.hire_date,'MM-dd-yyyy')             hire_date        " &
                                                        " , TO_CHAR(gi.termination_date,'MM-dd-yyyy')      termination_date " &
                                                    " FROM                                                                  " &
                                                        " parties                 p                                         " &
                                                        " JOIN group_insured      gi  ON ( gi.pty_id = p.pty_id )           " &
                                                        " JOIN groups             g   ON ( g.grp_id = gi.grp_id )           " &
                                                    " ORDER BY                                                              " &
                                                        " GroupNum, PtyNum, LastName, FirstName, hire_date                  " &
                                                 " ) q  WHERE  1 = 1 " & filterExpression.ToUpper &
                              " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmdPty = New OracleCommand(query, conPty)
            daPty.SelectCommand = cmdPty
            daPty.Fill(dsPty)
            cmdPty.Dispose()
            query = " SELECT COUNT(*) FROM (                                                                                        " &
                                    " SELECT                                                                                        " &
                                            " q.*                                                                                   " &
                                    " FROM (                                                                                        " &
                                            " SELECT                                                                                " &
                                                     " p.name	                                        LastName                    " &
                                                     " , p.first_name	         	                    FirstName                   " &
                                                     " , p.fid_ssn	                                    SSN                         " &
                                                     " , p.middle_initial                               MI                          " &
                                                     " , p.suffix                                       Suffix                      " &
                                                     " , p.birth_date                                   DOB                         " &
                                                     " , p.pty_id	                                    PtyID                       " &
                                                     " , p.pty_num                                      PtyNum                      " &
                                                     " , p.member_id                                    MemberID                    " &
                                                     " , g.grp_num                                      GroupNum                    " &
                                                     " , g.grp_id                                       GrpID                       " &
                                                     " , gi.cobra_flag                                  cobra_flag                  " &
                                                     " , TO_CHAR(gi.hire_date,'MM-dd-yyyy')             hire_date                   " &
                                                     " , TO_CHAR(gi.termination_date,'MM-dd-yyyy')      termination_date            " &
                                            " FROM                                                                                  " &
                                                     " parties                   p                                                  " &
                                                     " JOIN group_insured        gi  ON ( gi.pty_id = p.pty_id )                    " &
                                                     " JOIN groups               g   ON ( g.grp_id =  gi.grp_id )                   " &
                                            " ORDER BY                                                                              " &
                                                     " GroupNum, PtyNum, LastName, FirstName ,hire_date                             " &
                                        " ) q  WHERE  1 = 1 " & filterExpression.ToUpper &
                    " ) "
            cmdPty = New OracleCommand(query, conPty)
            Dim partyCnt As Integer = cmdPty.ExecuteScalar
            For Each drPty As Data.DataRow In dsPty.Tables(0).Rows
                l_party = New Party
                l_party.LastName = drPty("LastName").ToString
                l_party.FirstName = drPty("FirstName").ToString
                l_party.SSN = drPty("SSN").ToString
                l_party.MI = drPty("MI").ToString
                l_party.Suffix = drPty("Suffix").ToString
                If drPty("DOB").ToString <> "" Then
                    l_party.DOB = Format(drPty("DOB"), "MM-dd-yyyy")
                End If
                l_party.PtyID = drPty("PtyID").ToString
                l_party.PtyNum = drPty("PtyNum").ToString
                l_party.MemberID = drPty("MemberID").ToString
                l_party.GroupNum = drPty("GroupNum").ToString
                l_party.GrpID = drPty("GrpID").ToString
                l_party.cobra_flag = drPty("cobra_flag").ToString
                l_party.hire_date = drPty("hire_date").ToString
                l_party.termination_date = drPty("termination_date").ToString
                l_party.RowCount = partyCnt
                l_party.ErrMsg = "SUCCESS"
                ptyList.Add(l_party)
            Next
        Catch ex As Exception
            l_party = New Party
            l_party.ErrMsg = "Problem in retrieving party List. Please contact Administrator"
            ptyList.Add(l_party)
        Finally
            dsPty.Clear()
            daPty.Dispose()
            cmdPty.Dispose()
            conPty.Close()
        End Try
        Return ptyList
    End Function

    Public Class Party
        Private _LastName As String
        Private _FirstName As String
        Private _SSN As String
        Private _MI As String
        Private _Suffix As String
        Private _DOB As String
        Private _ptyID As String
        Private _STU_ID As String
        Private _StudentId As String
        Private _PtyNum As String
        Private _MemberID As String
        Private _RowCount As Integer
        Private _errMsg As String
        Private _GroupNum As String
        Private _GrpID As String
        Private _cobra_flag As String
        Private _hire_date As String
        Private _termination_date As String

        Public Property GroupNum() As String
            Get
                Return Me._GroupNum
            End Get
            Set(ByVal value As String)
                If Me._GroupNum <> value Then
                    Me._GroupNum = value
                End If
            End Set
        End Property

        Public Property GrpID() As String
            Get
                Return Me._GrpID
            End Get
            Set(ByVal value As String)
                If Me._GrpID <> value Then
                    Me._GrpID = value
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

        Public Property SSN() As String
            Get
                Return Me._SSN
            End Get
            Set(ByVal value As String)
                If Me._SSN <> value Then
                    Me._SSN = value
                End If
            End Set
        End Property

        Public Property MI() As String
            Get
                Return Me._MI
            End Get
            Set(ByVal value As String)
                If Me._MI <> value Then
                    Me._MI = value
                End If
            End Set
        End Property

        Public Property Suffix() As String
            Get
                Return Me._Suffix
            End Get
            Set(ByVal value As String)
                If Me._Suffix <> value Then
                    Me._Suffix = value
                End If
            End Set
        End Property

        Public Property DOB() As String
            Get
                Return Me._DOB
            End Get
            Set(ByVal value As String)
                If Me._DOB <> value Then
                    Me._DOB = value
                End If
            End Set
        End Property

        Public Property PtyID() As String
            Get
                Return Me._ptyID
            End Get
            Set(ByVal value As String)
                If Me._ptyID <> value Then
                    Me._ptyID = value
                End If
            End Set
        End Property

        Public Property stu_id() As String
            Get
                Return Me._STU_ID
            End Get
            Set(ByVal value As String)
                If Me._STU_ID <> value Then
                    Me._STU_ID = value
                End If
            End Set
        End Property

        Public Property Student_id() As String
            Get
                Return Me._StudentId
            End Get
            Set(ByVal value As String)
                If Me._StudentId <> value Then
                    Me._StudentId = value
                End If
            End Set
        End Property

        Public Property PtyNum() As String
            Get
                Return Me._PtyNum
            End Get
            Set(ByVal value As String)
                If Me._PtyNum <> value Then
                    Me._PtyNum = value
                End If
            End Set
        End Property

        Public Property MemberID() As String
            Get
                Return Me._MemberID
            End Get
            Set(ByVal value As String)
                If Me._MemberID <> value Then
                    Me._MemberID = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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
        Public Property cobra_flag() As String
            Get
                Return Me._cobra_flag
            End Get
            Set(ByVal value As String)
                If Me._cobra_flag <> value Then
                    Me._cobra_flag = value
                End If
            End Set
        End Property
        Public Property hire_date() As String
            Get
                Return Me._hire_date
            End Get
            Set(ByVal value As String)
                If Me._hire_date <> value Then
                    Me._hire_date = value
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
    End Class
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetParties(ByVal PtyID As String, ByVal Cigna_Clm_id As String, ByVal GrpID As String, ByVal SSN As String, ByVal DOB As String, ByVal vendor As String, ByVal Cerpass_Clm_id As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim ErrMsg, cignaRxclmId As OracleParameter
        Dim cerpassRxclmId As OracleParameter
        Dim result As String = "SUCCESS"
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()
        Try
            If vendor = "CIGNA" Then
                query = " BEGIN                                                                " &
                            " UPDATE                                                           " &
                                " cigna_rx_claims                                              " &
                            " SET                                                              " &
                                " pty_id = :P_PTY_ID                                           " &
                                " , grp_id = :P_GRP_ID                                         " &
                                " , member_ssn = :P_SSN                                        " &
                                " , member_dob = :P_DOB                                        " &
                                " , err_mesg = 'Select Plan'                                   " &
                            " WHERE                                                            " &
                                " cig_rx_clm_det_id = :P_CIGNA_RX_CLAIM_ID  ;                  " &
                            " :P_MESSAGE := 'SUCCESS' ;                                        " &
                        " EXCEPTION                                                            " &
                            " WHEN OTHERS THEN                                                 " &
                            " :P_MESSAGE := 'ERROR IN UPDATING MEMBER NAME - ' || SQLERRM ;    " &
                            " ROLLBACK ;                                                       " &
                        " END; "
            ElseIf vendor = "CERPASS" Then
                query = " BEGIN                                                                " &
                            " UPDATE                                                           " &
                                " cerpass_rx_claims                                            " &
                            " SET                                                              " &
                                " pty_id = :P_PTY_ID                                           " &
                                " , grp_id = :P_GRP_ID                                         " &
                                " , member_ssn = :P_SSN                                        " &
                                " , member_dob = :P_DOB                                        " &
                                " , err_mesg = 'Select Plan'                                   " &
                            " WHERE                                                            " &
                                " cer_rx_clm_id = :P_CERPASS_RX_CLAIM_ID  ;                    " &
                            " :P_MESSAGE := 'SUCCESS' ;                                        " &
                        " EXCEPTION                                                            " &
                            " WHEN OTHERS THEN                                                 " &
                            " :P_MESSAGE := 'ERROR IN UPDATING MEMBER NAME - ' || SQLERRM ;    " &
                            " ROLLBACK ;                                                       " &
                        " END; "
            End If
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = PtyID
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = GrpID
            cmd.Parameters.Add("P_SSN", OracleType.VarChar, 12).Value = SSN
            cmd.Parameters.Add("P_DOB", OracleType.DateTime, 10).Value = Convert.ToDateTime(DOB)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            If vendor = "CIGNA" Then
                cignaRxclmId = New OracleParameter("P_CIGNA_RX_CLAIM_ID", OracleType.Number, 10)
                cignaRxclmId.Direction = Data.ParameterDirection.InputOutput
                If Cigna_Clm_id = "" Then
                    cignaRxclmId.Value = DBNull.Value
                Else
                    cignaRxclmId.Value = Cigna_Clm_id
                End If
                cmd.Parameters.Add(cignaRxclmId)
            ElseIf vendor = "CERPASS" Then
                cerpassRxclmId = New OracleParameter("P_CERPASS_RX_CLAIM_ID", OracleType.Number, 10)
                cerpassRxclmId.Direction = Data.ParameterDirection.InputOutput
                If Cerpass_Clm_id = "" Then
                    cerpassRxclmId.Value = DBNull.Value
                Else
                    cerpassRxclmId.Value = Cerpass_Clm_id
                End If
                cmd.Parameters.Add(cerpassRxclmId)

            End If
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If vendor = "CIGNA" Then
                    result = result + "|" + cignaRxclmId.Value.ToString
                ElseIf vendor = "CERPASS" Then
                    result = result + "|" + cerpassRxclmId.Value.ToString
                End If
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    Protected Sub Page_Unload(Sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

