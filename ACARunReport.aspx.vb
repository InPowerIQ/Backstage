''  Purpose : To call Report and run it background from Work  Queue
'' -----------------------------------------------------------------
'' Modiofication History
'' ---------------------------
'' Sridevi K R      11-11-2016      Initial
''
'' Sridevi K R      11-21-2016      Changed routine to Insert form at a time
''
'' Sridevi K R      11-29-2016      Change Query and run report and update the form generated flag
''
'' Sridevi K R      11-30-2016      change Query using aca_gen_form_bch_id and update the form generated flag
''
'' Sridevi K R      12-02-2016       Added Garbage collector
''
'' Sridevi K R      12-08-2016      Clear the data set
''
'' Sridevi K R      12-09-2016      To fix large file issue 
''
'' Dhamu            12-14-2016       Added PDF inside 1095c Block for refresh every EIN
''
'' Sridevi K R      01-16-2017      Added Grp num, Name, EIN in  ACASummary CoverPage
''
'' Sridevi K R      01-17-2017      Changed Order by for reporting Forms
''
'' Sridevi K R      03-02-2017      Changed Comp Address
''
'' Sridevi K R      03-14-2017      Added condtion to update the print status to UPDATED if the ann_rep_id's p.status is MAILED
''
'' Kavitha S        02-18-2020      To Remove sdamodharan@YourDomain.com 
''
'' Poorna K         03-27-2020      Changed the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                  To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''
'' Rekha M          03-03-2021      Made changes in Page_Load for Query_95C 
'' --------------------------------------------------------------------------------------------------------------------------------

Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.ReportViewer
Imports Telerik.Reporting
Imports Telerik.ReportViewer.WebForms
Imports System.IO
Imports ASPPDFLib

