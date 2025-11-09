
'========================================================================
' Purpose : To Master tax interface in the JobTraningCategories
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar         25-jun-2015    Initial 
''   
''=======================================================================
''Grid Used
'' 1. rgJobTraningCategories  - EntityDataSource - edsJobTraningCategories
''
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_JobTraningCategories
    Inherits System.Web.UI.Page
    Dim connjob As New OracleConnection
    Dim cmdjob As New OracleCommand
    Dim edititemdata As GridEditableItem
    Dim dataitem As GridDataItem
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsJobTraningCategories.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminModel")
    End Sub

    Protected Sub rgJobTraningCategories_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgJobTraningCategories.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            dataitem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgJobTraningCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgJobTraningCategories.EditIndexes.Count > 0 Or rgJobTraningCategories.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditJobTrnCatCode").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit JobTrnCatCode: " + DataBinder.Eval(e.Item.DataItem, "JOB_TRN_CAT_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add JobTrnCatCode "
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")

            End If
            If TypeOf e.Item Is GridEditableItem Then
                If e.Item.IsInEditMode And rgJobTraningCategories.MasterTableView.IsItemInserted Then
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(e.Item.FindControl("rtbJobTrnCatCode"), RadTextBox).Focus()
                    TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
                If e.Item.IsInEditMode And Not rgJobTraningCategories.MasterTableView.IsItemInserted Then    '' Update
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(e.Item.FindControl("rtbJobTrnCatCode"), RadTextBox).Focus()
                    TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If
        End If

    End Sub

    Protected Sub rgJobTraningCategories_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgJobTraningCategories.ItemDeleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True

            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgJobTraningCategories_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgJobTraningCategories.ItemInserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgJobTraningCategories_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgJobTraningCategories.ItemUpdated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True

            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub




    Protected Sub rgJobTraningCategories_NeedDataSource(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridNeedDataSourceEventArgs) Handles rgJobTraningCategories.NeedDataSource
        edsJobTraningCategories.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminModel")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgJobTraningCategories.MasterTableView.GetColumn("JOB_TRN_CAT_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgJobTraningCategories.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub edsJobTraningCategories_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsJobTraningCategories.Inserting
        Dim l_Connjob = TryCast(e.Entity, AdminModel.JOB_TRAINING_CATEGORIES)
        l_Connjob.JOB_TRN_CAT_CODE = l_Connjob.JOB_TRN_CAT_CODE.ToUpper
        l_Connjob.JOB_TRN_CAT_CODE = l_Connjob.DESCRIPTION.ToUpper
    End Sub

    Protected Sub edsJobTraningCategories_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsJobTraningCategories.Updating
        Dim l_Connjob = TryCast(e.Entity, AdminModel.JOB_TRAINING_CATEGORIES)
        l_Connjob.JOB_TRN_CAT_CODE = l_Connjob.JOB_TRN_CAT_CODE.ToUpper
        l_Connjob.JOB_TRN_CAT_CODE = l_Connjob.DESCRIPTION.ToUpper
    End Sub
End Class
