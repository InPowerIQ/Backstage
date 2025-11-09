'=====================================================================================
'' Purpose :To Print UnPaid Claim Summary Report.

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   20-Jun-2016          Initial
''
''  Vignesh               15-Sep-2016          To Add Ajax Load Panel.
''
''  Kavitha S             02-Mar-2020          Trdx Report Calling Via New Webservice Call   
''======================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports ReportsWS

Partial Class ReportsMenu_UnPaidClaimSummaryReport
    Inherits System.Web.UI.Page
    Dim rcbGroup As RadComboBox
    Dim report As New wsBackStage


    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rcbGroup = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)

        rcbGroup.OnClientSelectedIndexChanged = "rcbGroupSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroupOnClientDropDownClosed"
        rcbGroup.OnClientKeyPressing = "UnpaidClaimSummaryReport_OnClientKeyPressing"
        rcbGroup.Width = System.Web.UI.WebControls.Unit.Pixel(150)
        rcbGroup.TabIndex = "3"
        rcbTreaty.Focus()
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub


    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)> _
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


            query = " SELECT " & _
                             " *" & _
                    " FROM " & _
                            " ( " & _
                                " SELECT " & _
                                         "   try.try_id	 " & _
                                         " , try.description " & _
                                         " , try.effective_date " & _
                                         " , try.termination_date " & _
                                         " , SUBSTR(PTY_PKG.GET_PTY_NAME(try.pty_id),1, 255) CarrierFull" & _
                                " FROM " & _
                                          " treaties        try " & _
                                " WHERE " & EnterKeyCond & _
                                " ORDER BY " & _
                                        "try.effective_date DESC, try.termination_date DESC, try.description ASC" & _
                            ") " & _
                    " WHERE " & _
                                " rownum <= 50"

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
                    itemData.Attributes("effective_date") = Format(dtRow("effective_date"), "MM-dd-yyyy").ToString()
                    itemData.Attributes("termination_date") = Format(dtRow("termination_date"), "MM-dd-yyyy").ToString()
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanType(ByVal context As RadComboBoxContext) As RadComboBoxData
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

        Query = " SELECT " & _
                            "   pln_typ.pln_typ_id " & _
                            " , pln_typ.pln_typ_code " & _
                            " , pln_typ.description " & _
                " FROM " & _
                            " plan_types    pln_typ" & _
                " ORDER BY " & _
                            " pln_typ.pln_typ_code ASC "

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
                itemData.Text = dtRow("pln_typ_code").ToString
                itemData.Value = dtRow("pln_typ_id").ToString
                itemData.Attributes("description") = dtRow("description").ToString()
                itemData.Attributes("pln_typ_id") = dtRow("pln_typ_id").ToString()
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

    'Added - Calling TelerikReport (UnpaidClmSumRep) From ReportsWS  02-Mar-2020   Kavitha S'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunUnpaidClaimSummaryReport(ByVal trdxParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "UnpaidClmSumRep", trdxParamList, "pdf")
        Return OutFileName
    End Function
End Class
