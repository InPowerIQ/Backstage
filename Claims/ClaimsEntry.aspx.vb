'' Purpose :Entry the new claim and Manipulating the claims.

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   05-Aug-2015          Initial
''
''  Saravanan Thangaraj   27-Jul-2016          Added Address field Text and Tool tip
''
''  Vijayalakshmi.R.S     26-Dec-2016          ucAttachment changed to ucClientAttachment.
''
''  Malathy               31-Aug-2018          Added Attachment option in Audit Tab.
''
''  Malathy               29-Oct-2018          Audit tab attachment changed to CLAIM, PARTY, GROUP level
''
''  Malathy               05-Dec-2018          Added pln context for attachment in audit tab
''
''  Sangeetha              23-Jan-2019         Added imgStuInsurance,tblucIns in ajaxSettings for Student Insurance in Eligibility.
''
'' Sangeetha              29-Jan-2019         Added OnRequestStart for Student Insurance in Eligibility.  
''
'' Malathy                29-Jan-2019         Commented Ajax setting for student insurance
''
'' Malathy                06-Feb-2019         Added AJAX settings for student insurance
''
'' Malathy                15-Feb-2019         Added AJAX settings for dynamically loaded usercontrol
''
'' Anusha S               06-May-2020         Added hfDefaulttoTrdx hidden field for Rdf-Trdx conversion(eob_trial)
''
''Naveen Kumar S          07-Apr-2021         To fixed the error. While clicking the attachments in GetPlanId().
''
'' Nivetha P             29-Mar-2022          Added imgAuditAttach_OnClientClick() function for imgClaimAttach in Claim lines tab.
''=============================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports System.Web.Services.Protocols

Partial Class Claims_ClaimsEntry
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim da As New OracleDataAdapter
    Dim ds As New Data.DataSet

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPMSystem.asmx"))
        TryCast(ucClaimsEntry.FindControl("hfEditValue"), HiddenField).Value = Request("Formvalue")
        TryCast(ucClaimsEntry.FindControl("imgAuditAttach"), ImageButton).OnClientClick = "return imgAuditAttach_OnClientClick()"
        TryCast(ucClaimsEntry.FindControl("imgClaimAttach"), ImageButton).OnClientClick = "return imgAuditAttach_OnClientClick()"

        If Page.IsPostBack = False Then
            Try
                con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                Dim Query As String = " SELECT count(*) FROM user_role_privs WHERE username ='" & Session("UserName") & "' AND granted_role in ( 'ECS_ATTACH_MANAGEMENT_CLAIM') "
                cmd = New OracleCommand(Query, con)
                hfAttachRoleCnt.Value = cmd.ExecuteScalar().ToString
            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        TryCast(ucClaimsEntry.FindControl("hfDefaultToTrdx"), HiddenField).Value = Request("DefaultToTrdx")
    End Sub

    ''getting plan and grp id for attachment
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAttachmentId(ByVal planPrtID As String) As String
        Dim con As New OracleConnection
        Dim l_ConnStr As New ConnString
        Dim cmd As New OracleCommand
        Dim drRecords As OracleDataReader
        Dim l_claimAttach As String = ""
        Dim l_grp_id As String = String.Empty
        Dim l_pln_id As String = String.Empty
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Dim query As String = " SELECT " & _
                                         "   ( SELECT att_pkg.get_prt_grp_id (:P_PLN_PRT_ID)   FROM dual )  l_grpID " & _
                                         ",  ( SELECT att_pkg.get_prt_pln_id(:P_PLN_PRT_ID) FROM dual )  l_plnID " & _
                                  " FROM " & _
                                            " dual "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.VarChar).Value = planPrtID
            drRecords = cmd.ExecuteReader()

            If drRecords.HasRows Then
                drRecords.Read()
                l_grp_id = drRecords("l_grpID").ToString
                l_pln_id = drRecords("l_plnID").ToString
            End If
            l_claimAttach = String.Format("{0}|{1}", l_grp_id, l_pln_id)
        Catch ex As Exception
            cmd.Dispose()
            con.Close()
        End Try
        Return l_claimAttach
    End Function

    '' Added by Malathy on 30-Nov-2018 - To get plan ID
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanID(ByVal clmHdrId As String)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim result As String = ""
        Dim dr As OracleDataReader
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR,Session Expired"
            Return result
        End If

        Try
            con.Open()

            Dim query As String = " SELECT att_pkg.get_clm_det_pln_id(cd.clm_det_id) plnId FROM claim_details cd WHERE cd.clm_hdr_id= " & clmHdrId

            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                While dr.Read
                    If result = "" Then
                        result = dr("plnId").ToString
                    Else
                        result = result + "," + dr("plnId").ToString
                    End If
                End While
                dr.Close()
            Else
                result = "ERROR,NO_RECORD"
            End If
            dr.Dispose()

        Catch ex As Exception
            result = "ERROR," + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub rgClaimLines_OnAjaxRequest(ByVal sender As Object, ByVal e As AjaxRequestEventArgs)
        TryCast(ucClaimsEntry.FindControl("rgClaimLines"), RadGrid).Rebind()
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If (hfAttachRoleCnt.Value = "0") Then
            Dim rwAttachment As RadWindow = TryCast(ucClientAttachment.FindControl("rwAttachment"), RadWindow)
            Dim rgAttachment As RadGrid = TryCast(rwAttachment.Controls(0).FindControl("rgAttachment"), RadGrid)
            rgAttachment.MasterTableView.GetColumn("AttachmtDeleteColumn").HeaderStyle.Width = 0
            rgAttachment.MasterTableView.GetColumn("EditAttachCommandColumn").HeaderStyle.Width = 0
            rgAttachment.MasterTableView.GetColumn("AttachmtDeleteColumn").ItemStyle.Width = 0
            rgAttachment.MasterTableView.GetColumn("EditAttachCommandColumn").ItemStyle.Width = 0
            Dim cmdItem As GridCommandItem = DirectCast(rgAttachment.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Visible = False
        End If
    End Sub
End Class
