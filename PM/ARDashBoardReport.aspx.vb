'=====================================================================================
'' Purpose : AR Queue

''   Who                    When                    What  
'' ----------              -----------             -------
'' Kavikumar                25-APR-2015             Initial
'' 
'' Kavikumar                26-APR-2016             Added Default Select YesterDay Date And Report Title           
''
'' Vijaya Vaishnavi.J.M     13-Sep-2016             Add StyleSheet
''
'' Sridevi K R              22-Dec-2016             Changed for ajax loading Panel
''
'' K.K.PremKumar            07-Feb-2017             Changed RadDatePicker added
'' , Sridevi K R                                    Made code reivew Changes
''
'' M Rousset                15-MAY-2017             Add Dashboard, Day, User screens with charts, etc..
''
'' S kiruthiga              06-MAR-2019             To Change xlsx from xls 
'' 
'' Priyanka A               29-Oct-2020             Removed TO_NUMBER in sdsMax_Cat_Ages and sdsAvg_Max_Ages
''
'' Deepika G                16-Feb-2021             Changed calling path for Reports in RunARDashReport() function.
'' ----------------------------------------------------------------------------------------
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports Telerik.Web.UI.GridExcelBuilder
Imports System.Web.Services
Imports System.IO


Partial Class PM_ARDashBoardReport
    Inherits System.Web.UI.Page
    Dim TelerikReport As New wsBackStage
    Dim l_ClientTimeZone As String
    Dim l_OracleTimeZone As String

    Dim l_date As Date
    Dim l_user As String
    Dim l_category As String
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim dtClaimsPerCat As New DataTable
    Dim dtClaimsPerUser As New DataTable
    Dim dtAvgScores As New DataTable
    Dim PieSeries_ClmsPerCat As New PieSeries
    Dim PieSeries_ClmsPerUser As New PieSeries


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Dim l_row_num As String
        Dim l_OracleConnStr As New ConnString
        Try
            l_category = "0"

            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))


            If Session("username") Is Nothing Then
                ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
                Exit Sub
            End If

            If rtsMain.SelectedTab.Text = "Day" Then

                If rtsDay.SelectedTab.Text = "Age" Then
                    If ddlCatsDayAge.Text = "" Then
                        Try
                            con.Open()
                            cmd = New OracleCommand(sdsCategories.SelectCommand, con)

                            cmd.ExecuteNonQuery()

                            ddlCatsDayAge.DataSource = cmd.ExecuteReader()
                            ddlCatsDayAge.DataTextField = "description"
                            ddlCatsDayAge.DataValueField = "pm_ar_cat_id"
                            ddlCatsDayAge.DataBind()

                            ddlCatsDayAge.Items.Insert(0, New ListItem("All Categories", "0"))
                        Catch ex As Exception
                            rlErrorText.Text = "Error populating categories: " & ex.Message.ToString
                        Finally
                            If CBool(con.State) Then
                                cmd.Dispose()
                                con.Close()
                            End If
                        End Try
                    Else
                        l_category = ddlCatsDayAge.Text
                    End If

                ElseIf rtsDay.SelectedTab.Text = "Work" Then
                    If ddlCatsDayWork.Text = "" Then
                        Try
                            con.Open()
                            cmd = New OracleCommand(sdsCategories.SelectCommand, con)

                            cmd.ExecuteNonQuery()

                            ddlCatsDayWork.DataSource = cmd.ExecuteReader()
                            ddlCatsDayWork.DataTextField = "description"
                            ddlCatsDayWork.DataValueField = "pm_ar_cat_id"
                            ddlCatsDayWork.DataBind()

                            ddlCatsDayWork.Items.Insert(0, New ListItem("All Categories", "0"))
                        Catch ex As Exception
                            rlErrorText.Text = "Error populating categories: " & ex.Message.ToString
                        Finally
                            If CBool(con.State) Then
                                cmd.Dispose()
                                con.Close()
                            End If
                        End Try
                    Else
                        l_category = ddlCatsDayWork.Text
                    End If

                End If
                If dpDay.SelectedDate.ToString <> "" Then
                    If dpDay.SelectedDate <> l_date Then
                        l_date = dpDay.SelectedDate
                        Update_Charts()
                    End If
                Else
                    dpDay.SelectedDate = Today.AddDays(-1)
                    l_date = Today.AddDays(-1)
                    Update_Charts()
                End If

            ElseIf rtsMain.SelectedTab.Text = "User" Then
                If rtsUser.SelectedTab.Text = "Age" Then
                    If ddlCatsUserAge.Text = "" Then
                        Try
                            con.Open()
                            cmd = New OracleCommand(sdsCategories.SelectCommand, con)

                            cmd.ExecuteNonQuery()

                            ddlCatsUserAge.DataSource = cmd.ExecuteReader()
                            ddlCatsUserAge.DataTextField = "description"
                            ddlCatsUserAge.DataValueField = "pm_ar_cat_id"
                            ddlCatsUserAge.DataBind()

                            ddlCatsUserAge.Items.Insert(0, New ListItem("All Categories", "0"))
                        Catch ex As Exception
                            rlErrorText.Text = "Error populating categories: " & ex.Message.ToString
                        Finally
                            If CBool(con.State) Then
                                cmd.Dispose()
                                con.Close()
                            End If
                        End Try
                    Else
                        l_category = ddlCatsUserAge.Text
                    End If

                ElseIf rtsUser.SelectedTab.Text = "Work" Then
                    If ddlCatsUserWork.Text = "" Then
                        Try
                            con.Open()
                            cmd = New OracleCommand(sdsCategories.SelectCommand, con)

                            cmd.ExecuteNonQuery()

                            ddlCatsUserWork.DataSource = cmd.ExecuteReader()
                            ddlCatsUserWork.DataTextField = "description"
                            ddlCatsUserWork.DataValueField = "pm_ar_cat_id"
                            ddlCatsUserWork.DataBind()

                            ddlCatsUserWork.Items.Insert(0, New ListItem("All Categories", "0"))
                        Catch ex As Exception
                            rlErrorText.Text = "Error populating categories: " & ex.Message.ToString
                        Finally
                            If CBool(con.State) Then
                                cmd.Dispose()
                                con.Close()
                            End If
                        End Try
                    Else
                        l_category = ddlCatsUserWork.Text
                    End If

                End If

                If ddlUser.Text = "" Then
                    Try
                        con.Open()
                        cmd = New OracleCommand(sdsUsers.SelectCommand, con)

                        cmd.ExecuteNonQuery()

                        ddlUser.DataSource = cmd.ExecuteReader()
                        ddlUser.DataTextField = "username"
                        ddlUser.DataValueField = "username"
                        ddlUser.DataBind()

                        ddlUser.Items.Insert(0, New ListItem("--Select User--", "0"))
                    Catch ex As Exception
                        rlErrorText.Text = "Error populating Users: " & ex.Message.ToString
                    Finally
                        If CBool(con.State) Then
                            cmd.Dispose()
                            con.Close()
                        End If
                    End Try
                Else
                    l_user = ddlUser.Text
                    Update_Charts()
                End If

            ElseIf rtsMain.SelectedTab.Text = "Dashboard" Then

                sdsAvg_Scores.SelectCommand = "SELECT ar_rpt_date, TO_NUMBER(TO_CHAR(score,'9,999.99')) score FROM (SELECT ar_rpt_date, median(score) score FROM (  " & _
                        "SELECT username, ar_rpt_date, SUM(score) score   " & _
                       "FROM (  " & _
                       "SELECT   " & _
                            "u.username  " & _
                            ",a.ar_rpt_date  " & _
                            ", median(a.age_score) score  " & _
                        "FROM  " & _
                            "ar_rpt_age_scores a  " & _
                            "JOIN organization_users u on u.org_usr_id = a.org_usr_id  " & _
                        "GROUP BY   " & _
                            "u.username  " & _
                            ",a.ar_rpt_date  " & _
                        "UNION ALL  " & _
                        "SELECT  " & _
                            "u.username  " & _
                            ",w.ar_rpt_date  " & _
                            ", median(w.work_score) score  " & _
                        "FROM  " & _
                            "ar_rpt_work_scores w  " & _
                            "JOIN organization_users u on u.org_usr_id = w.org_usr_id  " & _
                        "GROUP BY   " & _
                            "u.username  " & _
                            ",w.ar_rpt_date  " & _
                        "UNION ALL  " & _
                        "SELECT   " & _
                            "u.username  " & _
                            ",c.ar_rpt_date  " & _
                            ", median(c.coll_score) score  " & _
                        "FROM  " & _
                            "ar_rpt_coll_scores c  " & _
                            "JOIN organization_users u on u.org_usr_id = c.org_usr_id  " & _
                        "GROUP BY   " & _
                            "u.username  " & _
                            ",c.ar_rpt_date)  " & _
                        "GROUP BY   " & _
                            "username  " & _
                           ", ar_rpt_date ) " & _
                        "GROUP BY  " & _
                            "ar_rpt_date 	" & _
                        "ORDER BY   " & _
                           "ar_rpt_date DESC ) 	" & _
                        "WHERE  " & _
                            "rownum <= 14	"

                sdsLowest_Scores.SelectCommand = "SELECT username, TO_NUMBER(TO_CHAR(score,'9,999.99')) score FROM (SELECT username, min(score) score FROM (  " & _
                        "SELECT username, ar_rpt_date, SUM(score) score   " & _
                       "FROM (  " & _
                       "SELECT   " & _
                            "u.username  " & _
                            ",a.ar_rpt_date  " & _
                            ", min(a.age_score) score  " & _
                        "FROM  " & _
                            "ar_rpt_age_scores a  " & _
                            "JOIN organization_users u on u.org_usr_id = a.org_usr_id  " & _
                        "WHERE " & _
                            "TRUNC(a.ar_rpt_date) >= TRUNC(SYSDATE) - 1 " & _
                        "GROUP BY   " & _
                            "u.username  " & _
                            ",a.ar_rpt_date  " & _
                        "UNION ALL  " & _
                        "SELECT  " & _
                            "u.username  " & _
                            ",w.ar_rpt_date  " & _
                            ", min(w.work_score) score  " & _
                        "FROM  " & _
                            "ar_rpt_work_scores w  " & _
                            "JOIN organization_users u on u.org_usr_id = w.org_usr_id  " & _
                        "WHERE " & _
                            "TRUNC(w.ar_rpt_date) >= TRUNC(SYSDATE) - 1 " & _
                        "GROUP BY   " & _
                            "u.username  " & _
                            ",w.ar_rpt_date  " & _
                        "UNION ALL  " & _
                        "SELECT   " & _
                            "u.username  " & _
                            ",c.ar_rpt_date  " & _
                            ", min(c.coll_score) score  " & _
                        "FROM  " & _
                            "ar_rpt_coll_scores c  " & _
                            "JOIN organization_users u on u.org_usr_id = c.org_usr_id  " & _
                        "WHERE " & _
                            "TRUNC(c.ar_rpt_date) >= TRUNC(SYSDATE) - 1 " & _
                        "GROUP BY   " & _
                            "u.username  " & _
                            ",c.ar_rpt_date)  " & _
                        "GROUP BY   " & _
                            "username  " & _
                           ", ar_rpt_date ) " & _
                        "GROUP BY  " & _
                            "username 	" & _
                        "ORDER BY   " & _
                           "score) 	" & _
                        "WHERE  " & _
                            "rownum <= 15 " & _
                        "ORDER BY 1"

                sdsAvg_Max_Ages.SelectCommand = "SELECT " &
                            "a.ar_rpt_date  " &
                            ", to_char(avg(a.max_age),'9,999') avg_max_age  " &
                        "FROM   " &
                            "ar_rpt_age_scores a   " &
                        "WHERE  " &
                            "TRUNC(ar_rpt_date) >= TRUNC(SYSDATE) - 14 " &
                        "GROUP BY   " &
                            "a.ar_rpt_date   " &
                        "ORDER BY  " &
                            "a.ar_rpt_date  "

                sdsMax_Cat_Ages.SelectCommand = "SELECT * FROM (SELECT category, TO_CHAR(AVG(max_age),'9,999') avg_max_age FROM ( " &
                         "SELECT pac.description category    " &
                            ", pt.ORG_USR_ID " &
                            ", MAX(TRUNC(SYSDATE) - TRUNC(pt.followup_date)) max_age    " &
                         "FROM     " &
                            "pm_ar_queue_txns pt    " &
                            "JOIN pm_ar_categories pac on pac.pm_ar_cat_id = pt.pm_ar_cat_id    " &
                         "WHERE    " &
                            "pac.sys_defined_flag = 'N'   " &
                            "AND pt.resolved_org_usr_id IS NULL " &
                            "AND TRUNC(pt.followup_date) <= TRUNC(SYSDATE) " &
                         "GROUP BY     " &
                            "pac.description " &
                            ", pt.ORG_USR_ID	 " &
                         "ORDER BY    " &
                            "3 DESC )  " &
                         "GROUP BY  " &
                            "category " &
                         "ORDER BY   " &
                            "2)		  " &
                         "WHERE   " &
                            "rownum <= 15  " &
                         "ORDER BY 1 "

                sdsCat_Claims.SelectCommand = "SELECT category, percentage, TO_CHAR(open_claims,'999,999') open_claims FROM (SELECT * FROM (SELECT " & _
                                "pac.description category   " & _
                                ", TO_NUMBER(TO_CHAR(sum(t.open_claims)  / (SELECT SUM(open_claims) FROM pm_ar_queue_txns WHERE resolved_org_usr_id IS NULL AND system_closed_flag = 'N' )  * 100,'999')) percentage   " & _
                                ",sum(t.open_claims) open_claims " & _
                            "FROM    " & _
                                "pm_ar_queue_txns t   " & _
                                "JOIN pm_ar_categories pac ON pac.pm_ar_cat_id = t.pm_ar_cat_id   " & _
                            "WHERE    " & _
                                "t.resolved_org_usr_id IS NULL   " & _
                                "AND t.system_closed_flag = 'N'   " & _
                                "AND pac.sys_defined_flag = 'N'	   " & _
                            "GROUP BY    " & _
                                "pac.description   ) i " & _
                            "WHERE percentage > 1 " & _
                            "UNION ALL " & _
                            "SELECT category, sum(percentage) percentage, sum(open_claims) open_claims FROM (SELECT   " & _
                                "'All Others' category " & _
                                ", TO_NUMBER(TO_CHAR(sum(t.open_claims)  / (SELECT SUM(open_claims) FROM pm_ar_queue_txns WHERE resolved_org_usr_id IS NULL AND system_closed_flag = 'N' )  * 100,'999')) percentage   " & _
                                ",sum(t.open_claims) open_claims " & _
                            "FROM    " & _
                                "pm_ar_queue_txns t   " & _
                                "JOIN pm_ar_categories pac ON pac.pm_ar_cat_id = t.pm_ar_cat_id   " & _
                            "WHERE    " & _
                                "t.resolved_org_usr_id IS NULL   " & _
                                "AND t.system_closed_flag = 'N'   " & _
                                "AND pac.sys_defined_flag = 'N'	   " & _
                            "GROUP BY    " & _
                                "pac.description   ) i " & _
                            "WHERE percentage <= 1 " & _
                            "GROUP BY category) " & _
                            "ORDER BY 2 DESC  "

                sdsUser_Claims.SelectCommand = "SELECT username, percentage, TO_CHAR(open_claims,'999,999') open_claims FROM (SELECT * FROM (SELECT " & _
                                "u.username " & _
                                ", TO_NUMBER(TO_CHAR(SUM(open_claims) / (select SUM(open_claims) from pm_ar_queue_txns where resolved_org_usr_id is null and system_closed_flag = 'N') * 100,'999')) percentage " & _
                                ", SUM(open_claims) open_claims  " & _
                            "FROM " & _
                                "pm_ar_queue_txns t  " & _
                                "join organization_users u on t.org_usr_id = u.org_usr_id  " & _
                            "WHERE " & _
                                "resolved_org_usr_id is null  " & _
                                "and system_closed_flag = 'N'  " & _
                            "GROUP BY    " & _
                                "u.username  ) i " & _
                            "WHERE percentage > 1" & _
                            "UNION ALL " & _
                            "SELECT username, sum(percentage) percentage, sum(open_claims) open_claims FROM (SELECT " & _
                                "'All Others' username " & _
                                ", TO_NUMBER(TO_CHAR(SUM(open_claims) / (select SUM(open_claims) from pm_ar_queue_txns where resolved_org_usr_id is null and system_closed_flag = 'N') * 100,'999')) percentage " & _
                                ", SUM(open_claims) open_claims  " & _
                            "FROM " & _
                                "pm_ar_queue_txns t  " & _
                                "join organization_users u on t.org_usr_id = u.org_usr_id  " & _
                            "WHERE " & _
                                "resolved_org_usr_id is null  " & _
                                "and system_closed_flag = 'N'  " & _
                            "GROUP BY    " & _
                                "u.username  ) i " & _
                            "WHERE percentage <= 1 " & _
                            "GROUP BY username) " & _
                            "ORDER BY 2 DESC"


                Try
                    'Populate Category Pie Chart
                    chartPieClaimsByCategory.PlotArea.Series.Clear()
                    dtClaimsPerCat.Clear()

                    PieSeries_ClmsPerCat.StartAngle = "90"
                    PieSeries_ClmsPerCat.LabelsAppearance.DataFormatString = "{0} %"
                    PieSeries_ClmsPerCat.TooltipsAppearance.DataFormatString = "{0} %"

                    con.Open()
                    cmd = New OracleCommand(sdsCat_Claims.SelectCommand.ToString, con)


                    dtClaimsPerCat.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
                    cmd.ExecuteNonQuery()
                    For i As Integer = 0 To dtClaimsPerCat.Rows.Count - 1
                        Dim item As New SeriesItem
                        item.Name = dtClaimsPerCat.Rows(i).Item("category") & "(" & dtClaimsPerCat.Rows(i).Item("open_claims") & ")"
                        item.YValue = dtClaimsPerCat.Rows(i).Item("percentage")
                        PieSeries_ClmsPerCat.Items.Add(item)
                    Next
                    chartPieClaimsByCategory.PlotArea.Series.Add(PieSeries_ClmsPerCat)
                Catch ex As Exception
                    rlErrorText.Text = "Error updating Claim Distribution By Category Pie Chart: " & ex.Message.ToString
                Finally
                    If CBool(con.State) Then
                        cmd.Dispose()
                        con.Close()
                    End If
                End Try
                Try
                    'Populate User Pie Chart
                    chartPieClaimsByUser.PlotArea.Series.Clear()
                    dtClaimsPerUser.Clear()

                    PieSeries_ClmsPerUser.StartAngle = "90"
                    PieSeries_ClmsPerUser.LabelsAppearance.DataFormatString = "{0} %"
                    PieSeries_ClmsPerUser.TooltipsAppearance.DataFormatString = "{0} %"

                    con.Open()
                    cmd = New OracleCommand(sdsUser_Claims.SelectCommand.ToString, con)


                    dtClaimsPerUser.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
                    cmd.ExecuteNonQuery()
                    For i As Integer = 0 To dtClaimsPerUser.Rows.Count - 1
                        Dim item As New SeriesItem
                        item.Name = dtClaimsPerUser.Rows(i).Item("username") & "(" & dtClaimsPerUser.Rows(i).Item("open_claims") & ")"
                        item.YValue = dtClaimsPerUser.Rows(i).Item("percentage")
                        PieSeries_ClmsPerUser.Items.Add(item)
                    Next
                    chartPieClaimsByUser.PlotArea.Series.Add(PieSeries_ClmsPerUser)
                Catch ex As Exception
                    rlErrorText.Text = "Error updating Claim Distribution By User Pie Chart: " & ex.Message.ToString
                Finally
                    If CBool(con.State) Then
                        cmd.Dispose()
                        con.Close()
                    End If
                End Try

            ElseIf rtsMain.SelectedTab.Text = "Original AR Rpt" Then
                Dim ReportDate As DateTime = New DateTime(Now.Year, Now.Month, Now.Day, Now.Hour, 0, 0)
                If Not Page.IsPostBack Then
                    rdtpResolvedUpto.SelectedDate = ReportDate
                    rdtpResolvedFrom.SelectedDate = ReportDate.AddDays(-1)
                End If

                rdtpResolvedFrom.Focus()
                rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        Catch ex As Exception
            rlErrorText.Text = "Page Load Error: " & ex.Message.ToString
        End Try

    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function RunARDashReport(ByVal ResolvedFrom As String, ByVal ResolvedTo As String, ByVal timeZone As String) As String
        Dim fileName As String = ""
        Dim DashBoard As New Telerik.Reporting.ReportBook()
        Dim AR_Posted_List As New Telerik.Reporting.Report()
        Dim AR_Open_Txns As New Telerik.Reporting.Report()
        Dim AR_Worked_List As New Telerik.Reporting.Report
        Dim AR_Claims_List As New Telerik.Reporting.Report
        Dim l_reportSource As New Telerik.Reporting.UriReportSource()

        Dim ReportName As String = ""
        Dim ParamList As String = ""
        ReportName = "AR_Open_Txns|AR_Worked_List|AR_Claims_List|AR_Posted_List"
        ParamList = "+P_AR_TITLE=AR Open Txns Transaction From - " + ResolvedFrom + " to " + ResolvedTo + "|" +
                    "+P_AR_TITLE=AR Worked List Transaction From - " + ResolvedFrom + " To " + ResolvedTo + "+P_FROM_DATE=" + ResolvedFrom + "+p_TO_DATE=" + ResolvedTo + "+P_TIME_ZONE=" + timeZone + "|" +
                    "+P_AR_TITLE=AR Claims List Transaction From - " + ResolvedFrom + " To " + ResolvedTo + "+P_FROM_DATE=" + ResolvedFrom + "+p_TO_DATE=" + ResolvedTo + "+P_TIME_ZONE=" + timeZone + "|" +
                    "+P_AR_TITLE=AR Posted List Transaction From - " + ResolvedFrom + " To " + ResolvedTo + "+P_FROM_DATE=" + ResolvedFrom + "+p_TO_DATE=" + ResolvedTo + "+P_TIME_ZONE=" + timeZone
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", ReportName, ParamList, "xlsx")
        Return OutFileName
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function DeserializeReport(ByVal uriReportSource As Telerik.Reporting.UriReportSource) As Telerik.Reporting.Report
        Dim settings = New System.Xml.XmlReaderSettings()
        settings.IgnoreWhitespace = True
        Using xmlReader = System.Xml.XmlReader.Create(uriReportSource.Uri, settings)
            Dim xmlSerializer = New Telerik.Reporting.XmlSerialization.ReportXmlSerializer()
            Dim report = DirectCast(xmlSerializer.Deserialize(xmlReader), Telerik.Reporting.Report)
            Return report
        End Using
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfFileName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub


    Protected Sub ddlUser_SelectedIndexChanged(ByVal sender As Object, ByVal e As System.EventArgs) Handles ddlUser.SelectedIndexChanged
        l_user = ddlUser.Text
        Update_Charts()
    End Sub

    Protected Sub Update_Charts()

        Dim l_order As String
        Try
            If rtsMain.SelectedTab.Text = "Day" Then
                'Update queries for Day
                If rbDay.SelectedValue = "Bottom 25" Then
                    l_order = "ASC"
                Else
                    l_order = "DESC"
                End If

                sdsNegScores.SelectCommand = "SELECT " &
                        "u.username " &
                        ",TO_CHAR(pt.resolved_on,'MM/DD/RRRR') moved_on " &
                        ", TRIM(pac.description) moved_from  " &
                        ", TRIM(pac1.description) moved_to  " &
                        ", TRIM(ar.description) response " &
                        ", pt.pm_ar_queue_txn_id ar_ref_num " &
                    "FROM  " &
                        "pm_ar_queue_txns pt1  " &
                        "join pm_ar_queue_txns pt ON pt1.source_pm_ar_queue_txn_id = pt.pm_ar_queue_txn_id  " &
                        "join ar_responses ar ON ar.ar_resp_id = pt.ar_resp_id  " &
                        "join pm_ar_categories pac ON pac.pm_ar_cat_id = pt.pm_ar_cat_id  " &
                        "join ar_responses ar1 ON pt1.ar_resp_id = ar1.ar_resp_id " &
                        "join pm_ar_categories pac1 ON pac1.pm_ar_cat_id = pt1.pm_ar_cat_id " &
                        "join organization_users u ON pt.resolved_org_usr_id = u.org_usr_id " &
                    "WHERE  " &
                        "TO_CHAR(pt.resolved_on,'RRRRMMDD') >= '" & l_date.ToString("yyyyMMdd") & "' " &
                        "AND pt1.ar_resp_id in (SELECT ar_resp_id FROM ar_responses WHERE ar_rpt_neg_resp = 'Y')" &
                    " GROUP BY  " &
                        " u.username " &
                        ",TO_CHAR(pt.resolved_on,'MM/DD/RRRR') " &
                        ", TRIM(pac.description)  " &
                        ", TRIM(pac1.description)  " &
                        ", TRIM(ar.description)  " &
                        ", pt.pm_ar_queue_txn_id " &
                    "ORDER BY  " &
                        "2 DESC "

                rgNegScores_Day.Rebind()
                rgNegScores_Day.Height = Math.Min(90 + (rgNegScores_Day.Items.Count * 35), 360)

                sdsTotal.SelectCommand = "SELECT username, ar_rpt_date, score FROM (" & _
                        "SELECT username, ar_rpt_date, SUM(score) score " & _
                       "FROM (" & _
                       "SELECT " & _
                           " u.username" & _
                           " ,a.ar_rpt_date" & _
                           " , sum(a.age_score) score" & _
                       " FROM" & _
                           " ar_rpt_age_scores a" & _
                           " JOIN organization_users u on u.org_usr_id = a.org_usr_id" & _
                       " GROUP BY " & _
                           " u.username" & _
                           " ,a.ar_rpt_date" & _
                       " UNION ALL" & _
                       " SELECT" & _
                           " u.username" & _
                           " ,w.ar_rpt_date" & _
                           " , sum(w.work_score) score" & _
                       " FROM" & _
                           " ar_rpt_work_scores w" & _
                           " JOIN organization_users u on u.org_usr_id = w.org_usr_id" & _
                       " GROUP BY " & _
                           " u.username" & _
                           " ,w.ar_rpt_date" & _
                       " UNION ALL" & _
                       " SELECT " & _
                           " u.username" & _
                           " ,c.ar_rpt_date" & _
                           " , sum(c.coll_score) score" & _
                       " FROM" & _
                           " ar_rpt_coll_scores c" & _
                           " JOIN organization_users u on u.org_usr_id = c.org_usr_id" & _
                       " GROUP BY " & _
                           " u.username" & _
                           " ,c.ar_rpt_date)" & _
                       " GROUP BY " & _
                           " username" & _
                           ", ar_rpt_date" & _
                       " ORDER BY " & _
                           "score " & l_order & ")" & _
                       " WHERE" & _
                           " TO_CHAR(ar_rpt_date,'RRRRMMDD') = '" & l_date.ToString("yyyyMMdd") & "'" & _
                           " AND rownum <= 25"

                sdsAge.SelectCommand = "SELECT username, ar_rpt_date, score FROM (" & _
                        "SELECT " & _
                            "u.username " & _
                            " ,a.ar_rpt_date" & _
                            " , sum(a.age_score) score " & _
                        "FROM " & _
                            "ar_rpt_age_scores a " & _
                            "JOIN organization_users u on u.org_usr_id = a.org_usr_id " & _
                        "WHERE " & _
                            l_category & " = 0 Or a.pm_ar_cat_id = " & l_category & _
                        " GROUP BY " & _
                            "u.username" & _
                            " ,a.ar_rpt_date " & _
                        "ORDER BY " & _
                            "score " & l_order & ") " & _
                        "WHERE" & _
                            " TO_CHAR(ar_rpt_date,'RRRRMMDD') = '" & l_date.ToString("yyyyMMdd") & "'" & _
                            " AND rownum <= 25 "

                sdsWork.SelectCommand = "SELECT username, ar_rpt_date, score FROM (" & _
                        "SELECT " & _
                            "u.username " & _
                            " , w.ar_rpt_date" & _
                            " , sum(w.work_score) score " & _
                        "FROM " & _
                            "ar_rpt_work_scores w " & _
                            "JOIN organization_users u on u.org_usr_id = w.org_usr_id " & _
                        "WHERE " & _
                            l_category & " = 0 Or w.pm_ar_cat_id = " & l_category & _
                        " GROUP BY " & _
                            "u.username" & _
                            " ,w.ar_rpt_date " & _
                        "ORDER BY " & _
                            "score " & l_order & ") " & _
                        "WHERE" & _
                            " TO_CHAR(ar_rpt_date,'RRRRMMDD') = '" & l_date.ToString("yyyyMMdd") & "'" & _
                            " AND rownum <= 25"

                sdsColl.SelectCommand = "SELECT username, ar_rpt_date, score FROM (" & _
                        "SELECT " & _
                            "u.username " & _
                            " ,c.ar_rpt_date" & _
                            " , sum(c.coll_score) score " & _
                        "FROM " & _
                            "ar_rpt_coll_scores c " & _
                            "JOIN organization_users u on u.org_usr_id = c.org_usr_id " & _
                        "GROUP BY " & _
                            "u.username" & _
                            " ,c.ar_rpt_date " & _
                        "ORDER BY " & _
                            "score " & l_order & ") " & _
                        "WHERE" & _
                            " TO_CHAR(ar_rpt_date,'RRRRMMDD') = '" & l_date.ToString("yyyyMMdd") & "'" & _
                            " AND rownum <= 25"

                sdsTotal_Details.SelectCommand = "SELECT ar_rpt_date, username, SUM(age_score) age_score, SUM(work_score) work_score, SUM(coll_score) coll_score, SUM(age_score) + SUM(work_score) + SUM(coll_score) total_score FROM  " & _
                    "(SELECT a.ar_rpt_date, u.username, SUM(age_score) age_score, 0 work_score, 0 coll_score FROM ar_rpt_age_scores a JOIN organization_users u ON u.org_usr_id = a.org_usr_id WHERE TO_CHAR(ar_rpt_date,'RRRRMMDD') = '" & l_date.ToString("yyyyMMdd") & "' GROUP BY a.ar_rpt_date, u.username " & _
                    "UNION ALL SELECT w.ar_rpt_date, u.username, 0 age_score, SUM(work_score) work_score, 0 coll_score FROM ar_rpt_work_scores w JOIN organization_users u ON u.org_usr_id = w.org_usr_id WHERE TO_CHAR(ar_rpt_date,'RRRRMMDD') = '" & l_date.ToString("yyyyMMdd") & "' GROUP BY w.ar_rpt_date, u.username " & _
                    "UNION ALL SELECT c.ar_rpt_date, u.username, 0 age_score, 0 work_score, SUM(coll_score) coll_score FROM ar_rpt_coll_scores c JOIN organization_users u ON u.org_usr_id = c.org_usr_id WHERE TO_CHAR(ar_rpt_date,'RRRRMMDD') = '" & l_date.ToString("yyyyMMdd") & "' GROUP BY c.ar_rpt_date, u.username)  " & _
                    "GROUP BY ar_rpt_date, username " & _
                    "ORDER BY 1,2 "

                sdsAge_Details.SelectCommand = "SELECT " & _
                            " a.ar_rpt_date" & _
                            " ,u.username " & _
                            " ,pac.description category " & _
                            " ,a.max_age " & _
                            " ,a.tot_clms_in_queue total_claims " & _
                            " ,a.age_score " & _
                        "FROM " & _
                            "ar_rpt_age_scores a " & _
                            "JOIN pm_ar_categories pac ON a.pm_ar_cat_id = pac.pm_ar_cat_id " & _
                            "JOIN organization_users u on u.org_usr_id = a.org_usr_id " & _
                        "WHERE" & _
                            " TO_CHAR(ar_rpt_date,'RRRRMMDD') = '" & l_date.ToString("yyyyMMdd") & "'" & _
                            "AND (" & ddlCatsDayAge.SelectedValue & " = 0 OR (" & ddlCatsDayAge.SelectedValue & " <> 0 AND pac.pm_ar_cat_id = " & ddlCatsDayAge.SelectedValue & ")) " & _
                        "ORDER BY " & _
                            "1,2,3 "

                sdsWork_Details.SelectCommand = "SELECT " & _
                            "w.ar_rpt_date " & _
                            ",u.username  " & _
                            ",pac.description category " & _
                            ",ar.description response " & _
                            ",ar.ar_rpt_resp_weight response_weight " & _
                            ",COUNT(pc.pm_ar_queue_clm_id) resp_clms_worked  " & _
                            ",ar.ar_rpt_resp_weight * COUNT(pc.pm_ar_queue_clm_id) resp_work_score " & _
                            ",w.tot_clms_work_goal cat_work_goal " & _
                            ",w.tot_clms_worked cat_clms_worked " & _
                            ",w.work_score cat_work_score " & _
                        "FROM  " & _
                            "pm_ar_queue_txns pt  " & _
                            "JOIN pm_ar_queue_claims pc on pt.pm_ar_queue_txn_id = pc.pm_ar_queue_txn_id " & _
                            "JOIN pm_ar_categories pac on pac.pm_ar_cat_id = pt.pm_ar_cat_id " & _
                            "JOIN organization_users u on u.org_usr_id = pt.resolved_org_usr_id " & _
                            "JOIN ar_responses ar ON ar.ar_resp_id = pt.ar_resp_id " & _
                            "JOIN ar_rpt_work_scores w ON u.org_usr_id = w.org_usr_id AND TRUNC(w.ar_rpt_date) = TRUNC(pt.resolved_on) AND w.pm_ar_cat_id = pac.pm_ar_cat_id " & _
                        "WHERE  " & _
                            "TO_CHAR(w.ar_rpt_date,'RRRRMMDD') =  '" & l_date.ToString("yyyyMMdd") & "' " & _
                            "AND pt.SYSTEM_CLOSED_FLAG = 'N' " & _
                            "AND pc.SYSTEM_CLOSED_FLAG = 'N' " & _
                            "AND (" & ddlCatsDayWork.SelectedValue & " = 0 OR (" & ddlCatsDayWork.SelectedValue & " <> 0 AND pac.pm_ar_cat_id = " & ddlCatsDayWork.SelectedValue & ")) " & _
                        "GROUP BY  " & _
                            "w.ar_rpt_date  " & _
                            ",u.username " & _
                            ",pac.description    " & _
                            ",ar.ar_rpt_resp_weight " & _
                            ",ar.description " & _
                            ",w.tot_clms_work_goal " & _
                            ",w.tot_clms_worked " & _
                            ",w.work_score " & _
                        "ORDER BY 1,2,3 "

                sdsColl_Details.SelectCommand = "SELECT " & _
                            " c.ar_rpt_date " & _
                            ",u.username " & _
                            ",cac.allocation_code " & _
                            ",c.ar_rpt_alloc_weight allocation_weight " & _
                            ",c.coll_score " & _
                            ",c.tot_clms_worked " & _
                            ",cac.description " & _
                        "FROM " & _
                            "ar_rpt_coll_scores c " & _
                            "JOIN organization_users u on u.org_usr_id = c.org_usr_id " & _
                            "JOIN claim_allocation_codes cac ON c.clm_alloc_id = cac.clm_alloc_id " & _
                        "WHERE" & _
                            " TO_CHAR(ar_rpt_date,'RRRRMMDD') = '" & l_date.ToString("yyyyMMdd") & "' " & _
                        "ORDER BY " & _
                            "1,2,3 "

            ElseIf rtsMain.SelectedTab.Text = "User" Then

                sdsNegScores.SelectCommand = "SELECT " & _
                        "u.username " & _
                        ",TO_CHAR(pt.resolved_on,'MM/DD/RRRR') moved_on " & _
                        ", TRIM(pac.description) moved_from  " & _
                        ", TRIM(pac1.description) moved_to  " & _
                        ", TRIM(ar.description) response " & _
                        ", pt.pm_ar_queue_txn_id ar_ref_num " & _
                    "FROM  " & _
                        "pm_ar_queue_txns pt1  " & _
                        "join pm_ar_queue_txns pt ON pt1.source_pm_ar_queue_txn_id = pt.pm_ar_queue_txn_id  " & _
                        "join ar_responses ar ON ar.ar_resp_id = pt.ar_resp_id  " & _
                        "join pm_ar_categories pac ON pac.pm_ar_cat_id = pt.pm_ar_cat_id  " & _
                        "join ar_responses ar1 ON pt1.ar_resp_id = ar1.ar_resp_id " & _
                        "join pm_ar_categories pac1 ON pac1.pm_ar_cat_id = pt1.pm_ar_cat_id " & _
                        "join organization_users u ON pt.resolved_org_usr_id = u.org_usr_id " & _
                    "WHERE  " & _
                        "u.username = '" & l_user & "' " & _
                        "AND pt1.ar_resp_id in (SELECT ar_resp_id FROM ar_responses WHERE ar_rpt_neg_resp = 'Y')" & _
                    " GROUP BY  " & _
                        " u.username " & _
                        ",TO_CHAR(pt.resolved_on,'MM/DD/RRRR') " & _
                        ", TRIM(pac.description)  " & _
                        ", TRIM(pac1.description)  " & _
                        ", TRIM(ar.description)  " & _
                        ", pt.pm_ar_queue_txn_id " & _
                    "ORDER BY  " & _
                        "2 DESC "

                rgNegScores_User.Rebind()
                rgNegScores_User.Height = Math.Min(90 + (rgNegScores_User.Items.Count * 35), 360)

                sdsTotal.SelectCommand = "SELECT username, ar_rpt_date, score FROM (" & _
                       "SELECT username, ar_rpt_date, SUM(score) score " & _
                      "FROM (" & _
                      "SELECT " & _
                          " u.username" & _
                          " ,a.ar_rpt_date" & _
                          " , sum(a.age_score) score" & _
                      " FROM" & _
                          " ar_rpt_age_scores a" & _
                          " JOIN organization_users u on u.org_usr_id = a.org_usr_id" & _
                      " GROUP BY " & _
                          " u.username" & _
                          " ,a.ar_rpt_date" & _
                      " UNION ALL" & _
                      " SELECT" & _
                          " u.username" & _
                          " ,w.ar_rpt_date" & _
                          " , sum(w.work_score) score" & _
                      " FROM" & _
                          " ar_rpt_work_scores w" & _
                          " JOIN organization_users u on u.org_usr_id = w.org_usr_id" & _
                      " GROUP BY " & _
                          " u.username" & _
                          " ,w.ar_rpt_date" & _
                      " UNION ALL" & _
                      " SELECT " & _
                          " u.username" & _
                          " ,c.ar_rpt_date" & _
                          " , sum(c.coll_score) score" & _
                      " FROM" & _
                          " ar_rpt_coll_scores c" & _
                          " JOIN organization_users u on u.org_usr_id = c.org_usr_id" & _
                      " GROUP BY " & _
                          " u.username" & _
                          " ,c.ar_rpt_date)" & _
                      " GROUP BY " & _
                          " username" & _
                          ", ar_rpt_date" & _
                      " ORDER BY " & _
                          "ar_rpt_date DESC)" & _
                      " WHERE" & _
                          " username = '" & l_user & "'" & _
                          " AND rownum <= 25"

                sdsAge.SelectCommand = "SELECT username, ar_rpt_date, score FROM (" & _
                        "SELECT " & _
                            "u.username " & _
                            " ,a.ar_rpt_date" & _
                            " , sum(a.age_score) score " & _
                        "FROM " & _
                            "ar_rpt_age_scores a " & _
                            "JOIN organization_users u on u.org_usr_id = a.org_usr_id " & _
                        "WHERE " & _
                            l_category & " = 0 Or a.pm_ar_cat_id = " & l_category & _
                        " GROUP BY " & _
                            "u.username" & _
                            " ,a.ar_rpt_date " & _
                        "ORDER BY " & _
                            "ar_rpt_date DESC) " & _
                        "WHERE" & _
                            " username = '" & l_user & "'" & _
                            " AND rownum <= 25"

                sdsWork.SelectCommand = "SELECT username, ar_rpt_date, score FROM (" & _
                        "SELECT " & _
                            "u.username " & _
                            " ,w.ar_rpt_date" & _
                            " , sum(w.work_score) score " & _
                        "FROM " & _
                            "ar_rpt_work_scores w " & _
                            "JOIN organization_users u on u.org_usr_id = w.org_usr_id " & _
                        "WHERE " & _
                            l_category & " = 0 Or w.pm_ar_cat_id = " & l_category & _
                        " GROUP BY " & _
                            "u.username" & _
                            " ,w.ar_rpt_date " & _
                        "ORDER BY " & _
                            "ar_rpt_date DESC) " & _
                        "WHERE" & _
                            " username = '" & l_user & "'" & _
                            " AND rownum <= 25"

                sdsColl.SelectCommand = "SELECT username, ar_rpt_date, score FROM (" & _
                        "SELECT " & _
                            "u.username " & _
                            " ,c.ar_rpt_date" & _
                            " , sum(c.coll_score) score " & _
                        "FROM " & _
                            "ar_rpt_coll_scores c " & _
                            "JOIN organization_users u on u.org_usr_id = c.org_usr_id " & _
                        "GROUP BY " & _
                            "u.username" & _
                            " ,c.ar_rpt_date " & _
                        "ORDER BY " & _
                            "ar_rpt_date DESC) " & _
                        "WHERE" & _
                            " username = '" & l_user & "'" & _
                            " AND rownum <= 25"

                sdsTotal_Details.SelectCommand = "SELECT ar_rpt_date, username, SUM(age_score) age_score, SUM(work_score) work_score, SUM(coll_score) coll_score, SUM(age_score) + SUM(work_score) + SUM(coll_score) total_score FROM  " & _
                        "(SELECT a.ar_rpt_date, u.username, SUM(age_score) age_score, 0 work_score, 0 coll_score FROM ar_rpt_age_scores a JOIN organization_users u ON u.org_usr_id = a.org_usr_id WHERE u.username = '" & l_user & "'  GROUP BY a.ar_rpt_date, u.username " & _
                        "UNION ALL SELECT w.ar_rpt_date, u.username, 0 age_score, SUM(work_score) work_score, 0 coll_score FROM ar_rpt_work_scores w JOIN organization_users u ON u.org_usr_id = w.org_usr_id WHERE u.username = '" & l_user & "'  GROUP BY w.ar_rpt_date, u.username " & _
                        "UNION ALL SELECT c.ar_rpt_date, u.username, 0 age_score, 0 work_score, SUM(coll_score) coll_score FROM ar_rpt_coll_scores c JOIN organization_users u ON u.org_usr_id = c.org_usr_id WHERE u.username = '" & l_user & "'  GROUP BY c.ar_rpt_date, u.username)  " & _
                        "GROUP BY ar_rpt_date, username " & _
                        "ORDER BY 1,2 "

                sdsAge_Details.SelectCommand = "SELECT " & _
                            " u.username " & _
                            " ,a.ar_rpt_date" & _
                            " ,pac.description category " & _
                            " ,a.max_age " & _
                            " ,a.tot_clms_in_queue total_claims " & _
                            " ,a.age_score " & _
                        "FROM " & _
                            "ar_rpt_age_scores a " & _
                            "JOIN pm_ar_categories pac ON a.pm_ar_cat_id = pac.pm_ar_cat_id " & _
                            "JOIN organization_users u on u.org_usr_id = a.org_usr_id " & _
                        "WHERE " & _
                            "u.username = '" & l_user & "' " & _
                            "AND (" & ddlCatsUserAge.SelectedValue & " = 0 OR (" & ddlCatsUserAge.SelectedValue & " <> 0 AND pac.pm_ar_cat_id = " & ddlCatsUserAge.SelectedValue & ")) " & _
                        "ORDER BY 1,2,3"

                sdsWork_Details.SelectCommand = "SELECT " & _
                            "u.username  " & _
                            ",w.ar_rpt_date " & _
                            ",pac.description category " & _
                            ",ar.description response " & _
                            ",ar.ar_rpt_resp_weight response_weight " & _
                            ",COUNT(pc.pm_ar_queue_clm_id) resp_clms_worked  " & _
                            ",ar.ar_rpt_resp_weight * COUNT(pc.pm_ar_queue_clm_id) resp_work_score " & _
                            ",w.tot_clms_work_goal cat_work_goal " & _
                            ",w.tot_clms_worked cat_clms_worked " & _
                            ",w.work_score cat_work_score " & _
                        "FROM  " & _
                            "pm_ar_queue_txns pt  " & _
                            "JOIN pm_ar_queue_claims pc on pt.pm_ar_queue_txn_id = pc.pm_ar_queue_txn_id " & _
                            "JOIN pm_ar_categories pac on pac.pm_ar_cat_id = pt.pm_ar_cat_id " & _
                            "JOIN organization_users u on u.org_usr_id = pt.resolved_org_usr_id " & _
                            "JOIN ar_responses ar ON ar.ar_resp_id = pt.ar_resp_id " & _
                            "JOIN ar_rpt_work_scores w ON u.org_usr_id = w.org_usr_id AND TRUNC(w.ar_rpt_date) = TRUNC(pt.resolved_on) AND w.pm_ar_cat_id = pac.pm_ar_cat_id " & _
                        "WHERE  " & _
                            "u.username = '" & l_user & "' " & _
                            "AND pt.SYSTEM_CLOSED_FLAG = 'N' " & _
                            "AND pc.SYSTEM_CLOSED_FLAG = 'N' " & _
                            "AND (" & ddlCatsUserWork.SelectedValue & " = 0 OR (" & ddlCatsUserWork.SelectedValue & " <> 0 AND pac.pm_ar_cat_id = " & ddlCatsUserWork.SelectedValue & ")) " & _
                        "GROUP BY  " & _
                            "w.ar_rpt_date  " & _
                            ",u.username " & _
                            ",pac.description    " & _
                            ",ar.ar_rpt_resp_weight " & _
                            ",ar.description " & _
                            ",w.tot_clms_work_goal " & _
                            ",w.tot_clms_worked " & _
                            ",w.work_score " & _
                        "ORDER BY 1,2,3 "

                sdsColl_Details.SelectCommand = "SELECT " & _
                            "u.username " & _
                            ",c.ar_rpt_date " & _
                            ",cac.allocation_code " & _
                            ",c.ar_rpt_alloc_weight allocation_weight " & _
                            ",c.coll_score " & _
                            ",c.tot_clms_worked " & _
                            ",cac.description " & _
                        "FROM " & _
                            "ar_rpt_coll_scores c " & _
                            "JOIN organization_users u on u.org_usr_id = c.org_usr_id " & _
                            "JOIN claim_allocation_codes cac ON c.clm_alloc_id = cac.clm_alloc_id " & _
                        "WHERE" & _
                            " u.username = '" & l_user & "' " & _
                        "ORDER BY " & _
                            "1,2,3 "


            End If
        Catch ex As Exception
            rlErrorText.Text = "Error Updating Chart Data: " & ex.Message.ToString
        End Try




    End Sub

    Protected Sub btnExportDayTotal_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnExportDayTotal.Click
        BindToExcel(rtsDay.SelectedTab.Text)
    End Sub

    Protected Sub btnExportUserTotal_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnExportUserTotal.Click
        BindToExcel(rtsUser.SelectedTab.Text)
    End Sub

    Protected Sub btnExportNegScores_Clicked(ByVal sender As Object, ByVal e As System.EventArgs)
        BindToExcel("NegScore")
    End Sub
    Protected Sub rbDay_SelectedIndexChanged(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbDay.SelectedIndexChanged
        Update_Charts()
    End Sub
    Protected Sub BindToExcel(ByVal exportSource As String)
        Dim dtExcel As New Data.DataTable
        Dim tw As New System.IO.StringWriter()
        Dim hw As New System.Web.UI.HtmlTextWriter(tw)
        Dim style As String = "<style>.text {mso-number-format:\@; } </style>"
        Dim l_title As String = ""

        Try
            con.Open()

            If exportSource = "Total" Then
                cmd = New OracleCommand(sdsTotal_Details.SelectCommand.ToString, con)
            ElseIf exportSource = "Age" Then
                cmd = New OracleCommand(sdsAge_Details.SelectCommand.ToString, con)
            ElseIf exportSource = "Work" Then
                cmd = New OracleCommand(sdsWork_Details.SelectCommand.ToString, con)
            ElseIf exportSource = "Collection" Then
                cmd = New OracleCommand(sdsColl_Details.SelectCommand.ToString, con)
            ElseIf exportSource = "NegScore" Then
                cmd = New OracleCommand(sdsNegScores.SelectCommand.ToString, con)
            End If

            If rtsMain.SelectedTab.Text = "User" Then
                l_title = ddlUser.Text
            ElseIf rtsMain.SelectedTab.Text = "Day" Then
                l_title = l_date.ToString("yyyyMMdd")
            End If


            dtExcel.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
            cmd.ExecuteNonQuery()

            Dim dgExcelGrid As New DataGrid()
            dgExcelGrid.DataSource = dtExcel
            '   Get the HTML for the control.
            dgExcelGrid.HeaderStyle.Font.Bold = True
            dgExcelGrid.BackColor = Drawing.Color.White
            dgExcelGrid.Font.Size = 10
            dgExcelGrid.Caption = "<div align='center' style='font-size: 12pt'><b>" + l_title + " " + exportSource + " Details</b></div><div align='center' style='font-size: 12pt'><b></b></div>"
            dgExcelGrid.HeaderStyle.HorizontalAlign = HorizontalAlign.Center
            dgExcelGrid.DataBind()
            dgExcelGrid.RenderControl(hw)

            '   Write the HTML back to the browser.
            Response.AddHeader("content-disposition", "attachment; filename=" + l_title + "_" + exportSource + "_Details.xls")
            Response.ContentType = "application/excel"
            Me.EnableViewState = False
            Response.Write(style.ToString)
            Response.Write(tw.ToString())
            Response.End()

        Catch ex As Exception
            If ex.Message <> "Thread was being aborted." Then
                rlErrorText.Text = ex.Message.ToString
            End If

        Finally
            If CBool(con.State) Then
                dtExcel.Clear()
                cmd.Dispose()
                con.Close()
            End If
        End Try
    End Sub

End Class
