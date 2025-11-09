'' Purpose : To call Telerik Reports using Web Service from Oracle pl/sql block
'' ----------------------------------------------------------------------------
''  Who         When        What
''  -------     --------    -----------------------------------------------------------------
''  Kumar       02-24-2016  Initial
''
''  Kumar       03-27-2017  To use current logged in User's Credentials for running the Report
''
''  Santhi      10-25-2017  Changed RunTelerikReport ConnectionString if it is comes from Backend
''
''  Santhi      11-01-2017  Changed RunTelerikReport ConnectionString if it is comes from Backend
''
'' Sangeetha M  01-10-2020  Added GetAOBAttachment for adding AOB pdf along with EDI PWK medical record

Imports System.Web
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports System.Data.OracleClient
Imports Telerik.Reporting
Imports System.IO
Imports wsBackStage
Imports ConnString
Imports System.Xml
Imports ASPPDFLib

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
' <System.Web.Script.Services.ScriptService()> _
<WebService(Namespace:="http://tempuri.org/")> _
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)> _
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()> _
Public Class wsTelerikReport
    Inherits System.Web.Services.WebService
    Dim objConnString As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    <WebMethod()>
    Public Function RunTelerikReport(ByVal dbUserID As String, ByVal dbName As String, ByVal dbPassword As String, ByVal reportName As String, ByVal paramList As String, ByVal destFileName As String, ByVal destFileFormat As String) As String
        Try
            Dim reportProcessor As New Processing.ReportProcessor()
            Dim destFileLocation As String
            Dim l_blob_dir As String
            Dim l_XmlReaderSettings As New XmlReaderSettings()
            Dim l_ReportXmlSerializer As Telerik.Reporting.XmlSerialization.ReportXmlSerializer
            Dim l_report As Telerik.Reporting.Report
            Dim l_SqlDataSource As New Telerik.Reporting.SqlDataSource()
            Dim l_table As Telerik.Reporting.Table

            '' To use current logged in User's Credentials for running the Report
            '' Added by Kumar on 03-27-2017 - START
            l_XmlReaderSettings.IgnoreWhitespace = True

            Using l_XmlReader As XmlReader = XmlReader.Create(Me.Server.MapPath("~/Reports/" & reportName & ".trdx"), l_XmlReaderSettings)
                l_ReportXmlSerializer = New Telerik.Reporting.XmlSerialization.ReportXmlSerializer()
                l_report = DirectCast(l_ReportXmlSerializer.Deserialize(l_XmlReader), Telerik.Reporting.Report)
            End Using

            '' For Data Source assigned to whole Report
            If Not l_report.DataSource Is Nothing Then
                l_SqlDataSource = TryCast(l_report.DataSource, Telerik.Reporting.SqlDataSource)
                l_SqlDataSource.ProviderName = "System.Data.OracleClient"
                '' Added by Santhi on 11-01-2017
                If dbUserID = "ECS" Then
                    l_SqlDataSource.ConnectionString = ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString
                Else
                    l_SqlDataSource.ConnectionString = objConnString.GetSqlConnString(dbUserID, dbPassword, dbName)
                End If
            End If

            '' Finding Report Sections
            '' Like Page Header, Page Footer, Report Header, Report Footer, Detail
            Dim l_sections As Telerik.Reporting.ReportItemBase.ItemCollection = l_report.Items

            '' For Data Sources assigned to all Tables inside the Report Sections
            '' Sections For Loop
            For sectionIndex As Integer = 0 To l_sections.Count - 1
                '' Items For Loop - Level 1
                For itemLvl1Index As Integer = 0 To l_sections.Item(sectionIndex).Items.Count - 1
                    If TypeOf (l_sections.Item(sectionIndex).Items(itemLvl1Index)) Is Telerik.Reporting.Table Then
                        l_table = TryCast(l_sections.Item(sectionIndex).Items(itemLvl1Index), Telerik.Reporting.Table)
                        l_SqlDataSource = TryCast(l_table.DataSource, Telerik.Reporting.SqlDataSource)

                        If Not l_SqlDataSource Is Nothing Then
                            l_SqlDataSource.ProviderName = "System.Data.OracleClient"
                            '' Added by Santhi on 11-01-2017
                            If dbUserID = "ECS" Then
                                l_SqlDataSource.ConnectionString = ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString
                            Else
                                l_SqlDataSource.ConnectionString = objConnString.GetSqlConnString(dbUserID, dbPassword, dbName)
                            End If
                        End If
                    End If

                    '' Items For Loop - Level 2
                    For itemLvl2Index As Integer = 0 To l_sections.Item(sectionIndex).Items.Item(itemLvl1Index).Items.Count - 1
                        If TypeOf (l_sections.Item(sectionIndex).Items.Item(itemLvl1Index).Items.Item(itemLvl2Index)) Is Telerik.Reporting.Table Then
                            l_table = TryCast(l_sections.Item(sectionIndex).Items.Item(itemLvl1Index).Items.Item(itemLvl2Index), Telerik.Reporting.Table)
                            l_SqlDataSource = TryCast(l_table.DataSource, Telerik.Reporting.SqlDataSource)

                            If Not l_SqlDataSource Is Nothing Then
                                l_SqlDataSource.ProviderName = "System.Data.OracleClient"
                                '' Added by Santhi on 11-01-2017
                                If dbUserID = "ECS" Then
                                    l_SqlDataSource.ConnectionString = ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString
                                Else
                                    l_SqlDataSource.ConnectionString = objConnString.GetSqlConnString(dbUserID, dbPassword, dbName)
                                End If
                            End If
                        End If
                    Next
                Next
            Next
            '' Added by Kumar on 03-27-2017 - END

            '' Adding parameters to the report
            Dim l_str As String() = paramList.Split("+")

            For param As Integer = 1 To l_str.Length - 1
                l_report.ReportParameters(l_str(param).Split("=")(0)).Value = l_str(param).Split("=")(1)
            Next

            Dim result As Processing.RenderingResult = reportProcessor.RenderReport(destFileFormat, l_report, Nothing)

            Try
                If dbUserID = "ECS" Then
                    con.ConnectionString = ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString
                Else
                    con.ConnectionString = objConnString.GetSqlConnString(dbUserID, dbPassword, dbName)
                End If
                con.Open()
                cmd = New OracleCommand("SELECT ecs_pkg.get_blob_dir('PORTAL') blob_dir FROM DUAL", con)
                l_blob_dir = cmd.ExecuteScalar()
                destFileLocation = l_blob_dir & destFileName & "." & destFileFormat
            Catch ex As Exception
                Return "Problem in getting Blob Directory location. " + ex.Message.ToString
            Finally
                cmd.Dispose()
                con.Close()
            End Try

            '' Creates a file with name destFile and store in Blob directory
            Using fs As New FileStream(destFileLocation, FileMode.Create)
                fs.Write(result.DocumentBytes, 0, result.DocumentBytes.Length)
            End Using
        Catch ex As Exception
            Return "Problem in Calling RunTelerikReport function in wsTelerikReport. " + ex.Message.ToString
        End Try

        Return "SUCCESS"
    End Function
    '' Added by Sangeetha M  on 01-10-2020
    <WebMethod()>
    Public Function GetAOBAttachment(ByVal l_attfiles As String, ByVal l_blob_dir As String) As String
        Dim l_files As String
        Dim fileName As String = ""
        Dim pdf As New PdfManager
        Dim parentDoc As IPdfDocument = pdf.CreateDocument
        Dim childDoc As IPdfDocument = pdf.CreateDocument
        Dim randomNumber As New Random()

        l_files = l_attfiles.Split("|")(0)

        If l_files.Split(".")(1) = "PDF" Then
            parentDoc = pdf.OpenDocument(l_blob_dir & l_files)
        End If

        For fileIndex As Integer = 1 To l_attfiles.Split("|").Length - 1
            l_files = l_attfiles.Split("|")(fileIndex)
            If l_files.Split(".")(1) = "PDF" Then
                childDoc = pdf.OpenDocument(l_blob_dir & l_files)
                parentDoc.AppendDocument(childDoc)
                fileName = "EDIPWKCoverSheet_BS" + DateTime.Now.Month.ToString + DateTime.Now.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString + ".PDF"
                parentDoc.Save(l_blob_dir & fileName)
                parentDoc = pdf.OpenDocument(l_blob_dir & fileName)
            End If

        Next



        Return fileName

    End Function

End Class