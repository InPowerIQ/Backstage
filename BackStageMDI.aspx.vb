'====================================================================================================================
''  Who                   When                        What
''  --------             -----------                  ---------------------------------------------------------------
''
'' Anandhi               09-Nov-2015                  Added Attachment Icon in MDI Window  
''
'' Saravanan Thangaraj   03-Dev-2015                  Added Claim Entry new Window open script 
''
'' Saravanan Thangaraj   19-Apr-2016                  Added Claim Entry page while closing show the confirmation window
'' Anandhi               15-May-2016                  Modified alert message when error occurs in screen
''
'' Saravanan Thangaraj   02-Jun-2016                  While Claim Entry page close  InboundRMI page rebind function removed
''
'' Dhamu                            20-Jun-2016             Added Function for Timeout Issue
'' 
'' Dhamu                            12-Jun-2016             Assigning session value for Timeout Issue
''
'' Malathy, Dhamu       10-Jul-2016                         Modified in CheckWindowOpen function for claims query screen,
''                                                          Query String Changed in CheckNewWindow function, In OnClientClose, 
''                                                          Click the button in claims Main instead of open new window.
'' Palani R             12-Aug-2016                         Check the previous page for restrict same url using same browser.
''
'' Saravanan            18-Aug-2016                   RefundReceipts Session close Event called from rwmBkstgMDI_OnClientBeforeClose event.
''
'' Ramsekar.K           24-Aug-2016                   Payroll Load Interface Page session close event added in rwmBkstgMDI_OnClientBeforeClose event.   
''
'' Malathy              01-Sep-2016                     Added Claims Main window Open in OnClientClose
''
'' Palani R             09-Sep-2016                     Restrict right click option for menu.
''
'' Malathy              29-Sep-2016                     Changed OnClientClose() for refresh the claims Main Screen
''
'' Malathy              15-Nov-2016                     Changed in OnClientClose() for show the activated screen after close claim entry page 
''
'' Ramsekar.K           15-Nov-2016                     Changed in rwmBkstgMDI_OnClientBeforeClose for Check unsaved changes in ReconciliationAction page.
''
'' Anandhi.V            22-Nov-2016                   CreditMemo Session close Event called from rwmBkstgMDI_OnClientBeforeClose event.
''
'' Malathy,             26-Dec-2016                    Changed CheckWindowOpen() to refresh the Claim Query Screen, Modified CheckWindowOpen() 
'' Karthik                                              function to fix performance issue when opening enroll screen from reconcile action. 
''
''Vijayalakshmi         06-Jan-2017                    ClaimsEntry Session close Event called from rwmBkstgMDI_OnClientBeforeClose event.
''
''Balkis                08-Mar-2017                    Made changes for create payment batch, create check batch and print check and EOBs.
''
'' Malathy              29-Mar-2017                    rwmBkstgMDI_OnClientBeforeClose - Change parameter
''
'' Malathy              17-Apr-2017                    Removed Minimize option
''
'' Dhamu                24-Apr-2017                 Commented assign session value in pagemethod
''
'' Balkis               01-Oct-2018                 Fixed the issue while maximize and minimize the window.
''
'' M.Ushanandhini       09-Nov-2018                   Added Legacy and New technology radio buttons for report conversion
''
'' Malathy              10-Jul-2019                   Changed Title based on Backstage Dev, Demo, Production
''
'' Nandhini A           12-Jul-2019                  Changed title from Backstage Dev into Backstage Development
''
'' Ramsekar.K           10-Sep-2019                  Chrome browser version no - 76.0.3809.132 - MDI window height issue fix
''
'' Ramsekar.K           28-Nov-2019                  MDI window height issue - fixed in version 78.0.3904.108.
''                                                   Hence reverting previous changes.
''
'' Poorna K             27-Mar-2020                  Change the datatype of oracleparameter from 'varchar' into 'char' and double the Char size.
''                                                   To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''
'' Sruthi V             06-Jan-2021                  Fixed the showReport button issue for claimsentry screen.
'' 
'' Sruthi V             07-Jan-2020                  Changed defaultToTrdx Flag Value while manually navigating to other pages manually. 
''=================================================================================================================================================================
Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.IO
Imports System.Configuration

