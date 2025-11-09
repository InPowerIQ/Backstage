'=====================================================================================
'' Purpose : To generate Invoice for that selected period

''   Who                    When                What  
'' ----------            -----------           -------
'' Vigneshwari            20- May-2015           Initial
'' 
'' Vigneshwari            24- Aug-2015           Set focus for Group dropdown,restrict default submit in chrome browser
''
'' Vigneshwari            19-Sep-2015            Changes for tab key selection
''
'' Prasanna               09-Oct-2015            Added Page_Unload Event  
''
'' Vigneshwari            07-Dec-2015            Removed hc.display_flag = 'Y' in sdsHealthCenter
'' 
'' Prasanna               06-Jan-2016           Initial shows 3 months to 10 months and getting last ten months method changed.
''
'' Vijaya Vaishnavi.J.M   13-Sep-2016           Add StyleSheet
''
'' Jaiyanthi              22-Sep-2016           Changed the size of the P_MESSAGE
''
'' Sangeetha.M            06-Sep-2018           Changed the dropdownwidth of rcbGroup and filter in GetGroups function
''
'' Yogeshkumar KG         25-Sep-2019           Changed the Invoice Month dropdown to populate Invoice Month from Jan'15 to current Month.
''-----------------------------------------------------------------------------------------------------------------------------------------

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data

