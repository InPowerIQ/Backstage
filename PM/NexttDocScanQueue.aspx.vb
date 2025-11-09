'=====================================================================
'' Purpose : Generate Nextt Doc Scan Queue
''
''   Who                   When              Purpose
'' ---------            -----------       ---------------
'' Dhamu                23-Aug-2016        Initial 
''
'' Jaiyanthi            26-Aug-2016        Added Group as Filter,added InsuranceGetImage() to send Image values to ucInsuranceInfoClient.ascx.
''
'' Jaiyanthi            29-Aug-2016        Added Zoom option to image and added Date as Filter.
''
'' Jaiyanthi            07-Sep-2016        To Close Insurance Window.
''
'' Dhamu                12-Sep-2017         To Add Pending Status, who_found column and Student name filter
''
'' Dhamu                12-Sep-2017         Change Alert message for changing Pening to new and new to pending status
''
'' Balkis               23-Apr-2018         Set rwInsurance radwindow's width and height based on browser width and height.
''
'' Malathy              31-Jul-2019         Changed image file name from .png to .jpg
''
'' Malathy              31-Jul-2019         Changed image file name from .png to .jpg
''
'' K. Jusmitha          25-Mar-2020         Cloud Migration - Changed Varchar as char with size 2000 in imgPendingComplete_Click
''
'' Santhosh S           11-JAN-2021         To fix Student Search Result

'' Santhosh S           21-JAN-2021         To fix Sorting of Student Search Result.
''
'' Jagatish M           20-FEB-2025         To fix the submit button is not showing.
'---------------------------------------------------------------------------------------

Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.IO
Imports Oracle.DataAccess.Types
Imports Telerik.Web.UI
Imports System.Data

