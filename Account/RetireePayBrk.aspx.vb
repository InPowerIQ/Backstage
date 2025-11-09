'================================================================================================================================
' Purpose : Report for Retiree Payment Breakdown.

'   Who             When           What
'' --------        -------        -------
''  Karthik        25-Dec-15       Intial
'' 
''  Karthik        16-Sep-16       Revisit, Loading panel changes.
''
''Uma Maheswari K   12-Dec-19     Fixed Session Expired issue.
''
''Uma Maheswari K   12-Dec-19    Made changes for Member ID.
''
'' Sruthi G         10/16/2020      RDF to Trdx Conversion
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports ReportsWS

Partial Class Account_RetireePayBrk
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
        rcbGroup.TabIndex = 1
        Dim rcbLocation As RadComboBox = TryCast(ucLocationForGrid.FindControl("rcbLocation"), RadComboBox)
        rcbLocation.OnClientSelectedIndexChanged = "rcbLocation_OnClientSelectedIndexChanged"
        rcbLocation.OnClientBlur = "rcbLocation_OnClientBlur"
        rcbLocation.Width = 150
        rcbLocation.TabIndex = 2
        If hfGrpID.Value = "" Then
            rcbLocation.Enabled = False
        End If
        If hfGrpID.Value = "" And hfRepLocID.Value = "" Then
            rcbParty.Enabled = False
        End If
        If Not Page.IsPostBack Then
            rcbGroup.Focus()
            rbGenerateExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunRetireePayBrk(ByVal param As String, ByVal Format As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "RetireePymBrk", param, Format)
        Return OutFileName
    End Function
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = context("matchStr").ToString.ToUpper

        If context("matchStr").ToString <> "" Then
            If context("matchStr").ToString.StartsWith("%") Or context("matchStr").ToString.EndsWith("%") Then
                EnterKeyCond = String.Format(" ( p.pty_num like '{0}%' OR p.name LIKE '{0}%' OR p.first_name LIKE '{0}%' OR p.fid_ssn LIKE '{0}' OR p.member_id LIKE '{0}')", matchStr)
            Else
                EnterKeyCond = String.Format(" ( p.pty_num like '{0}%' OR p.name LIKE '{0}%' OR p.first_name LIKE '{0}%' OR p.fid_ssn LIKE '%{0}%' OR p.member_id LIKE '%{0}%')", matchStr)
            End If
        End If


        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                             " p.pty_num " &
                             " , p.name " &
                             " , p.first_name " &
                             " , p.pty_id " &
                             " , p.fid_ssn " &
                             " , p.member_id " &
                    " FROM " &
                             " parties p " &
                    " WHERE " &
                             EnterKeyCond &
                             " AND pty_id IN " &
                                " (SELECT " &
                                    " gi.pty_id " &
                                " FROM " &
                                    " group_insured gi " &
                                    " ,reporting_locations rl " &
                                " WHERE " &
                                    " gi.grp_id= " & context("grp_id") &
                                    " AND gi.cobra_flag = 'Y'" &
                                    " AND gi.grp_id = rl.grp_id " &
                                    " AND rl.rep_loc_id= " & IIf(context("rep_loc_id") <> "", context("rep_loc_id"), "rl.rep_loc_id") & ")" &
                    " ORDER BY " &
                             " p.pty_num"


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daParties As New OracleDataAdapter(cmd)
            Dim dtParties As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daParties.Fill(dtParties)

                If endOffset > dtParties.Rows.Count Then
                    endOffset = dtParties.Rows.Count
                End If

                If endOffset = dtParties.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtParties.Rows(DataItem)("fid_ssn").ToString()
                    itemData.Value = dtParties.Rows(DataItem)("pty_id").ToString()
                    itemData.Attributes("firstName") = dtParties.Rows(DataItem)("first_name").ToString()
                    itemData.Attributes("name") = dtParties.Rows(DataItem)("name").ToString()
                    itemData.Attributes("pty_num") = dtParties.Rows(DataItem)("pty_num").ToString()
                    itemData.Attributes("member_id") = dtParties.Rows(DataItem)("member_id").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("err_msg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtParties.Dispose()
                daParties.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPartyList(ByVal sortExpression As String, ByVal filterCond As String, ByVal grp_id As String, ByVal rep_loc_id As String) As Generic.List(Of Parties)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim PartiesList As New System.Collections.Generic.List(Of Parties)
        Dim daParties As New OracleDataAdapter
        Dim dsParties As New DataSet
        Dim l_pty_list As New Parties

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_pty_list = New Parties
            l_pty_list.ErrMsg = "Session Expired"
            PartiesList.Add(l_pty_list)
            Return PartiesList
        End If

        If sortExpression = "" Then
            sortExpression = " p.pty_num "
        End If
        Try
            query = " SELECT " & _
                             " p.pty_num " & _
                             " , p.name " & _
                             " , p.first_name " & _
                             " , p.pty_id " & _
                             " , p.fid_ssn " & _
                             " , p.member_id " & _
                    " FROM " & _
                             " parties p " & _
                    " WHERE " & _
                             " pty_id IN " & _
                                " (SELECT " & _
                                    " gi.pty_id " & _
                                " FROM " & _
                                    " group_insured gi " & _
                                    " ,reporting_locations rl " & _
                                " WHERE " & _
                                    " gi.grp_id= " & grp_id & _
                                    " AND gi.cobra_flag = 'Y'" & _
                                    " AND gi.grp_id = rl.grp_id " & _
                                    " AND rl.rep_loc_id= " & IIf(rep_loc_id <> "", rep_loc_id, "rl.rep_loc_id") & ")" & _
                                filterCond.ToUpper & _
                    " ORDER BY " & _
                             sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daParties.SelectCommand = cmd
            daParties.Fill(dsParties)
            For Each drParties As DataRow In dsParties.Tables(0).Rows
                l_pty_list = New Parties
                l_pty_list.fid_ssn = drParties("fid_ssn").ToString
                l_pty_list.pty_num = drParties("pty_num").ToString
                l_pty_list.first_name = drParties("first_name").ToString
                l_pty_list.name = drParties("name").ToString
                l_pty_list.pty_id = drParties("pty_id").ToString
                l_pty_list.member_id = drParties("member_id").ToString
                l_pty_list.ErrMsg = "SUCCESS"
                PartiesList.Add(l_pty_list)
            Next
        Catch ex As Exception
            l_pty_list = New Parties
            l_pty_list.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PartiesList.Add(l_pty_list)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return PartiesList
    End Function

    Public Class Parties
        Private _fid_ssn As String
        Private _pty_num As String
        Private _first_name As String
        Private _name As String
        Private _pty_id As String
        Private _member_id As String
        Private _ErrMsg As String

        Public Property fid_ssn As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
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

        Public Property first_name As String
            Get
                Return _first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property name As String
            Get
                Return _name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property pty_id As String
            Get
                Return _pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property
        Public Property member_id As String
            Get
                Return _member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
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

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class
