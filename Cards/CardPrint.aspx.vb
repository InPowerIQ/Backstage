'================================================================================================================================
' Purpose : To Print the Card.

' Who             When           What
''--------        -------        -------
''Revathi.G        14-Oct-15      Intial
''Revathi.G        02-Nov-2015    To change the Filter Condition for Upper and Lower Case  
''Manimaran.M      07-Jan-2016    To testing and modifing while status new
''Ramsekar.K       03-May-2016    Revisit Page. Remove unwanted Codes.
''Ramsekar.K       18-May-2016    Call ucCardPrint() in Client Side PageLoad.  
''Vignesh          12-Sep-2016    Added Stylesheet Link.
''
' Malathy          14-Nov-2016    Alignment Changes in grid 
''Ushanandhini M   15-Nov-2016    To add Ajax Loading Panel
''Poorna K         17-Apr-2017    Client Conversion.
''Gayathiri P      02-jan-2020    To add member_id column and removed no of cards column
'' Divya V         31-Mar-2020    Cloud Migration - Changed Varchar as char with size 2000
''Kasi Priyanka V  13-Oct-2020    Rdf to Trdx conversion and Changed Report calling path via ReportsWS webservice.
''Priyadharshini P 15-Jan-2021    Changed char size as 500 for Cloud Migration
'================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Collections.Generic
Imports ReportsWS


