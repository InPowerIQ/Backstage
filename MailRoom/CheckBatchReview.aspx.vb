'================================================================================================================================
' Purpose : Check Batch Review

'     Who                 When           What
''  --------            -----------     -------
''  Sethu. A            30-Sep-2015     Initial
''  Uma                 28-Mar-2016     Revisit Added Welcome Redirect Script & Tooltip implemented
''  Anandhi             08-Jul-2016     Modified getCheckBatch function lo load record automatically without typing any values.
''  Freeda              16-sep-2016     To add StyleSheet.
''  Vignesh Babu.S.S    17-Oct-2016     To Add Ajax Loading Panel.
'' Vijaya Vaishnavi.J.M 09-DEC-2016     To retrieve the latest 7 batchdate records by default
'' Vijaya Vaishnavi.J.M 15-Dec-2016     Modified the latest 7 batchdate records with batch_id Descending in getCheckBatch function
''  Karthick R.M        03-OCT-2019     RDF to Trdx conversion and Report calling path via ReportsWS webservice for ChkBatchReview.
''  Subashree S         10-Oct-2019     Rdf to Trdx conversion and Report Calling path via ReportsWs webservice for CheckReviewAge.
''  Subashree S         21-Jul-2020     To remove the Check Age button.
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports ReportsWS

Partial Class MailRoom_CheckBatchReveiew
    Inherits System.Web.UI.Page
    Dim Report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rcbBatch.Focus()
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getCheckBatch(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim CheckBatch As String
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
        EnterKeyCond = String.Format("WHERE  ( chk_bat.chk_bat_id like '{0}' OR chk_bat.batch_name LIKE '{0}' )", matchStr)

        '' Updated by Vignesh Babu.S.S on 11-15-2016 To add "matchStr" condition
        '' Updated by Vijaya Vaishnavi.J.M on 12-13-2016 To Change the TO_CHAR to TRUNC
        If context("matchStr").ToString <> "" Then
            CheckBatch = " SELECT " & _
                                     " chk_bat.chk_bat_id " & _
                                     " , cbs.chk_bat_status_id " & _
                                     " , chk_bat.batch_name " & _
                                     " , TRUNC(chk_bat.batch_date)            batch_date " & _
                                     " , cbs.chk_bat_status                   batch_status " & _
                                     " , TRUNC(chk_bat.process_through_date)  process_through_date" & _
                              " FROM " & _
                                     " check_batches             chk_bat " & _
                                     " JOIN check_batch_status   cbs     ON   (cbs.chk_bat_status_id = chk_bat.chk_bat_status_id) " & _
                                      EnterKeyCond & _
                          " ORDER BY " & _
                                     " chk_bat.chk_bat_id DESC "

            '' Added by Vijaya Vaishnavi.J.M on 12-12-2016 To retrieve the latest 7 batchdate records by default
        Else
            CheckBatch = " SELECT " & _
                                 " chk_bat.chk_bat_id " & _
                                 " , chk_bat.batch_name " & _
                                 " , TRUNC(chk_bat.process_through_date)         process_through_date" & _
                                 " , TRUNC(chk_bat.batch_date)                   batch_date" & _
                                 " , cbs.chk_bat_status_id " & _
                                 " , cbs.chk_bat_status                          batch_status" & _
                         " FROM " & _
                                  " check_batches   		        chk_bat " & _
                                  " JOIN check_batch_status      	cbs   ON ( cbs.chk_bat_status_id = chk_bat.chk_bat_status_id ) " & _
                         " WHERE " & _
                               " chk_bat .batch_date IN ( " & _
                                        " SELECT q.batch_date " & _
                                        " FROM  ( " & _
                                                   " SELECT              cb.batch_date " & _
                                                   " FROM                check_batches cb " & _
                                                   " GROUP BY            cb.batch_date " & _
                                                   " ORDER BY            cb.batch_date   desc " & _
                                                " ) q " & _
                                        " WHERE " & _
                                                " rownum < 8 " & _
                                "  ) " & _
                         " ORDER BY " & _
                              "  chk_bat.batch_date desc, chk_bat.chk_bat_id desc"

        End If

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(CheckBatch, con)
        Dim daChkBat As New OracleDataAdapter(cmd)
        Dim dtChkBat As New DataTable()

        Try
            con.Open()
            Dim itemsPerRequest As Integer = 15
            Dim itemOffset As Integer = context.NumberOfItems
            Dim endOffset As Integer = itemOffset + itemsPerRequest
            daChkBat.Fill(dtChkBat)

            If endOffset > dtChkBat.Rows.Count Then
                endOffset = dtChkBat.Rows.Count
            End If

            If endOffset = dtChkBat.Rows.Count Then
                comboData.EndOfItems = True
            Else
                comboData.EndOfItems = False
            End If

            For DataItem As Integer = itemOffset To endOffset - 1
                itemData = New RadComboBoxItemData()
                itemData.Text = dtChkBat.Rows(DataItem)("chk_bat_id").ToString()
                itemData.Value = dtChkBat.Rows(DataItem)("chk_bat_id").ToString()
                itemData.Attributes("chk_bat_status_id") = dtChkBat.Rows(DataItem)("chk_bat_status_id").ToString()
                itemData.Attributes("batch_name") = dtChkBat.Rows(DataItem)("batch_name").ToString()
                itemData.Attributes("batch_status") = dtChkBat.Rows(DataItem)("batch_status").ToString()

                If dtChkBat.Rows(DataItem)("batch_date").ToString() <> "" Then
                    itemData.Attributes("batch_date") = Format(dtChkBat.Rows(DataItem)("batch_date"), "dd-MMM-yy").ToUpper
                End If
                If dtChkBat.Rows(DataItem)("process_through_date").ToString() <> "" Then
                    itemData.Attributes("process_through_date") = Format(dtChkBat.Rows(DataItem)("process_through_date"), "dd-MMM-yy").ToUpper
                End If

                result.Add(itemData)
            Next

            comboData.Items = result.ToArray()

        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtChkBat.Dispose()
            daChkBat.Dispose()
            cmd.Dispose()
            con.Close()
        End Try


        Return comboData
    End Function

    'Protected Sub rbReview_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbReview.Click
    '    Report.RunReport("chk_batch_review", "PDF", "+P_CHK_BAT_ID=" & hfChkBatID.Value & "+P_THRESHOLD=" & rntbThreshold.Text & "+P_PRINT_OPTION=" & rcbPrintSection.SelectedValue & "+P_ORDERBY=" & rcbRepOrder.SelectedValue)
    'End Sub

    'Protected Sub rbCheckAge_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCheckAge.Click
    '    Report.RunReport("check_review_age", "PDF", "+P_CHK_BAT_ID=" & hfChkBatID.Value & "+P_THRESHOLD=" & rntbThreshold.Text & "+P_FROM_CHK_DATE=" & rdpFromChkDate.SelectedDate & "+P_PRINT_OPTION=" & rcbPrintSection.SelectedValue & "+P_ORDERBY=" & rcbRepOrder.SelectedValue)
    'End Sub

    '' Added by Vignesh Babu.S.S on 10-14-2016 To Retrieve The Report File
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    ''Added by Karthick R M on 03-OCT-2019 for changing Report calling path via ReportsWS webservice
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCheckBatchReviewReport(ByVal ReportName As String, ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", ReportName, paramList, "pdf")
        Return OutFileName
    End Function
End Class