Partial Class BackStageMDI
    Inherits System.Web.UI.Page
    Dim cmd As New OracleCommand
    Dim con As New OracleConnection
    Dim parm, Report_file_name As New OracleParameter
    Dim cmdSql As New SqlClient.SqlCommand
    Dim l_ConnStr As New ConnString
    Dim menu_xml As OracleLob
    Dim Attachcon As New OracleConnection
    Dim strFilePath As String
    Dim PrevPage As String = String.Empty

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        If Page.IsPostBack = False Then
            Get_Menu_Items()
            'Added 240 Mins for Session timeout
            Dim timeout As Integer = CInt(240) * 60
            ClientScript.RegisterStartupScript(Me.GetType(), "SessionAlert", "SessionExpireAlert(" & timeout & ");", True)
        End If
        strFilePath = Session("blob_dir")

        If (Not IsPostBack) Then
            If Request.UrlReferrer = Nothing Then
                PrevPage = ""
            Else
                PrevPage = Request.UrlReferrer.ToString()
            End If
            If PrevPage = "" Then
                Response.Redirect("~/WelcomeScreen.aspx")
            End If
        End If

        If Session("login_db") = "ECSDEV" Then
            Page.Title = "Backstage - Development"
        ElseIf Session("login_db") = "ECSDEMO" Then
            Page.Title = "Backstage - Demo"
        Else
            Page.Title = "Backstage - Production"
        End If

    End Sub

    Protected Sub Get_Menu_Items()
        menu_xml = OracleLob.Null

        Try
            '  Open the DataBase connection
            con.Open()
            '   Assign the Stoted Procedure to the Command variable
            cmd = New OracleCommand("backstage_pkg.get_backstage_menus", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            '   Assign the In & Out parameter to the procedure

            parm = New OracleParameter()
            parm.Direction = ParameterDirection.ReturnValue
            parm.OracleType = OracleType.Clob
            cmd.Parameters.Add(parm)

            parm = New OracleParameter()
            parm.ParameterName = "P_DB_USERNAME"
            parm.Direction = ParameterDirection.Input
            parm.OracleType = OracleType.VarChar
            parm.Size = 45
            parm.Value = UCase(Session("UserName"))
            cmd.Parameters.Add(parm)

            cmd.ExecuteNonQuery()

            menu_xml = cmd.Parameters(0).Value
            rmBKstgMDI.LoadXml(menu_xml.Value)

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
            cmd.Dispose()
            con.Close()
        Finally
            If con.State = ConnectionState.Open Then
                con.Close()
                cmd.Dispose()
            End If

        End Try
    End Sub
    <WebMethod(EnableSession:=True)> _
    Public Shared Function getSessionStatus() As String
        Dim l_msg As String = "True"
        If HttpContext.Current.Session("userName") Is Nothing Then
            l_msg = "False"
        Else
            'HttpContext.Current.Session("userName") = HttpContext.Current.Session("userName")
            'HttpContext.Current.Session("login_pwd") = HttpContext.Current.Session("login_pwd")
            'HttpContext.Current.Session("login_db") = HttpContext.Current.Session("login_db")
            'HttpContext.Current.Session("blob_dir") = HttpContext.Current.Session("blob_dir")
        End If
        Return l_msg
    End Function
    ''To get Attachments
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAttachments(ByVal menu_name As String) As System.Collections.Generic.IList(Of AttachmentList)
        Dim l_Sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daAttmt As New OracleDataAdapter
        Dim dsAttmt As New DataSet()
        Dim AttList As New System.Collections.Generic.List(Of AttachmentList)
        Dim AttDet As New AttachmentList


        If HttpContext.Current.Session("userName") Is Nothing Then
            AttDet = New AttachmentList
            AttDet.ErrMsg = "Session Expired"
            AttList.Add(AttDet)
        End If

        Try
            con.Open()
            Dim WhenValidate As String = " SELECT " & _
                                                                                          " a.att_id   " & _
                                                                                          " , a.description   " & _
                                                                    " FROM   " & _
                                                                                          " backstage_menus  bm   " & _
                                                                                          " JOIN attachments a ON (a.bac_men_id =bm.bac_men_id)   " & _
                                                                    " WHERE    " & _
                                                                                          " bm.description ='" & menu_name & "'  "

            cmd = New OracleCommand(WhenValidate, con)
            daAttmt.SelectCommand = cmd
            daAttmt.Fill(dsAttmt)

            For Each drAttmt As DataRow In dsAttmt.Tables(0).Rows
                AttDet = New AttachmentList
                AttDet.Description = drAttmt("description").ToString
                AttDet.Attid = drAttmt("att_id").ToString
                AttDet.ErrMsg = "SUCCESS"
                AttList.Add(AttDet)
            Next
            If dsAttmt.Tables(0).Rows.Count = 0 Then
                AttDet = New AttachmentList
                AttDet.ErrMsg = "NO RECORD"
                AttList.Add(AttDet)
            End If
        Catch ex As Exception
            AttDet = New AttachmentList
            AttDet.ErrMsg = "ERROR" + "|" + ex.Message.ToString
            AttList.Add(AttDet)
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return AttList
    End Function

    Public Class AttachmentList
        Private _att_id As String
        Private _Description As String
        Private _errMsg As String

        Public Property Attid() As String
            Get
                Return Me._att_id
            End Get
            Set(ByVal value As String)
                If Me._att_id <> value Then
                    Me._att_id = value
                End If
            End Set
        End Property

        Public Property Description() As String
            Get
                Return Me._Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Protected Sub btnHelp_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnHelp.Click
        ViewAttachments(hfAttId.Value)
    End Sub

    Private Sub ViewAttachments(ByVal att_id As String)
        Dim _FileName As String
        Attachcon.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Try
            'Open Database Connecton
            Attachcon.Open()
            'Call Oracle Store Procedure to retrieve attachments
            cmd = New OracleCommand("att_pkg.export_attachment", Attachcon)
            cmd.CommandType = Data.CommandType.StoredProcedure
            'Set the INPUT and OUTPUT Parameters
            cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 45).Value = att_id
            Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            Report_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Report_file_name)
            cmd.ExecuteNonQuery()
            Report_file_name.Value = Report_file_name.Value.ToString().Trim()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in viewing details. Please contact administrator")
            _FileName = Server.MapPath("EmptyFile.txt")
        Finally
            cmd.Dispose()
            'Close database connections
            Attachcon.Close()
        End Try

        If File.Exists(strFilePath & Report_file_name.Value) Then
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

        If File.Exists(strFilePath & Report_file_name.Value) Then
            Response.TransmitFile(strFilePath & Report_file_name.Value)
        End If
        Response.End()
    End Sub

End Class