Partial Class Cards_CardPrint
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_ConnStr As New ConnString
    Dim report As New wsBackStage
    Dim Location As Label
    Dim CrdTxnkey As String
    Dim GetLogoPath As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        con.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
        'edsCardsTxns.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "CardsModel")
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        hfLogoPath.Value = GetLogoPath.GetServerPath()
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function CardsPrint(ByVal hfCrdBatId As String) As System.Collections.Generic.IList(Of GetTrans)
        Dim l_ConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim dacrdpnt As New OracleDataAdapter
        Dim dscrdpnt As New DataSet()
        Dim l_crdpnt As New GetTrans
        Dim query As String
        Dim crdpntList As New System.Collections.Generic.List(Of GetTrans)

        Try
            con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " SELECT " & _
                                " cb.crd_bat_id         CRD_BAT_ID  " & _
                                " , cb.description      DESCRIPTION " & _
                                " , DECODE(cb.status, 'N', 'New', 'P', 'Processed')     STATUS " & _
                                " , cb.created_by       CREATED_BY " & _
                                " , cb.last_updated_by  LAST_UPDATED_BY  " & _
                                " , TO_CHAR(cb.action_time, 'MM-DD-RRRR HH24:MI:SS ')      ACTION_TIME " & _
                    " FROM " & _
                                " card_batches cb " & _
                    " WHERE " & _
                                " cb.crd_bat_type = 'CARD_PRINT' " & _
                                " AND cb.crd_bat_id=" & hfCrdBatId

            con.Open()
            cmd = New OracleCommand(query, con)
            dacrdpnt.SelectCommand = cmd
            dacrdpnt.Fill(dscrdpnt)

            For Each dr As DataRow In dscrdpnt.Tables(0).Rows
                l_crdpnt = New GetTrans
                l_crdpnt.crd_bat_id = dr("CRD_BAT_ID").ToString
                l_crdpnt.description = dr("DESCRIPTION").ToString
                l_crdpnt.status = dr("STATUS").ToString
                l_crdpnt.created_by = dr("CREATED_BY").ToString
                l_crdpnt.last_updated_by = dr("LAST_UPDATED_BY").ToString
                l_crdpnt.action_time = dr("ACTION_TIME").ToString
                l_crdpnt.ErrMsg = "SUCCESS"
                crdpntList.Add(l_crdpnt)
            Next

        Catch ex As Exception
            l_crdpnt = New GetTrans
            l_crdpnt.ErrMsg = ex.Message.ToString.Replace("""", "'")
            crdpntList.Add(l_crdpnt)
        Finally
            dscrdpnt.Clear()
            dacrdpnt.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return crdpntList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTxns(ByVal hfCrdBatId As String, ByVal pageIndex As Int16, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GetCardTxns)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim dacrd As New OracleDataAdapter
        Dim dscard As New DataSet()
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim cardList As New System.Collections.Generic.List(Of GetCardTxns)
        Dim l_card As New GetCardTxns
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_card = New GetCardTxns
            l_card.ErrMsg = "Session Expired"
            cardList.Add(l_card)
            Return cardList
        End If

        If sortExpression <> "" Then
            l_sortExpression = "ORDER BY " & sortExpression & ",crd_txn_id"
        Else
            l_sortExpression = "ORDER BY crd_txn_id" & ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "card_eff_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If
            If expression.FieldName = "grp_emp_address" Then
                If expression.FieldValue = "G" Then
                    expression.FieldValue = "Group"
                ElseIf expression.FieldValue = "E" Then
                    expression.FieldValue = "Employee"
                End If

            ElseIf expression.FieldName = "Txn_From" Then
                If expression.FieldValue = "E" Then
                    expression.FieldValue = "Enroll"
                ElseIf expression.FieldValue = "M" Then
                    expression.FieldValue = "Manual"
                ElseIf expression.FieldValue = "P" Then
                    expression.FieldValue = "Portal"
                ElseIf expression.FieldValue = "R" Then
                    expression.FieldValue = "Reprint"
                End If
            Else
                expression.FieldValue = expression.FieldValue.ToUpper
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If

            If l_filterExpression <> "" Then
                l_filterExpression = Replace(l_filterExpression, "comments", "UPPER(comments)")
            End If
        Next

        Try

            query = " WITH " &
                                " FUNCTION get_rep_loc(P_PTY_ID NUMBER, P_PLN_ID NUMBER) RETURN NUMBER IS " &
                                    " l_rep_loc_code VARCHAR2(10); " &
                                " BEGIN " &
                                    " SELECT " &
                                        " rep_loc_code " &
                                    " INTO " &
                                        " l_rep_loc_code " &
                                    " FROM " &
                                        " reporting_locations " &
                                    " WHERE " &
                                        " rep_loc_id = card_pkg.get_card_rep_loc_id (P_PTY_ID, P_PLN_ID) ; " &
                                    " RETURN l_rep_loc_code; " &
                                " EXCEPTION " &
                                    " WHEN OTHERS THEN " &
                                    " RETURN NULL; " &
                                " END; " &
                " SELECT * FROM ( " &
                                    " SELECT " &
                                                    " q.* " &
                                                    " , Count(*) OVER() CardPrintCnt" &
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                                    " FROM ( " &
                                                    " SELECT " &
                                                            " ct.crd_txn_id " &
                                                            " , DECODE(comments, NULL, 'N', 'Y')	                                            	has_comments " &
                                                            " , g.grp_num " &
                                                            " , p.pln_num " &
                                                            " , ppty.fid_ssn " &
                                                            " , ppty.member_id " &
                                                            " , rpty.dep_id " &
                                                            " , ppty.name							name " &
                                                            " , rpty.first_name				                                        	            first_name " &
                                                            " , ct.no_of_cards " &
                                                            " , npty.pty_num " &
                                                            " , ct.card_eff_date " &
                                                            " , DECODE(grp_emp_address,'G','Group','E','Employee')                              	grp_emp_address " &
                                                            " , rpty.name		                                                                	last_name " &
                                                            " , ppty.first_name			                                                        	fname " &
                                                            " , DECODE(txn_source_type,'E','Enroll','M','Manual','P','Portal','R','Reprint')    	Txn_From " &
                                                            " , ct.comments " &
                                                            " , get_rep_loc(ct.principal_pty_id, ct.pln_id)				                            ReportingLocation " &
                                                    " FROM " &
                                                            " card_txns		ct " &
                                                            " JOIN groups	g	ON ( g.grp_id = ct.grp_id ) " &
                                                            " JOIN plans	p	ON ( p.pln_id = ct.pln_id ) " &
                                                            " JOIN parties	ppty	ON ( ppty.pty_id = ct.principal_pty_id ) " &
                                                            " JOIN parties	rpty	ON ( rpty.pty_id = ct.related_pty_id ) " &
                                                            " LEFT JOIN parties	npty	ON ( npty.pty_id = ct.network_pty_id ) " &
                                                    " WHERE " &
                                                            " ct.crd_bat_id = " & hfCrdBatId &
                                    " ) q WHERE  1 = 1 " & l_filterExpression &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            dacrd.SelectCommand = cmd
            dacrd.Fill(dscard)

            For Each drcrd As DataRow In dscard.Tables(0).Rows
                l_card = New GetCardTxns
                l_card.crd_txn_id = drcrd("crd_txn_id").ToString
                l_card.has_comments = drcrd("has_comments").ToString
                l_card.grp_num = drcrd("grp_num").ToString
                l_card.pln_num = drcrd("pln_num").ToString
                l_card.fid_ssn = drcrd("fid_ssn").ToString
                l_card.member_id = drcrd("member_id").ToString
                l_card.dep_id = drcrd("dep_id").ToString
                l_card.name = drcrd("name").ToString
                l_card.first_name = drcrd("first_name").ToString
                l_card.no_of_cards = drcrd("no_of_cards").ToString
                l_card.pty_num = drcrd("pty_num").ToString
                If drcrd("card_eff_date").ToString() <> "" Then
                    l_card.card_eff_date = Format(drcrd("card_eff_date"), "MM-dd-yyyy")
                End If
                l_card.grp_emp_address = drcrd("grp_emp_address").ToString
                l_card.last_name = drcrd("last_name").ToString
                l_card.fname = drcrd("fname").ToString
                l_card.Txn_From = drcrd("Txn_From").ToString
                l_card.comments = drcrd("comments").ToString
                l_card.ReportingLocation = drcrd("ReportingLocation").ToString
                l_card.RowCount = drcrd("CardPrintCnt").ToString
                l_card.ErrMsg = "SUCCESS"
                cardList.Add(l_card)
            Next

        Catch ex As Exception
            l_card = New GetCardTxns
            l_card.ErrMsg = ex.Message.ToString.Replace("""", "'")
            cardList.Add(l_card)
        Finally
            dscard.Clear()
            dacrd.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return cardList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function EditCards(ByVal crdtxnID As String, ByVal grpemp As String, ByVal mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_cardID As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
            Return result
        End If

        Try
            Dim query As String = " BEGIN " &
                                        " IF :P_MODE = 'UPDATE' THEN " &
                                                " UPDATE " &
                                                        " card_txns " &
                                                " SET " &
                                                        " grp_emp_address = :P_GRP_EMP_ADDRESS " &
                                                " WHERE " &
                                                        " crd_txn_id = :P_CRD_TXN_ID ; " &
                                        " ELSIF :P_MODE = 'DELETE' THEN " &
                                                " UPDATE card_txns SET crd_bat_id = NULL WHERE crd_txn_id = :P_CRD_TXN_ID ; " &
                                        " END IF ; " &
                                        " :P_MESSAGE := 'SUCCESS' ; " &
                                " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                        " :P_MESSAGE := ' ERROR IN CARD_TXNS - '|| SQLERRM ; " &
                                        " ROLLBACK ; " &
                                " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_cardID = New OracleParameter("P_CRD_TXN_ID", OracleType.Number, 10)
            l_cardID.Direction = ParameterDirection.InputOutput
            If crdtxnID = "" Then
                l_cardID.Value = DBNull.Value
            Else
                l_cardID.Value = crdtxnID
            End If
            cmd.Parameters.Add(l_cardID)
            cmd.Parameters.Add("P_GRP_EMP_ADDRESS", OracleType.VarChar, 1).Value = grpemp
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If mode <> "DELETE" Then
                    result = result + "|" + l_cardID.Value.ToString
                End If
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function pop_card_template(ByVal CrdTxnID As String) As String
        Dim repmsg As String = "SUCCESS"
        Dim ErrMsg As OracleParameter
        Dim cmd As New OracleCommand
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Dim SQuery As String =
                               " DECLARE " & _
                                            " l_cursor		        SYS_REFCURSOR ; " & _
                                            " l_crd_txn_id	        NUMBER ; " & _
                                            " l_no_of_cards	        NUMBER ; " & _
                                            " l_pln_id 		        NUMBER ; " & _
                                            " l_crd_temp_id	        NUMBER ; " & _
                                            " l_crd_temp_id_new	    NUMBER ; " & _
                                            " l_str		            VARCHAR2(4000) ; " & _
                               " BEGIN " & _
                               " 	OPEN l_cursor FOR " & _
                                " 		SELECT " & _
                                " 			crd_txn_id " & _
                                " 			, no_of_cards " & _
                                " 			, pln_id " & _
                                " 			, crd_temp_id " & _
                                " 		FROM " & _
                                " 			card_txns " & _
                                " 		WHERE " & _
                                " 			crd_txn_id IN (" & CrdTxnID & ") ; " & _
                                " 	LOOP " & _
                                " 		FETCH l_cursor INTO l_crd_txn_id, l_no_of_cards, l_pln_id, l_crd_temp_id ; " & _
                                " 		EXIT WHEN l_cursor%NOTFOUND ; " & _
                                " 		IF l_no_of_cards = 0 THEN " & _
                                " 		    CONTINUE ; " & _
                                " 		END IF; " & _
                                " 		BEGIN " & _
                                " 			SELECT " & _
                                " 				pct.crd_temp_id " & _
                                " 			INTO	 " & _
                                " 				l_crd_temp_id_new      " & _
                                " 			FROM " & _
                                " 				plan_card_templates     pct " & _
                                " 			WHERE " & _
                                " 				pct.pln_id = l_pln_id  ; " & _
                                " 			IF NVL(l_crd_temp_id,0) <> l_crd_temp_id_new THEN " & _
                                " 				l_crd_temp_id := l_crd_temp_id_new ; " & _
                                " 				/*-- Update the temp_id */ " & _
                                " 				UPDATE " & _
                                " 					card_txns " & _
                                " 				SET " & _
                                " 					crd_temp_id = l_crd_temp_id_new " & _
                                " 				WHERE " & _
                                " 					crd_txn_id = l_crd_txn_id ; " & _
                                " 			END IF; " & _
                                " 		EXCEPTION " & _
                                " 			WHEN NO_DATA_FOUND THEN " & _
                                " 			SELECT " & _
                                " 				'For Group ' || g.grp_num || ' Plan ' || p.pln_num || ' (Eff.Dt.' ||  " & _
                                " 				TO_CHAR(p.effective_date, 'MM-DD-RRRR') || ') Card Template has not been setup. ' " & _
                                " 			INTO " & _
                                " 				l_str " & _
                                " 			FROM " & _
                                " 				plans     		p " & _
                                " 				JOIN groups  	g	ON (g.grp_id = p.grp_id) " & _
                                "			WHERE " & _
                                " 				p.pln_id = l_pln_id ; " & _
                                "               :P_MESSAGE := l_str ; " & _
                                "               ROLLBACK; " & _
                                "               RETURN ; " & _
                                "		END; " & _
                                " 	END LOOP ; " & _
                                " CLOSE l_cursor ;" & _
                                "   :P_MESSAGE := 'SUCCESS' ; " & _
                                "   EXCEPTION " & _
                                "   WHEN OTHERS THEN " & _
                                "       :P_MESSAGE := 'ERR In POP_CARD_TEMPLATE == ' || SQLERRM ; " & _
                                "   ROLLBACK ; " & _
                                "   END ; "



            con.Open()
            cmd = New OracleCommand(SQuery, con)
            cmd.CommandType = Data.CommandType.Text

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                repmsg = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
                ' repmsg = ErrMsg.Value.ToString
            Else
                repmsg = "SUCCESS|" + CrdTxnID
            End If

        Catch ex As Exception
            repmsg = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return repmsg
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function pop_rep_loc_code(ByVal CrdTxnID As String) As String
        Dim repmsg As String = "SUCCESS"
        Dim ErrMsg As OracleParameter
        Dim cmd As New OracleCommand
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Dim SQuery As String =
                             " DECLARE " & _
                                " l_cursor		        SYS_REFCURSOR ; " & _
                                " l_crd_txn_id	        NUMBER ; " & _
                                " l_no_of_cards	        NUMBER ; " & _
                                " l_rep_loc_id_old      NUMBER ; " & _
                                " l_pln_id              NUMBER ; " & _
                                " l_rep_loc_id          NUMBER ; " & _
                                " l_fid_ssn             VARCHAR2(20) ; " & _
                                " l_principal_pty_id    NUMBER ; " & _
                               " BEGIN " & _
                               " 	OPEN l_cursor FOR " & _
                                " 		SELECT " & _
                                " 			ct.crd_txn_id " & _
                                " 			, ct.no_of_cards " & _
                                "           , ct.pln_id " & _
                                " 			, ct.rep_loc_id " & _
                                "           , p.fid_ssn " & _
                                "           , ct.principal_pty_id " & _
                                " 		FROM " & _
                                " 			card_txns      ct " & _
                                "           JOIN parties p ON (p.pty_id = ct.principal_pty_id) " & _
                                " 		WHERE " & _
                                " 			ct.crd_txn_id IN (" & CrdTxnID & ") ; " & _
                                " 	LOOP " & _
                                " 		FETCH l_cursor INTO l_crd_txn_id, l_no_of_cards, l_pln_id, l_rep_loc_id_old, l_fid_ssn, l_principal_pty_id ; " & _
                                " 		EXIT WHEN l_cursor% NOTFOUND ; " & _
                                " 		IF l_no_of_cards = 0 THEN " & _
                                " 			CONTINUE ; " & _
                                " 		END IF; " & _
                                " 	    l_rep_loc_id := card_pkg.get_card_rep_loc_id ( " & _
                                "                               p_pty_id    => 	l_principal_pty_id " & _
                                "                               , p_pln_id 	=>	l_pln_id " & _
                                "                               );	" & _
                                "   IF l_rep_loc_id IS NULL THEN " & _
                                "       :P_MESSAGE := ' For SSN ' || l_fid_ssn || ' with Card Txn Id ' || l_crd_txn_id || ' Not able to populate Rep Loc Code ' ; " & _
                                "       ROLLBACK ; " & _
                                "       RETURN ; " & _
                                "   END IF ; " & _
                                "   IF NVL(l_rep_loc_id_old, 0 ) <> l_rep_loc_id THEN " & _
                                "       UPDATE card_txns SET rep_loc_id = l_rep_loc_id WHERE crd_txn_id = l_crd_txn_id ; " & _
                                "   END IF; " & _
                                " 	END LOOP ; " & _
                                " CLOSE l_cursor ; " & _
                                "	:P_MESSAGE := 'SUCCESS' ; " & _
                                " EXCEPTION " & _
                                " 	WHEN OTHERS THEN " & _
                                " 		:P_MESSAGE := 'ERR In POP_CARD_TEMPLATE == ' || SQLERRM ; " & _
                                "   ROLLBACK ; " & _
                                " END ; "
            con.Open()
            cmd = New OracleCommand(SQuery, con)
            cmd.CommandType = Data.CommandType.Text

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                repmsg = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
                ' repmsg = ErrMsg.Value.ToString
            Else
                repmsg = "SUCCESS|" + CrdTxnID
            End If

        Catch ex As Exception
            repmsg = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return repmsg
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function UpdateStatus(ByVal hfCrdBatId As String) As String
        Dim cmd As New OracleCommand
        Dim repmsg As String = "SUCCESS"
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Dim status As String = " BEGIN " & _
                                            "   UPDATE card_batches SET action_time = SYSDATE, status = 'P' WHERE crd_bat_id = " & hfCrdBatId & "  ;" & _
                                        "   END ; "
            con.Open()
            cmd = New OracleCommand(status, con)
            cmd.ExecuteNonQuery()

        Catch ex As Exception
            repmsg = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return repmsg
    End Function

    Public Class GetTrans
        Private _crd_bat_id As String
        Private _description As String
        Private _status As String
        Private _created_by As String
        Private _last_updated_by As String
        Private _action_time As String
        Private _errMsg As String

        Public Property crd_bat_id() As String
            Get
                Return Me._crd_bat_id
            End Get
            Set(ByVal value As String)
                If Me._crd_bat_id <> value Then
                    Me._crd_bat_id = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property status() As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property

        Public Property created_by() As String
            Get
                Return Me._created_by
            End Get
            Set(ByVal value As String)
                If Me._created_by <> value Then
                    Me._created_by = value
                End If
            End Set
        End Property

        Public Property last_updated_by() As String
            Get
                Return Me._created_by
            End Get
            Set(ByVal value As String)
                If Me._last_updated_by <> value Then
                    Me._last_updated_by = value
                End If
            End Set
        End Property

        Public Property action_time() As String
            Get
                Return Me._action_time
            End Get
            Set(ByVal value As String)
                If Me._action_time <> value Then
                    Me._action_time = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class GetCardTxns
        Private _crd_txn_id As String
        Private _has_comments As String
        Private _grp_num As String
        Private _pln_num As String
        Private _fid_ssn As String
        Private _member_id As String
        Private _dep_id As String
        Private _name As String
        Private _first_name As String
        Private _no_of_cards As String
        Private _pty_num As String
        Private _card_eff_date As String
        Private _grp_emp_address As String
        Private _last_name As String
        Private _fname As String
        Private _Txn_From As String
        Private _comments As String
        Private _ReportingLocation As String
        Private _principal_pty_id As String
        Private _pln_id As String
        Private _RowCount As String
        Private _errMsg As String

        Public Property crd_txn_id() As String
            Get
                Return Me._crd_txn_id
            End Get
            Set(ByVal value As String)
                If Me._crd_txn_id <> value Then
                    Me._crd_txn_id = value
                End If
            End Set
        End Property

        Public Property has_comments() As String
            Get
                Return Me._has_comments
            End Get
            Set(ByVal value As String)
                If Me._has_comments <> value Then
                    Me._has_comments = value
                End If
            End Set
        End Property

        Public Property grp_num() As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property pln_num() As String
            Get
                Return Me._pln_num
            End Get
            Set(ByVal value As String)
                If Me._pln_num <> value Then
                    Me._pln_num = value
                End If
            End Set
        End Property

        Public Property fid_ssn() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property
        Public Property member_id() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property


        Public Property dep_id() As String
            Get
                Return Me._dep_id
            End Get
            Set(ByVal value As String)
                If Me._dep_id <> value Then
                    Me._dep_id = value
                End If
            End Set
        End Property

        Public Property name() As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property first_name() As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property no_of_cards() As String
            Get
                Return Me._no_of_cards
            End Get
            Set(ByVal value As String)
                If Me._no_of_cards <> value Then
                    Me._no_of_cards = value
                End If
            End Set
        End Property

        Public Property pty_num() As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
                End If
            End Set
        End Property

        Public Property card_eff_date() As String
            Get
                Return Me._card_eff_date
            End Get
            Set(ByVal value As String)
                If Me._card_eff_date <> value Then
                    Me._card_eff_date = value
                End If
            End Set
        End Property

        Public Property grp_emp_address() As String
            Get
                Return Me._grp_emp_address
            End Get
            Set(ByVal value As String)
                If Me._grp_emp_address <> value Then
                    Me._grp_emp_address = value
                End If
            End Set
        End Property

        Public Property last_name() As String
            Get
                Return Me._last_name
            End Get
            Set(ByVal value As String)
                If Me._last_name <> value Then
                    Me._last_name = value
                End If
            End Set
        End Property

        Public Property fname() As String
            Get
                Return Me._fname
            End Get
            Set(ByVal value As String)
                If Me._fname <> value Then
                    Me._fname = value
                End If
            End Set
        End Property

        Public Property Txn_From() As String
            Get
                Return Me._Txn_From
            End Get
            Set(ByVal value As String)
                If Me._Txn_From <> value Then
                    Me._Txn_From = value
                End If
            End Set
        End Property

        Public Property comments() As String
            Get
                Return Me._comments
            End Get
            Set(ByVal value As String)
                If Me._comments <> value Then
                    Me._comments = value
                End If
            End Set
        End Property

        Public Property ReportingLocation() As String
            Get
                Return Me._ReportingLocation
            End Get
            Set(ByVal value As String)
                If Me._ReportingLocation <> value Then
                    Me._ReportingLocation = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    ''Added by Kasi Priyanka V on 13-Oct-20 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCardPrintReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CardPrint", ParamList, "PDF")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class