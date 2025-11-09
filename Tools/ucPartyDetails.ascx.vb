'================================================================================================================================
' Purpose : Add the party details..
'
' Modification history
'
'' Who              When           What
''--------        -------        -------
''                                Intial
''Siddharth      08-Feb-16        Fixed the First name and Last name column update problem.
''                                Removed the student ID filter control 
''Siddharth.R    25-mar-16        Enabled the StudentID Column in ucPartySearch.ascx
''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient

Partial Class ucPartyDetails
    Inherits System.Web.UI.UserControl
    Dim PtyDet As String = ""
    Dim l_ConnStr As New ConnString
    Dim Ptycon As New OracleConnection
    Dim Ptycmd As New OracleCommand

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsGroups.asmx"))
        edsParty.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EmploymentModel")
        Ptycon.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        TryCast(ucPartySearch.FindControl("hfShowAllParty"), HiddenField).Value = "N"

        TryCast(TryCast(ucPartySearch.FindControl("rwPartySearch"), RadWindow).Controls(0).FindControl("rtbStudentID"), RadTextBox).Enabled = True
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsParty_OnInserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_PtyDetl = TryCast(e.Entity, EmploymentModel.PARTIES)
        If l_PtyDetl IsNot Nothing Then
            l_PtyDetl.FID_SSN = l_PtyDetl.FID_SSN.Trim
            l_PtyDetl.PTY_NUM = l_PtyDetl.FID_SSN.Trim
            l_PtyDetl.PTY_TYPE = "PER"
        End If
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsParty_OnUpdating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_PtyDetl = TryCast(e.Entity, EmploymentModel.PARTIES)
        If l_PtyDetl IsNot Nothing Then
            l_PtyDetl.FID_SSN = l_PtyDetl.FID_SSN.Trim
            l_PtyDetl.PTY_NUM = l_PtyDetl.FID_SSN.Trim
            l_PtyDetl.PTY_TYPE = "PER"
        End If
    End Sub

    Protected Sub rdfEnrollment_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfEnrollment.ItemCreated
        If TypeOf e.Item Is RadDataFormEmptyDataItem Then
            Dim emptyitem As RadDataFormEmptyDataItem = DirectCast(e.Item, RadDataFormEmptyDataItem)
            TryCast(emptyitem.FindControl("rdpDOB"), RadDatePicker).MaxDate = Date.Today
        End If

        If TypeOf e.Item Is RadDataFormInsertItem Then
            Dim insertitem As RadDataFormInsertItem = DirectCast(e.Item, RadDataFormInsertItem)

            TryCast(insertitem.FindControl("rdpDOB"), RadDatePicker).MaxDate = Date.Today
        End If


        If Request("Context") = "View" Then
            If TypeOf e.Item Is RadDataFormEmptyDataItem Then
                Dim emptyitem As RadDataFormEmptyDataItem = DirectCast(e.Item, RadDataFormEmptyDataItem)
                TryCast(emptyitem.FindControl("imgAddParty"), ImageButton).Visible = False
            End If

            If TypeOf e.Item Is RadDataFormInsertItem Then
                Dim insertitem As RadDataFormInsertItem = DirectCast(e.Item, RadDataFormInsertItem)
                TryCast(insertitem.FindControl("imgAddParty"), ImageButton).Visible = False
            End If

            If TypeOf e.Item Is RadDataFormEditableItem Then
                Dim edititem As RadDataFormEditableItem = DirectCast(e.Item, RadDataFormEditableItem)
                TryCast(edititem.FindControl("imgAddParty"), ImageButton).Visible = False
                TryCast(edititem.FindControl("imgBtnSave"), ImageButton).Visible = False
                TryCast(edititem.FindControl("imgBtnCancel"), ImageButton).Visible = False
                TryCast(edititem.FindControl("rtbSSN"), RadTextBox).ReadOnly = True
                TryCast(edititem.FindControl("rtbFstName"), RadTextBox).ReadOnly = True
                TryCast(edititem.FindControl("rtbMI"), RadTextBox).ReadOnly = True
                TryCast(edititem.FindControl("rtbLastName"), RadTextBox).ReadOnly = True
                TryCast(edititem.FindControl("rdpDOB"), RadDatePicker).DateInput.ReadOnly = True
                TryCast(edititem.FindControl("rcbMaritalStatus"), RadComboBox).Enabled = False
                TryCast(edititem.FindControl("rcbSuffix"), RadComboBox).Enabled = False
                TryCast(edititem.FindControl("rcbGender"), RadComboBox).Enabled = False
            End If

        End If
    End Sub

    Protected Sub rdfEnrollment_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormDeletedEventArgs) Handles rdfEnrollment.ItemDeleted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
            End If
        End If
    End Sub

    Protected Sub rdfEnrollment_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfEnrollment.ItemInserted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rdfEnrollment_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfEnrollment.ItemUpdated
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rdfEnrollment_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfEnrollment.PreRender
        If rdfEnrollment.Items.Count > 0 Then
            rdfEnrollment.Items(0).FireCommandEvent("Edit", "")
            rdfEnrollment.Rebind()
        End If
    End Sub

End Class
