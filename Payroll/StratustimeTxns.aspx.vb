'================================================================================================================================
' Purpose : To View and Resend the Stratus time Transactions

'   Who                 When            What
''  --------            -------         -------
''  Damodharan,         27-Oct-2016     Initial
''   Santhi
''
''  Balkis              01-May-2017     Added IgnorePaging property while export to excel.
''
''  Sowndarya,           02-May-2017     Added grp num column in grid. 
''  Damodharan                           Remove IgnorePaging Property, Use allowpaging=false and export excel, Set header text for report.
''
''  Balkis              21-Jun-2017     Added Pay Rate Effective date column
''
''  Saranya A           25-Mar-2020     Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Payroll_StratustimeTxns
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsStratustimeBatches.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If Page.IsPostBack = False Then
            rdpFrom.SelectedDate = DateTime.Now.ToString("MM-dd-yyyy")
            rdpTo.SelectedDate = DateTime.Now.ToString("MM-dd-yyyy")

        End If
    End Sub

    Protected Sub rgStratustimeBatches_DataBinding(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgStratustimeBatches.DataBinding
        For Each col As GridColumn In rgStratustimeBatches.MasterTableView.RenderColumns
            col.FilterControlWidth = Unit.Percentage(70)
        Next
    End Sub

    Protected Sub rgStratustimeBatches_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgStratustimeBatches.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim lnkResend As LinkButton = TryCast(e.Item.FindControl("lnkResend"), LinkButton)
            lnkResend.OnClientClick = String.Format("return lnkResend_OnClientClick(this,'{0}');", e.Item.ItemIndex)
        End If
    End Sub

    Protected Sub rgStratustimeBatches_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgStratustimeBatches.ItemCommand
        If e.CommandName = "Resend" Then
            Dim con As New OracleConnection
            Dim cmd As New OracleCommand
            Try
                Dim message As New OracleParameter
                con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()

                Dim query As String = " BEGIN " & _
                                            " UPDATE " & _
                                                " stratustime_txns " & _
                                         " SET " & _
                                                " status = DECODE(operation, 'INSERT', 'NEW', 'UPDATE', 'SUBMITTED') " & _
                                                " , sta_time_bch_id = NULL " & _
                                        " WHERE " & _
                                                " sta_time_txn_id = :P_STA_TIME_TXN_ID ; " & _
                                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                             " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := SQLERRM ; " & _
                                                " ROLLBACK ; " & _
                                        " END ; "

                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_STA_TIME_TXN_ID", OracleType.Number, 10).Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("sta_time_txn_id")
                message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                message.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(message)
                cmd.ExecuteNonQuery()

                message.Value = message.Value.ToString().Trim()

                If message.Value <> "SUCCESS" Then
                    ramStratustime.Alert(message.Value.ToString.Replace("""", "'"))
                Else
                    rgStratustimeBatches.Rebind()
                End If
            Catch ex As Exception
                ramStratustime.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        ElseIf e.CommandName = RadGrid.ExportToExcelCommandName Then
            rgStratustimeBatches.MasterTableView.AllowPaging = False
            rgStratustimeBatches.PageSize = rgStratustimeBatches.Items.Count + 1
            rgStratustimeBatches.ExportSettings.FileName = "Stratustime_Txn_report_" & New Random().Next
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender

        If rgStratustimeBatches.MasterTableView.GetColumn("sta_time_bch_id").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("sta_time_bch_id").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("batch_date").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("batch_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("status").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("status").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("grp_num").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("grp_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("name").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("operation").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("operation").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("first_name").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("first_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("last_name").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("last_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("title").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("title").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("employee_number").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("employee_number").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("empStatus").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("empStatus").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("hire_date").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("hire_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("term_date").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("term_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("address_1").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("address_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("address_2").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("address_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("city").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("city").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("state").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("state").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("zip").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("zip").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("salary_type").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("salary_type").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("pay_rate").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("pay_rate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("pay_rate_eff_date").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("pay_rate_eff_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("ssn").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("ssn").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("source").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("source").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("cost_center_code").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("cost_center_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("work_site_code").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("work_site_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("department_code").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("department_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("emp_pay_info_id").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("emp_pay_info_id").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("description").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("description").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgStratustimeBatches.MasterTableView.GetColumn("failed_reason").CurrentFilterValue = "" Then
            rgStratustimeBatches.MasterTableView.GetColumn("failed_reason").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
