'=====================================================================================
'' Purpose : To select group from radcombobox
''
'=====================================================================================
'' This user control is being called from the following pages:
''
'' Page Name                Menu Name               Created By
''-----------------------------------------------------------------------------------
'' SetupPlans.aspx          Setup Plans             Dhamu, Balkis
'' SetupGroups.aspx         Setup Groups            Anandhi
''
''=====================================================================================
'' Modification History:
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Dhamu  ,             26-Sep-2014           Initial
''  Anandhi                 
''  Anandhi              14-Sep-2015           Fixed Dropdown Enter Key and Tab Key focus issue problem  
''  Anandhi              15-Sep-2015           Added auto_gen_aca_rep_flag in edsGroup (entityDataSource) Insert and Update Parameters
''
'' Anandhi               01-Oct-2015           Model Name = ucGroupInfoModel
'' Anandhi               29-Apr-2016           removed user control ucAttachment since its not used anywhere
'' Anandhi               12-May-2016           To expose MBI group num and MPI C code 
'=====================================================================================

Imports Telerik.Web.UI

Partial Class Tools_ucGroupInfo
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        EDSGroup.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucGroupInfoModel")

        If Page.ToString.Contains("setupgroups") And Request("Context") = "Normal" Then
            imgbtnAdd.Visible = True
            imgNotes.Visible = True
            imgAttach.Visible = True
            rgGroups.MasterTableView.GetColumn("EditCommandColumn").Display = True
            rgGroups.MasterTableView.GetColumn("cobraAdmin").Display = True
            rgGroups.MasterTableView.GetColumn("taxId").Display = True
            rgGroups.MasterTableView.GetColumn("mpi_c_code").Display = True
            '''' Modified by Anandhi on  12-May-2016  to expose MBI group num and MPI C code 
            rgGroups.MasterTableView.GetColumn("mbi_grp_num").Display = True
            rgGroups.MasterTableView.GetColumn("DeleteColumn").Display = True
            ShowExecuteNotes.Value = "SHOW"
        ElseIf Page.ToString.Contains("setupgroups") And Request("Context") = "View" Then
            imgbtnAdd.Visible = False
            imgNotes.Visible = True
            imgAttach.Visible = True
            rgGroups.MasterTableView.GetColumn("EditCommandColumn").Display = False
            rgGroups.MasterTableView.GetColumn("cobraAdmin").Display = True
            rgGroups.MasterTableView.GetColumn("taxId").Display = True
            rgGroups.MasterTableView.GetColumn("mpi_c_code").Display = True
            '''' Modified by Anandhi on  12-May-2016  to expose MBI group num and MPI C code 
            rgGroups.MasterTableView.GetColumn("mbi_grp_num").Display = True
            rgGroups.MasterTableView.GetColumn("DeleteColumn").Display = False
            ShowExecuteNotes.Value = "SHOW"
        End If
        imgbtnFind.Attributes.Add("onkeypress", "return onkeypress(e);")
    End Sub

    Protected Sub rgGroups_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGroups.ItemCommand
        If e.CommandName = "PerformInsert" Then
            If Not TryCast(e.Item.FindControl("chInsSchoolFlag"), CheckBox) Is Nothing Then
                EDSGroup.InsertParameters("SCHOOL_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("chInsSchoolFlag"), CheckBox).Checked = True, "Y", "N")
            End If
            If Not TryCast(e.Item.FindControl("chInsK12Flag"), CheckBox) Is Nothing Then
                EDSGroup.InsertParameters("K_12_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("chInsK12Flag"), CheckBox).Checked = True, "Y", "N")
            End If
            If Not TryCast(e.Item.FindControl("chInsCorpFlag"), CheckBox) Is Nothing Then
                EDSGroup.InsertParameters("CORPORATE_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("chInsCorpFlag"), CheckBox).Checked = True, "Y", "N")
            End If

        ElseIf e.CommandName = "Update" Then
            If Not TryCast(e.Item.FindControl("chEditSchoolFlag"), CheckBox) Is Nothing Then
                EDSGroup.UpdateParameters("SCHOOL_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("chEditSchoolFlag"), CheckBox).Checked = True, "Y", "N")
            End If
            If Not TryCast(e.Item.FindControl("chEditK12Flag"), CheckBox) Is Nothing Then
                EDSGroup.UpdateParameters("K_12_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("chEditK12Flag"), CheckBox).Checked = True, "Y", "N")
            End If
            If Not TryCast(e.Item.FindControl("chEditCorpFlag"), CheckBox) Is Nothing Then
                EDSGroup.UpdateParameters("CORPORATE_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("chEditCorpFlag"), CheckBox).Checked = True, "Y", "N")
            End If

        End If

        '''' Added by Anandhi on  12-May-2016  to expose MBI group num and MPI C code and to fix alignment issue
        If e.CommandName = "Edit" Then
            rgGroups.ClientSettings.Scrolling.FrozenColumnsCount = 0
            rgGroups.ClientSettings.Scrolling.ScrollHeight = 50
            rgGroups.ClientSettings.Scrolling.EnableColumnClientFreeze = False
        Else
            rgGroups.ClientSettings.Scrolling.ScrollHeight = 30
            rgGroups.ClientSettings.Scrolling.FrozenColumnsCount = 1
            rgGroups.ClientSettings.Scrolling.EnableColumnClientFreeze = True
        End If
    End Sub

    Protected Sub EDSGroup_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSGroup.Inserted
        Dim GROUPS = TryCast(e.Entity, GroupInfoModel.GROUPS)
        If Not GROUPS Is Nothing Then
            EDSGroup.WhereParameters("grp_id").DefaultValue = GROUPS.GRP_ID
        End If
    End Sub

    Protected Sub rgGroups_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgGroups.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgGroups_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgGroups.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
        rgGroups.MasterTableView.GetItems(GridItemType.NoRecordsItem)(0).FindControl("rcbGroup").Visible = False
    End Sub

    Protected Sub rgGroups_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgGroups.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
            rgGroups.MasterTableView.GetItems(GridItemType.NoRecordsItem)(0).FindControl("rcbGroup").Visible = False
        End If

    End Sub

    Protected Sub rgGroups_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgGroups.PreRender
        If Not Request.Params.Get("__EVENTTARGET") Is Nothing Then
            If Request.Params.Get("__EVENTTARGET").Contains("rgGroups") Then
                If rgGroups.MasterTableView.GetItems(GridItemType.Item).Length > 0 Then
                    TryCast(rgGroups.MasterTableView.Items(0).FindControl("rcbGroup"), RadComboBox).Focus()
                End If
            End If
        End If
    End Sub
End Class
