''================================================================================================================================
' Purpose : To add Bank Accounts.
'
''Modification History:
'
' Who             When           What
''--------        -------        -------
''Siddharth       14-oct-14      Initial
''Siddharth       06-oct-15      Create a separate model for performance issue.
''Siddharth       11-Nov-15      Clear all connection on page unload event.
''Palani          23-Jun-16      Revisit
''Nandini R       28-Sep-22      Added new tabs - Address and ACH Agreements for EFT.
''================================================================================================================================
' Grid used
' 1. rgBnkAccnts - EntityDataSource - edsBankAccnt, edsSignature

''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services

Partial Class Admin_BankAccounts
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsBankAccnt.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimsModel")
        sdsSignatures.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))

        '------ Addess User Control Functionality Start --------------------- '
        TryCast(ucAddress.FindControl("hfAdrContextId"), HiddenField).Value = "BNK_ACC_ID"
        TryCast(ucAddress.FindControl("hfAdrContextValue"), HiddenField).Value = hfBankAccid.Value
        TryCast(TryCast(ucAddress.FindControl("rgAddress"), RadGrid).Columns.FindByUniqueName("DeleteAddress"), GridButtonColumn).Visible = False
        '------ Addess User Control Functionality End ------------------------ '       

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
    End Sub

    Protected Sub imgAdd_OnClick(sender As Object, e As System.EventArgs)
        hfBankAccid.Value = ""
        TryCast(ucAddress.FindControl("hfAdrContextValue"), HiddenField).Value = ""
        TryCast(ucAddress.FindControl("rgAddress"), RadGrid).Rebind()
        rgACHAgreements.Rebind()
    End Sub

    Protected Sub rdfBankAccnt_ItemCommand(sender As Object, e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfBankAccnt.ItemCommand
        Dim cbReconcile As CheckBox = DirectCast(e.DataFormItem.FindControl("cbReconcile"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsBankAccnt.InsertParameters("RECONCILIATION_FLAG").DefaultValue = IIf(cbReconcile.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsBankAccnt.UpdateParameters("RECONCILIATION_FLAG").DefaultValue = IIf(cbReconcile.Checked = True, "Y", "N")
        End If
    End Sub

    Protected Sub btnBnkAccnt_Click(sender As Object, e As System.EventArgs) Handles btnBnkAccnt.Click
        rdfBankAccnt.Rebind()
    End Sub

    Protected Sub rdfBankAccnt_ItemCreated(sender As Object, e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfBankAccnt.ItemCreated
        If rdfBankAccnt.IsItemInserted Then
            Dim rtbBankCode As RadTextBox = TryCast(e.Item.FindControl("rtbBankCode"), RadTextBox)
            rtbBankCode.Focus()
        End If
    End Sub

    Protected Sub rdfBankAccnt_ItemDeleted(sender As Object, e As Telerik.Web.UI.RadDataFormDeletedEventArgs) Handles rdfBankAccnt.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rdfBankAccnt_ItemInserted(sender As Object, e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfBankAccnt.ItemInserted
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

    Protected Sub rdfBankAccnt_ItemUpdated(sender As Object, e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfBankAccnt.ItemUpdated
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

    Protected Sub rdfBankAccnt_PreRender(sender As Object, e As System.EventArgs) Handles rdfBankAccnt.PreRender
        If rdfBankAccnt.Items.Count > 0 Then
            rdfBankAccnt.Items(0).FireCommandEvent("Edit", "")
            rdfBankAccnt.Rebind()
            TryCast(ucAddress.FindControl("rgAddress"), RadGrid).Rebind()
            hfRoutingNum.Value = TryCast(rdfBankAccnt.Items(0).FindControl("rtbABA"), RadTextBox).Text.Trim()
            hfAccountNum.Value = TryCast(rdfBankAccnt.Items(0).FindControl("rtbAccountNo"), RadTextBox).Text
            hfZip.Value = TryCast(rdfBankAccnt.Items(0).FindControl("rtbZip"), RadTextBox).Text.Trim()
            hfDescription.Value = TryCast(rdfBankAccnt.Items(0).FindControl("rtbDescription"), RadTextBox).Text
        End If
        hfBankName.Value = ""
    End Sub

    Protected Sub edsBankAccnt_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBankAccnt.Inserted
        If e.Exception Is Nothing Then
            hfBankAccid.Value = TryCast(e.Entity, AdmClaimsModel.BANK_ACCOUNTS).BNK_ACC_ID
            TryCast(ucAddress.FindControl("hfAdrContextValue"), HiddenField).Value = TryCast(e.Entity, AdmClaimsModel.BANK_ACCOUNTS).BNK_ACC_ID
        End If
    End Sub

    Protected Sub edsBankAccnt_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsBankAccnt.Inserting
        Dim l_BankAccounts = TryCast(e.Entity, AdmClaimsModel.BANK_ACCOUNTS)
        If l_BankAccounts IsNot Nothing Then
            l_BankAccounts.BNK_ACC_CODE = l_BankAccounts.BNK_ACC_CODE
        End If
    End Sub

    Protected Sub edsBankAccnt_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsBankAccnt.Updating
        Dim l_BankAccounts = TryCast(e.Entity, AdmClaimsModel.BANK_ACCOUNTS)
        If l_BankAccounts IsNot Nothing Then
            l_BankAccounts.BNK_ACC_CODE = l_BankAccounts.BNK_ACC_CODE
        End If
    End Sub

    Protected Sub edsBankAccnt_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsBankAccnt.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        If hfBankAccid.Value <> "" Then
            rdfBankAccnt.IsItemInserted = False
        End If
        e.DataSource.Where += "it.BNK_ACC_ID=" & If(hfBankAccid.Value = "", "0", hfBankAccid.Value)
    End Sub

    Protected Sub rtsBnkAccnt_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsBnkAccnt.TabClick
        If rtsBnkAccnt.SelectedTab.Value = "ACHAgreements" Then
            rgACHAgreements.Rebind()
        End If
    End Sub
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function EditACHAgreements(ByVal achID As String) As String
        Dim con As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim retVal As String = ""
        Dim query As String = ""
        Try
            con.Open()
            If achID <> "" Then
                query = " SELECT COUNT(*) FROM era_transactions WHERE cli_ach_agr_id = :P_ACH_AGR_ID OR prov_ach_agr_id = :P_ACH_AGR_ID  "
                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_ACH_AGR_ID", OracleType.Number, 10).Value = achID
                retVal = cmd.ExecuteScalar
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal
    End Function

    Public Class ACHAgreements
        Private _achID As String
        Public Property achID() As String
            Get
                Return Me._achID
            End Get
            Set(ByVal value As String)
                If Me._achID <> value Then
                    Me._achID = value
                End If
            End Set
        End Property
    End Class
End Class