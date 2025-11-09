''=============================================================================================================================
' Purpose : To Generate Student Chart by Date of Service report

'    Who              When            What
'' --------         -------          -------
''  Saranya.R       03-Mar-2017       Initial
''
''  Saranya R       13-Mar-2017       In runreport function, Check if that injury has attachments or not
'' 
''  Saranya R       14-Mar-2017       In runreport function, changed the l_doc_notes_query to remove the blank page in ADSStuClinicalReport.
'' 
''  Deepika G       26-Dec-2018       Changed report calling path via new web service
''
''  Sruthi G         27-Mar-2020         cloud migration
''=============================================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ASPPDFLib
Imports Microsoft.Office.Interop
Imports ReportsWS


Partial Class ADS_StudentChartbyDOS
    Inherits System.Web.UI.Page
    Dim StudentReport As New wsTelerikReport
    Dim TelerikReport As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsPMSystem.asmx"))
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))

        ''if session expired redirect to welcome screen
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.TabIndex = "1"
        rcbGroup.Width = 140
        rcbGroup.Focus()
        rbGenerateReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

    End Sub
    <WebMethod(EnableSession:=True)> _
    Public Shared Function runReport(ByVal StuId As String, ByVal FromDate As String, ByVal ToDate As String, ByVal filenameformat As String) As String
        Dim returnVal As String
        Dim l_inj_att_count, l_doc_notes_count As String

        Dim objwsBackstage As New wsBackStage
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection
        Dim l_fileNames As OracleParameter
        Dim l_sqlConnStr As New ConnString
        Dim pdf As New PdfManager
        Dim parentDoc As IPdfDocument
        Dim childDoc As IPdfDocument
        Dim l_files As String()
        Dim paramlist As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        Dim l_reportFilename As String = ""

        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        paramlist = "+P_STU_ID=" & StuId & "+P_FROM_DATE=" & FromDate & "+P_TO_DATE=" & ToDate

        Try
            OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ADSStuClinicalReport", paramlist, "pdf")
            returnVal = OutFileName.Split("|")(1)
            l_reportFilename = OutFileName.Split("|")(1)
            parentDoc = pdf.OpenDocument(HttpContext.Current.Session("blob_dir") & returnVal)
            '' Check if the Injury has attachments
            Dim l_inj_att_query As String = " SELECT " & _
                                            "	COUNT (*) " & _
                                            " FROM " & _
                                            " 	attachments		att   " & _
                                            " 	JOIN injury_incidents	ii	ON (ii.inj_inc_id = att.inj_inc_id)   " & _
                                            " WHERE   " & _
                                            " 	ii.stu_id = " & StuId &
                                            " 	AND EXISTS      " & _
                                            " 	(     " & _
                                            " 		SELECT   " & _
                                            " 			1     " & _
                                            " 		FROM     " & _
                                            " 			treatment_hdrs th     " & _
                                            " 		WHERE     " & _
                                            " 			th.inj_inc_id = ii.inj_inc_id    " & _
                                            " 			AND TRUNC(th.treatment_date) BETWEEN '" & FromDate & "' AND '" & ToDate & "' " & _
                                            " 	)    "

            Try
                con.Open()
                cmd = New OracleCommand(l_inj_att_query, con)
                l_inj_att_count = cmd.ExecuteScalar

            Catch ex As Exception
                returnVal = "ERROR|" & ex.Message.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try

            If l_inj_att_count.ToString > 0 Then
                '' Injury Attachments 
                Dim l_inj_attach_report As String = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ADSInjuryAttachments", paramlist, "pdf")
                Dim l_InjAttFilename As String = l_inj_attach_report.Split("|")(1)
                l_reportFilename = l_inj_attach_report.Split("|")(1)
                childDoc = pdf.CreateDocument
                childDoc = pdf.OpenDocument(HttpContext.Current.Session("blob_dir") & l_InjAttFilename)
                parentDoc.AppendDocument(childDoc)

                Dim l_injAttach As String = " DECLARE " & _
                                                        " 	l_file_name VARCHAR2(4000) ; " & _
                                                        " BEGIN " & _
                                                        "   :P_FILE_NAMES := '' ;" & _
                                                        " 	FOR rec IN  " & _
                                                        " 	( " & _
                                                        " 		SELECT " & _
                                                        " 			DISTINCT att_id " & _
                                                        " 		FROM " & _
                                                        " 			attachments		att " & _
                                                        " 			JOIN injury_incidents	ii	ON (ii.inj_inc_id = att.inj_inc_id) " & _
                                                        " 		WHERE " & _
                                                        " 			ii.stu_id = " & StuId & " " & _
                                                        " 			AND EXISTS    " & _
                                                        " 			(   " & _
                                                        " 				SELECT " & _
                                                        " 					1   " & _
                                                        " 				FROM   " & _
                                                        " 					treatment_hdrs th   " & _
                                                        " 				WHERE   " & _
                                                        " 					th.inj_inc_id = ii.inj_inc_id  " & _
                                                        " 					AND TRUNC(th.treatment_date) BETWEEN '" & FromDate & "' AND '" & ToDate & "' " & _
                                                        " 			)   " & _
                                                        " 	) " & _
                                                        " 	LOOP  " & _
                                                        " 		att_pkg.export_attachment (rec.att_id, l_file_name ) ; " & _
                                                        " 		IF :P_FILE_NAMES IS NOT NULL THEN " & _
                                                        " 			:P_FILE_NAMES := :P_FILE_NAMES || '~' ; " & _
                                                        " 		END IF ; " & _
                                                        " 		:P_FILE_NAMES := :P_FILE_NAMES || l_file_name ; " & _
                                                        " 	END LOOP ; " & _
                                                        " END ; "

                cmd = New OracleCommand(l_injAttach, con)
                cmd.CommandType = CommandType.Text
                l_fileNames = New OracleParameter("P_FILE_NAMES", OracleType.Char, 2000)
                l_fileNames.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(l_fileNames)
                con.Open()
                cmd.ExecuteNonQuery()
                l_fileNames.Value = l_fileNames.Value.ToString().Trim()
                If l_fileNames.Value.ToString <> "" Then
                    l_files = l_fileNames.Value.ToString.Split("~")

                    If l_files.Length > 0 Then
                        For fileIndex As Integer = 0 To l_files.Length - 1
                            childDoc = pdf.CreateDocument
                            If l_files(fileIndex).Split(".")(1).ToUpper = "PDF" Then
                                childDoc = pdf.OpenDocument(HttpContext.Current.Session("blob_dir") & l_files(fileIndex))
                            ElseIf l_files(fileIndex).Split(".")(1).ToUpper = "TXT" Then
                                childDoc = pdf.OpenDocument(HttpContext.Current.Session("blob_dir") & ConvertTxtToPdf(l_files(fileIndex)))
                            ElseIf l_files(fileIndex).Split(".")(1).ToUpper = "DOCX" Then
                                '' childDoc = pdf.OpenDocument(HttpContext.Current.Session("blob_dir") & ConvertDocxToPdf(l_files(fileIndex)))

                            ElseIf l_files(fileIndex).Split(".")(1).ToUpper = "DOC" Then
                                ''  childDoc = pdf.OpenDocument(Session("blobDirectory") & ConvertDocxToPdf(l_files(fileItem)))
                            End If

                            parentDoc.AppendDocument(childDoc)
                            childDoc = Nothing
                        Next
                    End If
                End If
            End If

            Dim l_doc_notes_query As String = " SELECT " & _
                                                " 	COUNT (*) " & _
                                                " FROM " & _
                                                " ( " & _
                                                " 	SELECT " & _
                                                " 		COUNT (*)  rec_count  " & _
                                                " 	FROM " & _
                                                " 		injury_incidents 		ii " & _
                                                " 		JOIN injury_notes		i_n	ON ( ii.inj_inc_id = i_n.inj_inc_id ) " & _
                                                " 		JOIN injury_note_types	in_t	ON ( in_t.inj_not_typ_id = i_n.inj_not_typ_id AND in_t.clinical_flag = 'Y' ) " & _
                                                "		JOIN athletic_trainers	a_t	ON ( i_n.ath_trainer_id = a_t.ath_trainer_id ) " & _
                                                " 	WHERE " & _
                                                " 		ii.stu_id = " & StuId &
                                                " 		AND EXISTS ( " & _
                                                " 			SELECT  " & _
                                                " 				1 " & _
                                                " 			FROM " & _
                                                " 				treatment_hdrs th " & _
                                                " 			WHERE " & _
                                                " 				th.inj_inc_id = ii.inj_inc_id " & _
                                                " 				AND TRUNC(th.treatment_date) BETWEEN '" & FromDate & "' AND '" & ToDate & "' " & _
                                                " 		) " & _
                                                " 	UNION ALL " & _
                                                " 	SELECT " & _
                                                " 		COUNT (*)  rec_count " & _
                                                " 	FROM " & _
                                                " 		injury_incidents 		ii " & _
                                                " 		JOIN treatment_hdrs 	th	ON ( ii.inj_inc_id = th.inj_inc_id ) " & _
                                                " 		JOIN injury_notes		i_n	ON ( th.treat_hdr_id = i_n.treat_hdr_id ) " & _
                                                " 		JOIN injury_note_types	in_t	ON ( in_t.inj_not_typ_id = i_n.inj_not_typ_id AND in_t.clinical_flag = 'Y' ) " & _
                                                " 		JOIN athletic_trainers	a_t	ON ( i_n.ath_trainer_id = a_t.ath_trainer_id ) " & _
                                                " 	WHERE " & _
                                                " 		ii.stu_id = " & StuId &
                                                " 		AND TRUNC(th.treatment_date) BETWEEN '" & FromDate & "' AND '" & ToDate & "' " & _
                                                " 	UNION  ALL " & _
                                                " 	SELECT " & _
                                                " 		COUNT (*)   rec_count " & _
                                                " 	FROM " & _
                                                " 		doctor_orders	d_or " & _
                                                " 	WHERE " & _
                                                " 		d_or.stu_id = " & StuId &
                                                " 		AND TRUNC (d_or.issue_date) BETWEEN '" & FromDate & "' AND '" & ToDate & "' " & _
                                                " ) " & _
                                                " WHERE " & _
                                                " rec_count > 0 "

            Try
                con.Open()
                cmd = New OracleCommand(l_doc_notes_query, con)
                l_doc_notes_count = cmd.ExecuteScalar

            Catch ex As Exception
                returnVal = "ERROR|" & ex.Message.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try

            If l_doc_notes_count.ToString > 0 Then
                '' Doctor Order, Injury and Treatment Notes

                Dim l_dr_order_report As String = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "InjTrmtNotes", paramlist, "pdf")
                Dim l_drFilename As String = l_dr_order_report.Split("|")(1)
                l_reportFilename = l_dr_order_report.Split("|")(1)
                childDoc = pdf.CreateDocument
                childDoc = pdf.OpenDocument(HttpContext.Current.Session("blob_dir") & l_drFilename)
                parentDoc.AppendDocument(childDoc)
            End If

            parentDoc.Save(HttpContext.Current.Session("blob_dir") & l_reportFilename & ".pdf", False)

            returnVal = "SUCCESS|" + parentDoc.FileName
        Catch ex As Exception
            returnVal = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            If Not parentDoc Is Nothing Then
                parentDoc.Close()
            End If
            If Not childDoc Is Nothing Then
                childDoc.Close()
                cmd.Dispose()
                con.Close()
            End If
        End Try
        Return returnVal
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Dim objwsBackstage2 As New wsBackStage
        objwsBackstage2.ShowBlobDirFile(hfFileName.Value)
    End Sub

    Public Shared Function ConvertTxtToPdf(ByVal inputFN As String) As String
        Dim outputFN As String = ""
        Dim pdf As New PdfManager

        Dim txtDoc As IPdfDocument = pdf.CreateDocument
        txtDoc.Title = "Injury Attachments"
        txtDoc.Creator = "System"
        Dim page As IPdfPage = txtDoc.Pages.Add(615, 500)
        Dim str As String = pdf.LoadTextFromFile(HttpContext.Current.Session("blob_dir") & inputFN)

        Dim pageParam As IPdfParam = pdf.CreateParam("x=10, y=490; width=605; height=490;")

        Do While Len(str) > 0
            Dim count As Integer = page.Canvas.DrawText(str, pageParam, txtDoc.Fonts("Segoe UI"))
            If count = Len(str) Then Exit Do

            page = page.NextPage
            str = Right(str, Len(str) - count)
        Loop
        outputFN = "InjAtt_" & DateTime.Now.Millisecond & ".pdf"
        txtDoc.Save(HttpContext.Current.Session("blob_dir") & outputFN, False)

        Return outputFN
    End Function
End Class
