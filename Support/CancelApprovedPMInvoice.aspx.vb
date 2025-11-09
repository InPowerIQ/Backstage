'==========================================================================================
'' Purpose : To Cancel the Approved Invoice
''
''   Who                        When                What  
'' ----------                -----------           -------
''  Yogeshkumar KG           03-Dec-2018           Initial
''  Yogeshkumar KG           26-Dec-2018           To show only the last generated Invoice
''  Suganya R                25-Mar-2020           Change the datatype of oracleparameter from 'varchar' into 'char' for OracleMigration 
''=========================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services

Partial Class Support_CancelApprovedPMInvoice
    Inherits System.Web.UI.Page
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If the session is timed out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbCancelInvoice.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rcbGroupWithHC.Focus()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function BindGroup(ByVal context As RadComboBoxContext) As RadComboBoxData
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
                    itemData.Attributes("GrpName") = dtRow("name").ToString()
                    itemData.Attributes("HCName") = dtRow("hc_name").ToString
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
    Public Shared Function BindInvoices(ByVal context As RadComboBoxContext) As RadComboBoxData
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

        If context("hcID").ToString <> "" Then

            query = " SELECT " &
                        " pi.pm_inv_id " &
                        " , TO_CHAR(pi.invoice_date, 'MM-DD-YYYY')  invoice_date " &
                        " , ROUND(pi.invoice_amount , 2)            invoice_amount " &
                        " , pi.invoicing_type " &
                        " , pi.status " &
                        " , cr.amount_chk " &
                        " , cr.chk_number " &
                   " FROM " &
                        " pm_invoices                            pi " &
                        " LEFT JOIN pm_invoice_check_register    picr ON ( pi.pm_inv_id = picr.pm_inv_id ) " &
                        " LEFT JOIN check_register               cr   ON ( picr.chk_reg_id = cr.chk_reg_id ) " &
                   " WHERE " &
                        " pi.hc_id = " & context("hcID").ToString &
                        " AND pi.status = 'APPROVED' " &
                        " AND pi.invoice_date = (  " &
                                 " SELECT " &
                                            " MAX(pm_inv.invoice_date) " &
                                 " FROM  " &
                                            " pm_invoices pm_inv " &
                                 " WHERE " &
                                            " pm_inv.hc_id = pi.hc_id " &
                                            " AND pm_inv.status = 'APPROVED' " &
                                            " ) " &
                    " ORDER BY " &
                         " pi.invoicing_type "


            Dim con As New OracleConnection(l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daSelectInv As New OracleDataAdapter(cmd)
            Dim dtSelectInv As New DataTable()
            Try
                con.Open()
                daSelectInv.Fill(dtSelectInv)
                For Each dtRow As DataRow In dtSelectInv.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("pm_inv_id").ToString()
                    itemData.Text = dtRow("pm_inv_id").ToString()
                    itemData.Attributes("InvDate") = dtRow("invoice_date").ToString()
                    itemData.Attributes("InvStatus") = dtRow("status").ToString()
                    itemData.Attributes("InvType") = dtRow("invoicing_type").ToString()
                    itemData.Attributes("InvAmount") = String.Format("{0:n2}", dtRow("invoice_amount"))
                    itemData.Attributes("ChkAmount") = String.Format("{0:n2}", dtRow("amount_chk"))
                    itemData.Attributes("ChkNo") = dtRow("chk_number").ToString()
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
                dtSelectInv.Dispose()
                daSelectInv.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    'Private Sub rbHiddenButton_Click(sender As Object, e As EventArgs) Handles rbHiddenButton.Click
    '    Dim con As New OracleConnection
    '    Dim cmd As New OracleCommand
    '    Dim l_oracleConnStr As New ConnString
    '    Dim ErrMsg As OracleParameter
    '    Try
    '        con = New OracleConnection(l_oracleConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
    '        con.Open()
    '        cmd = New OracleCommand("pm_inv_pkg.cancel_invoice", con)
    '        cmd.CommandType = CommandType.StoredProcedure
    '        cmd.Parameters.Add("P_PM_INV_ID", OracleType.Number, 10).Value = rcbInvoiceName.SelectedValue
    '        cmd.Parameters.Add("P_REASON", OracleType.VarChar, 80).Value = rtbReason.Text.TrimStart.ToString()
    '        ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 250)
    '        ErrMsg.Direction = ParameterDirection.Output
    '        cmd.Parameters.Add(ErrMsg)
    '        cmd.ExecuteNonQuery()

    '        If ErrMsg.Value = "SUCCESS" Then
    '            ramCancelInvoice.Alert("Invoice cancelled successfully.")
    '            rcbGroupWithHC.Text = String.Empty
    '            rcbGroupWithHC.SelectedValue = String.Empty
    '            rcbGroupWithHC.Items.Clear()
    '            rcbHealthCenter.Text = String.Empty
    '            rcbHealthCenter.SelectedValue = String.Empty
    '            rcbHealthCenter.Items.Clear()
    '            rcbInvoiceName.Text = String.Empty
    '            rcbInvoiceName.SelectedValue = String.Empty
    '            rcbInvoiceName.Items.Clear()
    '            rtbInvAmt.Text = ""
    '            rtbChkAmt.Text = ""
    '            rtbChkNo.Text = ""
    '            rtbReason.Text = ""
    '        Else
    '            MsgBox(ErrMsg.Value.ToString.Replace("""", "'"))
    '            ''ClientScript.RegisterClientScriptBlock(Me, GetType(Page), javascript: alert(ErrMsg.Value.ToString.Replace("""", "'")) )
    '            ''ClientScript.RegisterClientScriptBlock(Me.GetType(), "", ErrMsg.Value.ToString.Replace("""", "'"))
    '            '' ClientScript.RegisterClientScriptBlock(Me.GetType(), "", ErrMsg.Value.ToString.Replace("""", "'"))
    '            'ramCancelInvoice.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
    '        End If

    '    Catch ex As Exception
    '        'ramCancelInvoice.Alert(ex.Message.ToString.Replace("""", "'"))
    '        ClientScript.RegisterClientScriptBlock(Me.GetType(), "", ex.Message.ToString.Replace("""", "'"))
    '    Finally
    '        cmd.Dispose()
    '        con.Close()
    '    End Try
    'End Sub

    Private Sub rbCancelInvoice_Click(sender As Object, e As EventArgs) Handles rbCancelInvoice.Click
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_oracleConnStr As New ConnString
        Dim ErrMsg As OracleParameter
        Try
            con = New OracleConnection(l_oracleConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            con.Open()
            cmd = New OracleCommand("pm_inv_pkg.cancel_invoice", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_PM_INV_ID", OracleType.Number, 10).Value = rcbInvoiceName.SelectedValue
            cmd.Parameters.Add("P_REASON", OracleType.VarChar, 80).Value = rtbReason.Text.TrimStart.ToString()
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                ramCancelInvoice.Alert("Invoice cancelled successfully.")
                rcbGroupWithHC.Text = String.Empty
                rcbGroupWithHC.SelectedValue = String.Empty
                rcbGroupWithHC.Items.Clear()
                rcbHealthCenter.Text = String.Empty
                rcbHealthCenter.SelectedValue = String.Empty
                rcbHealthCenter.Items.Clear()
                rcbInvoiceName.Text = String.Empty
                rcbInvoiceName.SelectedValue = String.Empty
                rcbInvoiceName.Items.Clear()
                rtbInvAmt.Text = ""
                rtbChkAmt.Text = ""
                rtbChkNo.Text = ""
                rtbReason.Text = ""
            Else
                ramCancelInvoice.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            ramCancelInvoice.Alert(ex.Message.ToString.Replace("""", "'"))

        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
End Class
