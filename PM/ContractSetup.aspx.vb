'=====================================================================================
'' Purpose : Setup Contract Provisions

''   Who                    When                What  
'' ----------            -----------           -------
'' Vigneshwari            16- Apr-2015           Initial
''
'' Vigneshwari            25-Aug-2015            New usercontrol ucGroupwithHealthcenter for search group with health center
''
'' Vigneshwari            14-Sep-2015            Changes for tab key selection in group combobox
''
'' Prasanna               09-Oct-2015            Added Page_Unload Event  
''
'' Vigneshwari            07-Dec-2015            Removed hc.display_flag = 'Y' in sdsHealthCenter

'' Vijaya Vaishnavi.J.M   13-Sep-2016            Add StyleSheet
''
'' Priyanka C.S.          09-Apr-2018            Fixed the issue in rgMiscCharges grid Initial bind.

'' Following UserControls are used in this page
''
'' ucSearchGroup
'' ucPMContract
'' ucRevenueShare
'' ucMiscCharges
'' ucCommission
'' ucGroupForGrid
''
'' Arun Pandian. S       22-Sep-2021            Added HC Code Column in rcbGroupWithHC and rcbHealthCenter.
'=============================================================================================================================================


Imports System.Data.OracleClient
Imports System.IO
Imports System.Data
Imports Telerik.Web.UI

