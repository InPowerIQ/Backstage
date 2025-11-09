'=====================================================================
'' Purpose : Generate IRS Error Query
''
''   Who                         When              Purpose
'' ---------                 -----------       ---------------
'' Dhamu                3-May-2016        Initial 
''
'' Dhamu                26-Apr-2017     Fixed Issue in substring 
'====================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports ClosedXML.Excel
Imports System.IO

Partial Class ACA_ACAIRSErrorQuery
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsIRSErr.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsYear.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
      
    End Sub

    Protected Sub rgIRSErr_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgIRSErr.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgIRSErr.AllowFilteringByColumn = True
            ClearFilter(rgIRSErr)
            rgIRSErr.Rebind()
            TryCast(rgIRSErr.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgIRSErr.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgIRSErr.AllowFilteringByColumn = False
            rgIRSErr.Rebind()
            TryCast(rgIRSErr.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgIRSErr.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgIRSErr)
        End If
    End Sub

    Protected Sub rgIRSErr_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgIRSErr.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim lnkDescription As LinkButton = DirectCast(item.FindControl("lnkDescription"), LinkButton)
            lnkDescription.ForeColor = Drawing.Color.Blue
            lnkDescription.ToolTip = lnkDescription.Text
            lnkDescription.Attributes.Add("onClick", "LinkOnClick('" + lnkDescription.Text.ToString.Replace("'", "*") + "', '" + e.Item.ItemIndex.ToString + "'); return false;")
            If lnkDescription.Text.Length >= 47 Then
                lnkDescription.Text = lnkDescription.Text.Substring(0, 47) + "..."
            Else
                lnkDescription.Text = lnkDescription.Text
            End If

        End If
    End Sub

    Protected Sub rgIRSErr_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgIRSErr.PreRender
        If rgIRSErr.MasterTableView.Items.Count <> 0 And rgIRSErr.MasterTableView.IsItemInserted <> True Then
            If rgIRSErr.SelectedIndexes.Count = 0 Then
                rgIRSErr.SelectedIndexes.Add(0)
                rgIRSErr.MasterTableView.Items(0).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgIRSErr.AllowFilteringByColumn Then
                TryCast(rgIRSErr.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgIRSErr.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgIRSErr.AllowFilteringByColumn Then
                TryCast(rgIRSErr.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgIRSErr.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgIRSErr.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rcbYear_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbYear.SelectedIndexChanged
        rgIRSErr.Rebind()
    End Sub

    Protected Sub ClearFilter(ByVal filtergrid As RadGrid)
        For Each FltrCoulmn As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf FltrCoulmn Is GridBoundColumn Then
                Dim Coulmn As GridBoundColumn = TryCast(FltrCoulmn, GridBoundColumn)
                Coulmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    Protected Sub imgExpExcel_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daIRSQuery As New OracleDataAdapter
        Dim dtIRSQuery As New DataTable
        Dim Query As String

        Try
            con = New OracleConnection(l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            con.Open()

            Query = String.Format("SELECT " & _
                                                       " '1094B' form_type " & _
                                                       " , grp.grp_num " & _
                                                       " , grp.name      grp_name " & _
                                                       " , ari.employer_name " & _
                                                       " , ari.ein " & _
                                                       " , '' emp_name " & _
                                                       " , '' emp_ssn " & _
                                              " , aiec.error_code " & _
                                              " , aiec.description " & _
                                             " FROM " & _
                                                   "     aca_1094b aca_94b " & _
                                                     "  JOIN aca_reporting_info      ari ON (ari.aca_rep_info_id = aca_94b.aca_rep_info_id) " & _
                                                       "         JOIN groups                       grp ON (grp.grp_id = ari.grp_id) " & _
                                             " 	JOIN aca_irs_return_errors	aire	 ON (aire.aca_1094b_id = aca_94b.aca_1094b_id ) " & _
                                             " 	JOIN aca_irs_error_codes	aiec	ON (aiec.aca_irs_err_code_id = aire.aca_irs_err_code_id) " & _
                                             " WHERE " & _
                                               "         aca_94b.status = 'IRS_ERROR' " & _
                                                 "       AND aca_94b.aca_rep_year_id = " & rcbYear.SelectedValue & _
                                             " UNION " & _
                                             " SELECT  " & _
                                                       " '1094C' form_type " & _
                                                       " , grp.grp_num " & _
                                                       " , grp.name      grp_name " & _
                                                       " , ari.employer_name " & _
                                                      "  , ari.ein " & _
                                                       " , '' emp_name " & _
                                                       " , '' emp_ssn    " & _
                                              " , aiec.error_code " & _
                                              " , aiec.description " & _
                                             " FROM " & _
                                                      "  aca_1094c_part1_2 aca_94c " & _
                                                      " JOIN aca_reporting_info      ari ON (ari.aca_rep_info_id = aca_94c.aca_rep_info_id) " & _
                                                         "       JOIN groups                       grp ON (grp.grp_id = ari.grp_id) " & _
                                              " JOIN aca_irs_return_errors	aire	 ON (aire.ACA_1094C_PART1_2_ID = aca_94c.ACA_1094C_PART1_2_ID ) " & _
                                              " JOIN aca_irs_error_codes	aiec	ON (aiec.aca_irs_err_code_id = aire.aca_irs_err_code_id) " & _
                                             " WHERE " & _
                                                       " aca_94c.status = 'IRS_ERROR' " & _
                                                      "  AND aca_94c.aca_rep_year_id = " & rcbYear.SelectedValue & _
                                             " UNION " & _
                                             " SELECT  " & _
                                                       " '1095B' form_type " & _
                                                      "  , grp.grp_num " & _
                                                       " , grp.name      grp_name " & _
                                                      "  , ari.employer_name " & _
                                                      "  , ari.ein " & _
                                                      "  , aca_95b.RESP_IND_LAST_NAME || ', ' || aca_95b.RESP_IND_FIRST_NAME || NVL2(aca_95b.resp_ind_middle_initial, ' ' || aca_95b.resp_ind_middle_initial, NULL)       emp_name " & _
                                                      "  , aca_95b.resp_ind_ssn       emp_ssn " & _
                                              " , aiec.error_code " & _
                                              " , aiec.description " & _
                                             " FROM " & _
                                                       " aca_1095b_part1_2_3         aca_95b " & _
                                                      " JOIN aca_reporting_info      ari ON (ari.aca_rep_info_id = aca_95b.aca_rep_info_id) " & _
                                                              "  JOIN groups                       grp ON (grp.grp_id = ari.grp_id) " & _
                                             " JOIN aca_irs_return_errors	aire	 ON (aire.ACA_1095B_PART_1_2_3_ID = aca_95b.ACA_1095B_PART_1_2_3_ID ) " & _
                                              " JOIN aca_irs_error_codes	aiec	ON (aiec.aca_irs_err_code_id = aire.aca_irs_err_code_id) " & _
                                             " WHERE " & _
                                                       " aca_95b.status = 'IRS_ERROR' " & _
                                                       " AND aca_95b.aca_rep_year_id =  " & rcbYear.SelectedValue & _
                                             " UNION " & _
                                             " SELECT  " & _
                                                       " '1095C' form_type " & _
                                                      "  , grp.grp_num " & _
                                                      "  , grp.name      grp_name " & _
                                                      "  , ari.employer_name " & _
                                                       " , ari.ein " & _
                                                      "  , aca_95c.employee_last_name || ', ' || aca_95c.employee_first_name || NVL2(aca_95c.employee_middle_initial, ' ' || aca_95c.employee_middle_initial, NULL)  emp_name " & _
                                                      "  , aca_95c.emp_ssn             emp_ssn " & _
                                              " , aiec.error_code " & _
                                              " , aiec.description " & _
                                             " FROM " & _
                                                      "  aca_1095c_part1 aca_95c " & _
                                                      " JOIN aca_reporting_info      ari ON (ari.aca_rep_info_id = aca_95c.aca_rep_info_id) " & _
                                                             "   JOIN groups                       grp ON (grp.grp_id = ari.grp_id) " & _
                                             " JOIN aca_irs_return_errors	aire	 ON (aire.ACA_1095C_PART1_ID = aca_95c.ACA_1095C_PART1_ID ) " & _
                                              " JOIN aca_irs_error_codes	aiec	ON (aiec.aca_irs_err_code_id = aire.aca_irs_err_code_id) " & _
                                             " WHERE " & _
                                                      "  aca_95c.status = 'IRS_ERROR' " & _
                                                      "  AND aca_95c.aca_rep_year_id = " & rcbYear.SelectedValue)
            cmd = New OracleCommand(Query, con)
            daIRSQuery.SelectCommand = cmd
            daIRSQuery.Fill(dtIRSQuery)

            dtIRSQuery.Columns("form_type").ColumnName = "Form"
            dtIRSQuery.Columns("grp_num").ColumnName = "Group Num"
            dtIRSQuery.Columns("grp_name").ColumnName = "Group Name"
            dtIRSQuery.Columns("employer_name").ColumnName = "Employer Name"
            dtIRSQuery.Columns("ein").ColumnName = "EIN"
            dtIRSQuery.Columns("emp_name").ColumnName = "Employee Name"
            dtIRSQuery.Columns("emp_ssn").ColumnName = "Employee SSN"
            dtIRSQuery.Columns("error_code").ColumnName = "Error Code"
            dtIRSQuery.Columns("description").ColumnName = "Description"

            Dim wb As New XLWorkbook
            wb.Worksheets.Add("ACA IRS Error Query")
            wb.Worksheets.Worksheet("ACA IRS Error Query").Cell(3, 1).InsertTable(dtIRSQuery)
            Response.Clear()
            Response.Buffer = True
            Response.Charset = ""
            Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
            Response.AddHeader("content-disposition", "attachment;filename=ACA_IRS_Error_Query.xlsx")
            Using MyMemoryStream As New MemoryStream()
                wb.SaveAs(MyMemoryStream)
                MyMemoryStream.WriteTo(Response.OutputStream)
                Response.Flush()
                Response.End()
            End Using

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            dtIRSQuery.Clear()
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

End Class
