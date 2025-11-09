'=====================================================================================
'' Purpose : To view the Unmatched ERAs
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Santhi               20-Nov-2015           Initial
''
''  Santhi               04-Dec-2015           changed parameter name PayeeID to PayeeName while clicking the PreviewERA button
''
''  Santhi               14-Apr-2016           Add a new button called 'Mark as Matched' for changing the ERA status.
''
''  Santhi               15-Apr-2016           Added a new column called 'School'
''
''  Vijaya Vaishnavi     14-Sep-2016           Added StyleSheet
''
''  Balkis               28-Apr-2017           Added footer to show total amount.
''
'' Miranda,Mohana        07-Apr-2020           Changed to Char datatype for the output oracle parameter for cloud migration
''
''  Divyaeswari R        17-Feb-2021           UnmatchedERA report Calling path via ReportsWS webservice.
'=====================================================================================

Imports Telerik.Reporting
Imports Telerik.ReportViewer.WebForms
Imports System.IO
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class PM_UnmatchedERA
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim ReportsWSObj As New ReportsWS.wsTelerikReport
    Dim wsBackstage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsUnmatchedERA.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))

        If Not Page.IsPostBack Then
            rgUnmatchedERA.DataSource = String.Empty
            rdpFromDate.Focus()
        End If
    End Sub

    Protected Sub rgUnmatchedERA_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgUnmatchedERA.ItemCommand
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            Dim cmdItem As GridCommandItem = DirectCast(rgUnmatchedERA.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.CommandName = "ShowFilter" Then
                rgUnmatchedERA.AllowFilteringByColumn = True
                ClearFilterExpression(rgUnmatchedERA)
                BindERAClaims()
                TryCast(rgUnmatchedERA.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
                TryCast(rgUnmatchedERA.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf e.CommandName = "RemoveFilter" Then
                rgUnmatchedERA.AllowFilteringByColumn = False
                BindERAClaims()
                TryCast(rgUnmatchedERA.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
                TryCast(rgUnmatchedERA.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            ElseIf e.CommandName = "ClearFilter" Then
                ClearFilterExpression(rgUnmatchedERA)
                rgUnmatchedERA.AllowFilteringByColumn = True
                BindERAClaims()
            ElseIf e.CommandName = "RebindGrid" Or e.CommandName = "Filter" Then
                BindERAClaims()
            End If
        End If

        If e.CommandName = "MarkAsMatched" Then
            Dim ERA_ID As String = rgUnmatchedERA.MasterTableView.DataKeyValues(e.Item.ItemIndex)("ERAID")
            If ERA_ID <> "" Then
                Dim con As New OracleConnection
                Dim cmd As New OracleCommand
                Dim message As New OracleParameter
                Try
                    con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
                    con.Open()
                    Dim query As String = "BEGIN " & _
                                                " UPDATE " & _
                                                        " edi_eras " & _
                                                " SET " & _
                                                        " status = 'MATCHED' " & _
                                                        " , grp_id = :P_GRP_ID" & _
                                                " WHERE " & _
                                                        " edi_era_id = :P_ERA_ID ;" & _
                                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                           " EXCEPTION " & _
                                                " WHEN OTHERS THEN " & _
                                                    " :P_MESSAGE := 'ERROR IN UPDATING : ' || SQLERRM ;" & _
                                            " END ; "
                    cmd = New OracleCommand(query, con)
                    cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = hfGrpID.Value
                    cmd.Parameters.Add("P_ERA_ID", OracleType.Number).Value = ERA_ID
                    message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                    message.Direction = Data.ParameterDirection.Output
                    cmd.Parameters.Add(message)
                    cmd.ExecuteNonQuery()
                    message.Value = message.Value.ToString().Trim()
                    If message.Value = "SUCCESS" Then
                        hfGrpID.Value = ""
                        BindERAClaims()
                    Else
                        RadAjaxManager.GetCurrent(Me).Alert(message.ToString.Replace("""", "'"))
                    End If

                Catch ex As Exception
                    RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
                    cmd.Dispose()
                    con.Close()
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try
            End If

        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each UnmatchedERACol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf UnmatchedERACol Is GridBoundColumn Then
                Dim UnmatchedERATemp As GridBoundColumn = TryCast(UnmatchedERACol, GridBoundColumn)
                UnmatchedERATemp.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgUnmatchedERA_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgUnmatchedERA.ItemDataBound
        If TypeOf e.Item Is GridGroupHeaderItem Then
            Dim GrpHdrItem As GridGroupHeaderItem = TryCast(e.Item, GridGroupHeaderItem)
            Dim lnkPreview As LinkButton = TryCast(GrpHdrItem.FindControl("lnkPreview"), LinkButton)
            lnkPreview.OnClientClick = String.Format("return btnPreview_OnClientClick(this,{0},{1})", e.Item.DataItem("PayeeID"), e.Item.DataItem("PayeeName"))
            lnkPreview.Attributes.Add("PayeeID", e.Item.DataItem("PayeeID"))
            lnkPreview.Attributes.Add("PayeeName", e.Item.DataItem("PayeeName"))
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim item As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rbMatched As RadButton = TryCast(item.FindControl("rbMatched"), RadButton)
            Dim GrpID As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("GrpID").ToString
            rbMatched.Attributes.Add("Index", e.Item.ItemIndex)
            If GrpID <> "" Then
                Dim rcbGroup As RadComboBox = TryCast(item.FindControl("rcbGroup"), RadComboBox)
                Dim lblSchool As Label = TryCast(item.FindControl("lblSchool"), Label)
                rcbGroup.Visible = False
                lblSchool.Visible = True
            End If
        End If
    End Sub

    Protected Sub rgUnmatchedERA_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgUnmatchedERA.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgUnmatchedERA.AllowFilteringByColumn Then
                TryCast(rgUnmatchedERA.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgUnmatchedERA.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgUnmatchedERA.AllowFilteringByColumn Then
                TryCast(rgUnmatchedERA.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgUnmatchedERA.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgUnmatchedERA.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rbGetERA_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetERA.Click
        BindERAClaims()
    End Sub

    Protected Sub BindERAClaims()
        Dim from_date As String = Format(rdpFromDate.SelectedDate, "dd-MMM-yyyy")
        Dim to_date As String = Format(rdpToDate.SelectedDate, "dd-MMM-yyyy")
        sdsUnmatchedERA.SelectCommand = " SELECT " & _
                                                " ee.edi_era_id            ERAID " & _
                                                " , ee.pm_rec_id           PMRecID " & _
                                                " , ee.check_date          ERADate " & _
                                                " , ee.payer_id            PayerID " & _
                                                " , ee.payer_name          PayerName " & _
                                                " , ee.payee_id            PayeeID " & _
                                                " , ee.payee_name          PayeeName " & _
                                                " , ee.total_payment_amt   Amount " & _
                                                " , ee.check_number        CheckNum " & _
                                                " , ee.grp_id              GrpID " & _
                                                " , g.name                 Name " & _
                                        " FROM " & _
                                                " edi_eras      ee " & _
                                                " LEFT JOIN groups   g   ON(g.grp_id=ee.grp_id) " & _
                                        " WHERE " & _
                                                " ee.status = 'UNMATCHED' " & _
                                                " AND TRUNC(ee.check_date) BETWEEN '" & from_date & "' AND '" & to_date & "'"
        rgUnmatchedERA.DataSourceID = sdsUnmatchedERA.ID
        rgUnmatchedERA.Rebind()
    End Sub

    ''Added by Divyaeswari R on 17-Feb-2021 for changing Report calling path via ReportsWS webservice.
    Protected Sub lnkPreview_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)

        Dim paramList As String = ""
        Dim PayeeName As String = sender.Attributes("PayeeName")
        Dim OutFileName As String = ""

        For Each item As GridDataItem In rgUnmatchedERA.MasterTableView.Items
            If PayeeName = item.GetDataKeyValue("PayeeName") Then
                If paramList = "" Then
                    paramList = "+P_EDI_ERA_ID=" & item.GetDataKeyValue("ERAID")
                Else
                    paramList = paramList & "~" & "+P_EDI_ERA_ID=" & item.GetDataKeyValue("ERAID")
                End If
            End If
        Next

        paramList = "|" + paramList

        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "UnmatchedERA", paramList, "pdf")
        If OutFileName.Split("|")(0) = "SUCCESS" Then
            wsBackStage.ShowBlobDirFile(OutFileName.Split("|")(1))
        Else
            RadAjaxManager.GetCurrent(Me.Page).Alert(OutFileName.Split("|")(1))
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgUnmatchedERA.MasterTableView.GetColumn("ERADate").CurrentFilterValue = "" Then
            rgUnmatchedERA.MasterTableView.GetColumn("ERADate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgUnmatchedERA.MasterTableView.GetColumn("PayerID").CurrentFilterValue = "" Then
            rgUnmatchedERA.MasterTableView.GetColumn("PayerID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgUnmatchedERA.MasterTableView.GetColumn("PayerName").CurrentFilterValue = "" Then
            rgUnmatchedERA.MasterTableView.GetColumn("PayerName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgUnmatchedERA.MasterTableView.GetColumn("PayeeName").CurrentFilterValue = "" Then
            rgUnmatchedERA.MasterTableView.GetColumn("PayeeName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgUnmatchedERA.MasterTableView.GetColumn("Amount").CurrentFilterValue = "" Then
            rgUnmatchedERA.MasterTableView.GetColumn("Amount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgUnmatchedERA.MasterTableView.GetColumn("CheckNum").CurrentFilterValue = "" Then
            rgUnmatchedERA.MasterTableView.GetColumn("CheckNum").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgUnmatchedERA.MasterTableView.GetColumn("Name").CurrentFilterValue = "" Then
            rgUnmatchedERA.MasterTableView.GetColumn("Name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
