'================================================================================================================================
' Purpose : To Print Debit/Credit Memo Report in Excel and PDF.
''==================================================
''   Who              When           What
'' --------         -------        -------
''  RamSekar.K      18-Jul-16       Initial
''
''  Poorna.K        27-Sep-16       Add Ajax Panel
''
''  Meena B         19-Aug-19       Rdf to Trdx Conversion and TrdxReport calling via New Webservice call and  validation for optional parameters
'' =================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data

Partial Class ReportsMenu_ViewDebitCreditMemoReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage
    Dim MemoType As String = ""
    Dim ApprovedFlag As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.TabIndex = 7
        rbAll.Focus()
        rbGenerateExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunViewDtcrMemosReport(ByVal format As String, ByVal trdxParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "ViewDtcrMemos", trdxParamList, format)
        Return OutFileName
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBillLocation(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Query As String
        Dim match As String = ""
        Dim whereCond As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("grp_id").ToString <> "" Then

            match = context("match").ToString.ToUpper & "%"
            whereCond = String.Format(" AND ( rep_loc_code LIKE '{0}' OR description LIKE '{0}' ) ", match)

            Query = " SELECT " & _
                             "  rep_loc_id " & _
                             "  , rep_loc_code " & _
                             " 	, description " & _
                    " FROM   " & _
                             "  reporting_locations " & _
                    " WHERE  " & _
                             "  grp_id = " & context("grp_id").ToString &
                                whereCond &
                    " ORDER BY " & _
                             "  rep_loc_code "

            Dim conLocation As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmdLocation As New OracleCommand(Query, conLocation)
            Dim daLocation As New OracleDataAdapter(cmdLocation)
            Dim dtLocation As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                conLocation.Open()
                daLocation.Fill(dtLocation)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtLocation.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("rep_loc_code").ToString()
                    itemData.Value = dtRow("rep_loc_id").ToString()
                    itemData.Attributes("rep_loc_code") = dtRow("rep_loc_code").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtLocation.Dispose()
                daLocation.Dispose()
                cmdLocation.Dispose()
                conLocation.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Query As String
        Dim match As String = ""
        Dim whereCond As String = ""
        Dim GrpID As String = ""
        Dim RepLocID As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("match").ToString <> "" Then

            match = context("match").ToString.ToUpper & "%"
            whereCond = String.Format(" AND ( fid_ssn LIKE '{0}' OR pty_num LIKE '{0}' OR first_name LIKE '{0}' OR name LIKE '{0}' ) ", match)

            If context("grp_id").ToString <> "" Then
                GrpID = context("grp_id").ToString
            Else
                GrpID = "NULL"
            End If

            If context("rep_loc_id").ToString <> "" Then
                RepLocID = context("rep_loc_id").ToString
            Else
                RepLocID = "NULL"
            End If

            Query = " SELECT " & _
                             "  pty_id " & _
                             "  , fid_ssn " & _
                             " 	, pty_num " & _
                             " 	, first_name " & _
                             " 	, name " & _
                             " 	, name || decode(first_name, null, '', ', ') || first_name ptyName " & _
                    " FROM   " & _
                             " 	parties " & _
                    " WHERE  " & _
                             " 	pty_id  in (  " & _
                             " 		SELECT  " & _
                             " 			gi.pty_id " & _
                             " 		FROM   " & _
                             " 			reporting_locations rl " & _
                             " 			, group_insured gi " & _
                             "      WHERE " & _
                             " 			rl.rep_loc_id = decode(" & RepLocID & ", null , rl.rep_loc_id, " & RepLocID & " ) " & _
                             " 			AND rl.grp_id = decode(" & GrpID & " , null, rl.grp_id, " & GrpID & " ) " & _
                             " 			AND gi.grp_id = rl.grp_id " & _
                             "          ) " & _
                                whereCond &
                    " ORDER BY " & _
                             " 	pty_num "

            Dim conSSN As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmdSSN As New OracleCommand(Query, conSSN)
            Dim daSSN As New OracleDataAdapter(cmdSSN)
            Dim dtSSN As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                conSSN.Open()
                daSSN.Fill(dtSSN)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtSSN.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("pty_num") = dtRow("pty_num").ToString()
                    itemData.Attributes("first_name") = dtRow("first_name").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("ptyName") = dtRow("ptyName").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtSSN.Dispose()
                daSSN.Dispose()
                cmdSSN.Dispose()
                conSSN.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