Partial Class ACARunReport
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection(ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString)
    Dim cmd As New OracleCommand
    Dim ACAAnnRepID As String
    Dim ACAYear As String
    Dim fileName As String
    Dim fileFormat As String = "PDF"
    Dim daAnnRep As New OracleDataAdapter
    Dim dsAnnRep As New DataSet
    Dim dr As OracleDataReader
    Dim errmsg As New OracleParameter
    Dim DBName As String
    Dim comp_name As String = ""
    Dim ale_member_name As String = ""
    Dim ale_address As String = ""
    Dim aleAdd As String = ""
    Dim comp_address As String = ""
    Dim comp_city As String = ""
    Dim aca_1094c_part1_2_id As String = ""
    Dim Rcount As String
    Dim DepCount As String = ""
    Dim Part_ID As String = ""
    Dim EmpDetails As String = ""
    Dim EmprDet As String = ""
    Dim Covflag As String = ""
    Dim emp_addr As String = ""
    Dim CovAddr As String = ""
    Dim dep_cnt As String = ""
    Dim filer_name As String = ""
    Dim Empaddress As String = ""
    Dim EmpAdd As String = ""
    Dim Cov_Flag() As String
    Dim PartID() As String
    Dim empDetail() As String
    Dim CovProvDtls() As String
    Dim Part123ID() As String
    Dim EmplyrDet() As String
    Dim MultiFormStart As String
    Dim rbACARunReport As New ReportBook()
    Dim rsACARunReport As New InstanceReportSource()
    Dim Form95C, Add95C, Summary, blankPage, MultiForm, Form1094C, Form95b, Cover, Form1094B As New UriReportSource()
    Dim CoverRpt, RptSummary, Rptblank, RbtMultiForm, Rpt1095C, Rpt1095CDep, Rpt95b, Rpt1094C, Rpt1094B As New Report()
    Dim ACAGenformBchID As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        Dim rvACARunRpt As New Telerik.ReportViewer.WebForms.ReportViewer
        ACAGenformBchID = Request.Params.Get("ACA_GEN_FORM_BCH_ID")

        Try
            con.Open()
            Dim Query As String = "SELECT ecs_pkg.get_blob_dir('PORTAL') BlobDirName , ECS_PKG.GET_DATABASE_NAME Name FROM DUAL"
            cmd = New OracleCommand(Query, con)
            dr = cmd.ExecuteReader
            If dr.HasRows Then
                dr.Read()
                DBName = dr("Name").ToString
                If Session("blob_dir") Is Nothing Then
                    Session("blob_dir") = dr("BlobDirName").ToString
                End If
                dr.Close()
            End If
            dr.Dispose()
        Catch ex As Exception
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Try
            If con.State = ConnectionState.Closed Then
                con.Open()
            End If

            'Dim UpdQry As String = " BEGIN UPDATE aca_annual_reports SET aca_gen_form_bch_id = " & ACAGenformBchID & " WHERE aca_gen_form_bch_id IS NULL ; EXCEPTION WHEN OTHERS THEN ROLLBACK; END; "
            Dim UpdQry As String = " BEGIN " &
                                        " UPDATE aca_annual_reports SET aca_gen_form_bch_id = " & ACAGenformBchID & " WHERE aca_gen_form_bch_id IS NULL ; COMMIT ; " &
                                    " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                            " ROLLBACK; " &
                                    " END; "
            cmd = New OracleCommand(UpdQry, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.ExecuteNonQuery()

            Dim RptQuery As String = " SELECT " &
                                        " aar.aca_rep_info_id " &
                                        " , aar.aca_rep_year_id " &
                                        " , (SELECT report_year FROM aca_reporting_year WHERE aca_rep_year_id = aar.aca_rep_year_id )  report_yr " &
                                        " , aar.report" &
                                        " , aar.aca_ann_rep_id " &
                                     " FROM " &
                                        " aca_annual_reports aar " &
                                        " JOIN aca_reporting_year    ary ON (ary.aca_rep_year_id = aar.aca_rep_year_id)  " &
                                     " WHERE " &
                                        " aar.aca_gen_form_bch_id = " & ACAGenformBchID &
                                     " ORDER BY " &
                                        " aar.aca_rep_info_id "

            cmd = New OracleCommand(RptQuery, con)
            daAnnRep.SelectCommand = cmd
            daAnnRep.Fill(dsAnnRep)

            For Each drAnnRep As DataRow In dsAnnRep.Tables(0).Rows
                ACAYear = drAnnRep("report_yr").ToString
                ACAAnnRepID = drAnnRep("aca_ann_rep_id").ToString
                MultiFormStart = "NO"
                Try
                    If con.State = ConnectionState.Closed Then
                        con.Open()
                    End If

                    If drAnnRep("report").ToString = "1094C" Then
                        Dim daACARpt94c As New OracleDataAdapter
                        Dim dsACARpt94c As New Data.DataSet

                        Dim Query94C As String = " SELECT " &
                                                        " a94c.aca_1094c_part1_2_id " &
                                                        " ,  a94c.ale_member_name    " &
                                                        " , a94c.address_1 || ' ' ||  a94c.address_2   ale_address " &
                                                        " ,  a94c.city || ', ' ||  a94c.state || ' ' || a94c.zip aleAdd  " &
                                                        " , org.name " &
                                                        " , org.address " &
                                                        " , org.city || ', ' || org.state || ' ' ||org.zip     OrgAdd " &
                                                " FROM " &
                                                        " aca_1094c_part1_2 a94c" &
                                                        " JOIN organizations org ON (org.org_id = a94c.org_id ) " &
                                                " WHERE " &
                                                        " aca_ann_rep_id=" & ACAAnnRepID
                        daACARpt94c.SelectCommand = New OracleCommand(Query94C, con)
                        daACARpt94c.Fill(dsACARpt94c)

                        If dsACARpt94c.Tables(0).Rows.Count > 0 Then
                            comp_name = dsACARpt94c.Tables(0).Rows(0)("name").ToString
                            comp_address = dsACARpt94c.Tables(0).Rows(0)("address").ToString
                            comp_city = dsACARpt94c.Tables(0).Rows(0)("OrgAdd").ToString
                            ale_member_name = dsACARpt94c.Tables(0).Rows(0)("ale_member_name").ToString
                            ale_address = dsACARpt94c.Tables(0).Rows(0)("ale_address").ToString
                            aleAdd = dsACARpt94c.Tables(0).Rows(0)("aleAdd").ToString
                            aca_1094c_part1_2_id = dsACARpt94c.Tables(0).Rows(0)("aca_1094c_part1_2_id").ToString

                            '' Run Cover Page
                            Cover.Uri = Server.MapPath("~/Reports/Cover_page_emp.trdx")
                            CoverRpt = DeserializeReport(Cover)
                            CoverRpt.ReportParameters("P_GRP_NAME").Value = Trim(comp_name)
                            CoverRpt.ReportParameters("P_ADDRESS").Value = Trim(comp_address)
                            CoverRpt.ReportParameters("P_CITY").Value = Trim(comp_city)
                            CoverRpt.ReportParameters("P_EMP_NAME").Value = Trim(ale_member_name)
                            CoverRpt.ReportParameters("P_EMP_ADDR").Value = Trim(ale_address)
                            CoverRpt.ReportParameters("P_EMP_CITY").Value = Trim(aleAdd)
                            rbACARunReport.Reports.Add(CoverRpt)

                            Form1094C.Uri = Server.MapPath("~/Reports/FORM-1094C_" & ACAYear & ".trdx")
                            Rpt1094C = DeserializeReport(Form1094C)
                            Rpt1094C.ReportParameters("P_ANN_REP_ID").Value = ACAAnnRepID
                            Rpt1094C.ReportParameters("P_1094C_PART_ID").Value = aca_1094c_part1_2_id
                            Rpt1094C.ReportParameters("P_FNAME").Value = "Form <b>1094-C </b> " + " (" + ACAYear + ")"
                            Rpt1094C.ReportParameters("P_ACA_YR").Value = ACAYear
                            rbACARunReport.Reports.Add(Rpt1094C)
                        End If

                        dsACARpt94c.Dispose()
                        daACARpt94c.Dispose()
                        dsACARpt94c.Clear()

                    ElseIf drAnnRep("report").ToString = "1095C" Then
                        Dim daACARpt95c As New OracleDataAdapter
                        Dim dsACARpt95c As New Data.DataSet
                        Dim pdf As New PdfManager
                        Dim parentDoc As IPdfDocument = pdf.CreateDocument
                        Dim childDoc As IPdfDocument = pdf.CreateDocument
                        Part_ID = ""
                        Covflag = ""
                        EmpDetails = ""
                        EmprDet = ""
                        DepCount = ""
                        Rcount = ""

                        Dim Query_95C As String = " SELECT " &
                                                    " ROW_NUMBER() OVER (ORDER BY ap1.employee_last_name " &
                                                    "  || DECODE(ap1.employee_suffix, NULL, NULL, ' ' || ap1.employee_suffix)   " &
                                                    "  || decode(ap1.employee_first_name, NULL, '', ', ')   " &
                                                    "  || ap1.employee_first_name   " &
                                                    "  || DECODE(ap1.employee_middle_initial, NULL, NULL, ' ' || ap1.employee_middle_initial)) rowSeq " &
                                                    " , ap1.pty_id                                        PTY_ID " &
                                                    " , ap1.aca_1095c_part1_id                          PartID " &
                                                    " , ap1.employee_last_name  " &
                                                    " || DECODE(ap1.employee_suffix, NULL, NULL, ' ' || ap1.employee_suffix) " &
                                                    " || decode(ap1.employee_first_name, NULL, '', ', ') " &
                                                    " || ap1.employee_first_name " &
                                                    " || DECODE(ap1.employee_middle_initial, NULL, NULL, ' ' || ap1.employee_middle_initial) emp_name " &
                                                    " , ap1.emp_address_1 || ' ' || ap1.emp_address_2   emp_address " &
                                                    " , ap1.emp_city                                    emp_city " &
                                                    " , ap1.emp_state                                   emp_state" &
                                                    " , LTRIM(NVL2(ap1.emp_country, ', ' || ap1.emp_country, NULL) || ' ' || ap1.emp_zip)    emp_coun_zip" &
                                                    " , ( SELECT count(*) FROM aca_1095c_part3 ap3 WHERE ap3.aca_1095c_part1_id = ap1.aca_1095c_part1_id ) l_count" &
                                                    " , ap1.self_ins_flag                           Covflag " &
                                                    " , ap1.employer_name                                er_name " &
                                                    " , ap1.er_address_1 || ' ' || ap1.er_address_2     er_address " &
                                                    " , ap1.er_city                                    er_city " &
                                                    " , ap1.er_state                                   er_state" &
                                                    " , ap1.er_zip                                     er_zip" &
                                                    " , (CASE  WHEN  ary.report_year<=2019 AND (SELECT COUNT(*) FROM aca_1095c_part3 WHERE aca_1095c_part1_id = ap1.aca_1095c_part1_id ) <= 6  THEN 1 WHEN  ary.report_year  >=2020 AND  (SELECT COUNT(*) FROM aca_1095c_part3 WHERE aca_1095c_part1_id = ap1.aca_1095c_part1_id ) <= 13 THEN 1 ELSE 2 END)   sort_order " &
                                                " FROM " &
                                                    " aca_1095c_part1         ap1 " &
                                                    "  JOIN aca_reporting_year ary on (ary.aca_rep_year_id = ap1.aca_rep_year_id) " &
                                                " WHERE " &
                                                    " ap1.aca_ann_rep_id = " & ACAAnnRepID &
                                                " ORDER BY " &
                                                        " sort_order , emp_name  "

                        daACARpt95c.SelectCommand = New OracleCommand(Query_95C, con)
                        daACARpt95c.Fill(dsACARpt95c)

                        If dsACARpt95c.Tables(0).Rows.Count > 0 Then
                            For i = 0 To dsACARpt95c.Tables(0).Rows.Count - 1
                                If Part_ID = "" Then
                                    Part_ID = dsACARpt95c.Tables(0).Rows(i)("PartID").ToString
                                Else
                                    Part_ID = Part_ID + ", " + dsACARpt95c.Tables(0).Rows(i)("PartID").ToString
                                End If
                                If Covflag = "" Then
                                    Covflag = dsACARpt95c.Tables(0).Rows(i)("Covflag").ToString
                                Else
                                    Covflag = Covflag + "," + dsACARpt95c.Tables(0).Rows(i)("Covflag").ToString
                                End If
                                If EmpDetails = "" Then
                                    EmpDetails = dsACARpt95c.Tables(0).Rows(i)("emp_name").ToString + "~" + dsACARpt95c.Tables(0).Rows(i)("emp_address").ToString + "~" + dsACARpt95c.Tables(0).Rows(i)("emp_city").ToString + "~" + dsACARpt95c.Tables(0).Rows(i)("emp_state").ToString + "~" + dsACARpt95c.Tables(0).Rows(i)("emp_coun_zip").ToString
                                Else
                                    EmpDetails = EmpDetails + "|" + dsACARpt95c.Tables(0).Rows(i)("emp_name").ToString + "~" + dsACARpt95c.Tables(0).Rows(i)("emp_address").ToString + "~" + dsACARpt95c.Tables(0).Rows(i)("emp_city").ToString + "~" + dsACARpt95c.Tables(0).Rows(i)("emp_state").ToString + "~" + dsACARpt95c.Tables(0).Rows(i)("emp_coun_zip").ToString
                                End If
                                If EmprDet = "" Then
                                    EmprDet = dsACARpt95c.Tables(0).Rows(i)("er_name").ToString + "~" + dsACARpt95c.Tables(0).Rows(i)("er_address").ToString + "~" + dsACARpt95c.Tables(0).Rows(i)("er_city").ToString + "~" + dsACARpt95c.Tables(0).Rows(i)("er_state").ToString + "~" + dsACARpt95c.Tables(0).Rows(i)("er_zip").ToString
                                Else
                                    EmprDet = EmprDet + "|" + dsACARpt95c.Tables(0).Rows(i)("er_name").ToString + "~" + dsACARpt95c.Tables(0).Rows(i)("er_address").ToString + "~" + dsACARpt95c.Tables(0).Rows(i)("er_city").ToString + "~" + dsACARpt95c.Tables(0).Rows(i)("er_state").ToString + "~" + dsACARpt95c.Tables(0).Rows(i)("er_zip").ToString
                                End If
                                Rcount = dsACARpt95c.Tables(0).Rows.Count
                                If DepCount = "" Then
                                    DepCount = dsACARpt95c.Tables(0).Rows(i)("l_count").ToString
                                Else
                                    DepCount = DepCount + " , " + dsACARpt95c.Tables(0).Rows(i)("l_count").ToString
                                End If

                            Next
                            Summary.Uri = Server.MapPath("~/Reports/ACASummaryRpt.trdx")
                            RptSummary = DeserializeReport(Summary)
                            RptSummary.ReportParameters("P_ANN_REP_ID").Value = ACAAnnRepID
                            rbACARunReport.Reports.Add(RptSummary)

                            blankPage.Uri = Server.MapPath("~/Reports/FORM-BlankPage.trdx")
                            Rptblank = DeserializeReport(blankPage)
                            Rptblank.ReportParameters("P_SHOW_FLAG").Value = "N"
                            Rptblank.ReportParameters("P_ANN_REP_ID").Value = ""
                            rbACARunReport.Reports.Add(Rptblank)
                            Dim mainFileName As String = ""
                            For rowcount = 0 To Rcount - 1
                                Dim Dep_Count() As String
                                Dep_Count = DepCount.Split(",")
                                If (ACAYear >= 2020 And Dep_Count(rowcount) > 13) Or (ACAYear < 2020 And Dep_Count(rowcount) > 6) Then
                                    If MultiFormStart = "NO" Then
                                        MultiForm.Uri = Server.MapPath("~/Reports/FORM-BlankPage.trdx")
                                        RbtMultiForm = DeserializeReport(MultiForm)
                                        RbtMultiForm.ReportParameters("P_SHOW_FLAG").Value = "Y"
                                        RbtMultiForm.ReportParameters("P_ANN_REP_ID").Value = ACAAnnRepID
                                        rbACARunReport.Reports.Add(RbtMultiForm)
                                        MultiFormStart = "YES"
                                    End If

                                    blankPage.Uri = Server.MapPath("~/Reports/FORM-BlankPage.trdx")
                                    Rptblank = DeserializeReport(blankPage)
                                    Rptblank.ReportParameters("P_SHOW_FLAG").Value = "N"
                                    Rptblank.ReportParameters("P_ANN_REP_ID").Value = ""
                                    Rptblank.PageSettings.Landscape = True
                                    rbACARunReport.Reports.Add(Rptblank)
                                End If

                                Cover.Uri = Server.MapPath("~/Reports/Cover1095C_" & ACAYear & ".trdx") '' Adding cover page
                                CoverRpt = DeserializeReport(Cover)

                                EmplyrDet = EmprDet.Split("|")
                                CoverRpt.ReportParameters("P_GRP_NAME").Value = Trim(EmplyrDet(rowcount).Split("~")(0))

                                If EmplyrDet(rowcount).Split("~")(1) <> "" Then
                                    CoverRpt.ReportParameters("P_ADDRESS").Value = Trim(EmplyrDet(rowcount).Split("~")(1))
                                Else
                                    CoverRpt.ReportParameters("P_ADDRESS").Value = ""
                                End If

                                If EmplyrDet(rowcount).Split("~")(2) <> "" Then
                                    CoverRpt.ReportParameters("P_CITY").Value = Trim(EmplyrDet(rowcount).Split("~")(2) + ", " + EmplyrDet(rowcount).Split("~")(3) + " " + EmplyrDet(rowcount).Split("~")(4))
                                Else
                                    CoverRpt.ReportParameters("P_CITY").Value = ""
                                End If

                                empDetail = EmpDetails.Split("|")
                                CoverRpt.ReportParameters("P_EMP_NAME").Value = Trim(empDetail(rowcount).Split("~")(0))

                                If empDetail(rowcount).Split("~")(1) <> "" Then
                                    CoverRpt.ReportParameters("P_EMP_ADDR").Value = Trim(empDetail(rowcount).Split("~")(1))
                                Else
                                    CoverRpt.ReportParameters("P_EMP_ADDR").Value = ""
                                End If

                                If empDetail(rowcount).Split("~")(2) <> "" Then
                                    CoverRpt.ReportParameters("P_EMP_CITY").Value = Trim(empDetail(rowcount).Split("~")(2) + ", " + empDetail(rowcount).Split("~")(3) + " " + empDetail(rowcount).Split("~")(4))
                                Else
                                    CoverRpt.ReportParameters("P_EMP_CITY").Value = ""
                                End If
                                CoverRpt.ReportParameters("P_FORM_NAME").Value = "Form <b>1095-C </b> " + "(" + ACAYear + ")"
                                rbACARunReport.Reports.Add(CoverRpt)

                                ' Adding F1095C
                                Form95C.Uri = Server.MapPath("~/Reports/FORM-1095C_" & ACAYear & ".trdx")
                                Rpt1095C = DeserializeReport(Form95C)
                                '' Rpt1095C.ReportParameters("P_ANN_REP_ID").Value = ACAAnnRepID
                                Rpt1095C.ReportParameters("P_FNAME").Value = "Form <b>1095-C </b> " + " (" + ACAYear + ")"
                                Rpt1095C.ReportParameters("P_ACA_YR").Value = ACAYear

                                PartID = Part_ID.Split(",")
                                Rpt1095C.ReportParameters("P_PART1_ID").Value = PartID(rowcount)

                                Cov_Flag = Covflag.Split(",")
                                Rpt1095C.ReportParameters("P_COV_FLAG").Value = Cov_Flag(rowcount)

                                ' Adding additional Part3 report based on count                     
                                Rpt1095C.ReportParameters("P_DEP_CNT").Value = Dep_Count(rowcount)
                                rbACARunReport.Reports.Add(Rpt1095C)

                                If (rowcount Mod 400 = 0 And rowcount <> 0) Or (((rowcount + 1) / Rcount = 1) And rowcount + 1 = Rcount) Then
                                    ''Dim rvACARunRpt1095C As New Telerik.ReportViewer.WebForms.ReportViewer
                                    Dim instanceReportSource As New Telerik.Reporting.InstanceReportSource()
                                    instanceReportSource.ReportDocument = rbACARunReport
                                    'rvACARunRpt1095C.ReportSource = instanceReportSource
                                    fileName = String.Format("ACA{0}_{1}{2}.pdf", drAnnRep("report").ToString, ACAAnnRepID, New Random(DateTime.Now.Millisecond).Next.ToString)
                                    Dim reportProcessor1095C As New Telerik.Reporting.Processing.ReportProcessor()
                                    Dim result1095C As Telerik.Reporting.Processing.RenderingResult
                                    result1095C = reportProcessor1095C.RenderReport(fileFormat, instanceReportSource, Nothing)
                                    Using fs As New FileStream(String.Format("{0}{1}", Session("blob_dir"), fileName), FileMode.Create)
                                        fs.Write(result1095C.DocumentBytes, 0, result1095C.DocumentBytes.Length)
                                        fs.Close()
                                        fs.Dispose()
                                    End Using

                                    ''rvACARunRpt1095C.Dispose()
                                    result1095C = Nothing
                                    reportProcessor1095C = Nothing
                                    Rpt1095C = Nothing
                                    rbACARunReport.Dispose()
                                    rbACARunReport = New ReportBook
                                    childDoc = pdf.OpenDocument(Session("blob_dir") & fileName)
                                    parentDoc.AppendDocument(childDoc)

                                    mainFileName = String.Format("ACA{0}_{1}{2}.pdf", drAnnRep("report").ToString, ACAAnnRepID, New Random(DateTime.Now.Millisecond).Next.ToString)
                                    parentDoc.Save(Session("blob_dir") & mainFileName)
                                    parentDoc = pdf.OpenDocument(Session("blob_dir") & mainFileName)

                                    GC.Collect()
                                End If
                            Next
                            fileName = mainFileName
                        End If
                        daACARpt95c.Dispose()
                        dsACARpt95c.Dispose()
                        dsACARpt95c.Clear()

                    ElseIf drAnnRep("report").ToString = "1094B" Then

                        Dim daACARpt94b As New OracleDataAdapter
                        Dim dsACARpt94b As New Data.DataSet
                        comp_name = ""
                        comp_address = ""
                        comp_city = ""
                        filer_name = ""
                        Empaddress = ""
                        EmpAdd = ""

                        Cover.Uri = Server.MapPath("~/Reports/Cover_page_emp.trdx")
                        CoverRpt = DeserializeReport(Cover)

                        Dim Query_94B As String = " SELECT " &
                                                    " a94b.aca_1094b_id " &
                                                    " ,  a94b.filer_name    " &
                                                    " ,  a94b.address_1 || ' ' ||     a94b.address_2   Empaddress " &
                                                    " ,  a94b.city || ', ' ||  a94b.state || ' ' || a94b.zip EmpAdd  " &
                                                    " , org.name " &
                                                    " , org.address " &
                                                    " , org.city || ', ' || org.state || ' ' ||org.zip     OrgAdd " &
                                            " FROM " &
                                                    " aca_1094b a94b" &
                                                    " JOIN organizations org ON (org.org_id = a94b.org_id ) " &
                                            " WHERE " &
                                                    " aca_ann_rep_id=" & ACAAnnRepID

                        daACARpt94b.SelectCommand = New OracleCommand(Query_94B, con)
                        daACARpt94b.Fill(dsACARpt94b)
                        If dsACARpt94b.Tables(0).Rows.Count > 0 Then
                            comp_name = dsACARpt94b.Tables(0).Rows(0)("name").ToString
                            comp_address = dsACARpt94b.Tables(0).Rows(0)("address").ToString
                            comp_city = dsACARpt94b.Tables(0).Rows(0)("OrgAdd").ToString
                            filer_name = dsACARpt94b.Tables(0).Rows(0)("filer_name").ToString
                            Empaddress = dsACARpt94b.Tables(0).Rows(0)("Empaddress").ToString
                            EmpAdd = dsACARpt94b.Tables(0).Rows(0)("EmpAdd").ToString

                            CoverRpt.ReportParameters("P_GRP_NAME").Value = Trim(comp_name)
                            CoverRpt.ReportParameters("P_ADDRESS").Value = Trim(comp_address)
                            CoverRpt.ReportParameters("P_CITY").Value = Trim(comp_city)
                            CoverRpt.ReportParameters("P_EMP_NAME").Value = LTrim(filer_name)
                            CoverRpt.ReportParameters("P_EMP_ADDR").Value = LTrim(Empaddress)
                            CoverRpt.ReportParameters("P_EMP_CITY").Value = LTrim(EmpAdd)
                            rbACARunReport.Reports.Add(CoverRpt)

                            Form1094B.Uri = Server.MapPath("~/Reports/FORM-1094B_" & ACAYear & ".trdx")
                            Rpt1094B = DeserializeReport(Form1094B)
                            Rpt1094B.ReportParameters("P_ANN_REP_ID").Value = ACAAnnRepID
                            Rpt1094B.ReportParameters("P_FNAME").Value = "Form <b> 1094-B </b>" + " (" & ACAYear & ")"
                            Rpt1094B.ReportParameters("P_ACA_YR").Value = ACAYear
                            rbACARunReport.Reports.Add(Rpt1094B)
                        End If

                        daACARpt94b.Dispose()
                        dsACARpt94b.Dispose()
                        dsACARpt94b.Clear()

                    ElseIf drAnnRep("report").ToString = "1095B" Then

                        Dim daACARpt95b As New OracleDataAdapter
                        Dim dsACARpt95b As New Data.DataSet
                        Part_ID = ""
                        emp_addr = ""
                        dep_cnt = ""
                        Rcount = ""
                        CovAddr = ""
                        Dim Query_95B As String = " SELECT " &
                                                    " ap123.pty_id                    PTY_ID" &
                                                    " , ap123.aca_1095b_part_1_2_3_id  PartID " &
                                                    " , ap123.resp_ind_last_name  " &
                                                    " || DECODE(ap123.resp_ind_suffix, NULL, NULL, ' ' || ap123.resp_ind_suffix) " &
                                                    " || decode(ap123.resp_ind_first_name, NULL, '', ', ') " &
                                                    " || ap123.resp_ind_first_name " &
                                                    " || DECODE(ap123.resp_ind_middle_initial, NULL, NULL, ' ' || ap123.resp_ind_middle_initial) resp_ind_name " &
                                                    " , ap123.resp_ind_address_1 || NVL2(ap123.resp_ind_address_2, ', ' || ap123.resp_ind_address_2, NULL) resp_ind_address" &
                                                    " , ap123.resp_ind_city     resp_ind_city " &
                                                    " , ap123.resp_ind_state    resp_ind_state " &
                                                    " ,  LTRIM(NVL2(ap123.resp_ind_country, ', ' || ap123.resp_ind_country, NULL) || ' ' || ap123.resp_ind_zip)     resp_ind_coun_zip " &
                                                    " , ( SELECT count(*) FROM aca_1095b_part4 ap4 WHERE ap4.aca_1095b_part_1_2_3_id = ap123.aca_1095b_part_1_2_3_id ) l_count" &
                                                    " ,  ap123.oth_cov_prov_name " &
                                                    " ,  ap123.oth_cov_prov_add_1 || ' ' ||  ap123.oth_cov_prov_add_2     oth_cov_prov_add " &
                                                    " ,  ap123.oth_cov_prov_city  " &
                                                    " , ap123.oth_cov_prov_state " &
                                                    " , ap123.oth_cov_prov_zip " &
                                                    " , CASE WHEN (SELECT COUNT(*) FROM aca_1095b_part4 WHERE aca_1095b_part_1_2_3_id = ap123.aca_1095b_part_1_2_3_id ) <= 6 THEN 1 ELSE 2 END  sort_order " &
                                               " FROM " &
                                                   " aca_1095b_part1_2_3         ap123 " &
                                               " WHERE " &
                                                   " ap123.aca_ann_rep_id = " & ACAAnnRepID &
                                               " ORDER BY " &
                                                    " sort_order , resp_ind_name  "

                        daACARpt95b.SelectCommand = New OracleCommand(Query_95B, con)
                        daACARpt95b.Fill(dsACARpt95b)

                        If dsACARpt95b.Tables(0).Rows.Count > 0 Then

                            For i = 0 To dsACARpt95b.Tables(0).Rows.Count - 1
                                If Part_ID = "" Then
                                    Part_ID = dsACARpt95b.Tables(0).Rows(i)("PartID").ToString
                                Else
                                    Part_ID = Part_ID + ", " + dsACARpt95b.Tables(0).Rows(i)("PartID").ToString
                                End If
                                If emp_addr = "" Then
                                    emp_addr = dsACARpt95b.Tables(0).Rows(i)("resp_ind_name").ToString + " ~ " + dsACARpt95b.Tables(0).Rows(i)("resp_ind_address").ToString + " ~ " + dsACARpt95b.Tables(0).Rows(i)("resp_ind_city").ToString + " ~ " + dsACARpt95b.Tables(0).Rows(i)("resp_ind_state").ToString + " ~ " + dsACARpt95b.Tables(0).Rows(i)("resp_ind_coun_zip").ToString
                                Else
                                    emp_addr = emp_addr + "|" + dsACARpt95b.Tables(0).Rows(i)("resp_ind_name").ToString + " ~ " + dsACARpt95b.Tables(0).Rows(i)("resp_ind_address").ToString + " ~ " + dsACARpt95b.Tables(0).Rows(i)("resp_ind_city").ToString + " ~ " + dsACARpt95b.Tables(0).Rows(i)("resp_ind_state").ToString + " ~ " + dsACARpt95b.Tables(0).Rows(i)("resp_ind_coun_zip").ToString
                                End If
                                If dep_cnt = "" Then
                                    dep_cnt = dsACARpt95b.Tables(0).Rows(i)("l_count").ToString()
                                Else
                                    dep_cnt = dep_cnt + ", " + dsACARpt95b.Tables(0).Rows(i)("l_count").ToString()
                                End If
                                Rcount = dsACARpt95b.Tables(0).Rows.Count

                                If CovAddr = "" Then
                                    CovAddr = dsACARpt95b.Tables(0).Rows(i)("oth_cov_prov_name").ToString + "~" + dsACARpt95b.Tables(0).Rows(i)("oth_cov_prov_add").ToString + "~" + dsACARpt95b.Tables(0).Rows(i)("oth_cov_prov_city").ToString + "~" + dsACARpt95b.Tables(0).Rows(i)("oth_cov_prov_state").ToString + "~" + dsACARpt95b.Tables(0).Rows(i)("oth_cov_prov_zip").ToString
                                Else
                                    CovAddr = CovAddr + "|" + dsACARpt95b.Tables(0).Rows(i)("oth_cov_prov_name").ToString + "~" + dsACARpt95b.Tables(0).Rows(i)("oth_cov_prov_add").ToString + "~" + dsACARpt95b.Tables(0).Rows(i)("oth_cov_prov_city").ToString + "~" + dsACARpt95b.Tables(0).Rows(i)("oth_cov_prov_state").ToString + "~" + dsACARpt95b.Tables(0).Rows(i)("oth_cov_prov_zip").ToString
                                End If
                            Next

                            Summary.Uri = Server.MapPath("~/Reports/ACASummaryRpt.trdx")
                            RptSummary = DeserializeReport(Summary)
                            RptSummary.ReportParameters("P_ANN_REP_ID").Value = ACAAnnRepID
                            rbACARunReport.Reports.Add(RptSummary)

                            blankPage.Uri = Server.MapPath("~/Reports/FORM-BlankPage.trdx")
                            Rptblank = DeserializeReport(blankPage)
                            Rptblank.ReportParameters("P_SHOW_FLAG").Value = "N"
                            Rptblank.ReportParameters("P_ANN_REP_ID").Value = ""
                            rbACARunReport.Reports.Add(Rptblank)
                            For rowcount = 0 To Rcount - 1
                                Dim DepCount() As String
                                DepCount = dep_cnt.Split(",")

                                If DepCount(rowcount) > 6 Then
                                    If MultiFormStart = "NO" Then
                                        MultiForm.Uri = Server.MapPath("~/Reports/FORM-BlankPage.trdx")
                                        RbtMultiForm = DeserializeReport(MultiForm)
                                        RbtMultiForm.ReportParameters("P_SHOW_FLAG").Value = "Y"
                                        RbtMultiForm.ReportParameters("P_ANN_REP_ID").Value = ACAAnnRepID
                                        rbACARunReport.Reports.Add(RbtMultiForm)
                                        MultiFormStart = "YES"
                                    End If
                                    blankPage.Uri = Server.MapPath("~/Reports/FORM-BlankPage.trdx")
                                    Rptblank = DeserializeReport(blankPage)
                                    Rptblank.ReportParameters("P_SHOW_FLAG").Value = "N"
                                    Rptblank.ReportParameters("P_ANN_REP_ID").Value = ""
                                    Rptblank.PageSettings.Landscape = True
                                    rbACARunReport.Reports.Add(Rptblank)
                                End If

                                Cover.Uri = Server.MapPath("~/Reports/Cover1095B_" & ACAYear & ".trdx")
                                CoverRpt = DeserializeReport(Cover)


                                CovProvDtls = CovAddr.Split("|")
                                CoverRpt.ReportParameters("P_GRP_NAME").Value = Trim(CovProvDtls(rowcount).Split("~")(0))

                                If CovProvDtls(rowcount).Split("~")(1) <> "" Then
                                    CoverRpt.ReportParameters("P_ADDRESS").Value = Trim(CovProvDtls(rowcount).Split("~")(1))
                                Else
                                    CoverRpt.ReportParameters("P_ADDRESS").Value = ""
                                End If

                                If CovProvDtls(rowcount).Split("~")(2) <> "" Then
                                    CoverRpt.ReportParameters("P_CITY").Value = Trim(CovProvDtls(rowcount).Split("~")(2) + ", " + CovProvDtls(rowcount).Split("~")(3) + " " + CovProvDtls(rowcount).Split("~")(4))
                                Else
                                    CoverRpt.ReportParameters("P_CITY").Value = ""
                                End If

                                empDetail = emp_addr.Split("|")
                                CoverRpt.ReportParameters("P_EMP_NAME").Value = Trim(empDetail(rowcount).Split("~")(0))

                                If empDetail(rowcount).Split("~")(1) <> "" Then
                                    CoverRpt.ReportParameters("P_EMP_ADDR").Value = Trim(empDetail(rowcount).Split("~")(1))
                                Else
                                    CoverRpt.ReportParameters("P_EMP_ADDR").Value = ""
                                End If

                                If empDetail(rowcount).Split("~")(2) <> "" Then
                                    CoverRpt.ReportParameters("P_EMP_CITY").Value = Trim(empDetail(rowcount).Split("~")(2) + ", " + empDetail(rowcount).Split("~")(3) + " " + empDetail(rowcount).Split("~")(4))
                                Else
                                    CoverRpt.ReportParameters("P_EMP_CITY").Value = ""
                                End If

                                CoverRpt.ReportParameters("P_FORM_NAME").Value = "Form <b>1095-B </b> " + "(" & ACAYear & ")"
                                rbACARunReport.Reports.Add(CoverRpt)

                                '' Adding F1095B
                                Form95b.Uri = Server.MapPath("~/Reports/FORM-1095B_" & ACAYear & ".trdx")
                                Rpt95b = DeserializeReport(Form95b)

                                Part123ID = Part_ID.Split(",")
                                Rpt95b.ReportParameters("P_PART_123_ID").Value = Part123ID(rowcount)

                                Rpt95b.ReportParameters("P_FNAME").Value = "Form <b>1095-B </b> " + "(" & ACAYear & ")"
                                Rpt95b.ReportParameters("P_ACA_YR").Value = ACAYear

                                Rpt95b.ReportParameters("P_DEP_CNT").Value = DepCount(rowcount)
                                rbACARunReport.Reports.Add(Rpt95b)
                            Next
                        End If
                        daACARpt95b.Dispose()
                        dsACARpt95b.Dispose()
                        dsACARpt95b.Clear()
                    End If

                    '' Store report in blob
                    '' rsACARunReport.ReportDocument = rbACARunReport
                    If drAnnRep("report").ToString <> "1095C" Then
                        ''rvACARunRpt.Report = rbACARunReport
                        Dim InsRptsource As New Telerik.Reporting.InstanceReportSource()
                        InsRptsource.ReportDocument = rbACARunReport
                        fileName = String.Format("ACA{0}_{1}{2}.pdf", drAnnRep("report").ToString, ACAAnnRepID, New Random(DateTime.Now.Millisecond).Next.ToString)
                        Dim reportProcessor As New Telerik.Reporting.Processing.ReportProcessor()
                        Dim result As Telerik.Reporting.Processing.RenderingResult = reportProcessor.RenderReport(fileFormat, InsRptsource, Nothing)
                        Using fs As New FileStream(String.Format("{0}{1}", Session("blob_dir"), fileName), FileMode.Create)
                            fs.Write(result.DocumentBytes, 0, result.DocumentBytes.Length)
                            fs.Flush()
                        End Using
                        rbACARunReport = New ReportBook

                    End If

                    '' Insert Values
                    Dim Query As String = " DECLARE " &
                                        " l_clob                CLOB ; " &
                                        " l_message             VARCHAR2(4000);  " &
                                        " l_col_file_name       VARCHAR2(60)      := NULL ; " &
                                        " l_col_form            BLOB              := EMPTY_BLOB(); " &
                                        " l_cnt                 NUMBER ; " &
                                        " l_print_status        VARCHAR2(15) ; " &
                                    " BEGIN " &
                                        " IF :P_FILE_NAME IS NOT NULL THEN " &
                                            " l_col_file_name := :P_FILE_NAME ; " &
                                            " aca_irs_upl_pkg.aca_get_file_as_lob  " &
                                            " ( " &
                                                " P_FILENAME  => l_col_file_name  " &
                                                " , P_TYPE    => 'BLOB' " &
                                                " , P_CLOB    => l_clob " &
                                                " , P_BLOB    => l_col_form " &
                                                " , P_MESSAGE => l_message " &
                                            " ) ; " &
                                            " IF l_message <> 'SUCCESS' THEN " &
                                                " :P_MESSAGE := l_message ; " &
                                                " RETURN ;" &
                                            " END IF ;" &
                                        " END IF ; " &
                                        " SELECT COUNT(*) INTO l_cnt FROM aca_generated_forms WHERE aca_ann_rep_id = :P_ACA_ANN_REP_ID AND print_status = 'MAILED' ; " &
                                        " IF l_cnt = 0  THEN " &
                                        " 	l_print_status := 'NEW' ; " &
                                        " ELSE " &
                                        "	l_print_status := 'UPDATED'; " &
                                        " END IF; " &
                                        " IF :P_FILE_NAME IS NOT NULL THEN " &
                                            " INSERT INTO aca_generated_forms (  " &
                                                " aca_ann_rep_id " &
                                                " , file_name " &
                                                " , generated_form " &
                                                " , print_status " &
                                            " ) " &
                                            " VALUES " &
                                            " ( " &
                                                " :P_ACA_ANN_REP_ID   " &
                                                " , l_col_file_name " &
                                                " , l_col_form " &
                                                " , l_print_status " &
                                            " ) ; " &
                                             " :P_MESSAGE := 'SUCCESS' ;  " &
                                        " ELSE " &
                                             " :P_MESSAGE := 'NO FILE FOUND';  " &
                                             " RETURN ; " &
                                        " END IF ; " &
                                    " EXCEPTION " &
                                        " WHEN OTHERS THEN  " &
                                            " :P_MESSAGE := 'Problem in Saving aca_generated_forms - ' || SQLERRM ;  " &
                                            " ROLLBACK ; " &
                                    " END ; "

                    cmd = New OracleCommand(Query, con)
                    cmd.CommandType = Data.CommandType.Text
                    cmd.Parameters.Add(New OracleParameter("P_ACA_ANN_REP_ID", OracleType.Number, 10)).Value = ACAAnnRepID
                    If fileName <> "" Then
                        cmd.Parameters.Add(New OracleParameter("P_FILE_NAME", OracleType.VarChar, 225)).Value = fileName
                    Else
                        cmd.Parameters.Add(New OracleParameter("P_FILE_NAME", OracleType.VarChar, 225)).Value = ""
                    End If

                    errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                    errmsg.Direction = Data.ParameterDirection.Output
                    cmd.Parameters.Add(errmsg)
                    cmd.ExecuteNonQuery()

                    errmsg.Value = errmsg.Value.ToString().Trim()
                    If errmsg.Value = "SUCCESS" Then
                        UpdFormGenFlag(errmsg.Value)
                    Else
                        UpdFormGenFlag("Sub Routine - " & errmsg.Value.ToString)
                    End If

                Catch ex As Exception
                    UpdFormGenFlag("For Loop Query - " & ex.Message.ToString)
                Finally
                    con.Close()
                    cmd.Dispose()
                End Try

                rbACARunReport.Reports.Clear()
                rvACARunRpt.RefreshReport()
                fileName = ""
                GC.Collect()
            Next
        Catch ex As Exception
            UpdFormGenFlag("Main Query - " & ex.Message.ToString)
        Finally
            daAnnRep.Dispose()
            dsAnnRep.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    Public Function DeserializeReport(ByVal uriReportSource As UriReportSource) As Report
        Dim settings = New System.Xml.XmlReaderSettings()
        settings.IgnoreWhitespace = True
        Using xmlReader = System.Xml.XmlReader.Create(uriReportSource.Uri, settings)
            Dim xmlSerializer = New Telerik.Reporting.XmlSerialization.ReportXmlSerializer()
            Dim report = DirectCast(xmlSerializer.Deserialize(xmlReader), Telerik.Reporting.Report)
            Return report
        End Using
    End Function

    Private Sub UpdFormGenFlag(ByVal ErrorMsg As String)

        Dim ErrorMessage = "The error description is as follows for ACA Run Report: " & ErrorMsg &
                  vbNewLine & " ACA Ann Rep ID: " & ACAAnnRepID &
                   vbNewLine & "  file Name : " & fileName


        Try
            If con.State = ConnectionState.Closed Then
                con.Open()
            End If

            If ErrorMsg = "SUCCESS" Then
                Dim UpdFlagQry As String = " BEGIN " &
                                                " UPDATE aca_annual_reports SET form_generated_flag = 'Y' WHERE aca_ann_rep_id = " & ACAAnnRepID & " ; " &
                                                " UPDATE aca_gen_form_batches SET status = 'COMPLETED' WHERE aca_gen_form_bch_id = " & ACAGenformBchID & "; " &
                                            " EXCEPTION WHEN OTHERS THEN ROLLBACK; END; "
                cmd = New OracleCommand(UpdFlagQry, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.ExecuteNonQuery()
            Else
                Dim UpdBchIDQuery As String = " BEGIN " &
                                                " UPDATE aca_annual_reports SET aca_gen_form_bch_id = NULL WHERE aca_ann_rep_id = " & ACAAnnRepID & " ; " &
                                                " UPDATE aca_gen_form_batches SET status = 'COMPLETED' WHERE aca_gen_form_bch_id = " & ACAGenformBchID & "; " &
                                              " EXCEPTION WHEN OTHERS THEN ROLLBACK; END; "
                cmd = New OracleCommand(UpdBchIDQuery, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.ExecuteNonQuery()

                cmd = New OracleCommand("ecs_pkg.ecs_email", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_SENDER", OracleType.VarChar, 45).Value = "no_reply@YourDomain.com"
                cmd.Parameters.Add("P_RECIPIENT", OracleType.VarChar, 90).Value = "softwarealerts@YourDomain.com"
                cmd.Parameters.Add("P_SUBJECT", OracleType.VarChar, 520).Value = "ACA Run Report Error - " & DBName & " - " & ACAAnnRepID
                cmd.Parameters.Add("P_MSG", OracleType.VarChar, 4000).Value = ErrorMessage
                cmd.ExecuteNonQuery()
            End If
        Catch ex As Exception
            cmd = New OracleCommand("ecs_pkg.ecs_email", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_SENDER", OracleType.VarChar, 45).Value = "no_reply@YourDomain.com"
            cmd.Parameters.Add("P_RECIPIENT", OracleType.VarChar, 90).Value = "softwarealerts@YourDomain.com"
            cmd.Parameters.Add("P_SUBJECT", OracleType.VarChar, 520).Value = "ACA Run Report Error - " & DBName & " - " & ACAAnnRepID
            cmd.Parameters.Add("P_MSG", OracleType.VarChar, 4000).Value = ErrorMessage
            cmd.ExecuteNonQuery()
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub
End Class
