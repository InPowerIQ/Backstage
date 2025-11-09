'=======================================================================
'' Purpose :To Print QRCode Id Card 

'' Who                 When                What  
'' ----------          -----------         -------
'' Kavitha N
'' ,Suganya R          07-14-2020          Initial
'' 
'' Keerthiga K.A.
'' ,Santhosh S         03-18-2020          Added onrowselected, onrowdeselected and Sport Position column in rgQRCodePrint grid.
''
'' Keerthiga K.A.      03-19-2021          Implemented Clear Selection Option in rgQRCodePrint grid.
'===============================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services
Imports ReportsWS
Partial Class Cards_QRCodeCardPrint
    Inherits System.Web.UI.Page
    Dim l_constr As New ConnString
    Dim con, conAttach As New OracleConnection
    Dim l_connstr As New ConnString
    Dim cmd As OracleCommand
    Dim wsBackStage As New wsBackStage
    Dim GetLogoPath As New ReportsWS.wsTelerikReport
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        hfLogoPath.Value = GetLogoPath.GetServerPath()
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroup(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connstr As New ConnString
        Dim ComboData As New RadComboBoxData()
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            ComboData.Items = result.ToArray
            Return ComboData
        End If

        If context("matchStr").ToString.ToUpper <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format("AND ( g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)

            query = " SELECT " &
                              " g.grp_num " &
                              " ,g.name " &
                              " ,g.grp_id " &
                         " FROM " &
                              " groups g" &
                         " WHERE " &
                              "g.school_flag ='Y'" &
                             EnterKeyCond &
                         " ORDER BY " &
                               " g.name "

            Dim con As New OracleConnection
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGroup As New OracleDataAdapter(cmd)
            Dim dtGroup As New DataTable
            Try
                con.Open()
                daGroup.Fill(dtGroup)
                For Each drGroup As DataRow In dtGroup.Rows
                    itemData = New RadComboBoxItemData
                    itemData.Text = drGroup("grp_num").ToString()
                    itemData.Value = drGroup("grp_id").ToString()
                    itemData.Attributes("name") = drGroup("name").ToString()
                    result.Add(itemData)
                Next
                ComboData.Items = result.ToArray
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                ComboData.Items = result.ToArray()
            Finally
                dtGroup.Dispose()
                daGroup.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return ComboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSports(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim con As New OracleConnection(ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString)
        Dim l_connstr As New ConnString
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""


        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT 	                    " &
                             "	sport_id            " &
                             "	, description       " &
                    " FROM 			                " &
                         "	student_sports          " &
                    " ORDER BY                      " &
                         "	description  "


        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daSport As New OracleDataAdapter(cmd)
        Dim dtSport As New DataTable()
        Try
            con.Open()
            daSport.Fill(dtSport)
            For Each dtRow As DataRow In dtSport.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("description").ToString()
                itemData.Value = dtRow("sport_id").ToString()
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
            dtSport.Dispose()
            daSport.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetQRCodePrint(ByVal grp_id As String, ByVal sport_id As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal SortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of QRCodeCardPrint)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_QRCodeCardPrint As QRCodeCardPrint
        Dim query As String = String.Empty
        Dim QRCodeCardPrintList As New System.Collections.Generic.List(Of QRCodeCardPrint)
        Dim l_filterExpression As String = ""
        Dim filterExp As String
        Dim fromRecNo, toRecNo As Integer
        Dim l_where As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_QRCodeCardPrint = New QRCodeCardPrint
            l_QRCodeCardPrint.ErrMsg = "Session Expired"
            QRCodeCardPrintList.Add(l_QRCodeCardPrint)
            Return QRCodeCardPrintList
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        SortExpression = " ORDER BY " & If(SortExpression = String.Empty, " stu_name", SortExpression)
        For Each expression As GridFilterExpression In filterExpressionList
            If expression.FieldName = "stu_name" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(stu_name)"
                End If
            End If

            If expression.FieldName = "student_id" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(student_id)"
                End If
            End If
            If expression.FieldName = "dob" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(dob)"
                End If
            End If
            If expression.FieldName = "sport" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(sport)"
                End If
            End If

            If expression.FieldName = "pos_description" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(pos_description)"
                End If
            End If

            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExp
                Else
                    l_filterExpression = l_filterExpression + " AND " + filterExp
                End If
            End If
        Next

        Try
            con.Open()
            query = " SELECT * FROM (                                    " &
                        " SELECT                                         " &
                            " q.*                                        " &
                            " , COUNT(*) OVER() RowCount                 " &
                            " , ROW_NUMBER() OVER (" & SortExpression & ") rnum " &
                        " FROM ( " &
                            " SELECT " &
                            "      last_name || ', ' || first_name                 stu_name " &
                            "       , student_id " &
                            "       , TO_CHAR(birth_date, 'MM-DD-YYYY')             dob  " &
                            "       , sport  " &
                            "       , stu_id " &
                            "       , pos_description " &
                            " FROM " &
                                 " vw_portal_select_stu " &
                            " WHERE " &
                                 " grp_id = :P_GRP_ID " &
                                 " AND sel_for_active = 'Y' " &
                                 " AND sport_id IS NOT NULL " &
                                 " AND (:P_SPORT_ID IS NULL OR (:P_SPORT_ID IS NOT NULL AND sport_id = :P_SPORT_ID)) " &
                            " ORDER BY " &
                              "    stu_name " &
                            " ) q WHERE 1 = 1" & l_filterExpression.ToUpper &
                    " )  WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_SPORT_ID", OracleType.Number, 10).Value = IIf(String.IsNullOrEmpty(sport_id), DBNull.Value, sport_id)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(String.IsNullOrEmpty(grp_id), DBNull.Value, grp_id)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_QRCodeCardPrint = New QRCodeCardPrint
                l_QRCodeCardPrint.stu_name = dr("stu_name").ToString
                l_QRCodeCardPrint.stu_id = dr("stu_id").ToString
                l_QRCodeCardPrint.student_id = dr("student_id").ToString
                l_QRCodeCardPrint.dob = String.Format("{0:MM-dd-yyyy}", dr("dob")).ToString
                l_QRCodeCardPrint.sport = dr("sport").ToString
                l_QRCodeCardPrint.pos_description = dr("pos_description").ToString
                l_QRCodeCardPrint.RowCount = dr("RowCount")
                l_QRCodeCardPrint.ErrMsg = "SUCCESS"
                QRCodeCardPrintList.Add(l_QRCodeCardPrint)
            Next
        Catch ex As Exception
            l_QRCodeCardPrint = New QRCodeCardPrint
            l_QRCodeCardPrint.ErrMsg = ex.Message.Replace("""", "'")
            QRCodeCardPrintList.Add(l_QRCodeCardPrint)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return QRCodeCardPrintList
    End Function
    Public Class QRCodeCardPrint
        Private _stu_name As String
        Private _student_id As String
        Private _dob As String
        Private _sport As String
        Private _pos_description As String
        Private _stu_id As String
        Private _ErrMsg As String
        Private _RowCount As String

        Public Property stu_name As String
            Get
                Return _stu_name
            End Get
            Set(ByVal value As String)
                If Me._stu_name <> value Then
                    Me._stu_name = value
                End If
            End Set
        End Property

        Public Property student_id As String
            Get
                Return _student_id
            End Get
            Set(ByVal value As String)
                If Me._student_id <> value Then
                    Me._student_id = value
                End If
            End Set
        End Property

        Public Property dob As String
            Get
                Return _dob
            End Get
            Set(ByVal value As String)
                If Me._dob <> value Then
                    Me._dob = value
                End If
            End Set
        End Property
        Public Property sport As String
            Get
                Return _sport
            End Get
            Set(ByVal value As String)
                If Me._sport <> value Then
                    Me._sport = value
                End If
            End Set
        End Property
        Public Property stu_id As String
            Get
                Return _stu_id
            End Get
            Set(ByVal value As String)
                If Me._stu_id <> value Then
                    Me._stu_id = value
                End If
            End Set
        End Property

        Public Property pos_description As String
            Get
                Return _pos_description
            End Get
            Set(ByVal value As String)
                If Me._pos_description <> value Then
                    Me._pos_description = value
                End If
            End Set
        End Property

        Public Property RowCount As String
            Get
                Return _RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunQRCodePrintReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "QRCode", paramlist, "PDF")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(Sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class
