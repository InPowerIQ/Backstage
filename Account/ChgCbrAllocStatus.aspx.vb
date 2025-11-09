'=====================================================================================
'' Purpose : To change COBRA Allocation Status
''
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis               19-Oct-2015            Initial
''
''  Balkis               04-Nov-2015            Added page unload event, change show/hide filter alignment.
''
''  Karthik              27-Nov-2015            Added group filter to enhance performance, paging.
''
''  Balkis               23-Jun-2016            Revisit
''  
''  Sruthi G             08-May-2018            Added REFUND and RECONCILED Status in rcbStatus ComboBox

''Sathish kumar S R      15-Jun-2021           Added the Document Number and the member details in rgChgCbrAllocStatus

''Sathish Kumar S R     16-Jun-2021            Fixed Alignments changes and move the memo field column next to Admin Fee column as per Sri instructions
''
''================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class ChgCbrAllocStatus
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "N"
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientBlur = "rcbGroup_OnClientBlur"
        AddHandler rcbGroup.SelectedIndexChanged, AddressOf rcbGroup_OnSelectedIndexChanged
        rcbGroup.TabIndex = 2
        rcbGroup.AutoPostBack = True
        sdsChgCbrAllocStatus.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub rcbGroup_OnSelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        rgChgCbrAllocStatus.Rebind()
    End Sub

    Protected Sub rgChgCbrAllocStatus_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgChgCbrAllocStatus.ItemCommand
        If e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues
            Dim cmd As New OracleCommand
            Dim con As New OracleConnection
            con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

            Try
                con.Open()
                Dim query As String = " UPDATE " & _
                                            " cobra_receipt_alloc " & _
                                      " SET " & _
                                            " status='" & newValues("STATUS").ToString & "', memo='" & newValues("MEMO").ToString & "'" & _
                                      " WHERE " & _
                                            " cbr_rct_all_id = " & newValues("CBR_RCT_ALL_ID").ToString

                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()

            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        If e.CommandName = "ShowFilter" Then
            rgChgCbrAllocStatus.AllowFilteringByColumn = True
            TryCast(rgChgCbrAllocStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgChgCbrAllocStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgChgCbrAllocStatus.Rebind()

        ElseIf e.CommandName = "RemoveFilter" Then
            rgChgCbrAllocStatus.AllowFilteringByColumn = False
            CobraRcptClearFilter(rgChgCbrAllocStatus)
            TryCast(rgChgCbrAllocStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgChgCbrAllocStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgChgCbrAllocStatus.Rebind()

        ElseIf e.CommandName = "ClearFilter" Then
            CobraRcptClearFilter(rgChgCbrAllocStatus)
            rgChgCbrAllocStatus.Rebind()
            rgChgCbrAllocStatus.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub CobraRcptClearFilter(ByVal filtergrid As RadGrid)
        For Each PlanFltrCoulmn As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf PlanFltrCoulmn Is GridBoundColumn Then
                Dim PlanCoulmn As GridBoundColumn = TryCast(PlanFltrCoulmn, GridBoundColumn)
                PlanCoulmn.CurrentFilterValue = String.Empty
            End If
            If TypeOf PlanFltrCoulmn Is GridTemplateColumn Then
                Dim PlanCoulmn As GridTemplateColumn = TryCast(PlanFltrCoulmn, GridTemplateColumn)
                PlanCoulmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgChgCbrAllocStatus_PreRender(sender As Object, e As System.EventArgs) Handles rgChgCbrAllocStatus.PreRender
        If rgChgCbrAllocStatus.AllowFilteringByColumn Then
            If rgChgCbrAllocStatus.MasterTableView.CommandItemDisplay <> GridCommandItemDisplay.None Then
                TryCast(rgChgCbrAllocStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgChgCbrAllocStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).CommandName = "RemoveFilter"
            End If
        ElseIf Not rgChgCbrAllocStatus.AllowFilteringByColumn Then
            If rgChgCbrAllocStatus.MasterTableView.CommandItemDisplay <> GridCommandItemDisplay.None Then
                TryCast(rgChgCbrAllocStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgChgCbrAllocStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgChgCbrAllocStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsClrFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgChgCbrAllocStatus.MasterTableView.GetColumn("PTY_SSN").CurrentFilterValue = "" Then
            rgChgCbrAllocStatus.MasterTableView.GetColumn("PTY_SSN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgChgCbrAllocStatus.MasterTableView.GetColumn("MEMBER_ID").CurrentFilterValue = "" Then
            rgChgCbrAllocStatus.MasterTableView.GetColumn("MEMBER_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgChgCbrAllocStatus.MasterTableView.GetColumn("PTY_LAST_NAME").CurrentFilterValue = "" Then
            rgChgCbrAllocStatus.MasterTableView.GetColumn("PTY_LAST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgChgCbrAllocStatus.MasterTableView.GetColumn("PTY_FIRST_NAME").CurrentFilterValue = "" Then
            rgChgCbrAllocStatus.MasterTableView.GetColumn("PTY_FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgChgCbrAllocStatus.MasterTableView.GetColumn("DOCUMENT_NUM").CurrentFilterValue = "" Then
            rgChgCbrAllocStatus.MasterTableView.GetColumn("DOCUMENT_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgChgCbrAllocStatus.MasterTableView.GetColumn("GRP_NUM").CurrentFilterValue = "" Then
            rgChgCbrAllocStatus.MasterTableView.GetColumn("GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgChgCbrAllocStatus.MasterTableView.GetColumn("REP_LOC_CODE").CurrentFilterValue = "" Then
            rgChgCbrAllocStatus.MasterTableView.GetColumn("REP_LOC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgChgCbrAllocStatus.MasterTableView.GetColumn("BILL_PERIOD").CurrentFilterValue = "" Then
            rgChgCbrAllocStatus.MasterTableView.GetColumn("BILL_PERIOD").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgChgCbrAllocStatus.MasterTableView.GetColumn("BILL_NUM").CurrentFilterValue = "" Then
            rgChgCbrAllocStatus.MasterTableView.GetColumn("BILL_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgChgCbrAllocStatus.MasterTableView.GetColumn("STATUS").CurrentFilterValue = "" Then
            rgChgCbrAllocStatus.MasterTableView.GetColumn("STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgChgCbrAllocStatus.MasterTableView.GetColumn("DISBURSED_AMT").CurrentFilterValue = "" Then
            rgChgCbrAllocStatus.MasterTableView.GetColumn("DISBURSED_AMT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgChgCbrAllocStatus.MasterTableView.GetColumn("ADMIN_FEE").CurrentFilterValue = "" Then
            rgChgCbrAllocStatus.MasterTableView.GetColumn("ADMIN_FEE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgChgCbrAllocStatus.MasterTableView.GetColumn("GRP_NAME").CurrentFilterValue = "" Then
            rgChgCbrAllocStatus.MasterTableView.GetColumn("GRP_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgChgCbrAllocStatus.MasterTableView.GetColumn("MEMO").CurrentFilterValue = "" Then
            rgChgCbrAllocStatus.MasterTableView.GetColumn("MEMO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
