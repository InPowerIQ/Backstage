'==========================================================================
'' Purpose: To do Request Forward the Unknown Receipts
'' Who                    When               What
''-----                 ---------          ----------
''Santhi                10-May-2016         Initial
''
''Santhi                16-Jun-2016         Make Carrier Name column as Optional.
''
''=========================================================================================
Imports Telerik.Web.UI
Imports System.IO
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services

Partial Class PM_ForwdUnknownPymt
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsUnkonwnReceipts.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))

        If Not Page.IsPostBack Then
            rgUnknownReceipts.DataSource = String.Empty
            rcbReceGroup.Focus()
        End If
    End Sub

    Protected Sub rgUnknownReceipts_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgUnknownReceipts.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgUnknownReceipts.AllowFilteringByColumn = True
            TryCast(rgUnknownReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgUnknownReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            BindUnknownReceipts()

        ElseIf e.CommandName = "RemoveFilter" Then
            rgUnknownReceipts.AllowFilteringByColumn = False
            ClearFilter(rgUnknownReceipts)
            TryCast(rgUnknownReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgUnknownReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            BindUnknownReceipts()

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgUnknownReceipts)
            BindUnknownReceipts()

        ElseIf e.CommandName = "RebindGrid" Or e.CommandName = "Filter" Or e.CommandName = "Sort" Then
            BindUnknownReceipts()
        End If
    End Sub

    Protected Sub ClearFilter(ByVal filtergrid As RadGrid)
        For Each Col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Col Is GridBoundColumn Then
                Dim column As GridBoundColumn = TryCast(Col, GridBoundColumn)
                column.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgUnknownReceipts_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgUnknownReceipts.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim imgBtnAttach As ImageButton = TryCast(e.Item.FindControl("imgbtnAttach"), ImageButton)
            imgBtnAttach.OnClientClick = String.Format("return imgbtnAttach_OnClientClick(this, '{0}',{1});", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pm_rec_id"), e.Item.ItemIndex)
        End If
    End Sub

    Protected Sub rgUnknownReceipts_PreRender(sender As Object, e As System.EventArgs) Handles rgUnknownReceipts.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgUnknownReceipts.AllowFilteringByColumn Then
                TryCast(rgUnknownReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgUnknownReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

            ElseIf Not rgUnknownReceipts.AllowFilteringByColumn Then
                TryCast(rgUnknownReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgUnknownReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgUnknownReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClrFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgUnknownReceipts.MasterTableView.GetColumn("grp_name").CurrentFilterValue = "" Then
            rgUnknownReceipts.MasterTableView.GetColumn("grp_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnknownReceipts.MasterTableView.GetColumn("ins_carr_name").CurrentFilterValue = "" Then
            rgUnknownReceipts.MasterTableView.GetColumn("ins_carr_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnknownReceipts.MasterTableView.GetColumn("amount").CurrentFilterValue = "" Then
            rgUnknownReceipts.MasterTableView.GetColumn("amount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgUnknownReceipts.MasterTableView.GetColumn("document_num").CurrentFilterValue = "" Then
            rgUnknownReceipts.MasterTableView.GetColumn("document_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnknownReceipts.MasterTableView.GetColumn("grp_name").CurrentFilterValue = "" Then
            rgUnknownReceipts.MasterTableView.GetColumn("grp_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnknownReceipts.MasterTableView.GetColumn("billing_memo").CurrentFilterValue = "" Then
            rgUnknownReceipts.MasterTableView.GetColumn("billing_memo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnknownReceipts.MasterTableView.GetColumn("grp_num").CurrentFilterValue = "" Then
            rgUnknownReceipts.MasterTableView.GetColumn("grp_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnknownReceipts.MasterTableView.GetColumn("ins_carr_address_1").CurrentFilterValue = "" Then
            rgUnknownReceipts.MasterTableView.GetColumn("ins_carr_address_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnknownReceipts.MasterTableView.GetColumn("ins_carr_address_2").CurrentFilterValue = "" Then
            rgUnknownReceipts.MasterTableView.GetColumn("ins_carr_address_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnknownReceipts.MasterTableView.GetColumn("ins_carr_city").CurrentFilterValue = "" Then
            rgUnknownReceipts.MasterTableView.GetColumn("ins_carr_city").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnknownReceipts.MasterTableView.GetColumn("ins_carr_state").CurrentFilterValue = "" Then
            rgUnknownReceipts.MasterTableView.GetColumn("ins_carr_state").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnknownReceipts.MasterTableView.GetColumn("ins_carr_zip").CurrentFilterValue = "" Then
            rgUnknownReceipts.MasterTableView.GetColumn("ins_carr_zip").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub
    
    Protected Sub btnReceipts_Click(sender As Object, e As System.EventArgs) Handles btnReceipts.Click
        BindUnknownReceipts()
    End Sub

    Protected Sub BindUnknownReceipts()
        Dim wherecond As String = ""
        If rcbReceCarrierName.SelectedValue <> "" Then
            wherecond = " AND ( vpr.ins_car_id= " & rcbReceCarrierName.SelectedValue & " OR vpr.pm_ins_car_id = " & rcbReceCarrierName.SelectedValue & ")"
        End If
        sdsUnkonwnReceipts.SelectCommand = " SELECT " & _
                                               " vpr.pm_rec_id " & _
                                               " , vpr.grp_name " & _
                                               " , vpr.ins_carr_name " & _
                                               " , vpr.amount " & _
                                               " , vpr.era_flag " & _
                                               " , vpr.payment_type " & _
                                               " , vpr.document_num " & _
                                               " , vpr.billing_memo " & _
                                               " , vpr.grp_num " & _
                                               " , vpr.ins_carr_address_1 " & _
                                               " , vpr.ins_carr_address_2 " & _
                                               " , vpr.ins_carr_city " & _
                                               " , vpr.ins_carr_state " & _
                                               " , vpr.ins_carr_zip " & _
                                               " , vpr.pm_rec_bch_date " & _
                                           " FROM " & _
                                               " vw_pm_receipts vpr " & _
                                           " WHERE " & _
                                               " vpr.grp_id = " & rcbReceGroup.SelectedValue & _
                                               wherecond & _
                                               " AND vpr.amount = " & rntbAmount.Text & _
                                               " AND vpr.status IN ('NEW', 'VERIFIED') " & _
                                               " AND vpr.posted_amount = 0  " & _
                                           " ORDER BY " & _
                                               " vpr.grp_name, vpr.amount "

        rgUnknownReceipts.DataSourceID = sdsUnkonwnReceipts.ID
        rgUnknownReceipts.Rebind()
    End Sub

    Protected Sub rbRequestForward_Click(sender As Object, e As System.EventArgs) Handles rbRequestForward.Click
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim message As New OracleParameter

        Try
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

            Dim AttQuery As String = " SELECT count(*) FROM attachments WHERE pm_rec_id = " & rgUnknownReceipts.MasterTableView.GetSelectedItems(0).GetDataKeyValue("pm_rec_id")
            con.Open()
            cmd = New OracleCommand(AttQuery, con)
            Dim count As String = cmd.ExecuteScalar.ToString
            If count = 0 Then
                RadAjaxManager.GetCurrent(Me).Alert("Cannot Forward this Receipt, because this receipt doesn't have an attachment.")
            Else
                Dim query As String = "BEGIN " & _
                                               " UPDATE " & _
                                                       " pm_receipts " & _
                                               " SET " & _
                                                       " status = 'REQ_FWD' " & _
                                               " WHERE " & _
                                                       " pm_rec_id = :P_PM_REC_ID ;" & _
                                               " :P_MESSAGE := 'SUCCESS' ; " & _
                                          " EXCEPTION " & _
                                               " WHEN OTHERS THEN " & _
                                                   " :P_MESSAGE := 'ERROR IN UPDATING : ' || SQLERRM ;" & _
                                                   " ROLLBACK ; " & _
                                           " END ; "
                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number).Value = rgUnknownReceipts.MasterTableView.GetSelectedItems(0).GetDataKeyValue("pm_rec_id")
                message = New OracleParameter("P_MESSAGE", OracleType.VarChar, 2000)
                message.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(message)
                cmd.ExecuteNonQuery()

                If message.Value = "SUCCESS" Then
                    hfGrpID.Value = ""
                    rcbReceGroup.Text = ""
                    rcbReceCarrierName.Text = ""
                    rntbAmount.Text = ""
                    rgUnknownReceipts.DataSourceID = ""
                    rgUnknownReceipts.DataSource = String.Empty
                    RadAjaxManager.GetCurrent(Me).Alert("Receipt status changed successfully")
                Else
                    RadAjaxManager.GetCurrent(Me).Alert(message.ToString.Replace("""", "'"))
                End If

            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    ''For Getting Attachment ID
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAttachmentIDs(ByVal PMRecID As String) As String
        Dim l_attIDs As String = ""
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString
        Dim dtAttach As New DataTable
        Dim daAttach As New OracleDataAdapter

        con = New OracleConnection(l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try

            Dim query As String = " SELECT " & _
                                            " att_id " & _
                                  " FROM " & _
                                            " attachments " & _
                                   " WHERE " & _
                                            " pm_rec_id =" & PMRecID

            con.Open()
            cmd = New OracleCommand(query, con)
            daAttach.SelectCommand = cmd
            daAttach.Fill(dtAttach)

            If dtAttach.Rows.Count > 0 Then
                For Each row As DataRow In dtAttach.Rows
                    If l_attIDs = "" Then
                        l_attIDs = row("att_id")
                    Else
                        l_attIDs = String.Format("{0}|{1}", l_attIDs, row("att_id"))
                    End If
                Next
            End If
        Catch ex As Exception
            l_attIDs = "ERROR" + "|" + ex.Message.ToString
        Finally
            dtAttach.Dispose()
            daAttach.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return l_attIDs
    End Function

    Protected Sub btnAttach_Click(sender As Object, e As System.EventArgs) Handles btnAttach.Click
        ViewAttachments(hfAttchID.Value)
    End Sub

    ''Function to View Attachment 
    Private Sub ViewAttachments(ByVal att_id As String)
        Dim _FileName As String
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection
        Dim Report_file_name As New OracleParameter
        Dim strFilePath As String
        strFilePath = Session("blob_dir")
        con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

        Try
            'Open Database Connecton
            con.Open()
            'Call Oracle Store Procedure to retrieve attachments
            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            'Set the INPUT and OUTPUT Parameters
            cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 45).Value = att_id
            Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.VarChar, 200)
            Report_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Report_file_name)
            cmd.ExecuteNonQuery()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in viewing details. Please contact administrator")
            _FileName = Server.MapPath("EmptyFile.txt")
        Finally
            cmd.Dispose()
            'Close database connections
            con.Close()
        End Try

        If File.Exists(strFilePath & Report_file_name.Value) Then
            _FileName = Report_file_name.Value
        Else
            _FileName = Server.MapPath("EmptyFile.txt")
        End If

        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & _FileName)
        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(_FileName, 4)) = ".PDF" Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(strFilePath & Report_file_name.Value) Then
            Response.TransmitFile(strFilePath & Report_file_name.Value)
        End If
        Response.End()
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