Partial Class NexttDocScanQueue
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim da As New OracleDataAdapter
    Dim ds As New Data.DataSet
    Dim dr As OracleDataReader
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Page.IsPostBack = False Then
            'getImage()
            getImageOracleFunction()
        End If

    End Sub

    Private Sub getImageOracleFunction()
        Dim l_connstr As New ConnString
        Dim l_where As String = ""
        con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If rcbNexttGroup.SelectedValue <> "" Then
            l_where = " AND nds.grp_id = " & rcbNexttGroup.SelectedValue
        End If

        If rtbSerachStudent.Text <> "" And rtbSerachStudent.Text.Length >= 3 Then
            If l_where = "" Then
                l_where = " AND UPPER(nds.student_name) LIKE '" & rtbSerachStudent.Text.ToUpper().Trim() & "%'"
            Else
                l_where = l_where + " AND UPPER(nds.student_name) LIKE '" & rtbSerachStudent.Text.ToUpper().Trim() & "%'"
            End If
        End If

        If rdpDate.SelectedDate IsNot Nothing Then
            l_where = l_where + " AND nds.received_date = '" & Format(rdpDate.SelectedDate, "dd-MMM-yyyy") & "'"
        End If

        Try
            Dim sQuery As String = "SELECT " &
                                                                "  nds.student_name " &
                                                                " , DECODE(nds.stu_id, NULL, NULL, " &
                                                                "           pm_pkg.get_student_name(nds.stu_id) " &
                                                                "           || ' <br/> ' " &
                                                                "           || ( SELECT ' <b> ID: </b> ' || s.student_id || ' <br/> ' || ' <b> DOB: </b> ' || TO_CHAR(p.birth_date, 'MM-DD-YYYY') || ' <br/> ' || g.name FROM students s JOIN parties p ON ( s.pty_id = p.pty_id ) JOIN groups g ON ( s.grp_id = g.grp_id ) WHERE s.stu_id = nds.stu_id )  " &
                                                                "   )   found_student_info " &
                                                                " , nds.school_name  " &
                                                                " , nds.student_id " &
                                                                " , nds.received_date " &
                                                                " , nds.image_type " &
                                                                ", nds.user_host_address " &
                                                                " , nds.user_host_name " &
                                                                " , nds.user_agent " &
                                                                " , nds.stu_id " &
                                                                " , nds.grp_id " &
                                                                " , nds.nextt_doc_scan_id " &
                                                                " , nds.who_found " &
                                                    " FROM " &
                                                                " nextt_doc_scans nds " &
                                                    " WHERE " &
                                                            " nds.status = '" & rcbStatus.SelectedValue & "' " &
                                                            l_where &
                                                    " ORDER BY  nds.received_date , nds.student_name "
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            Dim da As New OracleDataAdapter
            da.SelectCommand = cmd
            da.Fill(ds)
            rgNexttDocScanner.DataSource = ds
            rgNexttDocScanner.Rebind()
            ''cmd = New Oracle.DataAccess.Client.OracleCommand(sQuery, con)
            ''dr1 = cmd.ExecuteReader
            ''If dr1.HasRows Then
            ''    While dr1.Read
            ''        frontImage = dr1.GetOracleClob(5)
            ''        '  retMsg = dr("front_image").ToString
            ''    End While
            ''    'Dim fileType As String = fileName.Split(".")(1)
            ''    Dim bytes As Byte() = Convert.FromBase64String(frontImage.Value.ToString)
            ''    ' Dim fs As New FileStream(String.Format("C:\{0}{1}.{2}", New Random().Next(), "_NexttDoc", "png"), FileMode.OpenOrCreate)
            ''    'fs.Write(bytes, 0, bytes.Length)
            ''    'fs.Close()
            ''    Dim rb As New RadBinaryImage
            ''    'rbiFront.DataValue = bytes
            ''    ' imgFront.Src = "data:image/png;base64," & frontImage.Value.ToString
            ''    'divFrontImage.Style.Add("background", "url(data:image/png;base64," & frontImage.Value & ") no-repeat;")
            ''End If


            'cmd = New Oracle.DataAccess.Client.OracleCommand(sQuery, con)
            'da.SelectCommand = cmd
            'da.Fill(ds)
            'Dim dts As New Data.DataTable
            'Dim student_name As New DataColumn("student_name", GetType(String))
            'Dim student_id As New DataColumn("student_id", GetType(String))
            'Dim found_student_info As New DataColumn("found_student_info", GetType(String))
            'Dim stu_id As New DataColumn("stu_id", GetType(String))
            'Dim grp_id As New DataColumn("grp_id", GetType(String))
            'Dim school_name As New DataColumn("school_name", GetType(String))
            'Dim received_date As New DataColumn("received_date", GetType(Date))
            'Dim front_image As New DataColumn("front_image", GetType(Byte()))
            'Dim front_image_base64 As New DataColumn("front_image_base64", GetType(String))
            'Dim back_image As New DataColumn("back_image", GetType(Byte()))
            'Dim back_image_base64 As New DataColumn("back_image_base64", GetType(String))
            'Dim nextt_doc_scan_id As New DataColumn("nextt_doc_scan_id", GetType(String))
            'dts.Columns.Add(student_name)
            'dts.Columns.Add(student_id)
            'dts.Columns.Add(found_student_info)
            'dts.Columns.Add(stu_id)
            'dts.Columns.Add(grp_id)
            'dts.Columns.Add(school_name)
            'dts.Columns.Add(received_date)
            'dts.Columns.Add(front_image)
            'dts.Columns.Add(front_image_base64)
            'dts.Columns.Add(back_image)
            'dts.Columns.Add(back_image_base64)
            'dts.Columns.Add(nextt_doc_scan_id)
            'Dim drs As DataRow
            'cmd = New Oracle.DataAccess.Client.OracleCommand(sQuery, con)
            'dr1 = cmd.ExecuteReader
            'If dr1.HasRows Then
            '    While dr1.Read
            '        drs = dts.NewRow()
            '        drs("student_name") = dr1("student_name").ToString
            '        drs("student_id") = dr1("student_id").ToString
            '        drs("found_student_info") = dr1("found_student_info").ToString
            '        drs("stu_id") = dr1("stu_id").ToString
            '        drs("grp_id") = dr1("grp_id").ToString
            '        drs("school_name") = dr1("school_name").ToString
            '        drs("received_date") = dr1("received_date").ToString
            '        Dim FrontBytes As Byte() = Convert.FromBase64String(dr1.GetOracleClob(5).Value.ToString)
            '        drs("front_image") = FrontBytes
            '        drs("front_image_base64") = "data:image/png;base64," + dr1.GetOracleClob(5).Value.ToString
            '        Dim BackBytes As Byte() = Convert.FromBase64String(dr1.GetOracleClob(6).Value.ToString)
            '        drs("back_image") = BackBytes
            '        drs("back_image_base64") = "data:image/png;base64," + dr1.GetOracleClob(6).Value.ToString
            '        drs("nextt_doc_scan_id") = dr1("nextt_doc_scan_id").ToString
            '        dts.Rows.Add(drs)
            '    End While
            'End If
            'rgNexttDocScanner.DataSource = dts
            'rgNexttDocScanner.DataBind()

            'If ds.Tables(0).Rows.Count >= 1 Then
            '    divFrontImage.Style.Add("width", "290px")
            '    divFrontImage.Style.Add("height", "63px")
            '    divFrontImage.Style.Add("background", "url(data:image/png;base64," & ds.Tables(0).Rows(0)("front_image") & ") no-repeat;")
            'End If

            'da.SelectCommand = cmd
            'da.Fill(ds)



        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
            ds.Dispose()
            da.Dispose()
        End Try


    End Sub

    Public Sub getImage()
        Dim l_connstr As New ConnString
        Dim con As New Oracle.DataAccess.Client.OracleConnection
        Dim cmd As New Oracle.DataAccess.Client.OracleCommand
        Dim dr1 As Oracle.DataAccess.Client.OracleDataReader
        Dim da As New Oracle.DataAccess.Client.OracleDataAdapter
        Dim frontImage As OracleClob

        con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Try

            Dim sQuery As String = "SELECT " &
                                                                "  nds.student_name " &
                                                                " , DECODE(nds.stu_id, NULL, NULL, " &
                                                                "           pm_pkg.get_student_name(nds.stu_id) " &
                                                                "           || ' <br/> ' " &
                                                                "           || ( SELECT ' <b> ID: </b> ' || s.student_id || ' <br/> ' || ' <b> DOB: </b> ' || TO_CHAR(p.birth_date, 'MM-DD-YYYY') || ' <br/> ' || g.name FROM students s JOIN parties p ON ( s.pty_id = p.pty_id ) JOIN groups g ON ( s.grp_id = g.grp_id ) WHERE s.stu_id = nds.stu_id )  " &
                                                                "   )   found_student_info " &
                                                                " , nds.school_name  " &
                                                                " , nds.student_id " &
                                                                " , nds.received_date " &
                                                                " ,  nds.front_image " &
                                                                " , nds.back_image " &
                                                                " , nds.image_type " &
                                                                ", nds.user_host_address " &
                                                                " , nds.user_host_name " &
                                                                " , nds.user_agent " &
                                                                " , nds.stu_id " &
                                                                " , nds.grp_id " &
                                                                " , nds.nextt_doc_scan_id " &
                                                    "FROM " &
                                                                " nextt_doc_scans nds " &
                                                                " WHERE nds.status ='" & rcbStatus.SelectedValue & "' " &
                                                    "ORDER BY NVL2( nds.stu_id, 1, 2), nds.received_date desc, nds.student_name "
            con.Open()

            ''cmd = New Oracle.DataAccess.Client.OracleCommand(sQuery, con)
            ''dr1 = cmd.ExecuteReader
            ''If dr1.HasRows Then
            ''    While dr1.Read
            ''        frontImage = dr1.GetOracleClob(5)
            ''        '  retMsg = dr("front_image").ToString
            ''    End While
            ''    'Dim fileType As String = fileName.Split(".")(1)
            ''    Dim bytes As Byte() = Convert.FromBase64String(frontImage.Value.ToString)
            ''    ' Dim fs As New FileStream(String.Format("C:\{0}{1}.{2}", New Random().Next(), "_NexttDoc", "png"), FileMode.OpenOrCreate)
            ''    'fs.Write(bytes, 0, bytes.Length)
            ''    'fs.Close()
            ''    Dim rb As New RadBinaryImage
            ''    'rbiFront.DataValue = bytes
            ''    ' imgFront.Src = "data:image/png;base64," & frontImage.Value.ToString
            ''    'divFrontImage.Style.Add("background", "url(data:image/png;base64," & frontImage.Value & ") no-repeat;")
            ''End If


            'cmd = New Oracle.DataAccess.Client.OracleCommand(sQuery, con)
            'da.SelectCommand = cmd
            'da.Fill(ds)
            Dim dts As New Data.DataTable
            Dim student_name As New DataColumn("student_name", GetType(String))
            Dim student_id As New DataColumn("student_id", GetType(String))
            Dim found_student_info As New DataColumn("found_student_info", GetType(String))
            Dim stu_id As New DataColumn("stu_id", GetType(String))
            Dim grp_id As New DataColumn("grp_id", GetType(String))
            Dim school_name As New DataColumn("school_name", GetType(String))
            Dim received_date As New DataColumn("received_date", GetType(Date))
            Dim front_image As New DataColumn("front_image", GetType(Byte()))
            'Dim front_image_base64 As New DataColumn("front_image_base64", GetType(String))
            Dim back_image As New DataColumn("back_image", GetType(Byte()))
            ' Dim back_image_base64 As New DataColumn("back_image_base64", GetType(String))
            Dim nextt_doc_scan_id As New DataColumn("nextt_doc_scan_id", GetType(String))
            dts.Columns.Add(student_name)
            dts.Columns.Add(student_id)
            dts.Columns.Add(found_student_info)
            dts.Columns.Add(stu_id)
            dts.Columns.Add(grp_id)
            dts.Columns.Add(school_name)
            dts.Columns.Add(received_date)
            dts.Columns.Add(front_image)
            'dts.Columns.Add(front_image_base64)
            dts.Columns.Add(back_image)
            'dts.Columns.Add(back_image_base64)
            dts.Columns.Add(nextt_doc_scan_id)
            Dim drs As DataRow
            cmd = New Oracle.DataAccess.Client.OracleCommand(sQuery, con)
            dr1 = cmd.ExecuteReader
            If dr1.HasRows Then
                While dr1.Read
                    drs = dts.NewRow()
                    drs("student_name") = dr1("student_name").ToString
                    drs("student_id") = dr1("student_id").ToString
                    drs("found_student_info") = dr1("found_student_info").ToString
                    drs("stu_id") = dr1("stu_id").ToString
                    drs("grp_id") = dr1("grp_id").ToString
                    drs("school_name") = dr1("school_name").ToString
                    drs("received_date") = dr1("received_date").ToString
                    Dim FrontBytes As Byte() = Convert.FromBase64String(dr1.GetOracleClob(5).Value.ToString)
                    drs("front_image") = FrontBytes
                    'drs("front_image_base64") = "data:image/png;base64," + dr1.GetOracleClob(5).Value.ToString
                    Dim BackBytes As Byte() = Convert.FromBase64String(dr1.GetOracleClob(6).Value.ToString)
                    drs("back_image") = BackBytes
                    'drs("back_image_base64") = "data:image/png;base64," + dr1.GetOracleClob(6).Value.ToString
                    drs("nextt_doc_scan_id") = dr1("nextt_doc_scan_id").ToString
                    dts.Rows.Add(drs)
                End While
            End If
            rgNexttDocScanner.DataSource = dts
            rgNexttDocScanner.DataBind()

            'If ds.Tables(0).Rows.Count >= 1 Then
            '    divFrontImage.Style.Add("width", "290px")
            '    divFrontImage.Style.Add("height", "63px")
            '    divFrontImage.Style.Add("background", "url(data:image/png;base64," & ds.Tables(0).Rows(0)("front_image") & ") no-repeat;")
            'End If

            'da.SelectCommand = cmd
            'da.Fill(ds)



        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        'Dim l_connstr As New ConnString
        'Dim con As New OracleConnection
        'Dim l_ret As New OracleParameter
        ''    Dim frontImage As OracleLob
        'con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        'Try


        '    Dim sQuery As String = " DECLARE " & _
        '                                            " l_frnt_image  CLOB; " & _
        '        " BEGIN " & _
        '        " DBMS_LOB.CREATETEMPORARY(:P_FRONT_IMAGE, true); " & _
        '        "SELECT " & _
        '                                                        "  front_image into  l_frnt_image " & _
        '                                            "FROM " & _
        '                                                        " nextt_doc_scans; " & _
        '                                                        " :P_FRONT_IMAGE := l_frnt_image;" & _
        '            " END;"
        '    con.Open()
        '    'cmd = New OracleCommand(sQuery, con)
        '    'da.SelectCommand = cmd
        '    'da.Fill(ds)
        '    'If ds.Tables(0).Rows.Count >= 1 Then
        '    '    divFrontImage.Style.Add("width", "290px")
        '    '    divFrontImage.Style.Add("height", "63px")
        '    '    divFrontImage.Style.Add("background", "url(data:image/png;base64," & ds.Tables(0).Rows(0)("front_image") & ") no-repeat;")
        '    'End If
        '    cmd = New OracleCommand(sQuery, con)

        '    l_ret = New OracleParameter("P_FRONT_IMAGE", OracleType.Clob)
        '    l_ret.Direction = Data.ParameterDirection.Output
        '    cmd.Parameters.Add(l_ret)
        '    cmd.ExecuteNonQuery()
        '    Dim bytes As Byte() = Convert.FromBase64String(TryCast(l_ret.Value, OracleLob).Value)
        '    Dim fs As New FileStream(String.Format("C:\{0}{1}.{2}", New Random().Next(), "_NexttDoc", "png"), FileMode.OpenOrCreate)
        '    fs.Write(bytes, 0, bytes.Length)
        '    fs.Close()
        '    ' imgFront.Src = "data:image/png;base64," & TryCast(l_ret.Value, OracleLob).Value
        '    'If dr.HasRows Then
        '    '    While dr.Read
        '    '        frontImage = dr(5)
        '    '        '  retMsg = dr("front_image").ToString
        '    '    End While

        '    '    imgFront.Src = "data:image/png;base64," & frontImage.Value
        '    '    'divFrontImage.Style.Add("background", "url(data:image/png;base64," & frontImage.Value & ") no-repeat;")
        '    'End If

        'Catch ex As Exception
        'Finally
        '    cmd.Dispose()
        '    con.Close()
        'End Try
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetStuGrpId(ByVal stuId As String, ByVal nexttDocScanId As String) As Array
        Dim StuGrpId(3) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim dr As OracleDataReader
        StuGrpId(0) = "SUCCESS"
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            Dim sQuery As String
            sQuery = "SELECT grp_id" &
                  " , DECODE(stu_id, NULL, NULL, " &
                                                                "           pm_pkg.get_student_name(stu_id) " &
                                                                "           || ' <br/> ' " &
                                                                "           || ( SELECT ' <b> ID: </b> ' || s.student_id || ' <br/> ' || ' <b> DOB: </b> ' || TO_CHAR(p.birth_date, 'MM-DD-YYYY') || ' <br/> ' || g.name FROM students s JOIN parties p ON ( s.pty_id = p.pty_id ) JOIN groups g ON ( s.grp_id = g.grp_id ) WHERE s.stu_id = " & stuId & " )  " &
                                                                "   )   found_student_info " &
                " FROM students WHERE stu_id = " & stuId
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            dr = cmd.ExecuteReader
            If dr.HasRows Then
                While dr.Read
                    StuGrpId(1) = dr("grp_id").ToString
                    StuGrpId(2) = dr("found_student_info").ToString
                End While
            End If
            dr.Close()
            cmd.Dispose()
            con.Close()
            Dim updQuery As String = "UPDATE nextt_doc_scans SET stu_id = " & stuId & ", grp_id = " & StuGrpId(1) & ", who_found = USER WHERE nextt_doc_scan_id = " & nexttDocScanId
            con.Open()
            cmd = New OracleCommand(updQuery, con)
            cmd.ExecuteNonQuery()
            con.Close()
            cmd.Dispose()
        Catch ex As Exception
            StuGrpId(0) = "ERROR|" & ex.Message.Replace("""", "'")
            StuGrpId(1) = ""
            StuGrpId(2) = ""
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return StuGrpId
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetInsImage() As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New Data.DataSet
        Dim dr As OracleDataReader
        Dim frontImage As OracleLob
        Dim retMsg As String = ""
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))


        Try


            Dim sQuery As String = "SELECT " &
                                                                " received_date " &
                                                                " , student_name " &
                                                                " , school_name  " &
                                                                " , student_id " &
                                                                " ,  image_type " &
                                                                "  , front_image " &
                                                                " , back_image " &
                                                                ", user_host_address " &
                                                                " , user_host_name " &
                                                                " , user_agent " &
                                                                " , stu_id " &
                                                    "FROM " &
                                                                " nextt_doc_scans "
            con.Open()
            'cmd = New OracleCommand(sQuery, con)
            'da.SelectCommand = cmd
            'da.Fill(ds)
            'If ds.Tables(0).Rows.Count >= 1 Then
            '    divFrontImage.Style.Add("width", "290px")
            '    divFrontImage.Style.Add("height", "63px")
            '    divFrontImage.Style.Add("background", "url(data:image/png;base64," & ds.Tables(0).Rows(0)("front_image") & ") no-repeat;")
            'End If
            cmd = New OracleCommand(sQuery, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                While dr.Read
                    frontImage = dr(5)
                    '  retMsg = dr("front_image").ToString
                End While

                '  divFrontImage.Style.Add("background", "url(data:image/png;base64," & frontImage.Value & ") no-repeat;")
            End If

            retMsg = frontImage.Value.ToString
        Catch ex As Exception
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retMsg
    End Function

    Protected Sub rgNexttDocScanner_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgNexttDocScanner.ItemCommand
        If e.CommandName = "Page" Or e.CommandName = "ChangePageSize" Or e.CommandName = "Sort" Then
            'getImage()
            getImageOracleFunction()
        End If
    End Sub

    Protected Sub rgNexttDocScanner_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgNexttDocScanner.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim stu_id As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("stu_id").ToString()
            Dim grp_id As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("grp_id").ToString()
            Dim nextt_doc_scan_id As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("nextt_doc_scan_id").ToString()
            Dim lblStuName As Label = TryCast(e.Item.FindControl("lblStuName"), Label)
            Dim imgbtnInsurance As ImageButton = TryCast(e.Item.FindControl("imgbtnInsurance"), ImageButton)
            Dim ibSearchCustomer As ImageButton = TryCast(e.Item.FindControl("ibSearchCustomer"), ImageButton)
            Dim imgComplete As ImageButton = TryCast(e.Item.FindControl("imgComplete"), ImageButton)
            Dim imgPending As ImageButton = TryCast(e.Item.FindControl("imgPending"), ImageButton)
            If rcbStatus.SelectedValue = "NEW" Then
                imgPending.ImageUrl = "~/Picture/Pending.jpg"
                imgPending.Attributes("source") = "Pending"
            ElseIf rcbStatus.SelectedValue = "PENDING" Then
                imgPending.ImageUrl = "~/Picture/New.jpg"
                imgPending.Attributes("source") = "New"
            ElseIf rcbStatus.SelectedValue = "COMPLETED" Then
                imgPending.ImageUrl = "~/Picture/Pending.jpg"
                imgPending.Attributes("source") = "Pending"
            End If

            Dim lnkFrontImage As LinkButton = TryCast(e.Item.FindControl("lnkFrontImage"), LinkButton)
            Dim lnkBackImage As LinkButton = TryCast(e.Item.FindControl("lnkBackImage"), LinkButton)

            imgbtnInsurance.OnClientClick = String.Format("return imgbtnInsurance_OnClick('{0}','{1}','{2}');", stu_id, grp_id, e.Item.ItemIndex)
            ibSearchCustomer.OnClientClick = String.Format("return ibSearchCustomer_OnClientClick('{0}','{1}','{2}');", stu_id, grp_id, e.Item.ItemIndex)
            imgComplete.OnClientClick = String.Format("return imgPendingComplete_OnClientClick('{0}','{1}','{2}','{3}');", nextt_doc_scan_id, lblStuName.Text, e.Item.ItemIndex, "complete")
            imgPending.OnClientClick = String.Format("return imgPendingComplete_OnClientClick('{0}','{1}','{2}','{3}');", nextt_doc_scan_id, lblStuName.Text, e.Item.ItemIndex, IIf(rcbStatus.SelectedValue = "PENDING", "pending", "new"))
            lnkFrontImage.OnClientClick = String.Format("return lnkFrontImage_OnClientClick('{0}','{1}');", nextt_doc_scan_id, e.Item.ItemIndex)
            lnkBackImage.OnClientClick = String.Format("return lnkBackImage_OnClientClick('{0}','{1}');", nextt_doc_scan_id, e.Item.ItemIndex)


            If stu_id <> "" Then
                ' e.Item.BackColor = Drawing.Color.LightSkyBlue
            Else
                imgbtnInsurance.Visible = False
            End If

        End If
    End Sub

    'Protected Sub rcbNexttGroup_OnSelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbNexttGroup.SelectedIndexChanged
    '    getImageOracleFunction()
    'End Sub
    Protected Sub rcbStatus_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbStatus.SelectedIndexChanged

        If e.Value = "COMPLETED" Then
            rgNexttDocScanner.MasterTableView.Columns.FindByUniqueName("searchIcon").Display = False
            rgNexttDocScanner.MasterTableView.Columns.FindByUniqueName("CompleteQueue").Display = False
        Else
            rgNexttDocScanner.MasterTableView.Columns.FindByUniqueName("searchIcon").Display = True
            rgNexttDocScanner.MasterTableView.Columns.FindByUniqueName("CompleteQueue").Display = True
        End If

        'getImageOracleFunction()
    End Sub

    Protected Sub imgPendingComplete_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs)
        Dim imgPendingComplete As ImageButton = TryCast(sender, ImageButton)
        Dim item As GridDataItem = TryCast(imgPendingComplete.NamingContainer, GridDataItem)
        Dim nextt_doc_scan_id As String = Convert.ToString(item.GetDataKeyValue("nextt_doc_scan_id"))
        Dim ErrorMsg As OracleParameter
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand

        Try
            Dim completeQuery As String = " BEGIN " &
                                                  " UPDATE nextt_doc_scans SET status= " & IIf(imgPendingComplete.ID = "imgComplete", "'COMPLETED'", IIf(imgPendingComplete.Attributes("source") = "Pending", "'PENDING'", "'NEW'")) & " WHERE nextt_doc_scan_id =:P_NEXTT_DOC_SCAN_ID; " &
                                                   " :P_MESSAGE :='SUCCESS'; " &
                                        " EXCEPTION " &
                                                    " WHEN OTHERS THEN " &
                                                        " :P_MESSAGE := 'Contact Administrator: ' || SQLERRM ; " &
                                                        " ROLLBACK; " &
                                        " END; "

            con.Open()
            cmd = New OracleCommand(completeQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_NEXTT_DOC_SCAN_ID", OracleType.Number, 10).Value = nextt_doc_scan_id
            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)
            cmd.ExecuteNonQuery()
            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
            If ErrorMsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrorMsg.Value)
            Else
                'getImage()
                getImageOracleFunction()
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub btnReset_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnReset.Click
        ' getImage()
        getImageOracleFunction()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function InsuranceGetImage(ByVal nextDocScanId As String) As Generic.IList(Of ImageListBox)
        Dim l_sqlconnstr As New ConnString
        Dim conImage As New Oracle.DataAccess.Client.OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New Oracle.DataAccess.Client.OracleCommand
        Dim da As New Oracle.DataAccess.Client.OracleDataAdapter
        Dim ds As New Data.DataSet
        Dim ImgList As New Generic.List(Of ImageListBox)()
        Dim l_img As ImageListBox
        conImage.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try

            Dim sQuery As String = "SELECT " &
                                                                "   nds.front_image  FrontImage" &
                                                                " , nds.back_image   BackImage " &
                                                                " , nds.nextt_doc_scan_id " &
                                                    "FROM " &
                                                                " nextt_doc_scans nds " &
                                                                " WHERE nds.nextt_doc_scan_id= " & nextDocScanId
            conImage.Open()
            cmd = New Oracle.DataAccess.Client.OracleCommand(sQuery, conImage)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each row As DataRow In ds.Tables(0).Rows
                l_img = New ImageListBox
                l_img.Frontimage = row("FrontImage").ToString
                l_img.BackImage = row("BackImage").ToString
                l_img.ErrorMsg = "SUCCESS"
                ImgList.Add(l_img)
            Next

        Catch ex As Exception
            l_img = New ImageListBox
            l_img.ErrorMsg = ex.Message.Replace("""", "'")
            ImgList.Add(l_img)
        Finally
            cmd.Dispose()
            conImage.Close()
            ds.Dispose()
            da.Dispose()
        End Try

        Return ImgList

    End Function

    Public Class ImageListBox
        Private _errorMsg As String
        Private _Frontimage, _BackImage As String
        Public Property ErrorMsg As String
            Get
                Return _errorMsg
            End Get
            Set(ByVal value As String)
                If Me._errorMsg <> value Then
                    Me._errorMsg = value
                End If
            End Set
        End Property
        Public Property Frontimage As String
            Get
                Return _Frontimage
            End Get
            Set(ByVal value As String)
                If Me._Frontimage <> value Then
                    Me._Frontimage = value
                End If
            End Set
        End Property
        Public Property BackImage As String
            Get
                Return _BackImage
            End Get
            Set(ByVal value As String)
                If Me._BackImage <> value Then
                    Me._BackImage = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetNexttScanGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim GroupcomboBox As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String = ""
        Dim matchStr As String = ""
        Dim l_connstr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            GroupcomboBox.Items = result.ToArray()
            Return GroupcomboBox
        End If



        query = String.Format(" SELECT " &
                            "   g.name " &
                            " , g.grp_id " &
                            " , g.grp_num " &
                " FROM " &
                            " groups g " &
                " WHERE " &
                            " g.grp_id IN ( SELECT nds.grp_id FROM nextt_doc_scans nds ) " &
               " ORDER BY " &
                            " g.grp_num  ")

        Dim conGroups As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdGroups As New OracleCommand(query, conGroups)
        Dim daClaimGroups As New OracleDataAdapter(cmdGroups)
        Dim dtClaimGroups As New DataTable()

        Try
            conGroups.Open()
            daClaimGroups.Fill(dtClaimGroups)
            For Each dtRow As DataRow In dtClaimGroups.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("name").ToString()
                itemData.Value = dtRow("grp_id").ToString()
                itemData.Attributes("name") = dtRow("name").ToString()
                itemData.Attributes("grp_num") = dtRow("grp_num").ToString()
                result.Add(itemData)
            Next
            GroupcomboBox.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            result.Add(itemData)
            GroupcomboBox.Items = result.ToArray()
        Finally
            dtClaimGroups.Dispose()
            daClaimGroups.Dispose()
            cmdGroups.Dispose()
            conGroups.Close()
        End Try



        Return GroupcomboBox
    End Function

    Protected Sub rbReceGetRecord_Click(sender As Object, e As System.EventArgs) Handles rbReceGetRecord.Click
        rgNexttDocScanner.MasterTableView.CurrentPageIndex = 0
        getImageOracleFunction()
    End Sub
End Class
