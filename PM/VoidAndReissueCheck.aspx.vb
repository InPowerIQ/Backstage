'==========================================================================================
'' Purpose : To Void and Reissue PM Checks
''
''   Who                        When                What  
'' ----------                -----------           -------
''  Monica V K               24-Apr-2019           Initial
''
'' Miranda,Mohana            07-Apr-2020           Changed to Char datatype for the output oracle parameter for cloud migration
''=========================================================================================
Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI

Partial Class PM_VoidAndReissueCheck
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        rcbGroup.Focus()
        rbCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCheck(ByVal GrpId As String, ByVal HCId As String, ByVal CheckNo As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As IList(Of Check)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daCheck As New OracleDataAdapter
        Dim dsCheck As New DataSet
        Dim l_Check As New Check
        Dim query As String = String.Empty
        Dim CheckList As New List(Of Check)
        Dim filterExp As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Check = New Check
            l_Check.ErrMsg = "Session Expired"
            CheckList.Add(l_Check)
        End If

        Try
            con.Open()

            For Each expression As GridFilterExpression In filterExpressionList
                If expression.FieldName = "invoice_date" Then
                    If expression.FieldValue <> "" Then
                        expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                    End If
                End If
                filterExp = wsBackStage.GetFilterExpression(expression)
                If filterExp <> "" Then
                    l_filterExpression = l_filterExpression + " And " + filterExp.ToUpper
                End If
            Next

            If CheckNo <> "" Then
                query = " SELECT " &
                            " q.* " &
                            " , COUNT(*) OVER() CheckCount" &
                    " FROM ( " &
                            " SELECT " &
                                    " pm.pm_inv_id " &
                                    " , pm.invoice_date " &
                                    " , pm.invoice_amount " &
                                    " , cr.chk_reg_id " &
                                    " , cr.chk_number " &
                                    " , cr.amount_chk " &
                                    " , cs.chk_status " &
                                    " , hc.hc_name " &
                                    " , g.name " &
                            " FROM " &
                                    " pm_invoice_check_register	pcr " &
                                    " JOIN check_register		cr	ON ( pcr.chk_reg_id = cr.chk_reg_id ) " &
                                    " JOIN pm_invoices		    pm	ON ( pcr.pm_inv_id = pm.pm_inv_id ) " &
                                    " JOIN check_status		    cs	ON ( cs.chk_status_id = cr.chk_status_id ) " &
                                    " JOIN health_centers		hc	ON ( pm.hc_id = hc.hc_id ) " &
                                    " JOIN groups			    g	ON ( g.grp_id = hc.grp_id ) " &
                            " WHERE " &
                                    " g.grp_id = " & GrpId &
                                    " AND hc.hc_id = " & HCId &
                                    " AND cr.chk_number = " & CheckNo &
                                    " AND cs.chk_status LIKE 'PRINTED'" &
                            " ORDER BY " &
                                    " pm.invoice_date DESC " &
                    " ) q WHERE 1=1 " & l_filterExpression.ToUpper

            Else
                query = " SELECT " &
                            " q.* " &
                            " , COUNT(*) OVER() CheckCount" &
                    " FROM ( " &
                            " SELECT " &
                                    " pm.pm_inv_id " &
                                    " , pm.invoice_date " &
                                    " , pm.invoice_amount " &
                                    " , cr.chk_reg_id " &
                                    " , cr.chk_number " &
                                    " , cr.amount_chk " &
                                    " , cs.chk_status " &
                                    " , hc.hc_name " &
                                    " , g.name " &
                            " FROM " &
                                    " pm_invoice_check_register	pcr " &
                                    " JOIN check_register		cr	ON ( pcr.chk_reg_id = cr.chk_reg_id ) " &
                                    " JOIN pm_invoices		    pm	ON ( pcr.pm_inv_id = pm.pm_inv_id ) " &
                                    " JOIN check_status		    cs	ON ( cs.chk_status_id = cr.chk_status_id ) " &
                                    " JOIN health_centers		hc	ON ( pm.hc_id = hc.hc_id ) " &
                                    " JOIN groups			    g	ON ( g.grp_id = hc.grp_id ) " &
                            " WHERE " &
                                    " g.grp_id = " & GrpId &
                                    " AND hc.hc_id = " & HCId &
                                    " AND cs.chk_status LIKE 'PRINTED'" &
                            " ORDER BY " &
                                    " pm.invoice_date DESC " &
                    " ) q WHERE 1=1 " & l_filterExpression.ToUpper
            End If

            cmd = New OracleCommand(query, con)
            daCheck.SelectCommand = cmd
            daCheck.Fill(dsCheck)

            For Each dr As DataRow In dsCheck.Tables(0).Rows
                l_Check = New Check
                l_Check.pm_inv_id = dr("pm_inv_id").ToString
                l_Check.invoice_date = Format(dr("invoice_date"), "MM-dd-yyyy").ToString
                l_Check.invoice_amount = String.Format("{0:n2}", dr("invoice_amount"))
                l_Check.chk_reg_id = dr("chk_reg_id").ToString
                l_Check.chk_number = dr("chk_number").ToString
                l_Check.amount_chk = String.Format("{0:n2}", dr("amount_chk"))
                l_Check.chk_status = dr("chk_status").ToString
                l_Check.hc_name = dr("hc_name").ToString
                l_Check.name = dr("name").ToString
                l_Check.RowCount = dr("CheckCount").ToString
                l_Check.ErrMsg = "SUCCESS"
                CheckList.Add(l_Check)
            Next

        Catch ex As Exception
            l_Check = New Check
            l_Check.ErrMsg = ex.Message.Replace("""", "'")
            CheckList.Add(l_Check)

        Finally
            dsCheck.Clear()
            daCheck.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CheckList
    End Function
    Public Class Check
        Private _ErrMsg As String
        Private _pm_inv_id As String
        Private _invoice_date As String
        Private _invoice_amount As String
        Private _chk_reg_id As String
        Private _chk_number As String
        Private _amount_chk As String
        Private _chk_status As String
        Private _hc_name As String
        Private _name As String
        Private _RowCount As String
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
        Public Property pm_inv_id() As String
            Get
                Return Me._pm_inv_id
            End Get
            Set(ByVal value As String)
                If Me._pm_inv_id <> value Then
                    Me._pm_inv_id = value
                End If
            End Set
        End Property
        Public Property invoice_date() As String
            Get
                Return Me._invoice_date
            End Get
            Set(ByVal value As String)
                If Me._invoice_date <> value Then
                    Me._invoice_date = value
                End If
            End Set
        End Property
        Public Property invoice_amount() As String
            Get
                Return Me._invoice_amount
            End Get
            Set(ByVal value As String)
                If Me._invoice_amount <> value Then
                    Me._invoice_amount = value
                End If
            End Set
        End Property
        Public Property chk_reg_id() As String
            Get
                Return Me._chk_reg_id
            End Get
            Set(ByVal value As String)
                If Me._chk_reg_id <> value Then
                    Me._chk_reg_id = value
                End If
            End Set
        End Property
        Public Property chk_number() As String
            Get
                Return Me._chk_number
            End Get
            Set(ByVal value As String)
                If Me._chk_number <> value Then
                    Me._chk_number = value
                End If
            End Set
        End Property
        Public Property amount_chk() As String
            Get
                Return Me._amount_chk
            End Get
            Set(ByVal value As String)
                If Me._amount_chk <> value Then
                    Me._amount_chk = value
                End If
            End Set
        End Property
        Public Property chk_status() As String
            Get
                Return Me._chk_status
            End Get
            Set(ByVal value As String)
                If Me._chk_status <> value Then
                    Me._chk_status = value
                End If
            End Set
        End Property
        Public Property hc_name() As String
            Get
                Return Me._hc_name
            End Get
            Set(ByVal value As String)
                If Me._hc_name <> value Then
                    Me._hc_name = value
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
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function BindGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_connStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper

            query = " SELECT " &
                        " g.grp_id " &
                        " , g.grp_num " &
                        " , g.name " &
                        " , hc.hc_id " &
                        " , hc.hc_name " &
                    " FROM " &
                        " groups g " &
                        " JOIN health_centers hc  ON ( g.grp_id = hc.grp_id ) " &
                    " WHERE " &
                        " ( " &
                            "  UPPER(g.grp_num) LIKE '%" & matchStr & "%'" &
                            " OR " &
                            " UPPER(g.name) LIKE '%" & matchStr & "%'" &
                            " OR " &
                            " UPPER(hc.hc_name) LIKE '%" & matchStr & "%'" &
                        " ) " &
                        " AND g.school_flag = 'Y' " &
                        " AND EXISTS ( " &
                            " SELECT " &
                                " 1 " &
                            " FROM " &
                                " pm_contracts pc " &
                            " WHERE " &
                                " pc.hc_id = hc.hc_id " &
                        " ) " &
                    " ORDER BY " &
                        " g.grp_num, hc.hc_name "

            Dim con As New OracleConnection(l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daInvoice As New OracleDataAdapter(cmd)
            Dim dtInvoice As New DataTable()
            Try
                con.Open()
                daInvoice.Fill(dtInvoice)
                For Each dtRow As DataRow In dtInvoice.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("hc_id").ToString()
                    itemData.Attributes("grp_id") = dtRow("grp_id").ToString()
                    itemData.Attributes("grpName") = dtRow("name").ToString()
                    itemData.Attributes("hcName") = dtRow("hc_name").ToString
                    itemData.Attributes("hcID") = dtRow("hc_id").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()

            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtInvoice.Dispose()
                daInvoice.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function BindHealthCenter(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_connStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        If context("GrpID").ToString <> "" Then
            query = " SELECT " &
                        " hc.hc_id " &
                        " , hc.hc_name " &
                " FROM " &
                        " health_centers hc " &
                " WHERE " &
                        " hc.grp_id = " & context("GrpID").ToString &
                        " AND EXISTS ( " &
                            " SELECT " &
                                " 1 " &
                            " FROM " &
                                " pm_contracts pc " &
                            " WHERE " &
                                " pc.hc_id = hc.hc_id " &
                        " ) " &
                " ORDER BY " &
                        " hc.hc_name "

            Dim con As New OracleConnection(l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daHealthCenter As New OracleDataAdapter(cmd)
            Dim dtHealthCenter As New DataTable()
            Try
                con.Open()
                daHealthCenter.Fill(dtHealthCenter)
                For Each dtRow As DataRow In dtHealthCenter.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("hc_id").ToString()
                    itemData.Text = dtRow("hc_name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtHealthCenter.Dispose()
                daHealthCenter.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function chkReissue(ByVal ChkRegid As String, ByVal InvId As String, ByVal reason As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_oracleConnStr As New ConnString
        Dim ErrMsg, chkBatch As OracleParameter
        Dim result As String = ""
        Try
            con = New OracleConnection(l_oracleConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()
            cmd = New OracleCommand("pm_inv_pkg.void_reissue_inv_chk", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_PM_INV_ID", OracleType.Number, 10).Value = InvId
            cmd.Parameters.Add("P_CHK_REG_ID", OracleType.Number, 10).Value = ChkRegid
            cmd.Parameters.Add("P_REASON", OracleType.VarChar, 80).Value = reason
            chkBatch = New OracleParameter("P_CHK_BAT_ID", OracleType.Number, 10)
            chkBatch.Direction = ParameterDirection.Output
            cmd.Parameters.Add(chkBatch)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            result = ErrMsg.Value.ToString + "|" + chkBatch.Value.ToString
        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
End Class