Partial Class PM_GenerateInvoice
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim Msg As OracleParameter
    Dim l_Year, l_Month As String
    Dim dsResult As New DataSet("DataResult")
    Dim dtResult As New DataTable("TableResult")
    Dim drResult As DataRow
    Dim Caption As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsHealthCenter.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        ' Dim l_lastYear As Date = DateAndTime.Now().AddYears(-3)
        ' Dim l_CurrentYear As String = DateAndTime.Now().Year.ToString()

        ' Dim l_lastMonth As Date = DateAndTime.Now().AddMonths(-2)
        Dim l_item As RadComboBoxItem
        Dim l_startOfMonth, l_endOfMonth, l_tempDate As Date

        If rcbMonth.Items.Count = 0 Then
            '' Added by Prasanna on 06-Jan-2016 - Begin
            ''For loop changed by Yogeshkumar KG (25-Sep-2019) to populate Invoice Month from Jan'15 to current month as per Sri request.
            For Month As Integer = 0 To Integer.MinValue Step -1
                l_tempDate = DateAndTime.Now.AddMonths(Month)

                If l_tempDate.Month < 10 Then
                    l_item = New RadComboBoxItem(l_tempDate.Year & " - " & "0" & l_tempDate.Month, l_tempDate.Year & "-" & "0" & l_tempDate.Month)
                Else
                    l_item = New RadComboBoxItem(l_tempDate.Year & " - " & l_tempDate.Month, l_tempDate.Year & "-" & l_tempDate.Month)
                End If

                l_tempDate = l_tempDate.AddMonths(-1)
                l_startOfMonth = New Date(l_tempDate.Year, l_tempDate.Month, 1)
                l_endOfMonth = l_startOfMonth.AddMonths(1).AddDays(-1)

                l_item.Attributes.Add("FromDate", Format(l_startOfMonth, "MM-dd-yyyy"))
                l_item.Attributes.Add("ToDate", Format(l_endOfMonth, "MM-dd-yyyy"))
                rcbMonth.Items.Add(l_item)
                ''Added by Yogeshkumar KG on 25-Sep-2019
                If l_tempDate.Year = "2014" And l_tempDate.Month = "12" Then
                    Exit For
                End If
            Next
        End If

        If rcbMonth.SelectedValue <> "" Then

            l_Year = rcbMonth.SelectedValue.Split("-")(0)
            l_Month = rcbMonth.SelectedValue.Split("-")(1)
        End If

        If Not Page.IsPostBack Then

            If rcbMonth.Items.Count <> 0 Then
                rcbMonth.Items(0).Selected = True
                lblTransFromDate.Text = rcbMonth.Items(0).Attributes("FromDate")
                lblTransToDate.Text = rcbMonth.Items(0).Attributes("ToDate")

            End If
            rbGenerateInvoice.UseSubmitBehavior = False

        End If

        rwError.VisibleOnPageLoad = False
        dtResult.Columns.Add(New DataColumn("Result"))


    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_ConnStr As New ConnString

        If context("matchStr").ToString.Contains("-") Then
            matchStr = context("matchStr").ToString.Split(" - ")(0) & "%"
        Else
            matchStr = context("matchStr").ToString.ToUpper & "%"
        End If


        EnterKeyCond = String.Format(" ( g.grp_num like '%{0}%' OR g.name LIKE '%{0}%' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                            " g.grp_num || ' (' || g.name || ') '  grpName " & _
                            " , g.grp_id " & _
                             " , g.grp_num " & _
                              " , g.name " & _
                              " , g.amd_office_key " & _
                " FROM " & _
                            " groups g " & _
                " WHERE " & _
                            EnterKeyCond &
                           "AND g.school_flag='Y'" & _
                              " AND EXISTS " & _
                                    " (" & _
                                       " SELECT " & _
                                              "1 " & _
                                       " FROM " & _
                                               "group_amd_billing_info gabi " & _
                                       " WHERE " & _
                                               "gabi.grp_id = g.grp_id " & _
                                     ")" & _
                  " ORDER BY " & _
                            " g.grp_num "


            Dim con As New OracleConnection
            con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)

                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = String.Format("{0} - {1} ", dtRow("grp_num").ToString(), dtRow("name").ToString())

                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                    itemData.Attributes("grpName") = dtRow("grpName").ToString()

                    itemData.Attributes("amdofficekey") = dtRow("amd_office_key").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub rcbGroup_SelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)


        sdsHealthCenter.SelectCommand = " SELECT " & _
                                              " hc.hc_name  " & _
                                              " , hc.hc_id" & _
                                        " FROM " & _
                                             " health_centers  hc" & _
                                        " WHERE " & _
                                              " hc.grp_id= " & If(rcbGroup.SelectedValue = "", "0", rcbGroup.SelectedValue) &
                                        " ORDER BY " & _
                                              " hc.hc_name"


        rcbHealthCenter.Items.Clear()
        rcbHealthCenter.ClearSelection()
        rcbHealthCenter.Items.Add(New RadComboBoxItem("All Health Centers", ""))
        rcbHealthCenter.DataBind()
        rcbHealthCenter.Items(0).Selected = True
        lblTransFromDate.Text = rcbMonth.SelectedItem.Attributes("FromDate")
        lblTransToDate.Text = rcbMonth.SelectedItem.Attributes("ToDate")
        rcbGroup.Focus()
    End Sub

    Protected Sub rbGenerateInvoice_Click(sender As Object, e As System.EventArgs) Handles rbGenerateInvoice.Click

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand


        lblTransFromDate.Text = rcbMonth.SelectedItem.Attributes("FromDate")
        lblTransToDate.Text = rcbMonth.SelectedItem.Attributes("ToDate")
        Try
            con.Open()
            cmd = New OracleCommand("PM_INV_PKG.CREATE_PM_INVOICE", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            If rcbHealthCenter.SelectedValue <> "" Then
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = DBNull.Value
                cmd.Parameters.Add("P_HC_ID", OracleType.Number, 10).Value = rcbHealthCenter.SelectedValue
            ElseIf rcbGroup.SelectedValue <> "" Then
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = rcbGroup.SelectedValue
                cmd.Parameters.Add("P_HC_ID", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = DBNull.Value
                cmd.Parameters.Add("P_HC_ID", OracleType.Number, 10).Value = DBNull.Value
            End If



            cmd.Parameters.Add("P_PERIOD_YEAR", OracleType.Number, 4).Value = l_Year
            cmd.Parameters.Add("P_PERIOD_MONTH", OracleType.Number, 2).Value = l_Month
            Msg = New OracleParameter("P_MESSAGE", OracleType.Clob)   ''Changed size of the P_MESSAGE - 09-22-2016 Jaiyanthi 
            Msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Msg)
            cmd.ExecuteNonQuery()

            Dim measssageClob As String = TryCast(Msg.Value, OracleLob).Value()

            rwError.VisibleOnPageLoad = True
            rwError.Visible = True
            rwError.Enabled = True

            drResult = dtResult.NewRow()
            drResult("Result") = measssageClob.Replace(Chr(10), "<br/>")

            dtResult.Rows.Add(drResult)

            rgResult.DataSource = dtResult
            rgResult.Rebind()



        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
            cmd.Dispose()
            con.Close()
        Finally
            If con.State = ConnectionState.Open Then
                con.Close()
                cmd.Dispose()
            End If
        End Try


    End Sub

    Protected Sub rbPrint_Click(sender As Object, e As System.EventArgs) Handles rbPrint.Click
        rgResult.MasterTableView.ExportToPdf()

    End Sub

    Protected Sub rgResult_PdfExporting(sender As Object, e As Telerik.Web.UI.GridPdfExportingArgs) Handles rgResult.PdfExporting
        Dim l_HealthCenter As String
        Dim l_Group As String
        Dim l_dateTime As String = Format(DateAndTime.Now, "MM-dd-yyyy hh:mm tt")
        If rcbHealthCenter.SelectedValue <> "" Then
            l_HealthCenter = rcbHealthCenter.Text
        Else

            l_HealthCenter = "All Health Centers"
        End If

        If rcbGroup.SelectedValue <> "" Then
            l_Group = rcbGroup.Text
        Else

            l_Group = "All Groups"
        End If


        Caption = "<div align='left' style='font-size:12pt'><b> Invoice Month : </b> " + rcbMonth.SelectedValue + "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; <b> Transaction Date : From : </b>" + lblTransFromDate.Text + " <b> To: </b>" + lblTransToDate.Text + "&nbsp;&nbsp;&nbsp;&nbsp; <b> Reported Time: </b> " + l_dateTime + "</div>" & _
                    " <div align='left' style='font-size:12pt'><b> Group : </b> " + l_Group + "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; <b> Health Center : </b> " + l_HealthCenter + "</div>"
        e.RawHTML = Caption + e.RawHTML
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class