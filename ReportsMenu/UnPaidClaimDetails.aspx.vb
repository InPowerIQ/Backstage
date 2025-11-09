'=====================================================================================
'' Purpose :To Print UnPaid Claim Details.

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   24-Jun-2016          Initial
''  Vignesh               16-Sep-2016          To Add Ajax Loading Panel.
''
''  Kavitha N             30-Jan-2019         Added Button(rbPrintExcel) for new Report UnPaidClmDetRepXls
''
''  Sarulatha T S         11-Feb-2019          Rdf to Trdx Conversion for pdf report and called UnpaidClmDetRep report for both pdf and excel
'======================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports ReportsWS
Partial Class ReportsMenu_UnPaidClaimDetails
    Inherits System.Web.UI.Page
    Dim rcbGroup As RadComboBox
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsReportClaims.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        rcbGroup = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroupSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroupOnClientDropDownClosed"
        rcbGroup.Width = System.Web.UI.WebControls.Unit.Pixel(150)
        rcbGroup.TabIndex = "4"
        rdpReceivedDateFrom.Focus()
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function Get_Treaties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format("  try.description like '{0}'", matchStr)

        If context("matchStr").ToString <> "" Then


            query = " SELECT " &
                                "   try.try_id	 " &
                                " , try.description " &
                                " , SUBSTR(PTY_PKG.GET_PTY_NAME(try.pty_id),1, 255) CarrierFull" &
                    " FROM " &
                                " treaties        try " &
                    " WHERE " & EnterKeyCond &
                    " ORDER BY " &
                            " CarrierFull ASC"


            Dim con As New OracleConnection
            Dim l_sqlConnStr As New ConnString
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                con.Open()
                daStud.Fill(dtStud)

                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("description").ToString()
                    itemData.Value = dtRow("try_id").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    itemData.Attributes("CarrierFull") = dtRow("CarrierFull").ToString()
                    itemData.Attributes("try_id") = dtRow("try_id").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetLocation(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim Query As String = ""
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        If context("matchStr").ToString <> "" Then
            EnterKeyCond = String.Format(" AND rep_loc.rep_loc_code like '{0}'", matchStr)
        Else
            EnterKeyCond = ""
        End If
        If context("matchStr").ToString <> "" Then
            Query = " SELECT " &
                                "   rep_loc.rep_loc_id " &
                                " , rep_loc.grp_id " &
                                " , rep_loc.rep_loc_code " &
                                " , rep_loc.description " &
                                " , g.grp_num" &
                                " , g.name" &
                    " FROM " &
                                " reporting_locations rep_loc" &
                                " JOIN  groups        g     ON  (rep_loc.grp_id = g.grp_id)" &
                    " WHERE " &
                                 " rep_loc.grp_id in" &
                                    " ( " &
                                        " SELECT " &
                                                " grp_id " &
                                        " FROM " &
                                                " groups " &
                                        " WHERE  " &
                                                " grp_id = " & IIf(context("GrpID").ToString = "", "grp_id", context("GrpID")) &
                                    " ) " & EnterKeyCond &
                    " ORDER BY " &
                                "rep_loc.rep_loc_code ASC"

            Dim con As New OracleConnection
            Dim l_sqlConnStr As New ConnString
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(Query, con)
            Dim da As New OracleDataAdapter(cmd)
            Dim dt As New DataTable()

            Try
                con.Open()
                da.Fill(dt)
                For Each dtRow As DataRow In dt.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("rep_loc_code").ToString
                    itemData.Value = dtRow("rep_loc_id").ToString
                    itemData.Attributes("description") = dtRow("description").ToString
                    itemData.Attributes("grp_num") = dtRow("grp_num").ToString
                    itemData.Attributes("name") = dtRow("name").ToString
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
                dt.Dispose()
                da.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetClaimStatus(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Query As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If



        Query = " SELECT " &
                            "   clm_sta.clm_sta_id " &
                            " , clm_sta.clm_sta_code " &
                            " , clm_sta.description " &
                " FROM " &
                            " claim_status clm_sta " &
                " ORDER BY " &
                            " clm_sta.clm_sta_code "



        Dim con As New OracleConnection
        Dim l_sqlConnStr As New ConnString
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(Query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)

            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("clm_sta_code").ToString
                itemData.Value = dtRow("clm_sta_id").ToString
                itemData.Attributes("description") = dtRow("description").ToString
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
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetEmpSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format("  pty_lov.fid_ssn like '{0}'", matchStr)


        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                             " *" &
                    " FROM " &
                            " ( " &
                                " SELECT " &
                                         "   pty_lov.pty_id	 " &
                                         " , pty_lov.fid_ssn " &
                                         " , pty_lov.birth_date " &
                                         " , pty_lov.gender " &
                                         " , SUBSTR(pty_pkg.get_pty_name(pty_lov.pty_id), 1, 30)    pty_name " &
                                " FROM " &
                                          " parties    pty_lov " &
                                " WHERE  " &
                                          " EXISTS " &
                                                 " ( " &
                                                        " SELECT " &
                                                                " 1 " &
                                                        " FROM " &
                                                                " group_insured " &
                                                        " WHERE " &
                                                                EnterKeyCond &
                                                                " AND pty_id  = pty_lov.pty_id " &
                                                    ")" &
                                " ORDER BY " &
                                        " pty_lov.fid_ssn ASC, pty_lov.birth_date ASC) " &
                                 " WHERE " &
                                        " ROWNUM <= 50"

            Dim con As New OracleConnection
            Dim l_sqlConnStr As New ConnString
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("birth_date") = Format(dtRow("birth_date"), "MM-dd-yyyy").ToString()
                    itemData.Attributes("gender") = dtRow("gender").ToString()
                    itemData.Attributes("pty_name") = dtRow("pty_name").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    '' Added By Sarulatha T S on (07-23-2019) for Report Calling(UnpaidClmDetRep)
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunUnpaidClaimDetailsReport(ByVal ParamList As String, ByVal RptFormat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "UnpaidClmDetRep", ParamList, RptFormat)
        Return OutFileName
    End Function
End Class
