
'========================================================================
' Purpose : Confinemnents
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
'' Malathy          17-May-16        Initial 
''   
'' Nandhinidevi     15-sep-2016      Added Stylesheet
''
'' Keerthana A      30-Dec-2019      Made changes for Member ID.
''
'' Sahimeenal K     25-Mar-2020      To change the datatype of oracleParameter VarChar to Char
''=======================================================================
Imports Telerik
Imports Telerik.Web.UI
Imports System.Globalization
Imports System.Data.OracleClient
Imports System.Data


Partial Class Claims_Confinements
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim pErrMsg, confcode As New OracleParameter
    Dim l_confcode As String
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsConfinements.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimPrecertModel")
        edsPrecert.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimPrecertModel")
        con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        TryCast(ucPartyTypeSearch.FindControl("hfPtyType"), HiddenField).Value = "INS"
    End Sub

    Protected Sub rdfConfinements_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfConfinements.ItemCommand
        If e.CommandName = "InitInsert" Then
            HfConfid.Value = ""
        End If
        If e.CommandName = "PerformInsert" Then
            edsConfinements.InsertParameters("PATIENT_PTY_ID").DefaultValue = hfConfPatientID.Value
            edsConfinements.InsertParameters("PRE_CERT_ID").DefaultValue = DirectCast(e.DataFormItem.FindControl("rcbPrecert"), RadComboBox).SelectedValue
        ElseIf e.CommandName = "Update" Then
            edsConfinements.UpdateParameters("PATIENT_PTY_ID").DefaultValue = hfConfPatientID.Value
        End If
    End Sub

    Protected Sub btnSelcon_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSelcon.Click
        rdfConfinements.Rebind()
    End Sub

    Protected Sub edsConfinements_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsConfinements.Inserted
        If e.Exception Is Nothing Then
            HfConfid.Value = TryCast(e.Entity, ClaimPrecertModel.CONFINEMENTS).CONF_ID
        End If
    End Sub

    Protected Sub edsConfinements_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsConfinements.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        If HfConfid.Value <> "" Then
            rdfConfinements.IsItemInserted = False
        End If
        e.DataSource.Where += "it.CONF_ID=" & If(HfConfid.Value = "", "0", HfConfid.Value)
    End Sub

    Protected Sub rdfConfinements_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfConfinements.ItemCreated
        If HfConfid.Value = "" Then
            If TypeOf e.Item Is RadDataFormInsertItem Then
                Dim insertitem As RadDataFormInsertItem = TryCast(e.Item, RadDataFormInsertItem)
                DirectCast(insertitem.FindControl("rtbPatientName"), RadTextBox).Text = ""
                DirectCast(insertitem.FindControl("rcbPatientSSN"), RadComboBox).Focus()
                TryCast(insertitem.FindControl("rbtnCancel"), RadButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        Else
            If TypeOf e.Item Is RadDataFormEditableItem Then
                Dim editItem As RadDataFormEditableItem = TryCast(e.Item, RadDataFormEditableItem)
                DirectCast(editItem.FindControl("rtbPatientName"), RadTextBox).Text = HfPtyName.Value
                DirectCast(editItem.FindControl("rdpAdmissionDate"), RadDatePicker).Focus()
                TryCast(editItem.FindControl("rbtnDelete"), RadButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rdfConfinements_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormDeletedEventArgs) Handles rdfConfinements.ItemDeleted

        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            HfConfid.Value = ""
        End If
    End Sub

    Protected Sub rdfConfinements_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfConfinements.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rdfConfinements_ItemInserting(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfConfinements.ItemInserting
        getConfCode()
        edsConfinements.InsertParameters("CONF_CODE").DefaultValue = l_confcode
    End Sub

    Protected Sub rdfConfinements_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfConfinements.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rdfConfinements_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfConfinements.PreRender
        If rdfConfinements.Items.Count > 0 Then
            rdfConfinements.Items(0).FireCommandEvent("Edit", "")
            rdfConfinements.Rebind()
        Else
            If Not rdfConfinements.IsItemInserted Then
                rdfConfinements.IsItemInserted = True
                rdfConfinements.Rebind()
            End If
        End If
    End Sub

    Protected Sub edsPrecert_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPrecert.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.PATIENT_PTY_ID=" & If(hfConfPatientID.Value = "", "0", hfConfPatientID.Value)

    End Sub
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-25-2020 By Sahimeenal K
    'Named Routines Start
    Function getConfCode() As String

        Try
            Dim query As String = " DECLARE " & _
                                            " l_conf_code varchar2(10) ; " & _
                                             " l_last_code number ; " & _
                                " BEGIN " & _
   " /* Select count of records for this patient */ " & _
                                 " BEGIN " & _
                                            " Select NVL(MAX(TO_NUMBER(conf_code)), 0) " & _
                                            " INTO l_last_code " & _
                                " FROM confinements " & _
                                " WHERE patient_pty_id = " & hfConfPatientID.Value & "; " & _
                                            " Exception " & _
                                            " WHEN NO_DATA_FOUND THEN " & _
                                            " l_last_code := 0 ; " & _
                                            " WHEN OTHERS THEN " & _
                                            "   :P_MESSAGE := 'Error: ' || SQLERRM ; " & _
                                            "   RETURN ; " & _
                                            " END ; " & _
    " /* Add 1 to l_cnt  */ " & _
                                            " l_conf_code := LTRIM(RTRIM(TO_CHAR(l_last_code+1))) ; " & _
                                            " :P_CONF_CODE := l_conf_code ;     " & _
                                            " :P_MESSAGE := 'SUCCESS'; " & _
                                            " EXCEPTION " & _
                                             " WHEN OTHERS THEN " & _
                                            "  :P_MESSAGE := 'Error: ' || SQLERRM  ; " & _
                                            " END; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            pErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 1200)
            pErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pErrMsg)
            confcode = New OracleParameter("P_CONF_CODE", OracleType.Char, 1200)
            confcode.Direction = ParameterDirection.Output
            cmd.Parameters.Add(confcode)
            cmd.ExecuteNonQuery()
            pErrMsg.Value = pErrMsg.Value.ToString().Trim()
            confcode.Value = confcode.Value.ToString().Trim()
            If pErrMsg.Value = "SUCCESS" Then
                l_confcode = confcode.Value
            Else
                RadAjaxManager.GetCurrent(Me).Alert(pErrMsg.Value.Replace("""", "'"))
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return l_confcode
    End Function

    Protected Sub rcbPatientSSN_OnSelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        Dim rcbPatientSSN As RadComboBox = TryCast(sender, RadComboBox)
        Dim rcbPrecert As RadComboBox = TryCast(rcbPatientSSN.NamingContainer.FindControl("rcbPrecert"), RadComboBox)
        rcbPrecert.Items.Clear()
        rcbPrecert.DataBind()
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
