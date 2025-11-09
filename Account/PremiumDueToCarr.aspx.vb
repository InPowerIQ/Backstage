'================================================================================================================================
' Purpose : Report for premium due to carriers.

'   Who             When           What
'' --------        -------        -------
''  Karthik        29-Dec-15       Intial
'' 
''  Nandhinidevi    16-sep-2016     Added a Ajax Loading Panel and Revisit.
''
''  Suganya R       23-Jun-2020    Changed Report calling path via ReportsWS web service.
'' ==============================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class Account_PremiumDueToCarr
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientBlur = "rcbGroup_OnClientBlur"
        rcbGroup.TabIndex = 4
        Dim rcbParties As RadComboBox = TryCast(ucParties.FindControl("rcbParties"), RadComboBox)
        Dim hfPartyType As HiddenField = TryCast(ucParties.FindControl("hfPartyType"), HiddenField)
        hfPartyType.Value = "'CAR'"
        rcbParties.Width = 250
        rcbParties.OnClientSelectedIndexChanged = "rcbParties_OnClientSelectedIndexChanged"
        rcbParties.OnClientBlur = "rcbParties_OnClientBlur"
        rcbParties.TabIndex = 3
        If Not Page.IsPostBack Then
            rntbBillMonth.Value = Date.Today.Month
            rntbBillYear.Value = Date.Today.Year
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~\wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    ''Added by Suganya R on 23-Jun-2020 for Changed Report calling path via ReportsWS web service
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPremiumDueToCarrReport(ByVal trdxparamlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "PremiumDueToCarrier", trdxparamlist, "pdf")
        Return OutFileName
    End Function

    'Protected Sub rbGenRep_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGenRep.Click
    '    Dim result, reportname, paramlist As String
    '    Dim rcbParties As RadComboBox = TryCast(ucParties.FindControl("rcbParties"), RadComboBox)
    '    Dim p_bill_date As String = Format(DateTime.Parse(rntbBillMonth.Value.ToString + "-01-" + rntbBillYear.Value.ToString), "MM-dd-yyyy")
    '    reportname = "premium_due_to_carrier"
    '    paramlist = "+p_bill_date=" + p_bill_date + "+P_grp_id=" + hfGrpID.Value + "+p_carrier_pty_id=" + hfPtyId.Value
    '    result = wsBackStage.RunReport(reportname, "PDF", paramlist)
    '    If result.ToUpper <> "SUCCESS" Then
    '        hfExceptionMess.Value = result
    '        ScriptManager.RegisterStartupScript(Me, [GetType](), "displayalertmessage", "Showalert();", True)
    '    End If
    'End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetParties(ByVal sortExpression As String, ByVal filterCond As String) As Generic.List(Of Parties)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim PartiesList As New System.Collections.Generic.List(Of Parties)
        Dim daParties As New OracleDataAdapter
        Dim dtParties As New DataTable
        Dim l_parties As New Parties

        If HttpContext.Current.Session("username") Is Nothing Then
            l_parties = New Parties
            l_parties.ErrMsg = "Session Expired"
            PartiesList.Add(l_parties)
            Return PartiesList
        End If

        If sortExpression = "" Then
            sortExpression = "p.pty_num, p.name"
        End If
        Try
            query = " SELECT " & _
                              "   p.pty_num " & _
                              " , p.pty_id " & _
                              " , p.name " & _
                        " FROM " & _
                              " parties p " & _
                        " WHERE " & _
                            " p.pty_id IN (select pty_id from party_usages ps, party_types pt where ps.pty_typ_id = pt.pty_typ_id AND pt.pty_typ_code = 'CAR') " & filterCond.ToUpper & _
                        " ORDER BY " & sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daParties.SelectCommand = cmd
            daParties.Fill(dtParties)
            For Each drParties As DataRow In dtParties.Rows
                l_parties = New Parties
                l_parties.pty_id = drParties("pty_id").ToString
                l_parties.pty_num = drParties("pty_num").ToString
                l_parties.Name = drParties("name").ToString
                l_parties.ErrMsg = "SUCCESS"
                PartiesList.Add(l_parties)
            Next
        Catch ex As Exception
            l_parties = New Parties
            l_parties.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PartiesList.Add(l_parties)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return PartiesList
    End Function

    Public Class Parties
        Private _pty_id As String
        Private _pty_num As String
        Private _Name As String
        Private _ErrMsg As String

        Public Property pty_id As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property pty_num As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
                End If
            End Set
        End Property

        Public Property Name As String
            Get
                Return _Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
