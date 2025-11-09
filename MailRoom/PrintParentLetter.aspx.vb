'================================================================================================================================
''   Who                        When                 What  
'' ----------                   -----------          ----------------------------
'' Sangeetha.M                  13-Nov-2018               Initial
''
'' Vijaya Vaishnavi J M         31-Mar-2020               Change the datatype of oracleparameter from 'varchar' into 'char'
''                                                        To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                                        Function Name - PrintLetters
'================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.IO
Imports System.Data
Imports System.Web.Services
Imports ReportsWS

Partial Class MailRoom_PrintParentLetter
    Inherits System.Web.UI.Page
    Dim TelerikReport As New wsBackStage


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPrintParent(ByVal sortExpression As String) As System.Collections.Generic.List(Of PrintLetter)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_constr As New ConnString
        Dim LetterQuery As String
        Dim daLetter As New OracleDataAdapter
        Dim dsLetter As New DataSet
        Dim l_PrintLetter As New PrintLetter
        Dim PrintLetterList As New System.Collections.Generic.List(Of PrintLetter)

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PrintLetter = New PrintLetter
            l_PrintLetter.ErrMsg = "Session Expired"
            PrintLetterList.Add(l_PrintLetter)
            Return PrintLetterList
        End If



        If sortExpression <> "" Then
            sortExpression = " ORDER BY " & sortExpression & ", GroupNum "
        Else
            sortExpression = "ORDER BY GroupName, ParentLastName, ParentFirstName" & ""
        End If


        Try
            LetterQuery = "SELECT * FROM (                                                                                " &
                                               " SELECT                                                                   " &
                                    " q.*                                                                                 " &
                                    " , ROW_NUMBER() OVER (" & sortExpression & ") rnum                                   " &
                                    " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) LetterRowCount                                " &
                                      " FROM (                                                                            " &
                                        " SELECT                                               						      " &
                                            " pg.par_guar_id                                                              " &
                                            " , g.grp_id             			    						              " &
                                            " , g.grp_num                 		 GroupNum					              " &
                                            " , g.name      				     GroupName			                      " &
                                            " , pg.last_name                     ParentLastName					          " &
                                            " , pg.first_name                    ParentFirstName					      " &
                                            " , pg.print_status                  PrintStatus					          " &
                                         " FROM                                                  					      " &
                                            " groups                        g                                     	      " &
                                            " JOIN parent_guardians         pg      ON  ( g.grp_id = pg.grp_id )          " &
                                         " WHERE                                                                          " &
                                             " pg.print_status = 'READY'                                                  " &
                                             " AND pg.active_flag = 'Y'                                                   " &
                                             " ) q WHERE 1=1                                                              " &
                                    " )"


            con.Open()
            cmd = New OracleCommand(LetterQuery, con)
            daLetter.SelectCommand = cmd
            daLetter.Fill(dsLetter)

            For Each drLetter As DataRow In dsLetter.Tables(0).Rows
                l_PrintLetter = New PrintLetter
                l_PrintLetter.par_guar_id = drLetter("par_guar_id").ToString
                l_PrintLetter.GroupNum = drLetter("GroupNum").ToString
                l_PrintLetter.GroupName = drLetter("GroupName").ToString
                l_PrintLetter.ParentLastName = drLetter("ParentLastName").ToString
                l_PrintLetter.ParentFirstName = drLetter("ParentFirstName").ToString
                l_PrintLetter.PrintStatus = drLetter("PrintStatus").ToString
                l_PrintLetter.LetterRowCount = drLetter("LetterRowCount").ToString
                l_PrintLetter.ErrMsg = "SUCCESS"
                PrintLetterList.Add(l_PrintLetter)
            Next

        Catch ex As Exception
            l_PrintLetter = New PrintLetter
            l_PrintLetter.ErrMsg = ex.Message.ToString.Replace("""", "'")

        Finally
            dsLetter.Clear()
            daLetter.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return PrintLetterList
    End Function

    Public Class PrintLetter

        Private _GroupNum As String
        Private _GroupName As String
        Private _ParentLastName As String
        Private _ParentFirstName As String
        Private _PrintStatus As String
        Private _ErrMsg As String
        Private _LetterRowCount As String
        Private _par_guar_id As String

        Public Property par_guar_id() As String
            Get
                Return Me._par_guar_id
            End Get
            Set(ByVal value As String)
                If Me._par_guar_id <> value Then
                    Me._par_guar_id = value
                End If
            End Set
        End Property
        Public Property GroupNum() As String
            Get
                Return Me._GroupNum
            End Get
            Set(ByVal value As String)
                If Me._GroupNum <> value Then
                    Me._GroupNum = value
                End If
            End Set
        End Property
        Public Property GroupName() As String
            Get
                Return Me._GroupName
            End Get
            Set(ByVal value As String)
                If Me._GroupName <> value Then
                    Me._GroupName = value
                End If
            End Set
        End Property
        Public Property ParentLastName() As String
            Get
                Return Me._ParentLastName
            End Get
            Set(ByVal value As String)
                If Me._ParentLastName <> value Then
                    Me._ParentLastName = value
                End If
            End Set
        End Property
        Public Property ParentFirstName() As String
            Get
                Return Me._ParentFirstName
            End Get
            Set(ByVal value As String)
                If Me._ParentFirstName <> value Then
                    Me._ParentFirstName = value
                End If
            End Set
        End Property
        Public Property PrintStatus() As String
            Get
                Return Me._PrintStatus
            End Get
            Set(ByVal value As String)
                If Me._PrintStatus <> value Then
                    Me._PrintStatus = value
                End If
            End Set
        End Property

        Public Property LetterRowCount() As String
            Get
                Return Me._LetterRowCount
            End Get
            Set(ByVal value As String)
                If Me._LetterRowCount <> value Then
                    Me._LetterRowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
    <WebMethod(EnableSession:=True)> _
    Public Shared Function PrintLetters(ByVal ParGuarId As String, ByVal Description As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        If ParGuarId <> "" Then
            Try
                con.Open()
                Dim message As New OracleParameter
                Dim query As String = " DECLARE                                      " &
                                        " l_err_point               NUMBER := 0;     " &
                                        " l_par_stu_appr_bch_id     NUMBER;          " &
                                    " BEGIN                                          " &
                                            " l_err_point := 1;                      " &
                                            " INSERT INTO                            " &
                                                " parent_stu_appr_batches(           " &
                                                    " description                    " &
                                                    " , batch_date                   " &
                                                    " )                              " &
                                                " VALUES(                            " &
                                                    "  :P_DESCRIPTION                " &
                                                    " , SYSDATE                      " &
                                                    " )                              " &
                                                " RETURNING                          " &
                                                    " par_stu_appr_bch_id            " &
                                                " INTO                               " &
                                                    " l_par_stu_appr_bch_id;         " &
                                            " l_err_point := 2;                      " &
                                            " UPDATE                                 " &
                                                 " parent_guardians                  " &
                                            " SET                                    " &
                                                " print_status = 'PRINTED'           " &
                                                " , last_par_stu_appr_bch_id = l_par_stu_appr_bch_id " &
                                            " WHERE                                         " &
                                                " par_guar_id IN (" & ParGuarId & " );      " &
                                            " l_err_point := 3;                             " &
                                            " UPDATE                                        " &
                                                 " parent_student_access                    " &
                                            " SET                                           " &
                                                " last_par_stu_appr_bch_id = l_par_stu_appr_bch_id " &
                                            " WHERE                                         " &
                                                " par_guar_id IN (" & ParGuarId & " )       " &
                                                " AND active_flag = 'Y' ;                   " &
                                            " :P_MESSAGE := 'SUCCESS' ;                     " &
                                 " EXCEPTION                                                " &
                                    " WHEN OTHERS THEN                                      " &
                                        " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN PRINTLETTERS - ' || SQLERRM ; " &
                                        " ROLLBACK ; " & _
                                " END ; "

                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = Description
                message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                message.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(message)
                cmd.ExecuteNonQuery()
                message.Value = message.Value.ToString().Trim()
                If message.Value <> "SUCCESS" Then
                    result = "ERROR|" + message.Value.Replace("""", "'")
                End If

            Catch ex As Exception
                result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return result
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPrintLetter(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ParentLetter", ParamList, "pdf")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class



