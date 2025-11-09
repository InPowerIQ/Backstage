'=====================================================================================
'' Purpose : To pay amount with credit card.

''   Who                    When                What  
'' ----------            -----------           -------
''  Vijayalakshmi         23-Jun-2016           Initial     
''  Poorna.K              05-Oct-2016           Added Ajax Loading Panel
''
''  Vijayalakshmi         02-Jan-2017           Added hide ajax for GetViewImageSuccess()
''
''  Vijayalakshmi         13-Apr-2017           Insured SSN and fid SSN Column changed from Int32 to String.
''
''  Muralidharan N        02-Jan-2020           Added member_id in GetPaywithCredit().
''
''  Sahimeenal K          31-Mar-2020           To change the datatype of oracleParameter VarChar to Char
''
''  Anusha S              09-Apr-2020           Changed Report calling path via ReportsWS webservice.
''
'' Yohapriya S,          05-Aug-2020             Added Trdx Report Calling in ViewImage().
'' Sathish Kumar S
''
'' Sathish Kumar S       07-Oct-2020            Added Trdx Report Calling in ViewImage() for EdiUb92Clm report. 
'===========================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports System.IO
Imports System.Net
Imports System.Collections.Generic

Partial Class Claims_PayWithCreditCard
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim report As New wsBackStage


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    ''Added by Anusha S on 09-Apr-2020 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPayWithCreditCardReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "EobTrial", ParamList, "pdf")
        Return OutFileName
    End Function

    '' show attachment while clik edit claim and view cliam
    Protected Sub btnViewAttach_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnViewAttach.Click
        report.ShowBlobDirFile(hfFileName.Value)
    End Sub
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    '' Deny button
    Protected Sub btnDenyPayment_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnDenyPayment.Click

        Dim errMsg As New OracleParameter
        Dim Query As String
        Try
            con.Open()
            Query = " DECLARE  " & _
                            "    l_obj_val_id    NUMBER  :=  NULL;" & _
                        " BEGIN                                " & _
                            "   /* Get the Alt KEY - Id for ACCEPTS_CREDIT_CARD */" & _
                            " SELECT " & _
                                " ocv.obj_val_id " & _
                            " INTO    " & _
                                " l_obj_val_id " & _
                            " FROM             " & _
                                "   object_classifications  oc " & _
                                " , object_class_values   ocv " & _
                            " WHERE " & _
                                " oc.name = 'ACCEPTS_CREDIT_CARD'         " & _
                                " AND oc.obj_cls_id = ocv.obj_cls_id ; " & _
                            " " & _
                            " /*Provider is not accepting the credit card payment */ " & _
                            " /* Create the Alt Key for this provider, as not accepting the credit card payment */ " & _
                            " INSERT INTO " & _
                                " object_class_instances " & _
                               " ( " & _
                                    "   pty_id " & _
                                    " , effective_date " & _
                                    " , obj_val_id " & _
                               " ) " & _
                            "  VALUES (   " & _
                                "  :P_PROV_PTY_ID " & _
                                ", TRUNC(SYSDATE) " & _
                                ", l_obj_val_id " & _
                            "   ); " & _
                            " " & _
                            " /* Update the Credit Card payment status as DENIED, to release it for Regular ( Check ) Payment */ " & _
                            " UPDATE " & _
                                " cc_claim_payments " & _
                            " SET " & _
                                " status = 'DENIED'  " & _
                            " WHERE " & _
                                " cc_clm_pay_id IN " & _
                                " ( " & _
                                    "  SELECT " & _
                                        " cc_clm_pay_id " & _
                                    " FROM " & _
                                        " cc_claim_payments " & _
                                    " WHERE " & _
                                        " provider_pty_id = :P_PROV_PTY_ID " & _
                                        " AND status = 'NEW' " & _
                                " ); " & _
                            " UPDATE cc_claim_payments SET  status='DENIED' WHERE cc_clm_pay_id= :P_CC_CLM_PAY_ID; " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                        " EXCEPTION " & _
                            " WHEN OTHERS THEN " & _
                            " :P_MESSAGE := 'ERROR IN DENY_PAYMENT - ' || SQLERRM ;  " & _
                                " ROLLBACK ; " & _
                                " RETURN ; " & _
                        "END ;"

            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            If hfProviderPtyID.Value <> "" Then
                cmd.Parameters.Add("P_PROV_PTY_ID", OracleType.Number).Value = hfProviderPtyID.Value
            Else
                cmd.Parameters.Add("P_PROV_PTY_ID", OracleType.Number).Value = DBNull.Value
            End If
            cmd.Parameters.Add("P_CC_CLM_PAY_ID", OracleType.Number).Value = hfCcClmPayId.Value
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)

            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value <> "SUCCESS" Then
                ramPayWithCC.Alert(errMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            ramPayWithCC.Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    '' Image button
    <WebMethod(EnableSession:=True)>
    Public Shared Function ViewImage(ByVal clmHdrID As String, ByVal report_type As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim pMessage, pFileName, pAttId As New OracleParameter
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim l_Result As String = ""


        Try
            Dim sQuery As String = " DECLARE " &
                                                " l_att_id NUMBER ; " &
                                                " l_file_name VARCHAR(100) ; " &
                                                " l_msg VARCHAR(4000) ; " &
                                                " l_frm_type varchar2(10) ; " &
                                                " l_report_name varchar2(60) ; " &
                                   " BEGIN " &
                                           " :P_FILE_NAME := NULL ; " &
                                           " if :P_CLM_HDR_ID is not null then " &
                                                       " IF clm_pkg.get_clm_edi_source(:P_CLM_HDR_ID) IS NOT NULL THEN " &
                                                               " BEGIN " &
                                                                       " SELECT " &
                                                                                   " frm_typ_code " &
                                                                        " INTO " &
                                                                                   " l_frm_type " &
                                                                       " FROM " &
                                                                                   " claim_hdrs ch " &
                                                                                   " , claim_form_types cft " &
                                                                       " WHERE " &
                                                                                   " ch.clm_hdr_id = :P_CLM_HDR_ID " &
                                                                                   " AND cft.frm_typ_id = ch.frm_typ_id ; " &
                                                                                   " /*-- Determine report name */ " &
                                                                       " IF l_frm_type = 'UB92' THEN " &
                                                                            " IF :P_REPORT_TYPE = 'rdf' THEN" &
                                                                                " l_report_name := 'edi_ub92_clm.rdf' ; " &
                                                                            " ELSIF :P_REPORT_TYPE = 'trdx' THEN" &
                                                                                " l_report_name := 'EdiUb92Clm' ;" &
                                                                            " END IF ; " &
                                                                       " ELSIF l_frm_type = 'HCFA' THEN " &
                                                                            " IF :P_REPORT_TYPE = 'rdf' THEN" &
                                                                                " l_report_name := 'edi_hcfa_clm.rdf' ; " &
                                                                            " ELSIF :P_REPORT_TYPE = 'trdx' THEN" &
                                                                                " l_report_name := 'EdiHcfaClm' ;" &
                                                                            " END IF ; " &
                                                                       " ELSIF l_frm_type = 'DENTAL' THEN " &
                                                                            " If :P_REPORT_TYPE = 'rdf' THEN" &
                                                                                " l_report_name := 'edi_dent_clm.rdf' ; " &
                                                                            " ELSIF :P_REPORT_TYPE = 'trdx' THEN" &
                                                                                " l_report_name := 'EdiDentClm' ;" &
                                                                            " END IF ; " &
                                                                       " END IF ; " &
                                                                       " /*-- Call report*/ " &
                                                                       " IF :P_REPORT_TYPE = 'rdf' THEN" &
                                                                           " sch_rep_pkg.run_report(l_report_name,  " &
                                                                           " 	'FILE',  " &
                                                                           " 	'PDF',  " &
                                                                           " 	ecs_pkg.get_blob_dir('FILE')  " &
                                                                           " 		|| :P_CLM_HDR_ID  " &
                                                                           " 		|| '.pdf', '+P_CLM_HDR_ID=' " &
                                                                           " 		|| :P_CLM_HDR_ID) ; " &
                                                                           " :P_FILE_NAME := :P_CLM_HDR_ID || '.pdf' ; " &
                                                                       " ELSIF :P_REPORT_TYPE = 'trdx' THEN " &
                                                                           " telerik_rep_pkg.run_trdx_report('ECS' " &
                                                                           " , ecs_pkg.get_database_name " &
                                                                           " , NULL " &
                                                                           " , l_report_name " &
                                                                           " , '+P_CLM_HDR_ID=' " &
                                                                           " || :P_CLM_HDR_ID " &
                                                                           " , 'BS' " &
                                                                           " , 'PDF' " &
                                                                           " , '' " &
                                                                           " , '' " &
                                                                           " , '' " &
                                                                           " , '' " &
                                                                           " , '' " &
                                                                           " , '' " &
                                                                           " , '' " &
                                                                           " , l_msg " &
                                                                           " , l_file_name ) ;" &
                                                                           " :P_FILE_NAME := l_file_name ; " &
                                                                        " END IF ; " &
                                                               " END ; " &
                                                           " ELSE " &
                                                                   " BEGIN " &
                                                                           " SELECT a.att_id " &
                                                                           " INTO l_att_id " &
                                                                           " FROM  attachments a " &
                                                                                    " , attachment_types t " &
                                                                           " WHERE a.clm_hdr_id =  :P_CLM_HDR_ID " &
                                                                                   " and a.att_typ_id = t.att_typ_id " &
                                                                                   " and t.att_typ_code ='CLAIM' " &
                                                                                   " and rownum < 2 ;    " &
                                                                   " EXCEPTION " &
                                                                               " WHEN OTHERS THEN " &
                                                                                        " :P_ATT_ID := NULL ; " &
                                                                                        " :P_MESSAGE := 'No claim image attached' ; " &
                                                                                        " RETURN ; " &
                                                                            " END ; " &
                                                                   " END IF ; " &
                                                       " END IF ; " &
                                                                           " :P_MESSAGE := 'SUCCESS' ; " &
                                                                           " :P_ATT_ID:=l_att_id; " &
                                    " EXCEPTION  " &
                                             " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := 'Error: ' || SQLERRM  ;  " &
                                   " END; "

            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.VarChar, 10).Value = clmHdrID
            cmd.Parameters.Add("P_REPORT_TYPE", OracleType.VarChar, 50).Value = report_type

            pMessage = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            pMessage.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pMessage)
            pFileName = New OracleParameter("P_FILE_NAME", OracleType.Char, 2000)
            pFileName.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pFileName)
            pAttId = New OracleParameter("P_ATT_ID", OracleType.Char, 2000)
            pAttId.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pAttId)
            cmd.ExecuteNonQuery()
            pMessage.Value = pMessage.Value.ToString().Trim()
            pFileName.Value = pFileName.Value.ToString().Trim()
            pAttId.Value = pAttId.Value.ToString().Trim()
            If pMessage.Value.ToString = "SUCCESS" Then
                l_Result = String.Format("{0}|{1}|{2}", pMessage.Value.ToString(), pFileName.Value.ToString(), pAttId.Value.ToString())
            Else
                l_Result = pMessage.Value.ToString
            End If

        Catch ex As Exception
            l_Result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_Result
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    Protected Sub btnMakePayment_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnMakePayment.Click
        Dim errMsg As New OracleParameter
        Dim Query As String = "DECLARE " & _
                                    " l_con_inf_id    NUMBER          :=  NULL;   /*  Contact Info Id for BILL_PHONE */" & _
                                    " l_info          VARCHAR2(60)    :=  NULL;   /*  Contact Info Value */" & _
                                    " l_add_info_flag VARCHAR2(01)    :=  'N';    /*  Flag to add the Contact Info Yes/No */" & _
                              " BEGIN " & _
                                    " /* Update the Current Contact Informations for this provider */ " & _
                                    " BEGIN " & _
                                            " SELECT " & _
                                                     "  ci.con_inf_id " & _
                                                     " ,ci.info " & _
                                            " INTO     " & _
                                                    "  l_con_inf_id " & _
                                                    " ,l_info " & _
                                            " FROM	" & _
                                                    "  contact_info              ci  " & _
                                                    " ,contact_info_types        cit " & _
                                            " WHERE " & _
                                                    "  ci.pty_id = :P_PROV_PTY_ID " & _
                                                    "  AND TRUNC(SYSDATE) BETWEEN ci.effective_date  AND NVL(ci.termination_date, TRUNC(SYSDATE)) " & _
                                                    "  AND ci.inf_typ_id = cit.inf_typ_id " & _
                                                    "  AND cit.inf_typ_code = 'BILL_PHONE'; " & _
                                            " IF l_info <> :P_CONTACT_PHONE THEN " & _
                                                " UPDATE " & _
                                                        " contact_info " & _
                                                " SET " & _
                                                        " termination_date = TRUNC(SYSDATE) - 1 " & _
                                                " WHERE " & _
                                                        " con_inf_id = l_con_inf_id ; " & _
                                                        " l_add_info_flag  := 'Y'; " & _
                                            " END IF; " & _
                                    " EXCEPTION " & _
                                            " WHEN NO_DATA_FOUND THEN " & _
                                                    " /* Create the Phone number */ " & _
                                                        " l_add_info_flag  := 'Y'; " & _
                                            " WHEN TOO_MANY_ROWS THEN " & _
                                                    " /* Create the Phone number */ " & _
                                                        " l_add_info_flag  := 'N'; " & _
                                    " END; " & _
                                            " IF l_add_info_flag = 'Y' THEN " & _
                                                " INSERT INTO " & _
                                                    " contact_info " & _
                                                    " ( " & _
                                                        "  inf_typ_id           /*  Info Type Id */" & _
                                                        " ,info                 /*  Information Value */" & _
                                                        " ,effective_date       /*  Effective Date  Default SYSDATE */ " & _
                                                        " ,pty_id               /*  Provider Party Id */ " & _
                                                    " ) " & _
                                                " SELECT " & _
                                                    "   inf_typ_id                              /*  Info Type Id */" & _
                                                    " ,:P_CONTACT_PHONE        /*  Information Value */" & _
                                                    " ,TRUNC(SYSDATE)                           /*  Effective Date  Default SYSDATE */" & _
                                                    " ,:P_PROV_PTY_ID       /*  Provider Party Id */" & _
                                                " FROM " & _
                                                    " contact_info_types " & _
                                                " WHERE " & _
                                                    " inf_typ_code = 'BILL_PHONE';         " & _
                                            " END IF; " & _
                                        " /* Pay the Claim through the Credit Card */" & _
                                " cc_pym_pkg.create_cc_payments ( P_CC_CLM_PAY_ID => :P_CC_CLM_PAY_ID ); " & _
                                " UPDATE CC_CLAIM_PAYMENTS SET STATUS= 'PAID' WHERE CC_CLM_PAY_ID= :P_CC_CLM_PAY_ID;" & _
                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                " EXCEPTION " & _
                                    " WHEN OTHERS THEN " & _
                                        " :P_MESSAGE := 'ERROR IN DENY_PAYMENT - ' || SQLERRM ;  " & _
                                        " ROLLBACK ; " & _
                                            " RETURN ;" & _
                                " END ;"

        Try
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            If hfProviderPtyID.Value <> "" Then
                cmd.Parameters.Add("P_PROV_PTY_ID", OracleType.Number).Value = hfProviderPtyID.Value
            Else
                cmd.Parameters.Add("P_PROV_PTY_ID", OracleType.Number).Value = DBNull.Value
            End If

            cmd.Parameters.Add("P_CC_CLM_PAY_ID", OracleType.Number).Value = hfCcClmPayId.Value
            cmd.Parameters.Add("P_CONTACT_PHONE", OracleType.VarChar, 60).Value = hfContactPhone.Value

            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value <> "SUCCESS" Then
                ramPayWithCC.Alert(errMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            ramPayWithCC.Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    ''Release button
    Protected Sub btnRelease_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnRelease.Click

        Dim errMsg As New OracleParameter
        Dim Query As String = " BEGIN " & _
                                         "   DELETE FROM cc_claim_payment_history WHERE cc_clm_pay_id = :P_CC_CLM_PAY_ID; " & _
                                         "   DELETE FROM cc_claim_payments WHERE cc_clm_pay_id = :P_CC_CLM_PAY_ID; " & _
                                         "   :P_MESSAGE := 'SUCCESS' ; " & _
                              " EXCEPTION " & _
                                     " WHEN OTHERS THEN " & _
                                         ":P_MESSAGE := 'ERROR IN RELEASE - ' || SQLERRM ;  " & _
                                         " ROLLBACK ; " & _
                                         " RETURN ; " & _
                              "END ; "

        Try
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            If hfCcClmPayId.Value <> "" Then
                cmd.Parameters.Add("P_CC_CLM_PAY_ID", OracleType.Number).Value = hfCcClmPayId.Value
            Else
                cmd.Parameters.Add("P_CC_CLM_PAY_ID", OracleType.Number).Value = DBNull.Value
            End If
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value <> "SUCCESS" Then
                ramPayWithCC.Alert(errMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            ramPayWithCC.Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    <WebMethod()> _
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim DateVal As String = ""
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.DoesNotContain
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.StartsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EndsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.Between
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.NotBetween
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.IsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.IsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                    Exit Select
                End If
        End Select

        Return New String(filterExpressionVal)
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPaywithCredit(ByVal SortExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PaywithCreditCard)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAddress As New OracleDataAdapter
        Dim dsAddress As New DataSet
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim PaywithCreditCard As New PaywithCreditCard
        Dim query As String = String.Empty
        Dim PaywithCreditCardList As New System.Collections.Generic.List(Of PaywithCreditCard)

        If HttpContext.Current.Session("username") Is Nothing Then
            PaywithCreditCard = New PaywithCreditCard
            PaywithCreditCard.ErrMsg = "Session Expired"
            PaywithCreditCardList.Add(PaywithCreditCard)
        End If

        For Each expression As GridFilterExpression In filterExpressionlist

            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = " WHERE 1=1 " & l_filterExpression
        Else
            l_filterExpression = ""
        End If

        Try
            con.Open()
            SortExpression = " ORDER BY " & If(SortExpression = String.Empty, "ClaimAgeDate", SortExpression)

            query = "SELECT * FROM ( " &
                                        " SELECT " &
                                                        " q.* " &
                                                            " , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " &
                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                        " FROM ( " &
                                                        " SELECT " &
                                                             "  ccp.amount_paid         amountPaid" &
                                                             " , SUM(ccp.amount_paid) OVER (PARTITION BY 1) sum_amount_paid " &
                                                            " , ccp.status " &
                                                            " , LTRIM(TO_CHAR(ccp.amount_paid, '$999,990.00'))  ConfirmPayment " &
                                                           "  , ccp.provider_pty_id " &
                                                           "  , ccp.cc_clm_pay_id " &
                                                           "  , ccp.clm_hdr_id" &
                                                           "  , ccp.contact_phone " &
                                                            " , ccp.contact_person " &
                                                            " , ccp.authorization_code  " &
                                                           "  , ccp.contact_email " &
                                                           "  , ccp.contact_fax " &
                                                           "  , ccp.memo " &
                                                           "  , ch.frm_typ_id " &
                                                           "  , TO_CHAR(ch.claim_age_date, 'MM-DD-RRRR')        claim_age_date " &
                                                           "  , TRUNC(SYSDATE) - ch.claim_age_date + 1          AgingDays " &
                                                           "  , a.address_1      " &
                                                            " , a.address_2  " &
                                                           "  , a.city   " &
                                                           "  , a.zip   " &
                                                            " , a.state " &
                                                            " , ou.username     " &
                                                           "  , p.name                          ptyName" &
                                                           "  , p.first_name                    firstName" &
                                                           "  , ch.claim_ref" &
                                                           "  , ch.patient_ac_num " &
                                                            " , ch.dos_from " &
                                                            " , ch.dos_to " &
                                                           "  , bc.cc_type " &
                                                            " , bc.cc_zip " &
                                                            " , bc.cc_expiry_date " &
                                                           "  , bc.cc_security_code " &
                                                            " , bc.cc_number " &
                                                            " , bc.cc_name_on_card " &
                                                           "  , g.grp_num " &
                                                            " , g.name                          grpName" &
                                                            " , p.fid_ssn " &
                                                           "  , p.birth_date " &
                                                            " , ip.fid_ssn            insuredFidSSN " &
                                                            " , ip.first_name         insuredFirstName " &
                                                            " , ip.name               insuredName " &
                                                            " , ip.birth_date         insuredBirthDate " &
                                                            " ,ch.claim_age_date        ClaimAgeDate" &
                                                            " , pr.name               providerName" &
                                                            " , pr.first_name            providerFirstName" &
                                                            " , ip.member_id          insuredMemberId " &
                                                  "  FROM  " &
                                                            " cc_claim_payments           ccp  " &
                                                            " JOIN claim_hdrs             ch    ON (ch.clm_hdr_id=ccp.clm_hdr_id) " &
                                                           "  LEFT JOIN addresses         a     ON (a.add_id=ch.billing_add_id) " &
                                                          "   JOIN organization_users     ou    ON (ou.org_usr_id=ccp.org_usr_id) " &
                                                           "  JOIN parties                p     ON (p.pty_id=ch.patient_pty_id) " &
                                                           "  JOIN parties                ip    ON (ip.pty_id=ch.insured_pty_id) " &
                                                            " JOIN parties               pr    ON (pr.pty_id=ccp.provider_pty_id) " &
                                                          "   JOIN bank_accounts     bc    ON (bc.bnk_acc_id=ccp.cc_bnk_acc_id) " &
                                                           "  LEFT JOIN groups            g     ON (g.grp_id=ch.grp_id) " &
                                                  "  WHERE      " &
                                                           "  ccp.status = 'NEW' " &
                                            " ) q  " & l_filterExpression.ToUpper &
                                    " ) "

            cmd = New OracleCommand(query, con)
            daAddress.SelectCommand = cmd
            daAddress.Fill(dsAddress)

            For Each dr As DataRow In dsAddress.Tables(0).Rows
                PaywithCreditCard = New PaywithCreditCard
                PaywithCreditCard.cc_clm_pay_id = dr("cc_clm_pay_id").ToString
                PaywithCreditCard.provider_pty_id = dr("provider_pty_id").ToString
                PaywithCreditCard.clm_hdr_id = dr("clm_hdr_id").ToString
                PaywithCreditCard.providerName = dr("providerName").ToString
                PaywithCreditCard.providerFirstName = dr("providerFirstName").ToString
                PaywithCreditCard.ptyName = dr("ptyName").ToString
                PaywithCreditCard.firstName = dr("firstName").ToString
                PaywithCreditCard.amountPaid = String.Format("{0:n}", dr("amountPaid"))
                If PaywithCreditCard.ConfirmPayment <> 0 Then
                    PaywithCreditCard.ConfirmPayment = String.Format("{0:n}", dr("ConfirmPayment"))
                End If
                PaywithCreditCard.sum_amount_paid = String.Format("{0:n}", dr("sum_amount_paid"))
                PaywithCreditCard.AgingDays = dr("AgingDays").ToString
                PaywithCreditCard.address_1 = dr("address_1").ToString
                PaywithCreditCard.address_2 = dr("address_2").ToString
                PaywithCreditCard.city = dr("city").ToString
                PaywithCreditCard.state = dr("state").ToString
                PaywithCreditCard.zip = dr("zip").ToString
                PaywithCreditCard.username = dr("username").ToString
                PaywithCreditCard.status = dr("status").ToString
                PaywithCreditCard.claim_ref = dr("claim_ref").ToString
                PaywithCreditCard.patient_ac_num = dr("patient_ac_num").ToString
                If dr("dos_from").ToString <> "" Then
                    PaywithCreditCard.dos_from = Format(dr("dos_from"), "MM-dd-yyyy")
                End If
                If dr("dos_to").ToString <> "" Then
                    PaywithCreditCard.dos_to = Format(dr("dos_to"), "MM-dd-yyyy")
                End If
                PaywithCreditCard.fid_ssn = dr("fid_ssn").ToString
                PaywithCreditCard.firstName = dr("firstName").ToString
                PaywithCreditCard.ptyName = dr("ptyName").ToString
                If dr("birth_date").ToString <> "" Then
                    PaywithCreditCard.birth_date = Format(dr("birth_date"), "MM-dd-yyyy")
                End If
                PaywithCreditCard.insuredFidSSN = dr("insuredFidSSN").ToString
                PaywithCreditCard.insuredFirstName = dr("insuredFirstName").ToString
                PaywithCreditCard.insuredName = dr("insuredName").ToString
                PaywithCreditCard.insuredMemberId = dr("insuredMemberId").ToString
                If dr("insuredBirthDate").ToString <> "" Then
                    PaywithCreditCard.insuredBirthDate = Format(dr("insuredBirthDate"), "MM-dd-yyyy")
                End If
                PaywithCreditCard.grp_num = dr("grp_num").ToString
                PaywithCreditCard.grpName = dr("grpName").ToString
                PaywithCreditCard.cc_type = dr("cc_type").ToString
                PaywithCreditCard.cc_zip = dr("cc_zip").ToString
                PaywithCreditCard.cc_number = dr("cc_number").ToString
                If dr("cc_expiry_date").ToString <> "" Then
                    PaywithCreditCard.cc_expiry_date = Format(dr("cc_expiry_date"), "MM-dd-yyyy")
                End If
                PaywithCreditCard.cc_security_code = dr("cc_security_code").ToString
                PaywithCreditCard.cc_name_on_card = dr("cc_name_on_card").ToString

                PaywithCreditCard.contact_phone = dr("contact_phone").ToString
                PaywithCreditCard.contact_person = dr("contact_person").ToString
                PaywithCreditCard.authorization_code = dr("authorization_code").ToString
                PaywithCreditCard.contact_email = dr("contact_email").ToString
                PaywithCreditCard.contact_fax = dr("contact_fax").ToString
                PaywithCreditCard.memo = dr("memo").ToString

                PaywithCreditCard.ErrMsg = "SUCCESS"
                PaywithCreditCardList.Add(PaywithCreditCard)
            Next
        Catch ex As Exception
            PaywithCreditCard = New PaywithCreditCard
            PaywithCreditCard.ErrMsg = ex.Message.Replace("""", "'")
            PaywithCreditCardList.Add(PaywithCreditCard)
        Finally
            dsAddress.Clear()
            daAddress.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PaywithCreditCardList
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(enableSession:=True)> _
    Public Shared Function PayWithCCSave(ByVal paywithccID As String, ByVal contactPhone As String, ByVal contactPerson As String, ByVal authCode As String, ByVal contactEmail As String, ByVal contactFax As String, ByVal memo As String) As String

        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim result = "SUCCESS"
        Try
            Dim query As String = " BEGIN " & _
                                            " 	/* -- Updating the Address */ " & _
                                           " UPDATE " & _
                                                "  cc_claim_payments " & _
                                           "  SET " & _
                                                "  contact_phone = :P_CONTACT_PHONE" & _
                                                ", authorization_code = :P_AUTH_CODE" & _
                                                ", contact_person  =:P_CONTACT_PERSON" & _
                                                ", contact_fax = :P_CONTACT_FAX" & _
                                                ", contact_email = :P_CONTACT_EMAIL" & _
                                                ", memo =:P_MEMO" & _
                                        " WHERE " & _
                                                " cc_clm_pay_id = :P_CC_CLM_PAY_ID ; " & _
                                     "  " & _
                                " 	:P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                                " 	WHEN OTHERS THEN " & _
                                                        "  :P_MESSAGE := SQLERRM ; " & _
                                                        " ROLLBACK ;" & _
                            " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)

            cmd.Parameters.Add("P_CC_CLM_PAY_ID", OracleType.Number, 10).Value = paywithccID
            cmd.Parameters.Add("P_CONTACT_PHONE", OracleType.VarChar, 60).Value = contactPhone
            cmd.Parameters.Add("P_CONTACT_PERSON", OracleType.VarChar, 60).Value = contactPerson
            cmd.Parameters.Add("P_AUTH_CODE", OracleType.VarChar, 60).Value = authCode
            cmd.Parameters.Add("P_CONTACT_FAX", OracleType.VarChar, 60).Value = contactFax
            cmd.Parameters.Add("P_CONTACT_EMAIL", OracleType.VarChar, 60).Value = contactEmail
            cmd.Parameters.Add("P_MEMO", OracleType.VarChar, 500).Value = memo

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = String.Format("{0}", ErrMsg.Value)
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
End Class

Public Class PaywithCreditCard
    Private _cc_clm_pay_id As Int32
    Private _provider_pty_id As Int32
    Private _clm_hdr_id As Int32
    Private _ptyName As String
    Private _firstName As String
    Private _amountPaid As Double
    Private _ConfirmPayment As Double
    Private _sum_amount_paid As Double
    Private _AgingDays As Int32
    Private _errMsg As String
    Private _address_1 As String
    Private _address_2 As String
    Private _city As String
    Private _state As String
    Private _zip As String
    Private _username As String
    Private _status As String
    Private _providerName As String
    Private _providerFirstName As String
    Private _claim_ref As String
    Private _patient_ac_num As String
    Private _dos_from As String
    Private _dos_to As String
    Private _grp_num As String
    Private _grpName As String
    Private _fid_ssn As String
    Private _birth_date As String
    Private _insuredFidSSN As String
    Private _insuredFirstName As String
    Private _insuredMemberId As String
    Private _insuredName As String
    Private _insuredBirthDate As String
    Private _cc_type As String
    Private _cc_zip As String
    Private _cc_number As String
    Private _cc_expiry_date As String
    Private _cc_security_code As String
    Private _cc_name_on_card As String
    Private _contact_phone As String
    Private _contact_person As String
    Private _authorization_code As String
    Private _contact_email As String
    Private _contact_fax As String
    Private _memo As String

    Public Property cc_clm_pay_id() As Int32
        Get
            Return Me._cc_clm_pay_id
        End Get
        Set(ByVal value As Int32)
            If Me._cc_clm_pay_id <> value Then
                Me._cc_clm_pay_id = value
            End If
        End Set
    End Property

    Public Property provider_pty_id() As Int32
        Get
            Return Me._provider_pty_id
        End Get
        Set(ByVal value As Int32)
            If Me._provider_pty_id <> value Then
                Me._provider_pty_id = value
            End If
        End Set
    End Property
    Public Property clm_hdr_id() As Int32
        Get
            Return Me._clm_hdr_id
        End Get
        Set(ByVal value As Int32)
            If Me._clm_hdr_id <> value Then
                Me._clm_hdr_id = value
            End If
        End Set
    End Property

    Public Property ptyName() As String
        Get
            Return Me._ptyName
        End Get
        Set(ByVal value As String)
            If Me._ptyName <> value Then
                Me._ptyName = value
            End If
        End Set
    End Property

    Public Property username() As String
        Get
            Return Me._username
        End Get
        Set(ByVal value As String)
            If Me._username <> value Then
                Me._username = value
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
    Public Property providerName() As String
        Get
            Return Me._providerName
        End Get
        Set(ByVal value As String)
            If Me._providerName <> value Then
                Me._providerName = value
            End If
        End Set
    End Property

    Public Property providerFirstName() As String
        Get
            Return Me._providerFirstName
        End Get
        Set(ByVal value As String)
            If Me._providerFirstName <> value Then
                Me._providerFirstName = value
            End If
        End Set
    End Property

    Public Property firstName() As String
        Get
            Return Me._firstName
        End Get
        Set(ByVal value As String)
            If Me._firstName <> value Then
                Me._firstName = value
            End If
        End Set
    End Property

    Public Property AgingDays() As Int32
        Get
            Return Me._AgingDays
        End Get
        Set(ByVal value As Int32)
            If Me._AgingDays <> value Then
                Me._AgingDays = value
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
    Public Property insuredFidSSN() As String
        Get
            Return Me._insuredFidSSN
        End Get
        Set(ByVal value As String)
            If Me._insuredFidSSN <> value Then
                Me._insuredFidSSN = value
            End If
        End Set
    End Property

    Public Property insuredMemberId() As String
        Get
            Return Me._insuredMemberId
        End Get
        Set(ByVal value As String)
            If Me._insuredMemberId <> value Then
                Me._insuredMemberId = value
            End If
        End Set
    End Property
    Public Property patient_ac_num() As String
        Get
            Return Me._patient_ac_num
        End Get
        Set(ByVal value As String)
            If Me._patient_ac_num <> value Then
                Me._patient_ac_num = value
            End If
        End Set
    End Property

    Public Property claim_ref() As String
        Get
            Return Me._claim_ref
        End Get
        Set(ByVal value As String)
            If Me._claim_ref <> value Then
                Me._claim_ref = value
            End If
        End Set
    End Property

    Public Property ConfirmPayment() As Double
        Get
            Return Me._ConfirmPayment
        End Get
        Set(ByVal value As Double)
            If Me._ConfirmPayment <> value Then
                Me._ConfirmPayment = value
            End If
        End Set
    End Property

    Public Property sum_amount_paid() As Double
        Get
            Return Me._sum_amount_paid
        End Get
        Set(ByVal value As Double)
            If Me._sum_amount_paid <> value Then
                Me._sum_amount_paid = value
            End If
        End Set
    End Property

    Public Property amountPaid() As Double
        Get
            Return Me._amountPaid
        End Get
        Set(ByVal value As Double)
            If Me._amountPaid <> value Then
                Me._amountPaid = value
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

    Public Property address_1() As String
        Get
            Return Me._address_1
        End Get
        Set(ByVal value As String)
            If Me._address_1 <> value Then
                Me._address_1 = value
            End If
        End Set
    End Property

    Public Property address_2() As String
        Get
            Return Me._address_2
        End Get
        Set(ByVal value As String)
            If Me._address_2 <> value Then
                Me._address_2 = value
            End If
        End Set
    End Property

    Public Property city() As String
        Get
            Return Me._city
        End Get
        Set(ByVal value As String)
            If Me._city <> value Then
                Me._city = value
            End If
        End Set
    End Property

    Public Property state() As String
        Get
            Return Me._state
        End Get
        Set(ByVal value As String)
            If Me._state <> value Then
                Me._state = value
            End If
        End Set
    End Property

    Public Property zip() As String
        Get
            Return Me._zip
        End Get
        Set(ByVal value As String)
            If Me._zip <> value Then
                Me._zip = value
            End If
        End Set
    End Property

    Public Property dos_from() As String
        Get
            Return Me._dos_from
        End Get
        Set(ByVal value As String)
            If Me._dos_from <> value Then
                Me._dos_from = value
            End If
        End Set
    End Property

    Public Property dos_to() As String
        Get
            Return Me._dos_to
        End Get
        Set(ByVal value As String)
            If Me._dos_to <> value Then
                Me._dos_to = value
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
    Public Property grpName() As String
        Get
            Return Me._grpName
        End Get
        Set(ByVal value As String)
            If Me._grpName <> value Then
                Me._grpName = value
            End If
        End Set
    End Property
    Public Property birth_date() As String
        Get
            Return Me._birth_date
        End Get
        Set(ByVal value As String)
            If Me._birth_date <> value Then
                Me._birth_date = value
            End If
        End Set
    End Property
    Public Property insuredFirstName() As String
        Get
            Return Me._insuredFirstName
        End Get
        Set(ByVal value As String)
            If Me._insuredFirstName <> value Then
                Me._insuredFirstName = value
            End If
        End Set
    End Property

    Public Property insuredName() As String
        Get
            Return Me._insuredName
        End Get
        Set(ByVal value As String)
            If Me._insuredName <> value Then
                Me._insuredName = value
            End If
        End Set
    End Property
    Public Property insuredBirthDate() As String
        Get
            Return Me._insuredBirthDate
        End Get
        Set(ByVal value As String)
            If Me._insuredBirthDate <> value Then
                Me._insuredBirthDate = value
            End If
        End Set
    End Property
    Public Property cc_type() As String
        Get
            Return Me._cc_type
        End Get
        Set(ByVal value As String)
            If Me._cc_type <> value Then
                Me._cc_type = value
            End If
        End Set
    End Property
    Public Property cc_zip() As String
        Get
            Return Me._cc_zip
        End Get
        Set(ByVal value As String)
            If Me._cc_zip <> value Then
                Me._cc_zip = value
            End If
        End Set
    End Property
    Public Property cc_number() As String
        Get
            Return Me._cc_number
        End Get
        Set(ByVal value As String)
            If Me._cc_number <> value Then
                Me._cc_number = value
            End If
        End Set
    End Property
    Public Property cc_expiry_date() As String
        Get
            Return Me._cc_expiry_date
        End Get
        Set(ByVal value As String)
            If Me._cc_expiry_date <> value Then
                Me._cc_expiry_date = value
            End If
        End Set
    End Property
    Public Property cc_security_code() As String
        Get
            Return Me._cc_security_code
        End Get
        Set(ByVal value As String)
            If Me._cc_security_code <> value Then
                Me._cc_security_code = value
            End If
        End Set
    End Property
    Public Property cc_name_on_card() As String
        Get
            Return Me._cc_name_on_card
        End Get
        Set(ByVal value As String)
            If Me._cc_name_on_card <> value Then
                Me._cc_name_on_card = value
            End If
        End Set
    End Property
    Public Property contact_phone() As String
        Get
            Return Me._contact_phone
        End Get
        Set(ByVal value As String)
            If Me._contact_phone <> value Then
                Me._contact_phone = value
            End If
        End Set
    End Property
    Public Property contact_person() As String
        Get
            Return Me._contact_person
        End Get
        Set(ByVal value As String)
            If Me._contact_person <> value Then
                Me._contact_person = value
            End If
        End Set
    End Property
    Public Property authorization_code() As String
        Get
            Return Me._authorization_code
        End Get
        Set(ByVal value As String)
            If Me._authorization_code <> value Then
                Me._authorization_code = value
            End If
        End Set
    End Property
    Public Property contact_email() As String
        Get
            Return Me._contact_email
        End Get
        Set(ByVal value As String)
            If Me._contact_email <> value Then
                Me._contact_email = value
            End If
        End Set
    End Property
    Public Property contact_fax() As String
        Get
            Return Me._contact_fax
        End Get
        Set(ByVal value As String)
            If Me._contact_fax <> value Then
                Me._contact_fax = value
            End If
        End Set
    End Property
    Public Property memo() As String
        Get
            Return Me._memo
        End Get
        Set(ByVal value As String)
            If Me._memo <> value Then
                Me._memo = value
            End If
        End Set
    End Property

End Class