Partial Class PM_PMContract
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim dr As OracleDataReader

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsHealthCenter.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim rgContract = TryCast(ucPMContract.FindControl("rgContract"), RadGrid)
        Dim rgProcGroup = TryCast(ucRevenueShare.FindControl("rgProcGroup"), RadGrid)
        Dim rgRevShare = TryCast(ucRevenueShare.FindControl("rgRevenueShare"), RadGrid)
        Dim rgRanges = TryCast(ucRevenueShare.FindControl("rgRanges"), RadGrid)
        Dim rgCommission = TryCast(ucCommission.FindControl("rgCommission"), RadGrid)

        AddHandler rgRevShare.PreRender, AddressOf rgRevenueShare_PreRender
        AddHandler rgContract.ItemCommand, AddressOf rgContract_ItemCommand
        AddHandler rgContract.PreRender, AddressOf rgContract_PreRender
        AddHandler rgProcGroup.ItemCommand, AddressOf rgProcGroup_ItemCommand
        AddHandler rgRevShare.ItemCommand, AddressOf rgRevShare_ItemCommand
        AddHandler rgRanges.ItemCommand, AddressOf rgRanges_ItemCommand
        AddHandler rgCommission.ItemCommand, AddressOf rgCommission_ItemCommand

        If rgContract.SelectedItems.Count <> 0 Then
            TryCast(ucRevenueShare.FindControl("hfTierType"), HiddenField).Value = TryCast(rgContract.SelectedItems(0), GridDataItem).GetDataKeyValue("TIER_TYPE").ToString()
        End If
        TryCast(ucRevenueShare.FindControl("hfContractID"), HiddenField).Value = rgContract.SelectedValue
        TryCast(ucRevenueShare.FindControl("hfProcGroupID"), HiddenField).Value = rgProcGroup.SelectedValue
        TryCast(ucCommission.FindControl("hfSelContractID"), HiddenField).Value = rgContract.SelectedValue
      

    End Sub

    Protected Sub btnGroupSelect_Click(sender As Object, e As System.EventArgs) Handles btnGroupSelect.Click
       
        rcbHealthCenter.ClearSelection()
        rcbHealthCenter.DataBind()
        ClearGridEditInsertItems()
        Dim rgContract As RadGrid = TryCast(ucPMContract.FindControl("rgContract"), RadGrid)
        Dim rgRevShare As RadGrid = TryCast(ucRevenueShare.FindControl("rgRevenueShare"), RadGrid)
        Dim rgProcgroup As RadGrid = TryCast(ucRevenueShare.FindControl("rgProcGroup"), RadGrid)
        Dim rgProcgrouprange As RadGrid = TryCast(ucRevenueShare.FindControl("rgRanges"), RadGrid)
        Dim rgMiscCharges As RadGrid = TryCast(ucMiscCharges.FindControl("rgMiscCharges"), RadGrid)

        Try

            con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            cmd.Connection = con
            cmd.CommandText = " SELECT " & _
                                          " g.grp_id " & _
                                         "  , g.grp_num  " & _
                                         ", g.name  " & _
                                         ", g.amd_office_key " & _
                                         ", hc.hc_name " & _
                                         ", hc.hc_id " & _
                              " FROM " & _
                                        " groups g " & _
                                        " JOIN health_centers hc on(hc.grp_id=g.grp_id)" & _
                                " WHERE " & _
                                      "g.grp_id=" & hfGroupId.Value & _
                                      " AND hc.hc_id = " & hfHCId.Value
            con.Open()
            dr = cmd.ExecuteReader()
            dr.Read()
            rtbGrpName.Text = dr("name").ToString
            rcbGroupWithHC.Text = dr("grp_num").ToString

            rcbHealthCenter.SelectedValue = dr("hc_id").ToString
        Finally

            cmd.Dispose()
            con.Close()
        End Try
        If rcbHealthCenter.SelectedValue <> "" Then

            TryCast(ucPMContract.FindControl("hfHealthCenterid"), HiddenField).Value = rcbHealthCenter.SelectedValue
            TryCast(ucRevenueShare.FindControl("hfRevHealthCenterid"), HiddenField).Value = rcbHealthCenter.SelectedValue
            TryCast(ucMiscCharges.FindControl("hfMCHealthCtrid"), HiddenField).Value = rcbHealthCenter.SelectedValue
            TryCast(ucCommission.FindControl("hfCommHealthCenterId"), HiddenField).Value = rcbHealthCenter.SelectedValue
        End If


        TryCast(ucPMContract.FindControl("hfHealthCenterid"), HiddenField).Value = rcbHealthCenter.SelectedValue
    
        TryCast(ucMiscCharges.FindControl("hfMCHealthCtrid"), HiddenField).Value = rcbHealthCenter.SelectedValue
        rgContract.Rebind()
        rgRevShare.Rebind()
        rgProcgroup.Rebind()
        rgProcgrouprange.Rebind()
        rgMiscCharges.Rebind()
        TryCast(ucCommission.FindControl("rgCommission"), RadGrid).Rebind()
    End Sub

    Protected Sub rcbHealthCenter_SelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbHealthCenter.SelectedIndexChanged
        ClearGridEditInsertItems()
        Dim rgContract As RadGrid = TryCast(ucPMContract.FindControl("rgContract"), RadGrid)
        Dim rgRevShare As RadGrid = TryCast(ucRevenueShare.FindControl("rgRevenueShare"), RadGrid)
        Dim rgProcgroup As RadGrid = TryCast(ucRevenueShare.FindControl("rgProcGroup"), RadGrid)
        Dim rgProcgrouprange As RadGrid = TryCast(ucRevenueShare.FindControl("rgRanges"), RadGrid)
        Dim rgMiscCharges As RadGrid = TryCast(ucMiscCharges.FindControl("rgMiscCharges"), RadGrid)
        If rcbHealthCenter.SelectedValue <> "" Then
            TryCast(ucPMContract.FindControl("hfHealthCenterid"), HiddenField).Value = rcbHealthCenter.SelectedValue
            TryCast(ucRevenueShare.FindControl("hfRevHealthCenterid"), HiddenField).Value = rcbHealthCenter.SelectedValue
            TryCast(ucMiscCharges.FindControl("hfMCHealthCtrid"), HiddenField).Value = rcbHealthCenter.SelectedValue
            TryCast(ucCommission.FindControl("hfCommHealthCenterId"), HiddenField).Value = rcbHealthCenter.SelectedValue
            rcbGroupWithHC.Focus()
        End If

        rgContract.Rebind()
        rgProcgroup.Rebind()
        rgRevShare.Rebind()
        rgProcgrouprange.Rebind()
        rgMiscCharges.Rebind()

        If rgContract.Items.Count = 0 Then
            TryCast(ucRevenueShare.FindControl("hfContractID"), HiddenField).Value = ""
            TryCast(ucCommission.FindControl("hfSelContractID"), HiddenField).Value = ""
            TryCast(ucRevenueShare.FindControl("hfRevHealthCenterid"), HiddenField).Value = rcbHealthCenter.SelectedValue
            rgProcgroup.Rebind()
            TryCast(ucCommission.FindControl("rgCommission"), RadGrid).Rebind()
        End If
    End Sub

    Protected Sub rgContract_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs)
        Dim rgContract = TryCast(ucPMContract.FindControl("rgContract"), RadGrid)

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            TryCast(ucRevenueShare.FindControl("hfContractEditInsert"), HiddenField).Value = "True"
        End If
      

        If e.CommandName = "InitInsert" Then

            TryCast(ucRevenueShare.FindControl("hfContractID"), HiddenField).Value = ""
            TryCast(ucCommission.FindControl("hfSelContractID"), HiddenField).Value = ""


            ''when add new contract already opened grid editmode,insert mode reseted

            TryCast(ucRevenueShare.FindControl("rgProcGroup"), RadGrid).MasterTableView.IsItemInserted = False
            If TryCast(ucRevenueShare.FindControl("rgProcGroup"), RadGrid).EditItems.Count > 0 Then
                TryCast(ucRevenueShare.FindControl("rgProcGroup"), RadGrid).EditItems(0).Edit = False

            End If

            TryCast(ucCommission.FindControl("rgCommission"), RadGrid).MasterTableView.IsItemInserted = False
            If TryCast(ucCommission.FindControl("rgCommission"), RadGrid).EditItems.Count > 0 Then
                TryCast(ucCommission.FindControl("rgCommission"), RadGrid).EditItems(0).Edit = False
            End If

            TryCast(ucRevenueShare.FindControl("rgRevenueShare"), RadGrid).MasterTableView.IsItemInserted = False
            If TryCast(ucRevenueShare.FindControl("rgRevenueShare"), RadGrid).EditItems.Count > 0 Then
                TryCast(ucRevenueShare.FindControl("rgRevenueShare"), RadGrid).EditItems(0).Edit = False
            End If

            TryCast(ucRevenueShare.FindControl("rgRanges"), RadGrid).MasterTableView.IsItemInserted = False
            If TryCast(ucRevenueShare.FindControl("rgRanges"), RadGrid).EditItems.Count > 0 Then
                TryCast(ucRevenueShare.FindControl("rgRanges"), RadGrid).EditItems(0).Edit = False
            End If


        Else
            TryCast(ucRevenueShare.FindControl("hfContractID"), HiddenField).Value = rgContract.SelectedValue
            TryCast(ucCommission.FindControl("hfSelContractID"), HiddenField).Value = rgContract.SelectedValue

        End If


        ''when select contract already opened grid editmode,insert mode reseted

        If e.CommandName = "RowClick" Then

            TryCast(ucCommission.FindControl("hfCommKey"), HiddenField).Value = ""
            TryCast(ucRevenueShare.FindControl("hfProcGroupKeyValue"), HiddenField).Value = ""


            TryCast(ucRevenueShare.FindControl("rgProcGroup"), RadGrid).MasterTableView.IsItemInserted = False
            If TryCast(ucRevenueShare.FindControl("rgProcGroup"), RadGrid).EditItems.Count > 0 Then
                TryCast(ucRevenueShare.FindControl("rgProcGroup"), RadGrid).EditItems(0).Edit = False

            End If

            TryCast(ucCommission.FindControl("rgCommission"), RadGrid).MasterTableView.IsItemInserted = False
            If TryCast(ucCommission.FindControl("rgCommission"), RadGrid).EditItems.Count > 0 Then
                TryCast(ucCommission.FindControl("rgCommission"), RadGrid).EditItems(0).Edit = False

            End If

            TryCast(ucRevenueShare.FindControl("rgRevenueShare"), RadGrid).MasterTableView.IsItemInserted = False
            If TryCast(ucRevenueShare.FindControl("rgRevenueShare"), RadGrid).EditItems.Count > 0 Then
                TryCast(ucRevenueShare.FindControl("rgRevenueShare"), RadGrid).EditItems(0).Edit = False
            End If

            TryCast(ucRevenueShare.FindControl("rgRanges"), RadGrid).MasterTableView.IsItemInserted = False
            If TryCast(ucRevenueShare.FindControl("rgRanges"), RadGrid).EditItems.Count > 0 Then
                TryCast(ucRevenueShare.FindControl("rgRanges"), RadGrid).EditItems(0).Edit = False
            End If

        End If


        Dim rgProcGroup = TryCast(ucRevenueShare.FindControl("rgProcGroup"), RadGrid)
        If rgContract.SelectedItems.Count <> 0 Then
            TryCast(ucRevenueShare.FindControl("hfTierType"), HiddenField).Value = TryCast(rgContract.SelectedItems(0), GridDataItem).GetDataKeyValue("TIER_TYPE").ToString()
        End If


        TryCast(ucCommission.FindControl("rgCommission"), RadGrid).Rebind()
        rgProcGroup.Rebind()
        TryCast(ucRevenueShare.FindControl("rgRevenueShare"), RadGrid).Rebind()
        TryCast(ucRevenueShare.FindControl("rgRanges"), RadGrid).Rebind()


    End Sub

    Protected Sub rgRevenueShare_PreRender(sender As Object, e As System.EventArgs)

        '' Based on hfRevShareRangeCount value we not allow to change tier type in contract grid

        If TryCast(sender, RadGrid).Items.Count = 0 Then

            TryCast(ucPMContract.FindControl("hfRevShareRangeCount"), HiddenField).Value = "N"
        Else
            TryCast(ucPMContract.FindControl("hfRevShareRangeCount"), HiddenField).Value = "Y"
        End If


    End Sub

    '' When selecting group from group num combobox

    Protected Sub btnGrpNumSelect_Click(sender As Object, e As System.EventArgs) Handles btnGrpNumSelect.Click

        rcbHealthCenter.SelectedValue = hfHealthCenter.Value
        rcbHealthCenter.DataBind()
        ClearGridEditInsertItems()

        '' if one health center for group default select healthcenter
        If rcbHealthCenter.SelectedValue <> "" Then
            TryCast(ucPMContract.FindControl("hfHealthCenterid"), HiddenField).Value = rcbHealthCenter.SelectedValue
            TryCast(ucRevenueShare.FindControl("hfRevHealthCenterid"), HiddenField).Value = rcbHealthCenter.SelectedValue
            TryCast(ucMiscCharges.FindControl("hfMCHealthCtrid"), HiddenField).Value = rcbHealthCenter.SelectedValue
            TryCast(ucCommission.FindControl("hfCommHealthCenterId"), HiddenField).Value = rcbHealthCenter.SelectedValue
        End If

        Dim rgContract As RadGrid = TryCast(ucPMContract.FindControl("rgContract"), RadGrid)
        Dim rgRevShare As RadGrid = TryCast(ucRevenueShare.FindControl("rgRevenueShare"), RadGrid)
        Dim rgProcgroup As RadGrid = TryCast(ucRevenueShare.FindControl("rgProcGroup"), RadGrid)
        Dim rgProcgrouprange As RadGrid = TryCast(ucRevenueShare.FindControl("rgRanges"), RadGrid)
        TryCast(ucPMContract.FindControl("hfHealthCenterid"), HiddenField).Value = rcbHealthCenter.SelectedValue

     
        Dim rgMiscCharges As RadGrid = TryCast(ucMiscCharges.FindControl("rgMiscCharges"), RadGrid)
        rgMiscCharges.DataBind()
        rgContract.DataBind()
        rgRevShare.DataBind()
        rgProcgroup.DataBind()
        rgProcgrouprange.DataBind()

        TryCast(ucCommission.FindControl("rgCommission"), RadGrid).DataBind()
    End Sub

    Protected Sub rgContract_PreRender(sender As Object, e As System.EventArgs)

        '' set hfContractMode = Edit if edit the contract grid 

        If sender.EditIndexes.Count = 1 And Not sender.MasterTableView.IsItemInserted Then
            TryCast(ucRevenueShare.FindControl("hfContractMode"), HiddenField).Value = "Edit"
            TryCast(ucCommission.FindControl("hfContractMode"), HiddenField).Value = "Edit"
        Else
            TryCast(ucRevenueShare.FindControl("hfContractMode"), HiddenField).Value = ""
            TryCast(ucCommission.FindControl("hfContractMode"), HiddenField).Value = ""
        End If

        If TryCast(ucPMContract.FindControl("rgContract"), RadGrid).Items.Count = 0 Then
            TryCast(ucRevenueShare.FindControl("hfContractID"), HiddenField).Value = ""
            Dim rgProcGroup = TryCast(ucRevenueShare.FindControl("rgProcGroup"), RadGrid)
            rgProcGroup.Rebind()
        End If

    End Sub

    '' Clear all Insert and edit Indexes of all grid
    Public Sub ClearGridEditInsertItems()
        TryCast(ucPMContract.FindControl("rgContract"), RadGrid).EditIndexes.Clear()
        TryCast(ucPMContract.FindControl("rgContract"), RadGrid).MasterTableView.IsItemInserted = False
        TryCast(ucRevenueShare.FindControl("rgProcGroup"), RadGrid).EditIndexes.Clear()
        TryCast(ucRevenueShare.FindControl("rgProcGroup"), RadGrid).MasterTableView.IsItemInserted = False
        TryCast(ucRevenueShare.FindControl("rgRanges"), RadGrid).EditIndexes.Clear()
        TryCast(ucRevenueShare.FindControl("rgRanges"), RadGrid).MasterTableView.IsItemInserted = False
        TryCast(ucRevenueShare.FindControl("rgRevenueShare"), RadGrid).EditIndexes.Clear()
        TryCast(ucRevenueShare.FindControl("rgRevenueShare"), RadGrid).MasterTableView.IsItemInserted = False
        TryCast(ucMiscCharges.FindControl("rgMiscCharges"), RadGrid).EditIndexes.Clear()
        TryCast(ucMiscCharges.FindControl("rgMiscCharges"), RadGrid).MasterTableView.IsItemInserted = False
        TryCast(ucCommission.FindControl("rgCommission"), RadGrid).EditIndexes.Clear()
        TryCast(ucCommission.FindControl("rgCommission"), RadGrid).MasterTableView.IsItemInserted = False
    End Sub

    '' set hfEditInsert Value when we add or edit ProcGroup,RevShare,Ranges Grid

    Protected Sub rgProcGroup_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs)
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            TryCast(ucPMContract.FindControl("hfEditInsert"), HiddenField).Value = "ProcGroup"
        End If
    End Sub

    Protected Sub rgRevShare_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs)
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            TryCast(ucPMContract.FindControl("hfEditInsert"), HiddenField).Value = "RevShare"
        End If
    End Sub

    Protected Sub rgRanges_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs)
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            TryCast(ucPMContract.FindControl("hfEditInsert"), HiddenField).Value = "Ranges"
        End If
    End Sub

    Protected Sub rgCommission_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs)
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            TryCast(ucPMContract.FindControl("hfEditInsert"), HiddenField).Value = "Commission"
        End If
    End Sub

    Protected Sub rcbGroupWithHC_SelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbGroupWithHC.SelectedIndexChanged


        If rcbGroupWithHC.SelectedValue = "" Then
            rcbHealthCenter.SelectedValue = ""
            rtbGrpName.Text = ""
            rcbHealthCenter.Text = ""
            TryCast(ucPMContract.FindControl("hfHealthCenterid"), HiddenField).Value = ""
            TryCast(ucMiscCharges.FindControl("hfMCHealthCtrid"), HiddenField).Value = ""
        Else
            rcbHealthCenter.SelectedValue = hfHealthCenter.Value
        End If

        rcbHealthCenter.DataBind()
        ClearGridEditInsertItems()

        '' if one health center for group default select healthcenter
        If rcbHealthCenter.SelectedValue <> "" Then
            TryCast(ucPMContract.FindControl("hfHealthCenterid"), HiddenField).Value = rcbHealthCenter.SelectedValue
            TryCast(ucRevenueShare.FindControl("hfRevHealthCenterid"), HiddenField).Value = rcbHealthCenter.SelectedValue
            TryCast(ucMiscCharges.FindControl("hfMCHealthCtrid"), HiddenField).Value = rcbHealthCenter.SelectedValue
            TryCast(ucCommission.FindControl("hfCommHealthCenterId"), HiddenField).Value = rcbHealthCenter.SelectedValue
            rcbGroupWithHC.Focus()
        End If

        Dim rgContract As RadGrid = TryCast(ucPMContract.FindControl("rgContract"), RadGrid)
        Dim rgRevShare As RadGrid = TryCast(ucRevenueShare.FindControl("rgRevenueShare"), RadGrid)
        Dim rgProcgroup As RadGrid = TryCast(ucRevenueShare.FindControl("rgProcGroup"), RadGrid)
        Dim rgProcgrouprange As RadGrid = TryCast(ucRevenueShare.FindControl("rgRanges"), RadGrid)

        Dim rgMiscCharges As RadGrid = TryCast(ucMiscCharges.FindControl("rgMiscCharges"), RadGrid)
        rgMiscCharges.DataBind()
        rgContract.DataBind()
        rgRevShare.DataBind()
        rgProcgroup.DataBind()
        rgProcgrouprange.DataBind()

        TryCast(ucCommission.FindControl("rgCommission"), RadGrid).DataBind()


    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
