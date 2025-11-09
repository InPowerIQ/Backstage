'=================================================================================================================================
' Purpose    :   To Close the Injuries for Inactive Students
'
'   Who             When            What
'   -----------     ------------    ----------------------------
''  Shankari        16-Dec-16       Intial
''
''  Shankari        06-Jan-17       To Change the variable name in Script
''
''  Shankari        09-Jan-17       To Rename the "Group" to "School" and also to provide Export to Excel in rgCloseInjuryInacStu, rgInjuryDetails
''
''  Jone Selas N    13-Apr-2017     Clientside Conversion.Added F8 option for Get Open Injury button.
''
'' Sruthi G         27-Mar-2020     cloud Migration
''=====================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Collections.Generic
Imports System.Data
Imports System.IO

Partial Class ADS_CloseInjuryInactiveStu
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out,Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        TryCast(ucGroupForGridgrp.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGridgrp.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_ClientDropDownClosed"
        rcbGroup.Focus()
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetOpenInjury(ByVal GrpID As String, ByVal sortExpression As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CloseInjuryInacStu)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim l_CloseInjuryInacStu As New CloseInjuryInacStu
        Dim CloseInjuryInacStu As New System.Collections.Generic.List(Of CloseInjuryInacStu)
        Dim l_sortExpression As String
        Dim l_filterExpressionVal As String = ""
        Dim Query, filterExpressionVal As String
        Dim fromRecNo, toRecNo As Integer
        Dim cmd As New OracleCommand
        Dim daCloseInjuryInacStu As New OracleDataAdapter
        Dim dsCloseInjuryInacStu As New DataSet()
        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_CloseInjuryInacStu = New CloseInjuryInacStu
            l_CloseInjuryInacStu.ErrMsg = "Session Expired"
            CloseInjuryInacStu.Add(l_CloseInjuryInacStu)
            Return CloseInjuryInacStu
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & " , GrpID "
        Else
            l_sortExpression = " ORDER BY GrpNum, GrpID "
        End If

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpressionVal <> "" Then
                    l_filterExpressionVal = l_filterExpressionVal + "AND" + filterExpressionVal.ToUpper

                Else
                    l_filterExpressionVal = "AND" + filterExpressionVal
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            Query = "SELECT * FROM ( " & _
                                    " SELECT " & _
                                                    " q.* " & _
                                                    " , Count(*) OVER() CloseInjuryInacStuRowCount " & _
                                                    " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " & _
                                                    " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                    " FROM ( " & _
                                                     " SELECT " & _
                                                           "  grp.grp_num                   GrpNum" & _
                                                           "  , grp.name                    GrpName" & _
                                                           "  , COUNT (ii.inj_inc_id)       InjCount " & _
                                                           "  , grp.grp_id                  GrpID " & _
                                                     " FROM " & _
                                                           " 	vw_portal_select_stu	    vpss " & _
                                                           " 	JOIN groups		            grp	        ON (grp.grp_id = vpss.grp_id) " & _
                                                           "    JOIN injury_incidents        ii          ON (ii.stu_id = vpss.stu_id) " & _
                                                     " WHERE " & _
                                                           "  vpss.grp_id = NVL(" & IIf(GrpID = "", "NULL", GrpID) & ", vpss.grp_id) " & _
                                                           "  AND vpss.sel_for_active = 'N' " & _
                                                           "  AND ii.status = 'OPEN' " & _
                                                     " GROUP BY " & _
                                                        "   grp.grp_num " & _
                                                        "   , grp.name " & _
                                                        "   , grp.grp_id " & _
                                                     " ORDER BY " & _
                                                        "   grp.grp_num " & _
                                            " ) q WHERE 1 = 1 " & l_filterExpressionVal.ToUpper & _
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            con.Open()
            cmd = New OracleCommand(Query, con)
            daCloseInjuryInacStu.SelectCommand = cmd
            daCloseInjuryInacStu.Fill(dsCloseInjuryInacStu)

            For Each drCloseInjuryInacStu As DataRow In dsCloseInjuryInacStu.Tables(0).Rows
                l_CloseInjuryInacStu = New CloseInjuryInacStu
                l_CloseInjuryInacStu.GrpNum = drCloseInjuryInacStu("GrpNum").ToString
                l_CloseInjuryInacStu.GrpName = drCloseInjuryInacStu("GrpName").ToString
                l_CloseInjuryInacStu.InjCount = drCloseInjuryInacStu("InjCount").ToString
                l_CloseInjuryInacStu.GrpID = drCloseInjuryInacStu("GrpID").ToString
                l_CloseInjuryInacStu.CloseInjuryInacStuRowCount = drCloseInjuryInacStu("CloseInjuryInacStuRowCount").ToString
                l_CloseInjuryInacStu.ErrMsg = "SUCCESS"
                CloseInjuryInacStu.Add(l_CloseInjuryInacStu)
            Next

        Catch ex As Exception
            l_CloseInjuryInacStu = New CloseInjuryInacStu
            l_CloseInjuryInacStu.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CloseInjuryInacStu.Add(l_CloseInjuryInacStu)
        Finally
            dsCloseInjuryInacStu.Clear()
            daCloseInjuryInacStu.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CloseInjuryInacStu
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetInjuryDetails(ByVal GrpID As String, ByVal sortExpression As String) As System.Collections.Generic.IList(Of InjuryDetails)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim l_InjuryDetails As New InjuryDetails
        Dim InjuryDetails As New System.Collections.Generic.List(Of InjuryDetails)
        Dim Query, l_sortExpression As String
        Dim cmd As New OracleCommand
        Dim daInjuryDetails As New OracleDataAdapter
        Dim dsInjuryDetails As New DataSet()


        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_InjuryDetails = New InjuryDetails
            l_InjuryDetails.ErrMsg = "Session Expired"
            InjuryDetails.Add(l_InjuryDetails)
            Return InjuryDetails
        End If
        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & " , StuID "
        Else
            l_sortExpression = " ORDER BY StuName, StuID "
        End If

        Try
            Query = " SELECT * FROM ( " & _
                                    " SELECT                                                                                    " & _
                                                " q. *                                                                          " & _
                                                " , Count(*) OVER() InjuryDetailsRowCount                                       " & _
                                                " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum                         " & _
                                    " FROM (                                                                                    " & _
                                                " SELECT                                                                        " & _
                                                    " vpss.student_id			                StudentID                       " & _
                                                    " , vpss.name			                    StuName                         " & _
                                                    " , COUNT (ii.inj_inc_id)                   InjCount                        " & _
                                                    " , vpss.stu_id			                    StuID                           " & _
                                                    " , TO_CHAR (vpss.term_date,'MM-DD-YYYY')   TermDate                        " & _
                                                " FROM                                                                          " & _
                                                    " vw_portal_select_stu                      vpss                            " & _
                                                    " JOIN injury_incidents                     ii  ON(ii.stu_id = vpss.stu_id) " & _
                                                " WHERE                                                                         " & _
                                                    " vpss.grp_id = " & GrpID & _
                                                    " AND vpss.sel_for_active = 'N'                                             " & _
                                                    " AND ii.status = 'OPEN'                                                    " & _
                                                " GROUP BY                                                                      " & _
                                                    " vpss.student_id                                                           " & _
                                                    " , vpss.name                                                               " & _
                                                    " , vpss.stu_id                                                             " & _
                                                    " , vpss.term_date                                                          " & _
                                                " ORDER BY                                                                      " & _
                                                    " vpss.name                                                                 " & _
                                                " ) q                                                                           " & _
                                    " ) "

            con.Open()
            cmd = New OracleCommand(Query, con)
            daInjuryDetails.SelectCommand = cmd
            daInjuryDetails.Fill(dsInjuryDetails)

            For Each drInjuryDetails As DataRow In dsInjuryDetails.Tables(0).Rows
                l_InjuryDetails = New InjuryDetails
                l_InjuryDetails.StudentID = drInjuryDetails("StudentID").ToString
                l_InjuryDetails.StuName = drInjuryDetails("StuName").ToString
                l_InjuryDetails.InjCount = drInjuryDetails("InjCount").ToString
                l_InjuryDetails.StuID = drInjuryDetails("StuID").ToString
                l_InjuryDetails.TermDate = drInjuryDetails("TermDate").ToString
                l_InjuryDetails.InjuryDetailsRowCount = drInjuryDetails("InjuryDetailsRowCount").ToString
                l_InjuryDetails.ErrMsg = "SUCCESS"
                InjuryDetails.Add(l_InjuryDetails)
            Next
        Catch ex As Exception
            l_InjuryDetails = New InjuryDetails
            l_InjuryDetails.ErrMsg = ex.Message.ToString.Replace("""", "'")
            InjuryDetails.Add(l_InjuryDetails)
        Finally
            dsInjuryDetails.Clear()
            daInjuryDetails.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return InjuryDetails
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ExportInjuryCount(ByVal GrpID As String) As String
        Dim result As String = "SUCCESS"
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, FileName As OracleParameter
        Dim Query As String = ""

        Query = " DECLARE " & _
                " 	l_file_name	    VARCHAR2(400) ; " & _
                " 	l_file_path	    VARCHAR2(4000) := 'BLOB_DIR'; " & _
                " 	l_in_file		UTL_FILE.FILE_TYPE ; " & _
                " 	l_text		    VARCHAR2(4000) ;  " & _
                " BEGIN " & _
                " 	SELECT " & _
                "       'Close_Injuries_For_Group_' || TO_CHAR (SYSDATE, 'MM-DD-YYYY') || '.xls' " & _
                "   INTO " & _
                "       l_file_name " & _
                "   FROM " & _
                "       dual ; " & _
                "  " & _
                " 	l_in_file 	:= UTL_FILE.fopen(l_file_path, l_file_name, 'W') ; " & _
                " 	UTL_FILE.put_line(l_in_file, 'Inactive Students Injury Count') ; " & _
                " 	l_text := 'School#' || CHR(9) || 'School Name' || CHR (9) || 'Injury Count' ; " & _
                " 	UTL_FILE.put_line(l_in_file, l_text); " & _
                "  " & _
                " 	FOR rec IN  " & _
                " 	( " & _
                " 		SELECT   " & _
                " 			grp.grp_num 		        GrpNum  " & _
                " 			, grp.name		            GrpName  " & _
                " 			, COUNT (ii.inj_inc_id)	    InjCount   " & _
                " 			, grp.grp_id		        GrpID   " & _
                " 		FROM   " & _
                " 			vw_portal_select_stu	vpss   " & _
                " 			JOIN groups		        grp	ON (grp.grp_id = vpss.grp_id)   " & _
                " 			JOIN injury_incidents   ii	ON (ii.stu_id = vpss.stu_id)   " & _
                " 		WHERE   " & _
                " 			vpss.grp_id = NVL( " & IIf(GrpID = "", "NULL", GrpID) & ", vpss.grp_id)   " & _
                " 			AND vpss.sel_for_active = 'N'   " & _
                " 			AND ii.status = 'OPEN'   " & _
                " 		GROUP BY   " & _
                " 			grp.grp_num   " & _
                " 			, grp.name   " & _
                " 			, grp.grp_id   " & _
                " 		ORDER BY   " & _
                " 			grp.grp_num   " & _
                " 	) " & _
                " 	LOOP " & _
                " 		l_text := rec.GrpNum || CHR (9) || rec.GrpName || CHR (9) || rec.InjCount ; " & _
                " 		UTL_FILE.put_line(l_in_file, l_text); " & _
                " 	END LOOP ; " & _
                "  " & _
                " 	UTL_FILE.fclose(l_in_file) ; " & _
                " 	:P_MESSAGE := 'SUCCESS' ; " & _
                " 	:P_FILENAME := l_file_name ; " & _
                " EXCEPTION " & _
                " 	WHEN OTHERS THEN " & _
                " 		:P_MESSAGE := 'Error - ' || SQLERRM ; " & _
                " 		UTL_FILE.fclose(l_in_file) ; " & _
                " END ; "
        Try
            con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            FileName = New OracleParameter("P_FILENAME", OracleType.Char, 400)
            FileName.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(FileName)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            FileName.Value = FileName.Value.ToString().Trim()

            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + FileName.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ExportWindow(ByVal GrpID As String) As String
        Dim result As String = "SUCCESS"
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, FileName As OracleParameter
        Dim Query As String = ""

        Query = " DECLARE " & _
                " 	l_file_name	    VARCHAR2(400) ; " & _
                " 	l_file_path	    VARCHAR2(4000) := 'BLOB_DIR'; " & _
                " 	l_in_file		UTL_FILE.FILE_TYPE ; " & _
                " 	l_text		    VARCHAR2(4000) ;  " & _
                 " 	l_hdr	    VARCHAR2(2000) ;  " & _
                " 	l_name		    VARCHAR2(4000) ;  " & _
                " 	l_count			    VARCHAR2(4000) ;  " & _
                " BEGIN " & _
                " 	SELECT " & _
                "      grp.name		            GrpName  " & _
                "      , COUNT (ii.inj_inc_id)	    InjCount      " & _
                "      , grp.name ||'_' || TO_CHAR (SYSDATE, 'MM-DD-YYYY') || '.xls' " & _
                "   INTO " & _
                "       l_name " & _
                "      ,l_count " & _
                "      , l_file_name " & _
                "   FROM " & _
                "        vw_portal_select_stu	vpss                                  " & _
                "        JOIN groups		        grp	ON (grp.grp_id = vpss.grp_id) " & _
                "        JOIN injury_incidents   ii	ON (ii.stu_id = vpss.stu_id)      " & _
                "   WHERE " & _
                "       vpss.grp_id = NVL( " & IIf(GrpID = "", "NULL", GrpID) & ", vpss.grp_id)   " & _
                "        AND vpss.sel_for_active = 'N'                                   " & _
                "        AND ii.status = 'OPEN'                                 " & _
                "        GROUP BY                                " & _
                "              grp.name                                         " & _
                "  ; " & _
                " 	l_in_file 	:= UTL_FILE.fopen(l_file_path, l_file_name, 'W') ; " & _
                " l_hdr := 'Injury Details -'||l_name ||' - Total Count:'|| l_count ;" & _
                 " 	UTL_FILE.put_line(l_in_file, l_hdr ) ; " & _
                " l_text := 'StudentID' || CHR(9) || 'Student Name' || CHR(9) || 'Termination Date' || CHR(9) || 'Injury Count' ; " & _
                " 	UTL_FILE.put_line(l_in_file, l_text); " & _
                "  " & _
                " 	FOR rec IN  " & _
                " 	( " & _
                "       SELECT " & _
                "               vpss.student_id			                    StudentID " & _
                "               , vpss.name			                        StuName " & _
                "               , COUNT (ii.inj_inc_id)                     InjCount " & _
                "               , vpss.stu_id			                    StuID " & _
                "               , TO_CHAR (vpss.term_date,'MM-DD-YYYY')     TermDate " & _
                "       FROM " & _
                "               vw_portal_select_stu                        vpss " & _
                "               JOIN injury_incidents                       ii  ON(ii.stu_id = vpss.stu_id) " & _
                "       WHERE " & _
                "               vpss.grp_id = " & GrpID & _
                "       AND     vpss.sel_for_active = 'N' " & _
                "       AND     ii.status = 'OPEN' " & _
                "       GROUP BY " & _
                "               vpss.student_id " & _
                "               , vpss.name  " & _
                "               , vpss.stu_id " & _
                "               , vpss.term_date " & _
                "       ORDER BY  " & _
                "               vpss.name " & _
                " 	) " & _
                " 	LOOP " & _
                " 		l_text := rec.StudentID || CHR (9) || rec.StuName || CHR (9) || rec.TermDate  || CHR (9) || rec.InjCount ; " & _
                " 		UTL_FILE.put_line(l_in_file, l_text); " & _
                " 	END LOOP ; " & _
                "  " & _
                " 	UTL_FILE.fclose(l_in_file) ; " & _
                " 	:P_MESSAGE := 'SUCCESS' ; " & _
                " 	:P_FILENAME := l_file_name ; " & _
                " EXCEPTION " & _
                " 	WHEN OTHERS THEN " & _
                " 		:P_MESSAGE := 'Error - ' || SQLERRM ; " & _
                " 		UTL_FILE.fclose(l_in_file) ; " & _
                " END ; "
        Try
            con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            FileName = New OracleParameter("P_FILENAME", OracleType.Char, 400)
            FileName.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(FileName)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            FileName.Value = FileName.Value.ToString().Trim()

            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + FileName.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCloseInj(ByVal GrpID As String) As String
        Dim con As New OracleConnection
        Dim l_sqlconnstr As New ConnString
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim Query As String
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim result = "SUCCESS"

        Try
            Query = " DECLARE " & _
                                " 	l_err_point 	NUMBER := 0 ; " & _
                                " BEGIN " & _
                                " 	/* -- Get the Students from the group */ " & _
                                " 	FOR stu_rec IN " & _
                                " 	( " & _
                                " 	SELECT " & _
                                " 		stu_id " & _
                                " 	FROM " & _
                                " 		vw_portal_select_stu	vpss " & _
                                " 	WHERE " & _
                                " 		vpss.grp_id IN (" & GrpID & ") " & _
                                " 		AND vpss.sel_for_active = 'N' " & _
                                " 	ORDER BY " & _
                                " 		vpss.grp_id " & _
                                " 	) " & _
                                " 	LOOP " & _
                                " 		l_err_point := 1 ; " & _
                                "  " & _
                                " 		/* -- Update the injury incidents */ " & _
                                " 		UPDATE " & _
                                " 			injury_incidents " & _
                                " 		SET " & _
                                " 			status = 'CLOSED' " & _
                                " 			, closed_injury_date = SYSDATE  " & _
                                " 		WHERE " & _
                                " 			stu_id = stu_rec.stu_id " & _
                                " 			AND status = 'OPEN' ; " & _
                                "  " & _
                                " 		l_err_point := 2 ; " & _
                                " 	END LOOP ; " & _
                                "  " & _
                                " 	l_err_point := 3 ; " & _
                                " 	:P_MESSAGE := 'SUCCESS' ; " & _
                                " EXCEPTION " & _
                                " 	WHEN OTHERS THEN " & _
                                " 		:P_MESSAGE := 'Error - ' || l_err_point || ' => ' || SQLERRM ; " & _
                                " 		ROLLBACK ; " & _
                                " END ; "
            con.Open()
            cmd = New OracleCommand(Query, con)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                result = "SUCCESS|" + "Injuries have been Closed successfully"
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Public Class CloseInjuryInacStu
        Private _GrpNum As String
        Private _GrpName As String
        Private _InjCount As String
        Private _GrpID As String
        Private _CloseInjuryInacStuRowCount As Integer
        Private _ErrMsg As String


        Public Property GrpNum As String
            Get
                Return Me._GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
                End If
            End Set
        End Property
        Public Property GrpName As String
            Get
                Return Me._GrpName
            End Get
            Set(ByVal value As String)
                If Me._GrpName <> value Then
                    Me._GrpName = value
                End If
            End Set
        End Property
        Public Property InjCount As String
            Get
                Return Me._InjCount
            End Get
            Set(ByVal value As String)
                If Me._InjCount <> value Then
                    Me._InjCount = value
                End If
            End Set
        End Property
        Public Property GrpID As String
            Get
                Return Me._GrpID
            End Get
            Set(ByVal value As String)
                If Me._GrpID <> value Then
                    Me._GrpID = value
                End If
            End Set
        End Property

        Public Property CloseInjuryInacStuRowCount As String
            Get
                Return Me._CloseInjuryInacStuRowCount
            End Get
            Set(ByVal value As String)
                If Me._CloseInjuryInacStuRowCount <> value Then
                    Me._CloseInjuryInacStuRowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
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

    Public Class InjuryDetails
        Private _InjuryDetails As String
        Private _StudentID As String
        Private _StuName As String
        Private _InjCount As String
        Private _StuID As String
        Private _TermDate As String
        Private _InjuryDetailsRowCount As String
        Private _ErrMsg As String
        Public Property InjuryDetails As String
            Get
                Return Me._InjuryDetails
            End Get
            Set(ByVal value As String)
                If Me._InjuryDetails <> value Then
                    Me._InjuryDetails = value
                End If
            End Set
        End Property
        Public Property StudentID As String
            Get
                Return Me._StudentID
            End Get
            Set(ByVal value As String)
                If Me._StudentID <> value Then
                    Me._StudentID = value
                End If
            End Set
        End Property
        Public Property StuName As String
            Get
                Return Me._StuName
            End Get
            Set(ByVal value As String)
                If Me._StuName <> value Then
                    Me._StuName = value
                End If
            End Set
        End Property
        Public Property InjCount As String
            Get
                Return Me._InjCount
            End Get
            Set(ByVal value As String)
                If Me._InjCount <> value Then
                    Me._InjCount = value
                End If
            End Set
        End Property
        Public Property StuID As String
            Get
                Return Me._StuID
            End Get
            Set(ByVal value As String)
                If Me._StuID <> value Then
                    Me._StuID = value
                End If
            End Set
        End Property
        Public Property TermDate As String
            Get
                Return Me._TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
                End If
            End Set
        End Property
        Public Property InjuryDetailsRowCount As String
            Get
                Return Me._InjuryDetailsRowCount
            End Get
            Set(ByVal value As String)
                If Me._InjuryDetailsRowCount <> value Then
                    Me._InjuryDetailsRowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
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

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfFileName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

