''==========================================================================================
'' Purpose :  To Show Insurance details grid,CarrierInfo,Policy Info,Subscriber Info

'' Following UserControl are used in this page
'''' ucSearchInsuranceCarrier
''================================================================================================
'' Modification History
''-------------------------------------------------------------------------------------------------
''  Who                 When                    What
''-------------------------------------------------------------------------------------------------
'' Jaiyanthi,        15-Jul-2016               Initial
'' Kumar,
'' Prasanna
''
''
'' Jaiyanthi        26-Aug-2016               Added Flip Option to flip Images
''
'' Jaiyanthi        29-Aug-2016               Added Zoom option to images.
''
'' Jaiyanthi        07-Sep-2016               Added Complete option to change status in NEXT_DOC_SCANS
''
'' Jaiyanthi        08-Sep-2016              Allowed Space in entering city.
''
'' Jaiyanthi        19-Sep-2016              Exposed Softcare Mapped Carrier and Local Carrier in Carrier Info.
''
'' Jaiyanthi        21-Sep-2016              To Add RECONGIZED_BY_CARRIER.
''
'' Balkis           23-Apr-2018              Made changes to show self pay reason dropdown, if the billing method is 'SELFPAY'.
''
'' Malathy          31-Jan-2019              Hide the save and cancel button when show the read only mode
''
'' Sruthi V         12-Jul-2019              Added History Image.
''
'' Rubina A         18-Sep-2019              To change State textbox to combobox.
''
'' Anusha S         01-Apr-2020             Changed OracleOutputParameter datatype from Varchar to Char for Cloud migration
''
'' Divyaeswari R    17-Feb-2021              EDI_271 report Calling path via ReportsWS webservice.
''--------------------------------------------------------------------------------------------------
Imports System.Web.Services
Imports wsBackStage
Imports Telerik.Web.UI
Imports System.String
Imports System.Data
Imports System.Xml
Imports System.Web.Services.Protocols
Imports System.IO
Imports System.Data.OracleClient
Imports System.Runtime.Serialization
Imports System.Collections.Generic

Partial Class Tools_ucInsuranceInfoClient
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim ReportsWSObj As New ReportsWS.wsTelerikReport
    Dim wsBackstage As New wsBackStage


    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPMSystem.asmx"))

        rwCarrierName.VisibleOnPageLoad = False
        sdsInsState.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    End Sub

    Private Sub ViewAttachments(ByVal att_id As String)
        Dim _FileName As String
        Dim Report_file_name As New OracleParameter
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand

        Try
            'Open Database Connection
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db")))
            con.Open()
            'Call Oracle Store Procedure to retrieve attachments
            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            'Set the INPUT and OUTPUT Parameters
            cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 45).Value = att_id
            Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            Report_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Report_file_name)
            cmd.ExecuteNonQuery()
            Report_file_name.Value = Report_file_name.Value.ToString().Trim()        '' Added by Anusha S On 01-Apr-2020
        Catch ex As Exception
            'RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message)
            _FileName = Server.MapPath("EmptyFile.txt")
        Finally
            cmd.Dispose()
            'Close database connections
            con.Close()
        End Try

        If File.Exists(Session("blob_dir") & Report_file_name.Value) Then
            _FileName = Report_file_name.Value
        Else
            _FileName = Server.MapPath("EmptyFile.txt")
        End If
        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & _FileName)
        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(_FileName, 4)) = ".PDF" Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If
        If File.Exists(Session("blob_dir") & Report_file_name.Value) Then
            Response.TransmitFile(Session("blob_dir") & Report_file_name.Value)
        End If
        Response.End()
    End Sub

    Protected Sub btnViewAtt_Click(sender As Object, e As System.EventArgs) Handles btnViewAtt.Click
        ViewAttachments(hfVWAttID.Value)
    End Sub

    Protected Sub btnEditUpload_Click(sender As Object, e As System.EventArgs) Handles btnEditUpload.Click, btnInsUpload.Click
        Dim l_wsBackStage As New wsBackStage
        Dim l_attTypID As String = ""
        Dim l_fileName As String = ""
        Dim l_file_desc As String = ""
        Dim fileType As String = ""

        If rauInsFrontImage.UploadedFiles.Count > 0 Then
            l_attTypID = l_wsBackStage.getAttTypeId("INS_FRONT")
            l_fileName = "INS_FRONT" & "_" & hfStudentName.Value(hfStudentName.Value.Length - 1) & "_" & New Random(DateTime.Now.Millisecond).Next & "." & rauInsFrontImage.UploadedFiles(0).FileName.Split(".")(1)
            l_file_desc = "INS_FRONT" & "-" & hfStudentName.Value
            rauInsFrontImage.UploadedFiles(0).SaveAs(Session("blob_dir") & l_fileName, True)
            l_wsBackStage.UpdateInsuranceCard(l_attTypID, l_fileName, l_file_desc, hfStuInsInfoID.Value)
        End If

        If rauInsBackImage.UploadedFiles.Count > 0 Then
            l_attTypID = l_wsBackStage.getAttTypeId("INS_BACK")
            l_fileName = "INS_BACK" & "_" & hfStudentName.Value(hfStudentName.Value.Length - 1) & "_" & New Random(DateTime.Now.Millisecond).Next & "." & rauInsBackImage.UploadedFiles(0).FileName.Split(".")(1)
            l_file_desc = "INS_BACK" & "-" & hfStudentName.Value
            rauInsBackImage.UploadedFiles(0).SaveAs(Session("blob_dir") & l_fileName, True)
            l_wsBackStage.UpdateInsuranceCard(l_attTypID, l_fileName, l_file_desc, hfStuInsInfoID.Value)
        End If

        If rauIInsFrontImage.UploadedFiles.Count > 0 Then
            l_attTypID = l_wsBackStage.getAttTypeId("INS_FRONT")
            l_fileName = "INS_FRONT" & "_" & hfStudentName.Value(hfStudentName.Value.Length - 1) & "_" & New Random(DateTime.Now.Millisecond).Next & "." & rauIInsFrontImage.UploadedFiles(0).FileName.Split(".")(1)
            l_file_desc = "INS_FRONT" & "-" & hfStudentName.Value
            rauIInsFrontImage.UploadedFiles(0).SaveAs(Session("blob_dir") & l_fileName, True)
            l_wsBackStage.attachInsuranceCard(l_attTypID, l_fileName, l_file_desc, hfStuInsInfoID.Value)
        End If

        If rauIInsBackImage.UploadedFiles.Count > 0 Then
            l_attTypID = l_wsBackStage.getAttTypeId("INS_BACK")
            l_fileName = "INS_BACK" & "_" & hfStudentName.Value(hfStudentName.Value.Length - 1) & "_" & New Random(DateTime.Now.Millisecond).Next & "." & rauIInsBackImage.UploadedFiles(0).FileName.Split(".")(1)
            l_file_desc = "INS_BACK" & "-" & hfStudentName.Value
            rauIInsBackImage.UploadedFiles(0).SaveAs(Session("blob_dir") & l_fileName, True)
            l_wsBackStage.attachInsuranceCard(l_attTypID, l_fileName, l_file_desc, hfStuInsInfoID.Value)
        End If

    End Sub

    ''Added by Divyaeswari R on 17-Feb-2021 for changing Report calling path via ReportsWS webservice.
    Protected Sub imgInsInfoEDIReport_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs)
        Dim ParamList As String
        Dim OutFileName As String = ""
        ParamList = "+P_EDI_VOI_WORK_QUE_ID=" & hfInsInfoHisEDIWorkQueID.Value

        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "EDI_271", ParamList, "pdf")
        If OutFileName.Split("|")(0) = "SUCCESS" Then
            wsBackstage.ShowBlobDirFile(OutFileName.Split("|")(1))
        Else
            RadAjaxManager.GetCurrent(Me.Page).Alert(OutFileName.Split("|")(1))
        End If
    End Sub
End Class
