'========================================================================
''Purpose : To add Voluntary Dependents for coverages

''Who             When           What
''--------        -------        -----------------------
''KaviKumar       25-Nov-2014      Initial 
'
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Tools_ucVoluntaryDep
    Inherits System.Web.UI.UserControl
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsVoluntryDep.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EnrollPartyModel")
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        If Request("Context") = "View" Then
            rgVoluntary.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
        End If
    End Sub

    Protected Sub rgVoluntary_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgVoluntary.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure want to delete the Voluntary Dependent - {0}?');", TryCast(dataItem.FindControl("lblVolDepCoverage"), Label).Text)
            End If
        End If

        If TypeOf e.Item Is GridDataInsertItem Then
            TryCast(e.Item.FindControl("rntbVolVolume"), RadNumericTextBox).Text = 0
        End If

        If TypeOf e.Item Is GridCommandItem Then
            Dim cmditem As GridCommandItem = TryCast(e.Item, GridCommandItem)
            Dim lnkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
            If Request("Context") = "View" Then
                DirectCast(cmditem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("ibCancelChanges"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("ibSaveChanges"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lbSaveChanges"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lbCancelChanges"), LinkButton).Visible = False
                lnkinsbtn.Text = "Voluntary Dependants"
                lnkinsbtn.OnClientClick = "return false"
                lnkinsbtn.Style.Add("Cursor", "default")
            End If
        End If
    End Sub

    Protected Sub rgVoluntary_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgVoluntary.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgVoluntary_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgVoluntary.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub btnVolDep_Click(sender As Object, e As System.EventArgs) Handles btnVolDep.Click
        Dim l_rate_schedule_type As String = ""
        Dim l_planCount As String = ""

        Try
            con.Open()
            Dim PlanCount As String = " SELECT  " & _
                                                " COUNT(*) " & _
                                         " FROM " & _
                                                " bill_details bd " & _
                                         "WHERE " & _
                                                "bd.prt_cvg_id = " & hfCvgPartId.Value

            cmd = New OracleCommand(PlanCount, con)
            l_planCount = cmd.ExecuteScalar.ToString
            If hfVolCOntext.Value = "" Then
                If l_planCount > "0" Then
                    rgVoluntary.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
                    rgVoluntary.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
                Else
                    rgVoluntary.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.Top
                    rgVoluntary.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
                End If
            End If
            rgVoluntary.Rebind()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message)
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub


    Protected Sub edsVoluntryDep_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsVoluntryDep.Inserted

    End Sub

    Protected Sub edsVoluntryDep_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsVoluntryDep.Inserting

    End Sub
End Class
