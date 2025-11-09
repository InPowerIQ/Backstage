
'' Purpose : Fund allocate Receipts
''
''   Who                    When                             What  
'' ----------            -----------                        ---------
'' Jaiyanthi P H         24-Sep-2015                         Initial

'' Jaiyanthi             23-Oct-2015                        Added Page_Unload Event  

'' Divya Priya           13-Sep-2016                        To add style sheet
''
'' Saranya R             02-Apr-2020                        Change the datatype of oracle parameter from 'varchar' into 'char', double the size – Oracle cloud Migration
'====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Configuration

Partial Class Commission_FundAllocateReceipts
    Inherits System.Web.UI.Page
    Dim l_mnth As String
    Dim l_year As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If hfAllocate.Value <> "Yes" Then
            Dim ConRec As OracleConnection
            Dim CmdRec As New OracleCommand
            Dim l_Count As String = ""
            Dim l_ConnStr As New ConnString
            ConRec = New OracleConnection(l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            Dim Mnth As OracleParameter
            Dim year As OracleParameter
            Try
                Dim query As String
                query = " DECLARE " & _
                        "    l_month NUMBER ; " & _
                        "    l_year  NUMBER ; " & _
                        " BEGIN " & _
                         "/*   -- Default to last month */ " & _
                        "    SELECT  " & _
                        "        TO_CHAR(sysdate, 'MM')  " & _
                        "        , TO_CHAR(sysdate, 'YYYY')  " & _
                        "    INTO " & _
                        "        l_month " & _
                        "        , l_year " & _
                        "    FROM " & _
                        "        DUAL ; " & _
                        "                       " & _
                        "    IF l_month = 1 THEN " & _
                        "        l_month := 12 ; " & _
                        "        l_year := l_year - 1 ; " & _
                        "    ELSE " & _
                        "        l_month := l_month - 1 ; " & _
                        "    END IF ; " & _
                        "               " & _
                        " SELECT " & _
                        "        TO_CHAR( " & _
                        "            TO_DATE(l_month || '-01-' || l_year, 'MM-DD-RRRR') " & _
                        "        , 'MON') " & _
                        " INTO " & _
                        "        :P_MONTH " & _
                        " FROM  " & _
                        "       DUAL ; " & _
                        "    :P_YEAR := l_year ; " & _
                        "END ; "
                ConRec.Open()
                CmdRec = New OracleCommand(query, ConRec)
                Mnth = New OracleParameter("P_MONTH", OracleType.Char, 6)
                Mnth.Direction = ParameterDirection.Output
                CmdRec.Parameters.Add(Mnth)

                year = New OracleParameter("P_YEAR", OracleType.Number, 4)
                year.Direction = ParameterDirection.Output
                CmdRec.Parameters.Add(year)

                CmdRec.ExecuteNonQuery()

                Mnth.Value = Mnth.Value.ToString().Trim()
                rcbMonth.SelectedValue = Mnth.Value
                rntbYear.Text = year.Value
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in Getting Month & Year")
            Finally
                CmdRec.Dispose()
                ConRec.Close()
            End Try
        End If
    End Sub




    Protected Sub rbAllocate_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbAllocate.Click
        Dim l_mnth As String = rcbMonth.SelectedValue
        Dim l_year As String = rntbYear.Value

        Dim ConRec As OracleConnection
        Dim CmdRec As New OracleCommand

        Dim l_ConnStr As New ConnString
        ConRec = New OracleConnection(l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

        Dim result = "Completed fund allocation"
        Dim msg As OracleParameter
        Try
            Dim query As String
            query = "DECLARE " & _
                               " l_start_date DATE ; " & _
                               "   l_end_date   DATE ; " & _
                    "BEGIN " & _
                                " l_start_date := TO_DATE(:P_MONTH || '-01-' ||  " & _
                                " :P_YEAR, 'MON-DD-RRRR') ;  " & _
                                " l_end_date := last_day(l_start_date) ;  " & _
                                " comm_pkg.comm_fund_alloc_rcpt(   " & _
                                " P_START_DATE => l_start_date    " & _
                                " , P_END_DATE => l_end_date) ;   " & _
                   "   COMMIT ;   " & _
                               "   :P_MESSAGE := 'Completed fund allocation' ;  " & _
                       "EXCEPTION  " & _
                             "    WHEN OTHERS THEN  " & _
                             "   :P_MESSAGE := 'Error encountered during fund allocation: ' || SQLERRM         ;       " & _
                             " ROLLBACK; " & _
                                "END;  "

            ConRec.Open()
            CmdRec = New OracleCommand(query, ConRec)

            CmdRec.Parameters.Add("P_MONTH", OracleType.VarChar, 10).Value = l_mnth
            CmdRec.Parameters.Add("P_YEAR", OracleType.VarChar, 10).Value = l_year
            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            CmdRec.Parameters.Add(msg)
            CmdRec.ExecuteNonQuery()
            msg.Value = msg.Value.ToString().Trim()
            If msg.Value.ToString <> "Completed fund allocation" Then
                ramFundAllocation.Alert(msg.Value.ToString.Replace("""", "'"))
            Else
                ramFundAllocation.Alert(msg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in fund allocation")
        Finally

            CmdRec.Dispose()
            ConRec.Close()
        End Try

    End Sub


    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
