
'=====================================================================================
'' Purpose : To Print  the Accumulator Buckets 
''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj  01-Jan-2016           Initial
''
''  Malathy              23-May-2016           Initial
''
'' Nandhinidevi          13-sep-2016           Added Stylesheet

'' Reshma.R              11-Oct-2016           To add Ajax Loading Panel

'' M.Ushanandhini        09-Mar-2017           Changed "DELIMITEDDATA+DELIMITED_HDR=NO" to "DELIMITEDDATA_ONLY" 

'' S.Karthiga            29-Nov-2018           Changed Report Calling Path via New Web Service,Added Mandatory field in groupnum
''      
'' S.Karthiga            12-Aug-2019           To fixed alignment issue
''
'' M.Sangeetha           02-Jan-2020           To add Member ID column
'=====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports ReportsWS
Partial Class Claims_AccumulatorBuckets
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rcbGroupNum.Focus()
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    'Protected Sub rbPdf_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPdf.Click
    '    CheckValidaion("N", "PDF")
    'End Sub

    'Protected Sub rbExcel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbExcel.Click
    '    CheckValidaion("Y", "DELIMITEDDATA+DELIMITED_HDR=NO")
    'End Sub

    'Public Sub CheckValidaion(ByVal p_for_excel As String, ByVal ReportType As String)
    '    Dim param As String = String.Empty
    '    Dim EffDate As String = String.Empty
    '    Dim TermDate As String = String.Empty

    '    If rcbGroupNum.Text = "" Then
    '        hfSelGrpID.Value = ""
    '        rtbGrpName.Text = ""
    '    End If

    '    If rcbSSN.Text = "" Then
    '        hfSelPtyID.Value = ""
    '        rtbPartyName.Text = ""
    '    End If

    '    If Not rdpEffectiveDate.SelectedDate Is Nothing Then
    '        EffDate = Format(rdpEffectiveDate.SelectedDate, "dd-MMM-yyyy").ToUpper
    '    End If
    '    If Not rdpTerminationDate.SelectedDate Is Nothing Then
    '        TermDate = Format(rdpTerminationDate.SelectedDate, "dd-MMM-yyyy").ToUpper
    '    End If

    '    If ReportType = "PDF" Then
    '        param = "+p_grp_id=" & hfSelGrpID.Value & "+p_pty_id=" & hfSelPtyID.Value & "+p_eff_date=" & EffDate & "+p_term_date=" & TermDate & "+p_for_excel=" & p_for_excel
    '    ElseIf ReportType = "DELIMITEDDATA+DELIMITED_HDR=NO" Then
    '        param = "+p_for_excel=" & p_for_excel
    '        If hfSelGrpID.Value <> "" Then
    '            param = param + "+p_grp_id=" & hfSelGrpID.Value
    '        End If
    '        If hfSelPtyID.Value <> "" Then
    '            param = param + "+p_pty_id=" & hfSelPtyID.Value
    '        End If
    '        If Not rdpEffectiveDate.SelectedDate Is Nothing Then
    '            param = param + "+p_eff_date=" & EffDate
    '        End If
    '        If Not rdpTerminationDate.SelectedDate Is Nothing Then
    '            param = param + "+p_term_date=" & TermDate
    '        End If
    '    End If

    '    report.RunReport("accum_buckets", ReportType, param)
    'End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetrcbSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim grpID As String = ""
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        If context("GrpID").ToString = "" Then
            grpID = "null"
        Else
            grpID = context("GrpID").ToString
        End If



        If context("matchStr").ToString <> "" Then

            matchStr = context("matchStr").ToString.ToUpper
            If context("matchStr").ToString.StartsWith("%") Or context("matchStr").ToString.EndsWith("%") Then
                EnterKeyCond = String.Format(" ( p.fid_ssn LIKE '{0}' OR p.member_id LIKE '{0}')", matchStr)
            Else
                EnterKeyCond = String.Format(" ( p.fid_ssn LIKE '%{0}%' OR p.member_id LIKE '%{0}%')", matchStr)
            End If

            query = " SELECT " &
                            " p.fid_ssn " &
                            " , p.member_id" &
                            " , p.first_name " &
                            " , p.name	  " &
                            " , p.pty_id  " &
                            " , SUBSTR(pty_pkg.get_pty_name(p.pty_id), 1, 128)    FullName" &
                " FROM " &
                            " parties  p " &
                " WHERE " &
                            " pty_pkg.pty_is_employee(p.pty_id)='TRUE' " &
                            " AND p.pty_id IN" &
                                                "( " &
                                                    " SELECT " &
                                                        " distinct pty_id " &
                                                    " FROM " &
                                                        " group_insured where grp_id = nvl(" & grpID & ", grp_id ) " &
                                                " ) " &
                            " AND " &
                          EnterKeyCond &
                " ORDER BY " &
                            " p.name, p.first_name "

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daSSN As New OracleDataAdapter(cmd)
            Dim dtSSN As New DataTable()

            Try
                con.Open()
                daSSN.Fill(dtSSN)
                For Each dtRow As DataRow In dtSSN.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("first_name") = dtRow("first_name").ToString()
                    itemData.Attributes("member_id") = dtRow("member_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("FullName") = dtRow("FullName").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtSSN.Dispose()
                daSSN.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function
    '' Added By S.Karthiga On 11-29-2018 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunAccumulatorBucketsReport(ByVal param As String, ByVal RptFormat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "AccumBuckets", param, RptFormat)
        Return OutFileName
    End Function
End Class
