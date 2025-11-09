'=====================================================================
'' Purpose : To Set the Plan Abstract 
''
'' Dependent Pages :
''      ucGroupPlanSearch.ascx                  - To show select group and Plan
''      ucClientAttachments.ascx                - Attachments
''      ucClientNote.ascx                       - Notes

''   Who                            When              Purpose
'' ---------                    -----------       ---------------
'' Malathy, Saravanan            02-Nov-2015        Initial
''
'' Malathy                      13-Jul-2016         Changed update text into save for plan claim info
''
'' Saravanan                    19-Jul-2016         Fixed grid rebind in Accumulator
''
'' Saravanan                    20-Jul-2016         AddNewRecordButton_OnClientClick function name changed to AddNewRecordButtonCoPay_OnClientClick.
''
'' Vijayalakshmi                08-Dec-2016         Changed ongridCreated event from server side to client side.
''
''M.Ushanandhini                15-Dec-2016         ucAttachment changed to ucClientAttachment
''
''Vijayalakshmi                 09-Feb-2017         allow_edit_oop_acc_code(),allow_edit_acc_code() query changed.
''
''Vijayalakshmi                 14-Feb-2017         Increased height for Benefits RadGrid.
''
'' Malathy, Vijayalakshmi       04-May-2017         Entity data source to Client Conversion
''
'' Vijayalakshmi                15-May-2017         Removed gridCreated event in rgAccumulator_OnBatchEditClosed().
''
'' Mohanapriya,Malathy          17-June-2017         Perform Row Selection for insert and update in rgBenefits and rgAccumulator
''
'' Malathy                      03-Jul-2017         To remove the previous plan required field validation when select the new plan.
''
'' Vikehthasri                  28-Sep-2017         Added two new columns "Family Amt","No of Members" in rgAllowed
''
'' Meenakshi                    06-Oct-2017         Reintialized XML while deleting
'' 
'' Malathy                      18-Jun-2018         Fixed spelling mistake in medicare COB type and COB Type dropdowns.
''
'' Kavitha N                    26-Apr-2019         For Secondary Insurance plan added rcbInjurydetermination for Injury determination whether to add Plan_effective_date or Injury_date.
'' 
'' Kavitha N                    11-Nov-2019         To show rcbInjurydetermination for 'MEDVIV' Plans.
''
'' Sahimeenal K                 31-Mar-2020         To change the datatype of oracleParameter VarChar to Char
''============================================================================================================================================================

Imports System.Web.Services
Imports System.Web
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Collections.Generic

Partial Class Claims_SetupPlanAbstract
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me).Services.Add(New ServiceReference("~/wsClaims.asmx"))

        '' Cutback window
        rbCutbackCancel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        '' benefit rule window
        rbRangesCancel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rbBenCodeCancel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        ''Copay
        rbCancel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rbCopayOOPCancel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        ''Out Of Pocket
        rbOutOfPocketCancel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        ''Deductibles
        rbDedCancel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rbrbDedOOPCancel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        '' Co Insurance
        rbCoInsCancel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rbCoInsPerCancel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rbCoInsOOPCancel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        '' Allow Window
        rbAllowCancel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        '' Max Window
        rbMaxCancel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        If Request("Context") = "View" Then
            ''Copay
            rgCoPay.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgCoPay.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            ''Copay OOP
            rgCoPayOOP.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgCoPayOOP.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            ''OOP
            rgOutOfPocket.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgOutOfPocket.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            ''Deductibles
            rgDeductibles.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgDeductibles.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            ''Deductibles OOP
            rgDedOOP.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgDedOOP.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            ''Co Insurance
            rgCoInsurance.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgCoInsurance.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            ''Co Insurance Percentage
            rgPercentages.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgPercentages.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            ''Co Insurance OOP
            rgCoinOOP.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgCoinOOP.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            ''Allow
            rgAllowed.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgAllowed.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            ''Max
            rgMax.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgMax.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            ''Cutback Modifiers
            rgCutBackMod.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgCutBackMod.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            ''Ranges
            rgRanges.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgRanges.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            ''Benefit Code
            rgBenefitCodes.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgBenefitCodes.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            ''Benefits
            rgBenefits.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            rgBenefits.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            ''Accumulator
            rgAccumulator.MasterTableView.Columns.FindByUniqueName("AccumDeleteCommandColumn").Visible = False
            rgAccumulator.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            ''Ineligiblity
            rgIneligibility.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            ''Copy Button hide
            lblAcclvlCopy.Visible = False
            lblAccLvlText.Visible = False
            rcbAccLvl.Visible = False
            rbCopy.Visible = False
            ''table buttons
            rbtnSave.Visible = False
            rbtnCancel.Visible = False
            rbtnUpdate.Visible = False
            rbtnUpdateCancel.Visible = False
            rbtnDelete.Visible = False
        End If

    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAutoCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_ConnStr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim comboData As New RadComboBoxData

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        Dim query As String = " SELECT  " & _
                                   " ben_sch_id " & _
                                   " , ben_sch_code " & _
                                   " , description " & _
                                " FROM " & _
                                    " benefit_rule_schemes " & _
                                " ORDER BY " & _
                                    " ben_sch_code "

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daAutoCode As New OracleDataAdapter(cmd)
        Dim dtAutoCode As New DataTable()
        Try
            con.Open()
            daAutoCode.Fill(dtAutoCode)
            For Each dtRow As DataRow In dtAutoCode.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("ben_sch_code").ToString()
                itemData.Value = dtRow("ben_sch_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()

        Finally
            dtAutoCode.Dispose()
            daAutoCode.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGeneralInfo(ByVal PlnID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()

            query = " SELECT " &
                            " pci.bnk_acc_id " &
                            " ,pci.pln_clm_info_id " &
                            " ,pci.medicare_cob_type " &
                            " ,pci.cob_type " &
                            " ,pci.start_day_of_week " &
                            " ,pci.ben_sch_id " &
                            " ,pci.carry_over_type " &
                            " ,pci.pln_id " &
                            " ,pci.flex_manual_pay_type " &
                            " ,pci.flex_debit_pay_type " &
                            " , bc.bnk_acc_code                 BnkAccCode" &
                            " , brs.ben_sch_code                 BenSchCode" &
                            " , brs.description                  AutoCodeDesc" &
                            " , (SELECT count(*) FROM benefit_rules br WHERE br.pln_clm_info_id = pci.pln_clm_info_id) cnt " &
                            " , pci.inj_max_ben_period_from                                     injury_determination    " &
                    " FROM " &
                            " plan_claim_info 		pci  " &
                            " LEFT JOIN benefit_rule_schemes 	brs	ON (brs.ben_sch_id = pci.ben_sch_id) " &
                            " LEFT JOIN bank_accounts 	bc	ON (bc.bnk_acc_id = pci.bnk_acc_id) " &
                    " WHERE " &
                            " pci.pln_id=" & PlnID


            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("bnk_acc_id").ToString + "|" + dr("pln_clm_info_id").ToString + "|" + dr("medicare_cob_type").ToString + "|" + dr("cob_type").ToString +
                    "|" + dr("start_day_of_week").ToString + "|" + dr("ben_sch_id").ToString + "|" + dr("carry_over_type").ToString + "|" + dr("pln_id").ToString + "|" +
                    dr("flex_manual_pay_type").ToString + "|" + dr("flex_debit_pay_type").ToString + "|" + dr("BnkAccCode").ToString + "|" + dr("BenSchCode").ToString + "|" +
                    dr("AutoCodeDesc").ToString + "|" + dr("cnt").ToString + "|" + dr("injury_determination").ToString
                dr.Close()
            Else
                result = "NO_RECORD"
            End If
            dr.Dispose()

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAttachCnt(ByVal PlnID As String, ByVal GrpID As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim retVal As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            Dim query As String = " SELECT att_pkg.get_attachment_count(" & GrpID & " ," & PlnID & ")  FROM dual "

            con.Open()
            cmd = New OracleCommand(query, con)
            retVal = retVal + "|" + cmd.ExecuteScalar.ToString

        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return retVal
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageGeneralInfo(ByVal mode As String, ByVal hfPlnClmInfoId As String, ByVal rcbCOBType As String, ByVal rcbMedicareCOB As String, ByVal rcbStartDay As String,
                                             ByVal hfPlnId As String, ByVal rcbBnkAcc As String, ByVal rcbAutoCode As String, ByVal rcbCarryOver As String, ByVal rcbManualPay As String,
                                             ByVal rcbDebitCardPay As String, ByVal rcbInjuryDetermination As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim errMsg, PlnClmInfoId As New OracleParameter
        Dim result As String

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            cmd = New OracleCommand("BACKST_CLAIM_PKG.MNG_PLN_CLM_INFO", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 45).Value = mode
            PlnClmInfoId = New OracleParameter("P_PLN_CLM_INFO_ID", OracleType.Char, 40)
            PlnClmInfoId.Direction = ParameterDirection.InputOutput
            If hfPlnClmInfoId = "" Then
                PlnClmInfoId.Value = DBNull.Value
            Else
                PlnClmInfoId.Value = hfPlnClmInfoId
            End If
            cmd.Parameters.Add(PlnClmInfoId)
            cmd.Parameters.Add("P_COB_TYPE", OracleType.VarChar, 45).Value = rcbCOBType
            cmd.Parameters.Add("P_MEDICARE_COB_TYPE", OracleType.VarChar, 45).Value = rcbMedicareCOB
            cmd.Parameters.Add("P_START_DAY_OF_WEEK", OracleType.VarChar, 45).Value = rcbStartDay
            cmd.Parameters.Add("P_PLN_ID", OracleType.VarChar, 45).Value = hfPlnId
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.VarChar, 45).Value = rcbBnkAcc
            cmd.Parameters.Add("P_BEN_SCH_ID", OracleType.VarChar, 45).Value = rcbAutoCode
            cmd.Parameters.Add("P_CARRY_OVER_TYPE", OracleType.VarChar, 45).Value = rcbCarryOver
            cmd.Parameters.Add("P_FLEX_MANUAL_PAY_TYPE", OracleType.VarChar, 45).Value = rcbManualPay
            cmd.Parameters.Add("P_FLEX_DEBIT_PAY_TYPE", OracleType.VarChar, 45).Value = rcbDebitCardPay
            cmd.Parameters.Add("P_INJ_MAX_BEN_PERIOD_FROM", OracleType.VarChar, 45).Value = rcbInjuryDetermination
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            PlnClmInfoId.Value = PlnClmInfoId.Value.ToString().Trim()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                If mode = "DELETE" Then
                    result = errMsg.Value.ToString + "|" + ""
                Else
                    result = errMsg.Value.ToString + "|" + PlnClmInfoId.Value.ToString
                End If

            Else
                result = errMsg.Value.ToString
            End If

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetIneligibilityRule(ByVal PlnClmID As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of InelRules)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daInel As New OracleDataAdapter
        Dim dsInel As New DataSet()
        Dim InelRulesList As New System.Collections.Generic.List(Of InelRules)
        Dim l_InelRules As New InelRules
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String
        Dim InelRules As New InelRules

        If HttpContext.Current.Session("username") Is Nothing Then
            InelRules = New InelRules
            InelRules.ErrMsg = "Session Expired"
            InelRulesList.Add(InelRules)
            Return InelRulesList
        End If

        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "ine_rul_id ", sortExpressions)

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If PlnClmID = "" Then
            PlnClmID = "0"
        End If

        Try
            Dim query As String = " SELECT " & _
                                            " ir.ine_rul_id " & _
                                            " , ir.description " & _
                                            " , ir.ine_value_required " & _
                                            " , ir.ine_period_required " & _
                                            " , cir.inel_value " & _
                                            " , cir.inel_period " & _
                                            " , ic.ine_id " & _
                                            " , ic.ine_code " & _
                                            " , ic.ine_comment " & _
                                    " FROM " & _
                                                    " ineligible_rules                                 ir " & _
                                                    " LEFT JOIN claim_ineligibility_rules            cir ON (cir.ine_rul_id = ir.ine_rul_id AND cir.pln_clm_info_id =" & PlnClmID & ") " & _
                                                    " LEFT JOIN ineligible_codes                     ic  ON (ic.ine_id = cir.ine_id) " & _
                                    "  WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                            sortExpressions

            cmd = New OracleCommand(query, con)
            daInel.SelectCommand = cmd
            daInel.Fill(dsInel)

            For Each drInel As DataRow In dsInel.Tables(0).Rows
                InelRules = New InelRules
                InelRules.ine_rul_id = drInel("ine_rul_id").ToString
                InelRules.description = drInel("description").ToString
                InelRules.ine_value_required = drInel("ine_value_required").ToString
                InelRules.ine_period_required = drInel("ine_period_required").ToString
                If drInel("inel_value").ToString <> "" Then
                    InelRules.inel_value = drInel("inel_value").ToString
                Else
                    InelRules.inel_value = " "
                End If

                If drInel("inel_period").ToString <> "" Then
                    If drInel("inel_period").ToString = "D" Then
                        InelRules.inel_period = "DAYS"
                    ElseIf drInel("inel_period").ToString = "W" Then
                        InelRules.inel_period = "WEEKS"
                    ElseIf drInel("inel_period").ToString = "M" Then
                        InelRules.inel_period = "MONTHS"
                    ElseIf drInel("inel_period").ToString = "Y" Then
                        InelRules.inel_period = "YEARS"
                    Else
                        InelRules.inel_period = ""
                    End If
                Else
                    InelRules.inel_period = " "
                End If

                If drInel("ine_code").ToString <> "" Then
                    InelRules.ine_code = drInel("ine_code").ToString
                Else
                    InelRules.ine_code = " "
                End If
                InelRules.ine_id = drInel("ine_id").ToString
                If drInel("ine_comment").ToString <> "" Then
                    InelRules.ine_comment = drInel("ine_comment").ToString
                Else
                    InelRules.ine_comment = " "
                End If
                InelRules.ErrMsg = "SUCCESS"
                InelRulesList.Add(InelRules)
            Next

        Catch ex As Exception
            InelRules = New InelRules
            InelRules.ErrMsg = ex.Message.ToString
            InelRulesList.Add(InelRules)
        Finally
            dsInel.Clear()
            daInel.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return InelRulesList
    End Function

    Public Class InelRules
        Private _ine_rul_id As String
        Private _description As String
        Private _ine_value_required As String
        Private _ine_period_required As String
        Private _inel_value As String
        Private _inel_period As String
        Private _ine_id As String
        Private _ine_code As String
        Private _ine_comment As String
        Private _errMsg As String

        Public Property ine_rul_id() As String
            Get
                Return Me._ine_rul_id
            End Get
            Set(ByVal value As String)
                If Me._ine_rul_id <> value Then
                    Me._ine_rul_id = value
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

        Public Property ine_value_required() As String
            Get
                Return Me._ine_value_required
            End Get
            Set(ByVal value As String)
                If Me._ine_value_required <> value Then
                    Me._ine_value_required = value
                End If
            End Set
        End Property

        Public Property ine_period_required() As String
            Get
                Return Me._ine_period_required
            End Get
            Set(ByVal value As String)
                If Me._ine_period_required <> value Then
                    Me._ine_period_required = value
                End If
            End Set
        End Property

        Public Property inel_value() As String
            Get
                Return Me._inel_value
            End Get
            Set(ByVal value As String)
                If Me._inel_value <> value Then
                    Me._inel_value = value
                End If
            End Set
        End Property

        Public Property inel_period() As String
            Get
                Return Me._inel_period
            End Get
            Set(ByVal value As String)
                If Me._inel_period <> value Then
                    Me._inel_period = value
                End If
            End Set
        End Property

        Public Property ine_id() As String
            Get
                Return Me._ine_id
            End Get
            Set(ByVal value As String)
                If Me._ine_id <> value Then
                    Me._ine_id = value
                End If
            End Set
        End Property

        Public Property ine_code() As String
            Get
                Return Me._ine_code
            End Get
            Set(ByVal value As String)
                If Me._ine_code <> value Then
                    Me._ine_code = value
                End If
            End Set
        End Property

        Public Property ine_comment() As String
            Get
                Return Me._ine_comment
            End Get
            Set(ByVal value As String)
                If Me._ine_comment <> value Then
                    Me._ine_comment = value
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
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageIneligibleRules(ByVal Inel_xml As String, ByVal hfPlnClmInfoId As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim errMsg As New OracleParameter
        Dim result As String

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            cmd = New OracleCommand("Backst_claim_pkg.MNG_CLM_INEL_RULES", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CLM_INEL_RUL_XML", OracleType.Clob).Value = Inel_xml
            cmd.Parameters.Add("P_PLN_CLM_INFO_ID", OracleType.VarChar, 45).Value = hfPlnClmInfoId
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            result = errMsg.Value.ToString
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    ''=================================Accumulator-Co-Pay-Begin=========================''
    ''Copay
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCopay(ByVal sortExpression As String, ByVal plnClmInfoID As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AccumulatorCopay)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daCopay As New OracleDataAdapter
        Dim dsCopay As New DataSet
        Dim AccumulatorCopay As New AccumulatorCopay
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim AccumulatorCopayList As New System.Collections.Generic.List(Of AccumulatorCopay)

        If HttpContext.Current.Session("username") Is Nothing Then
            AccumulatorCopay = New AccumulatorCopay
            AccumulatorCopay.ErrMsg = "Session Expired"
            AccumulatorCopayList.Add(AccumulatorCopay)
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpressions = " ORDER BY period "
        End If


        Try
            query = " SELECT     " & _
                        " 			q.*     " & _
                        " 			, Count(*) OVER()                                   HeaderCnt     " & _
                        " 			, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                     " FROM  	 " & _
                        " (   " & _
                            " SELECT " & _
                                    "  pa.pln_acc_id                CopayplnAccID" & _
                                    " , pa.period                   period" & _
                                    " , pa.individual_amt           indivualAmt" & _
                                    " , ec.eob_code                 indiv_eob " & _
                                    " , ec.eob_comment              indiv_eob_comment " & _
                                    " , aat.accr_typ_code           Accrual_type " & _
                                    " , ic.ine_code                 ineCode" & _
                                    " , ic.ine_comment              ineComment" & _
                                    " , acc.acc_code                accCode" & _
                                    " , pa.ine_id                   inelID" & _
                                    " , pa.acc_id                   accID" & _
                                    " , pa.indiv_eob_id             indivEOBID" & _
                                    " , pa.accr_typ_id              accrTypID" & _
                                " FROM " & _
                                    " plan_accumulators          pa " & _
                                    " JOIN accum_accrual_types   aat  ON (aat.accr_typ_id = pa.accr_typ_id) " & _
                                    " JOIN accumulators          acc  ON (acc.acc_id= pa.acc_id )   " & _
                                    " LEFT JOIN eob_comments     ec   ON (ec.eob_id = pa.indiv_eob_id) " & _
                                    " LEFT JOIN ineligible_codes ic   ON (ic.ine_id = pa.ine_id) " & _
                                " WHERE " & _
                                    " pa.pln_clm_info_id = " & plnClmInfoID & _
                                    " AND EXISTS " & _
                                            " ( " & _
                                                " SELECT " & _
                                                    " 1 " & _
                                                "  FROM " & _
                                                    "  accumulators         accum " & _
                                                    "  JOIN accumulator_types     acc_typ    ON (acc_typ.acc_typ_id = accum.acc_typ_id) " & _
                                                  " WHERE " & _
                                                        " accum.acc_id = pa.acc_id " & _
                                                        " AND acc_typ.acc_typ_code = 'CO-PAY' " & _
                                             " ) " & _
                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            con.Open()
            cmd = New OracleCommand(query, con)
            daCopay.SelectCommand = cmd
            daCopay.Fill(dsCopay)

            For Each dr As DataRow In dsCopay.Tables(0).Rows
                AccumulatorCopay = New AccumulatorCopay
                AccumulatorCopay.CopayplnAccID = dr("CopayplnAccID").ToString
                AccumulatorCopay.inelID = dr("inelID").ToString
                AccumulatorCopay.accID = dr("accID").ToString
                AccumulatorCopay.indivEOBID = dr("indivEOBID").ToString
                AccumulatorCopay.accrTypID = dr("accrTypID").ToString
                AccumulatorCopay.period = dr("period").ToString
                AccumulatorCopay.indivualAmt = String.Format("{0:n}", dr("indivualAmt"))
                AccumulatorCopay.indiv_eob = dr("indiv_eob").ToString
                AccumulatorCopay.indiv_eob_comment = dr("indiv_eob_comment").ToString
                AccumulatorCopay.Accrual_type = dr("Accrual_type").ToString
                AccumulatorCopay.ineCode = dr("ineCode").ToString
                AccumulatorCopay.ineComment = dr("ineComment").ToString
                AccumulatorCopay.accCode = dr("accCode").ToString
                AccumulatorCopay.ErrMsg = "SUCCESS"
                AccumulatorCopayList.Add(AccumulatorCopay)
            Next
        Catch ex As Exception
            AccumulatorCopay = New AccumulatorCopay
            AccumulatorCopay.ErrMsg = ex.Message.Replace("""", "'")
            AccumulatorCopayList.Add(AccumulatorCopay)
        Finally
            dsCopay.Clear()
            daCopay.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AccumulatorCopayList
    End Function

    Public Class AccumulatorCopay
        Private _CopayplnAccID As String
        Private _inelID As String
        Private _accID As String
        Private _indivEOBID As String
        Private _accrTypID As String
        Private _period As String
        Private _indivualAmt As String
        Private _indiv_eob As String
        Private _indiv_eob_comment As String
        Private _Accrual_type As String
        Private _ineCode As String
        Private _ineComment As String
        Private _accCode As String
        Private _errMsg As String

        Public Property CopayplnAccID() As String
            Get
                Return Me._CopayplnAccID
            End Get
            Set(ByVal value As String)
                If Me._CopayplnAccID <> value Then
                    Me._CopayplnAccID = value
                End If
            End Set
        End Property

        Public Property accID() As String
            Get
                Return Me._accID
            End Get
            Set(ByVal value As String)
                If Me._accID <> value Then
                    Me._accID = value
                End If
            End Set
        End Property

        Public Property indivEOBID() As String
            Get
                Return Me._indivEOBID
            End Get
            Set(ByVal value As String)
                If Me._indivEOBID <> value Then
                    Me._indivEOBID = value
                End If
            End Set
        End Property

        Public Property accrTypID() As String
            Get
                Return Me._accrTypID
            End Get
            Set(ByVal value As String)
                If Me._accrTypID <> value Then
                    Me._accrTypID = value
                End If
            End Set
        End Property

        Public Property inelID() As String
            Get
                Return Me._inelID
            End Get
            Set(ByVal value As String)
                If Me._inelID <> value Then
                    Me._inelID = value
                End If
            End Set
        End Property

        Public Property period() As String
            Get
                Return Me._period
            End Get
            Set(ByVal value As String)
                If Me._period <> value Then
                    Me._period = value
                End If
            End Set
        End Property

        Public Property indivualAmt() As String
            Get
                Return Me._indivualAmt
            End Get
            Set(ByVal value As String)
                If Me._indivualAmt <> value Then
                    Me._indivualAmt = value
                End If
            End Set
        End Property

        Public Property indiv_eob() As String
            Get
                Return Me._indiv_eob
            End Get
            Set(ByVal value As String)
                If Me._indiv_eob <> value Then
                    Me._indiv_eob = value
                End If
            End Set
        End Property

        Public Property indiv_eob_comment() As String
            Get
                Return Me._indiv_eob_comment
            End Get
            Set(ByVal value As String)
                If Me._indiv_eob_comment <> value Then
                    Me._indiv_eob_comment = value
                End If
            End Set
        End Property

        Public Property Accrual_type() As String
            Get
                Return Me._Accrual_type
            End Get
            Set(ByVal value As String)
                If Me._Accrual_type <> value Then
                    Me._Accrual_type = value
                End If
            End Set
        End Property

        Public Property ineCode() As String
            Get
                Return Me._ineCode
            End Get
            Set(ByVal value As String)
                If Me._ineCode <> value Then
                    Me._ineCode = value
                End If
            End Set
        End Property

        Public Property ineComment() As String
            Get
                Return Me._ineComment
            End Get
            Set(ByVal value As String)
                If Me._ineComment <> value Then
                    Me._ineComment = value
                End If
            End Set
        End Property

        Public Property accCode() As String
            Get
                Return Me._accCode
            End Get
            Set(ByVal value As String)
                If Me._accCode <> value Then
                    Me._accCode = value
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
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function CopaySave(ByVal Mode As String, ByVal plnAccID As String, ByVal plnClmInfoID As String, ByVal acumulatorID As String, ByVal accrTypID As String, ByVal period As String, ByVal indivAmt As String, ByVal inelID As String, ByVal indivEOBID As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim ErrMsg, InsPlnAccID As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If

        Try
            con.Open()
            If Mode = "INSERT" Or Mode = "UPDATE" Then
                query = " BEGIN " & _
                            " IF :P_MODE = 'INSERT' THEN " & _
                                  " INSERT INTO  " & _
                                       " plan_accumulators ( " & _
                                        " period " & _
                                        " , individual_amt " & _
                                        " , ine_id " & _
                                        " , indiv_eob_id	 " & _
                                        " , acc_id " & _
                                        " , accr_typ_id " & _
                                        " , pln_clm_info_id " & _
                                    " ) " & _
                                   " VALUES " & _
                                        " ( " & _
                                        " :P_PERIOD " & _
                                        " , :P_INDIVIDUAL_AMT " & _
                                        " , :P_INE_ID " & _
                                        " , :P_INDIV_EOB_ID " & _
                                        " , :P_ACC_ID " & _
                                        " , :P_ACCR_TYP_ID " & _
                                        " , :P_PLN_CLM_INFO_ID " & _
                                    " )  " & _
                                   " RETURNING " & _
                                        " pln_acc_id " & _
                                   " INTO " & _
                                        " :P_PLN_ACC_ID ; " & _
                             " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                    " UPDATE " & _
                                        " plan_accumulators  " & _
                                    " SET " & _
                                        "   period		    = :P_PERIOD " & _
                                        " , individual_amt  = :P_INDIVIDUAL_AMT " & _
                                        " , ine_id	        = :P_INE_ID " & _
                                        " , indiv_eob_id 	= :P_INDIV_EOB_ID " & _
                                        " , acc_id	        = :P_ACC_ID " & _
                                        " , accr_typ_id	    = :P_ACCR_TYP_ID " & _
                                    " WHERE " & _
                                        " pln_acc_id = :P_PLN_ACC_ID ; " & _
                               " END IF; " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                        " EXCEPTION " & _
                            " WHEN OTHERS THEN " & _
                                " :P_MESSAGE := 'ERROR IN MNG_COPAY_PLAN_ACCUM - ' || SQLERRM ; " & _
                                " ROLLBACK; " & _
                        " END; "

                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
                cmd.Parameters.Add("P_PLN_CLM_INFO_ID", OracleType.Number, 10).Value = plnClmInfoID
                cmd.Parameters.Add("P_PERIOD", OracleType.Number, 5).Value = IIf(period <> "", period, DBNull.Value)
                cmd.Parameters.Add("P_INDIVIDUAL_AMT", OracleType.Number, 14).Value = IIf(indivAmt <> "", indivAmt, DBNull.Value)
                cmd.Parameters.Add("P_ACC_ID", OracleType.Number, 10).Value = acumulatorID
                cmd.Parameters.Add("P_ACCR_TYP_ID", OracleType.Number, 10).Value = accrTypID
                cmd.Parameters.Add("P_INE_ID", OracleType.Number, 10).Value = IIf(inelID <> "", inelID, DBNull.Value)
                cmd.Parameters.Add("P_INDIV_EOB_ID", OracleType.Number, 10).Value = IIf(indivEOBID <> "", indivEOBID, DBNull.Value)
                InsPlnAccID = New OracleParameter("P_PLN_ACC_ID", OracleType.Number, 10)
                InsPlnAccID.Direction = ParameterDirection.InputOutput
                If plnAccID = "" Then
                    InsPlnAccID.Value = DBNull.Value
                Else
                    InsPlnAccID.Value = plnAccID
                End If
                cmd.Parameters.Add(InsPlnAccID)

                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                retVal = String.Format("{0}|{1}", ErrMsg.Value, InsPlnAccID.Value)
            End If

            If Mode = "DELETE" Then
                query = " DELETE FROM plan_accumulators WHERE pln_acc_id = " & plnAccID
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    '' Copay Out of Pocket
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCopayOutOfPocket(ByVal sortExpression As String, ByVal plnAccID As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CopayOutOfPocket)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAddress As New OracleDataAdapter
        Dim dsAddress As New DataSet
        Dim CopayOutOfPocket As New CopayOutOfPocket
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim CopayOutOfPocketList As New System.Collections.Generic.List(Of CopayOutOfPocket)

        If HttpContext.Current.Session("username") Is Nothing Then
            CopayOutOfPocket = New CopayOutOfPocket
            CopayOutOfPocket.ErrMsg = "Session Expired"
            CopayOutOfPocketList.Add(CopayOutOfPocket)
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpressions = " ORDER BY seq "
        End If

        Try
            query = " SELECT     " & _
                        " 			q.*     " & _
                        " 			, Count(*) OVER()                                   HeaderCnt     " & _
                        " 			, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                     " FROM  	 " & _
                        " (   " & _
                            " SELECT " & _
                                         "   pao.acc_oop_id 			CopayaccOopID" & _
                                         " , pao.process_order	        seq " & _
                                         " , pao.accrue_only_flag 		accFlag" & _
                                         " , individual_amt 			indAmt" & _
                                         " , family_amt 			    familyAmt" & _
                                         " , aat.accr_typ_code			accrualType " & _
                                         " , acc.acc_code 			    copayAccCode" & _
                                         " , pao.oop_pln_acc_id         oopPlnAccID" & _
                                  " FROM " & _
                                         " plan_accum_oop	        pao " & _
                                         " JOIN plan_accumulators	pa       ON (pa.pln_acc_id = pao.oop_pln_acc_id) " & _
                                         " JOIN accum_accrual_types aat      ON (aat.accr_typ_id = pa.accr_typ_id) " & _
                                         " JOIN accumulators		acc      ON (acc.acc_id = pa.acc_id) " & _
                                  " WHERE " & _
                                         "pao.pln_acc_id= " & plnAccID & _
                                  "ORDER BY " & _
                                         "seq " & _
                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            con.Open()
            cmd = New OracleCommand(query, con)
            daAddress.SelectCommand = cmd
            daAddress.Fill(dsAddress)

            For Each dr As DataRow In dsAddress.Tables(0).Rows
                CopayOutOfPocket = New CopayOutOfPocket
                CopayOutOfPocket.CopayaccOopID = dr("CopayaccOopID").ToString
                CopayOutOfPocket.oopPlnAccID = dr("oopPlnAccID").ToString
                CopayOutOfPocket.seq = dr("seq").ToString
                CopayOutOfPocket.indAmt = String.Format("{0:n}", dr("indAmt"))
                CopayOutOfPocket.familyAmt = String.Format("{0:n}", dr("familyAmt"))
                CopayOutOfPocket.accFlag = dr("accFlag").ToString
                CopayOutOfPocket.accrualType = dr("accrualType").ToString
                CopayOutOfPocket.copayAccCode = dr("copayAccCode").ToString
                CopayOutOfPocket.ErrMsg = "SUCCESS"
                CopayOutOfPocketList.Add(CopayOutOfPocket)
            Next
        Catch ex As Exception
            CopayOutOfPocket = New CopayOutOfPocket
            CopayOutOfPocket.ErrMsg = ex.Message.Replace("""", "'")
            CopayOutOfPocketList.Add(CopayOutOfPocket)
        Finally
            dsAddress.Clear()
            daAddress.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CopayOutOfPocketList
    End Function

    Public Class CopayOutOfPocket
        Private _CopayaccOopID As String
        Private _oopPlnAccID As String
        Private _seq As String
        Private _indAmt As String
        Private _familyAmt As String
        Private _accFlag As String
        Private _accrualType As String
        Private _copayAccCode As String
        Private _errMsg As String

        Public Property CopayaccOopID() As String
            Get
                Return Me._CopayaccOopID
            End Get
            Set(ByVal value As String)
                If Me._CopayaccOopID <> value Then
                    Me._CopayaccOopID = value
                End If
            End Set
        End Property

        Public Property oopPlnAccID() As String
            Get
                Return Me._oopPlnAccID
            End Get
            Set(ByVal value As String)
                If Me._oopPlnAccID <> value Then
                    Me._oopPlnAccID = value
                End If
            End Set
        End Property

        Public Property seq() As String
            Get
                Return Me._seq
            End Get
            Set(ByVal value As String)
                If Me._seq <> value Then
                    Me._seq = value
                End If
            End Set
        End Property

        Public Property indAmt() As String
            Get
                Return Me._indAmt
            End Get
            Set(ByVal value As String)
                If Me._indAmt <> value Then
                    Me._indAmt = value
                End If
            End Set
        End Property

        Public Property familyAmt() As String
            Get
                Return Me._familyAmt
            End Get
            Set(ByVal value As String)
                If Me._familyAmt <> value Then
                    Me._familyAmt = value
                End If
            End Set
        End Property

        Public Property accFlag() As String
            Get
                Return Me._accFlag
            End Get
            Set(ByVal value As String)
                If Me._accFlag <> value Then
                    Me._accFlag = value
                End If
            End Set
        End Property

        Public Property accrualType() As String
            Get
                Return Me._accrualType
            End Get
            Set(ByVal value As String)
                If Me._accrualType <> value Then
                    Me._accrualType = value
                End If
            End Set
        End Property

        Public Property copayAccCode() As String
            Get
                Return Me._copayAccCode
            End Get
            Set(ByVal value As String)
                If Me._copayAccCode <> value Then
                    Me._copayAccCode = value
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
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function CopayOOPSave(ByVal Mode As String, ByVal accOOPID As String, ByVal plnACCID As String, ByVal oopPlnACCID As String, ByVal seq As String, ByVal accrueFlag As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim ErrMsg, InsAccOOPID As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If

        Try
            con.Open()
            If Mode = "INSERT" Or Mode = "UPDATE" Then
                query = " BEGIN " & _
                            " IF :P_MODE = 'INSERT' THEN " & _
                                " INSERT INTO  " & _
                                    " plan_accum_oop ( " & _
                                    " process_order " & _
                                    " , accrue_only_flag " & _
                                    " , pln_acc_id " & _
                                    " , oop_pln_acc_id " & _
                                    " ) " & _
                                " VALUES ( " & _
                                    " :P_PROCESS_ORDER " & _
                                    " , :P_ACCRUE_ONLY_FLAG " & _
                                    " , :P_PLN_ACC_ID " & _
                                    " , :P_OOP_PLN_ACC_ID " & _
                                         " )  " & _
                                    " RETURNING " & _
                                        " acc_oop_id " & _
                                    " INTO " & _
                                        " :P_ACC_OOP_ID ; " & _
                            " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                " UPDATE " & _
                                    " plan_accum_oop  " & _
                                " SET " & _
                                    "  process_order	= :P_PROCESS_ORDER " & _
                                    ", accrue_only_flag	= :P_ACCRUE_ONLY_FLAG " & _
                                " WHERE " & _
                                    " acc_oop_id = :P_ACC_OOP_ID ; " & _
                             " END IF; " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                        " EXCEPTION " & _
                            " WHEN OTHERS THEN " & _
                                " :P_MESSAGE := 'ERROR IN MNG_COPAY_ACCUM_OOP - ' || SQLERRM ; " & _
                                " ROLLBACK; " & _
                        " END; "

                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
                cmd.Parameters.Add("P_PROCESS_ORDER", OracleType.Number, 3).Value = seq
                cmd.Parameters.Add("P_ACCRUE_ONLY_FLAG", OracleType.VarChar, 1).Value = accrueFlag
                cmd.Parameters.Add("P_PLN_ACC_ID", OracleType.Number, 10).Value = plnACCID
                cmd.Parameters.Add("P_OOP_PLN_ACC_ID", OracleType.Number, 10).Value = oopPlnACCID
                InsAccOOPID = New OracleParameter("P_ACC_OOP_ID", OracleType.Number, 10)
                InsAccOOPID.Direction = ParameterDirection.InputOutput
                If accOOPID = "" Then
                    InsAccOOPID.Value = DBNull.Value
                Else
                    InsAccOOPID.Value = accOOPID
                End If
                cmd.Parameters.Add(InsAccOOPID)

                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                retVal = String.Format("{0}|{1}", ErrMsg.Value, InsAccOOPID.Value)
            End If

            If Mode = "DELETE" Then
                query = " DELETE FROM plan_accum_oop WHERE acc_oop_id  = " & accOOPID
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    '' Out of Pocket 
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetOutOfPocket(ByVal sortExpression As String, ByVal plnClmInfoID As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of OutOfPocket)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daOutOfPocket As New OracleDataAdapter
        Dim dsOutOfPocket As New DataSet
        Dim OutOfPocket As New OutOfPocket
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim OutOfPocketList As New System.Collections.Generic.List(Of OutOfPocket)

        If HttpContext.Current.Session("username") Is Nothing Then
            OutOfPocket = New OutOfPocket
            OutOfPocket.ErrMsg = "Session Expired"
            OutOfPocketList.Add(OutOfPocket)
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If SortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & SortExpression & ""
        Else
            l_sortExpressions = " ORDER BY FamilyMembers "
        End If
        Try
            query = " SELECT     " & _
                        " 			q.*     " & _
                        " 			, Count(*) OVER()                                   HeaderCnt     " & _
                        " 			, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                     " FROM  	 " & _
                        " (   " & _
                            " SELECT " & _
                                    "    pa.pln_acc_id                      OutOfPktPlnPAccID " & _
                                     " , pa.individual_amt                  IndividualAmt " & _
                                    "  , pa.family_amt                      FamilyAmt " & _
                                    "  , pa.no_of_family_members            FamilyMembers " & _
                                    "  , fam_com. eob_code                  FamilyEOB " & _
                                    "  , fam_com.eob_comment                FamilyEOBComment " & _
                                    "  , aat.accr_typ_code                  AccrualType " & _
                                     " , acc.acc_code                       Accumulator " & _
                                    "  , ind_com.eob_code                   IndivEOB " & _
                                     " , ind_com.eob_comment                IndivComment " & _
                                    "  , pa.acc_id                          accID" & _
                                    "  , pa.indiv_eob_id                    indivEOBID" & _
                                    "  , pa.accr_typ_id                     accrTypID" & _
                                    "  , pa.family_eob_id                  familyEOBID" & _
                                " FROM  " & _
                                     " plan_accumulators          pa " & _
                                     " JOIN accum_accrual_types   aat        ON(aat.accr_typ_id = pa.accr_typ_id) " & _
                                     " JOIN accumulators          acc        ON (acc.acc_id = pa.acc_id) " & _
                                     " LEFT JOIN eob_comments     fam_com    ON (fam_com.eob_id = pa.family_eob_id) " & _
                                     " LEFT JOIN eob_comments     ind_com    ON (ind_com.eob_id = pa.indiv_eob_id) " & _
                                " WHERE " & _
                                     " pa.pln_clm_info_id =  " & plnClmInfoID & _
                                     " AND EXISTS " & _
                                           " ( " & _
                                           " SELECT  " & _
                                                " 1  " & _
                                            " FROM  " & _
                                                " accumulators               acc " & _
                                                " JOIN accumulator_types     att ON (att.acc_typ_id = acc.acc_typ_id) " & _
                                            " WHERE  " & _
                                                " acc.acc_id=pa.acc_id  " & _
                                                " AND att.acc_typ_code = 'OOP' " & _
                                           " ) " & _
                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper


            con.Open()
            cmd = New OracleCommand(query, con)
            daOutOfPocket.SelectCommand = cmd
            daOutOfPocket.Fill(dsOutOfPocket)

            For Each dr As DataRow In dsOutOfPocket.Tables(0).Rows
                OutOfPocket = New OutOfPocket
                OutOfPocket.OutOfPktPlnPAccID = dr("OutOfPktPlnPAccID").ToString
                OutOfPocket.accID = dr("accID").ToString
                OutOfPocket.indivEOBID = dr("indivEOBID").ToString
                OutOfPocket.accrTypID = dr("accrTypID").ToString
                OutOfPocket.familyEOBID = dr("familyEOBID").ToString
                OutOfPocket.FamilyMembers = dr("FamilyMembers").ToString
                OutOfPocket.IndividualAmt = String.Format("{0:n}", dr("IndividualAmt"))
                OutOfPocket.FamilyAmt = String.Format("{0:n}", dr("FamilyAmt"))
                OutOfPocket.FamilyEOB = dr("FamilyEOB").ToString
                OutOfPocket.FamilyEOBComment = dr("FamilyEOBComment").ToString
                OutOfPocket.AccrualType = dr("AccrualType").ToString
                OutOfPocket.IndivEOB = dr("IndivEOB").ToString
                OutOfPocket.IndivComment = dr("IndivComment").ToString
                OutOfPocket.Accumulator = dr("Accumulator").ToString
                OutOfPocket.ErrMsg = "SUCCESS"
                OutOfPocketList.Add(OutOfPocket)
            Next
        Catch ex As Exception
            OutOfPocket = New OutOfPocket
            OutOfPocket.ErrMsg = ex.Message.Replace("""", "'")
            OutOfPocketList.Add(OutOfPocket)
        Finally
            dsOutOfPocket.Clear()
            daOutOfPocket.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return OutOfPocketList
    End Function

    Public Class OutOfPocket
        Private _OutOfPktPlnPAccID As String
        Private _accID As String
        Private _indivEOBID As String
        Private _accrTypID As String
        Private _familyEOBID As String
        Private _IndividualAmt As String
        Private _FamilyAmt As String
        Private _FamilyMembers As String
        Private _FamilyEOB As String
        Private _FamilyEOBComment As String
        Private _AccrualType As String
        Private _Accumulator As String
        Private _IndivEOB As String
        Private _IndivComment As String
        Private _errMsg As String

        Public Property OutOfPktPlnPAccID() As String
            Get
                Return Me._OutOfPktPlnPAccID
            End Get
            Set(ByVal value As String)
                If Me._OutOfPktPlnPAccID <> value Then
                    Me._OutOfPktPlnPAccID = value
                End If
            End Set
        End Property

        Public Property accID() As String
            Get
                Return Me._accID
            End Get
            Set(ByVal value As String)
                If Me._accID <> value Then
                    Me._accID = value
                End If
            End Set
        End Property

        Public Property indivEOBID() As String
            Get
                Return Me._indivEOBID
            End Get
            Set(ByVal value As String)
                If Me._indivEOBID <> value Then
                    Me._indivEOBID = value
                End If
            End Set
        End Property

        Public Property accrTypID() As String
            Get
                Return Me._accrTypID
            End Get
            Set(ByVal value As String)
                If Me._accrTypID <> value Then
                    Me._accrTypID = value
                End If
            End Set
        End Property

        Public Property familyEOBID() As String
            Get
                Return Me._familyEOBID
            End Get
            Set(ByVal value As String)
                If Me._familyEOBID <> value Then
                    Me._familyEOBID = value
                End If
            End Set
        End Property

        Public Property IndividualAmt() As String
            Get
                Return Me._IndividualAmt
            End Get
            Set(ByVal value As String)
                If Me._IndividualAmt <> value Then
                    Me._IndividualAmt = value
                End If
            End Set
        End Property

        Public Property FamilyAmt() As String
            Get
                Return Me._FamilyAmt
            End Get
            Set(ByVal value As String)
                If Me._FamilyAmt <> value Then
                    Me._FamilyAmt = value
                End If
            End Set
        End Property

        Public Property FamilyMembers() As String
            Get
                Return Me._FamilyMembers
            End Get
            Set(ByVal value As String)
                If Me._FamilyMembers <> value Then
                    Me._FamilyMembers = value
                End If
            End Set
        End Property

        Public Property FamilyEOB() As String
            Get
                Return Me._FamilyEOB
            End Get
            Set(ByVal value As String)
                If Me._FamilyEOB <> value Then
                    Me._FamilyEOB = value
                End If
            End Set
        End Property

        Public Property FamilyEOBComment() As String
            Get
                Return Me._FamilyEOBComment
            End Get
            Set(ByVal value As String)
                If Me._FamilyEOBComment <> value Then
                    Me._FamilyEOBComment = value
                End If
            End Set
        End Property

        Public Property AccrualType() As String
            Get
                Return Me._AccrualType
            End Get
            Set(ByVal value As String)
                If Me._AccrualType <> value Then
                    Me._AccrualType = value
                End If
            End Set
        End Property

        Public Property Accumulator() As String
            Get
                Return Me._Accumulator
            End Get
            Set(ByVal value As String)
                If Me._Accumulator <> value Then
                    Me._Accumulator = value
                End If
            End Set
        End Property

        Public Property IndivEOB() As String
            Get
                Return Me._IndivEOB
            End Get
            Set(ByVal value As String)
                If Me._IndivEOB <> value Then
                    Me._IndivEOB = value
                End If
            End Set
        End Property

        Public Property IndivComment() As String
            Get
                Return Me._IndivComment
            End Get
            Set(ByVal value As String)
                If Me._IndivComment <> value Then
                    Me._IndivComment = value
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
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function OutOfPocketSave(ByVal Mode As String, ByVal PlnAccOOPID As String, ByVal plnClmInfoID As String, ByVal oopAccumID As String, ByVal oopAccrTypID As String, ByVal oopIndivAmt As String, ByVal oopFamilyAmt As String, ByVal oopNoOfMember As String, ByVal oopIndivEOBID As String, ByVal oopFamilyEOBID As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim ErrMsg, InsOOPID As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If

        Try
            con.Open()
            If Mode = "INSERT" Or Mode = "UPDATE" Then
                query = " BEGIN " & _
                             " IF :P_MODE = 'INSERT' THEN " & _
                                  " INSERT INTO " & _
                                   " plan_accumulators ( " & _
                                        " individual_amt " & _
                                        " , family_amt " & _
                                        " , no_of_family_members " & _
                                        " , family_eob_id " & _
                                        " , acc_id " & _
                                        " , accr_typ_id " & _
                                        " , indiv_eob_id " & _
                                        " , pln_clm_info_id " & _
                                    " ) " & _
                                   " VALUES " & _
                                    " ( " & _
                                        " :P_INDIVIDUAL_AMT " & _
                                        " , :P_FAMILY_AMT " & _
                                        " , :P_NO_OF_FAMILY_MEMBERS " & _
                                        " , :P_FAMILY_EOB_ID " & _
                                        " , :P_ACC_ID " & _
                                        " , :P_ACCR_TYP_ID " & _
                                        " , :P_INDIV_EOB_ID " & _
                                        " , :P_PLN_CLM_INFO_ID " & _
                                    " ) " & _
                                " RETURNING  " & _
                                    " pln_acc_id " & _
                                " INTO " & _
                                    " :P_PLN_ACC_ID ; " & _
                             " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                  " UPDATE " & _
                                        " plan_accumulators " & _
                                  " SET " & _
                                       " individual_amt         = :P_INDIVIDUAL_AMT " & _
                                       " , family_amt 	        = :P_FAMILY_AMT " & _
                                       " , no_of_family_members = :P_NO_OF_FAMILY_MEMBERS " & _
                                       " , family_eob_id 	    = :P_FAMILY_EOB_ID " & _
                                       " , acc_id 		        = :P_ACC_ID " & _
                                       " , accr_typ_id 	        = :P_ACCR_TYP_ID " & _
                                       " , indiv_eob_id	        = :P_INDIV_EOB_ID " & _
                                  " WHERE " & _
                                       " pln_acc_id =  :P_PLN_ACC_ID ; " & _
                              " END IF; " & _
                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                                    " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'ERROR IN MNG_OOP_PLAN_ACCUM - ' || SQLERRM ; " & _
                                            " ROLLBACK; " & _
                                    " END; "

                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
                cmd.Parameters.Add("P_PLN_CLM_INFO_ID", OracleType.Number, 10).Value = plnClmInfoID
                cmd.Parameters.Add("P_NO_OF_FAMILY_MEMBERS", OracleType.Number, 2).Value = IIf(oopNoOfMember <> "", oopNoOfMember, DBNull.Value)
                cmd.Parameters.Add("P_INDIVIDUAL_AMT", OracleType.Number, 14).Value = IIf(oopIndivAmt <> "", oopIndivAmt, DBNull.Value)
                cmd.Parameters.Add("P_FAMILY_AMT", OracleType.Number, 14).Value = IIf(oopFamilyAmt <> "", oopFamilyAmt, DBNull.Value)
                cmd.Parameters.Add("P_ACC_ID", OracleType.Number, 10).Value = oopAccumID
                cmd.Parameters.Add("P_ACCR_TYP_ID", OracleType.Number, 10).Value = oopAccrTypID
                cmd.Parameters.Add("P_FAMILY_EOB_ID", OracleType.Number, 10).Value = IIf(oopFamilyEOBID <> "", oopFamilyEOBID, DBNull.Value)
                cmd.Parameters.Add("P_INDIV_EOB_ID", OracleType.Number, 10).Value = IIf(oopIndivEOBID <> "", oopIndivEOBID, DBNull.Value)
                InsOOPID = New OracleParameter("P_PLN_ACC_ID", OracleType.Number, 10)
                InsOOPID.Direction = ParameterDirection.InputOutput
                If PlnAccOOPID = "" Then
                    InsOOPID.Value = DBNull.Value
                Else
                    InsOOPID.Value = PlnAccOOPID
                End If
                cmd.Parameters.Add(InsOOPID)

                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                retVal = String.Format("{0}|{1}", ErrMsg.Value, InsOOPID.Value)
            End If

            If Mode = "DELETE" Then
                query = " DELETE FROM plan_accumulators WHERE pln_acc_id  = " & PlnAccOOPID
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    '' Deductible
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetDeductible(ByVal sortExpression As String, ByVal plnClmInfoID As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Deductibles)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daDeductible As New OracleDataAdapter
        Dim dsDeductible As New DataSet
        Dim Deductibles As New Deductibles
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim DeductiblesList As New System.Collections.Generic.List(Of Deductibles)

        If HttpContext.Current.Session("username") Is Nothing Then
            Deductibles = New Deductibles
            Deductibles.ErrMsg = "Session Expired"
            DeductiblesList.Add(Deductibles)
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpressions = " ORDER BY period "
        End If

        Try
            query = " SELECT     " & _
                        " 			q.*     " & _
                        " 			, Count(*) OVER()                                   HeaderCnt     " & _
                        " 			, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                     " FROM  	 " & _
                        " (   " & _
                            " SELECT " & _
                                    " pa.pln_acc_id          	      DedPlnAccId " & _
                                    " , pa.period                     Period " & _
                                    " , pa.individual_amt             IndividualAmt " & _
                                    " , pa.family_amt                 FamilyAmt " & _
                                    " , pa.no_of_family_members       FamilyMembers " & _
                                    " , pa.individual_unit            IndividualUnit " & _
                                    " , pa.family_unit                FamilyUnit " & _
                                    " , fam_eob.eob_code              FamilyEOB " & _
                                    " , fam_eob.eob_comment           FamilyComment " & _
                                    " , acc.acc_code                  Accumulator " & _
                                    " , aat.accr_typ_code             AccrualType " & _
                                    " , ind_eob.eob_code              IndividualEOB " & _
                                    " , ind_eob.eob_comment           IndividualComment " & _
                                    " , pa.acc_id                     accID" & _
                                    " , pa.indiv_eob_id               indivEOBID" & _
                                    " , pa.accr_typ_id                accrTypID" & _
                                    " , pa.family_eob_id              familyEOBID" & _
                            " FROM " & _
                                    " plan_accumulators 		pa " & _
                                     " JOIN accum_accrual_types	aat       ON(aat.accr_typ_id = pa.accr_typ_id) " & _
                                     " JOIN accumulators		acc       ON (acc.acc_id = pa.acc_id) " & _
                                     " LEFT JOIN eob_comments	fam_eob   ON (fam_eob.eob_id = pa.family_eob_id) " & _
                                     " LEFT JOIN eob_comments	ind_eob   ON (ind_eob .eob_id = pa.indiv_eob_id) " & _
                            " WHERE " & _
                                 " pln_clm_info_id = " & plnClmInfoID & _
                                 " AND EXISTS " & _
                               " ( " & _
                                      "  SELECT " & _
                                              "  1" & _
                                      "  FROM " & _
                                              "  accumulators               acc " & _
                                               " JOIN accumulator_types     att ON (att.acc_typ_id = acc.acc_typ_id) " & _
                                       " WHERE " & _
                                              "  acc.acc_id=pa.acc_id " & _
                                                " AND att.acc_typ_code = 'DED' " & _
                               " ) " & _
                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            con.Open()
            cmd = New OracleCommand(query, con)
            daDeductible.SelectCommand = cmd
            daDeductible.Fill(dsDeductible)

            For Each dr As DataRow In dsDeductible.Tables(0).Rows
                Deductibles = New Deductibles
                Deductibles.DedPlnAccId = dr("DedPlnAccId").ToString
                Deductibles.accID = dr("accID").ToString
                Deductibles.indivEOBID = dr("indivEOBID").ToString
                Deductibles.accrTypID = dr("accrTypID").ToString
                Deductibles.familyEOBID = dr("familyEOBID").ToString
                Deductibles.IndividualAmt = String.Format("{0:n}", dr("IndividualAmt"))
                Deductibles.FamilyAmt = String.Format("{0:n}", dr("FamilyAmt"))
                Deductibles.Period = dr("Period").ToString
                Deductibles.FamilyMembers = dr("FamilyMembers").ToString
                Deductibles.IndividualUnit = dr("IndividualUnit").ToString
                Deductibles.FamilyUnit = dr("FamilyUnit").ToString
                Deductibles.FamilyEOB = dr("FamilyEOB").ToString
                Deductibles.FamilyComment = dr("FamilyComment").ToString
                Deductibles.Accumulator = dr("Accumulator").ToString
                Deductibles.AccrualType = dr("AccrualType").ToString
                Deductibles.IndividualEOB = dr("IndividualEOB").ToString
                Deductibles.IndividualComment = dr("IndividualComment").ToString
                Deductibles.ErrMsg = "SUCCESS"
                DeductiblesList.Add(Deductibles)
            Next
        Catch ex As Exception
            Deductibles = New Deductibles
            Deductibles.ErrMsg = ex.Message.Replace("""", "'")
            DeductiblesList.Add(Deductibles)
        Finally
            dsDeductible.Clear()
            daDeductible.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return DeductiblesList
    End Function

    Public Class Deductibles
        Private _DedPlnAccId As String
        Private _accID As String
        Private _indivEOBID As String
        Private _accrTypID As String
        Private _familyEOBID As String
        Private _IndividualAmt As String
        Private _FamilyAmt As String
        Private _Period As String
        Private _FamilyMembers As String
        Private _IndividualUnit As String
        Private _FamilyEOB As String
        Private _FamilyComment As String
        Private _Accumulator As String
        Private _AccrualType As String
        Private _IndividualEOB As String
        Private _IndividualComment As String
        Private _FamilyUnit As String
        Private _errMsg As String

        Public Property DedPlnAccId() As String
            Get
                Return Me._DedPlnAccId
            End Get
            Set(ByVal value As String)
                If Me._DedPlnAccId <> value Then
                    Me._DedPlnAccId = value
                End If
            End Set
        End Property

        Public Property accID() As String
            Get
                Return Me._accID
            End Get
            Set(ByVal value As String)
                If Me._accID <> value Then
                    Me._accID = value
                End If
            End Set
        End Property

        Public Property indivEOBID() As String
            Get
                Return Me._indivEOBID
            End Get
            Set(ByVal value As String)
                If Me._indivEOBID <> value Then
                    Me._indivEOBID = value
                End If
            End Set
        End Property

        Public Property accrTypID() As String
            Get
                Return Me._accrTypID
            End Get
            Set(ByVal value As String)
                If Me._accrTypID <> value Then
                    Me._accrTypID = value
                End If
            End Set
        End Property

        Public Property familyEOBID() As String
            Get
                Return Me._familyEOBID
            End Get
            Set(ByVal value As String)
                If Me._familyEOBID <> value Then
                    Me._familyEOBID = value
                End If
            End Set
        End Property

        Public Property Period() As String
            Get
                Return Me._Period
            End Get
            Set(ByVal value As String)
                If Me._Period <> value Then
                    Me._Period = value
                End If
            End Set
        End Property

        Public Property FamilyMembers() As String
            Get
                Return Me._FamilyMembers
            End Get
            Set(ByVal value As String)
                If Me._FamilyMembers <> value Then
                    Me._FamilyMembers = value
                End If
            End Set
        End Property

        Public Property IndividualAmt() As String
            Get
                Return Me._IndividualAmt
            End Get
            Set(ByVal value As String)
                If Me._IndividualAmt <> value Then
                    Me._IndividualAmt = value
                End If
            End Set
        End Property

        Public Property FamilyAmt() As String
            Get
                Return Me._FamilyAmt
            End Get
            Set(ByVal value As String)
                If Me._FamilyAmt <> value Then
                    Me._FamilyAmt = value
                End If
            End Set
        End Property

        Public Property IndividualUnit() As String
            Get
                Return Me._IndividualUnit
            End Get
            Set(ByVal value As String)
                If Me._IndividualUnit <> value Then
                    Me._IndividualUnit = value
                End If
            End Set
        End Property

        Public Property FamilyEOB() As String
            Get
                Return Me._FamilyEOB
            End Get
            Set(ByVal value As String)
                If Me._FamilyEOB <> value Then
                    Me._FamilyEOB = value
                End If
            End Set
        End Property

        Public Property FamilyComment() As String
            Get
                Return Me._FamilyComment
            End Get
            Set(ByVal value As String)
                If Me._FamilyComment <> value Then
                    Me._FamilyComment = value
                End If
            End Set
        End Property

        Public Property Accumulator() As String
            Get
                Return Me._Accumulator
            End Get
            Set(ByVal value As String)
                If Me._Accumulator <> value Then
                    Me._Accumulator = value
                End If
            End Set
        End Property

        Public Property AccrualType() As String
            Get
                Return Me._AccrualType
            End Get
            Set(ByVal value As String)
                If Me._AccrualType <> value Then
                    Me._AccrualType = value
                End If
            End Set
        End Property

        Public Property IndividualEOB() As String
            Get
                Return Me._IndividualEOB
            End Get
            Set(ByVal value As String)
                If Me._IndividualEOB <> value Then
                    Me._IndividualEOB = value
                End If
            End Set
        End Property

        Public Property IndividualComment() As String
            Get
                Return Me._IndividualComment
            End Get
            Set(ByVal value As String)
                If Me._IndividualComment <> value Then
                    Me._IndividualComment = value
                End If
            End Set
        End Property

        Public Property FamilyUnit() As String
            Get
                Return Me._FamilyUnit
            End Get
            Set(ByVal value As String)
                If Me._FamilyUnit <> value Then
                    Me._FamilyUnit = value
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
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function DeductiblesSave(ByVal Mode As String, ByVal DedplnAccID As String, ByVal plnClmInfoID As String, ByVal DedacumulatorID As String, ByVal DedaccrTypID As String, ByVal Dedperiod As String, ByVal DedindivAmt As String, ByVal DedFamilyAmt As String, ByVal DedNoOfMem As String, ByVal DedIndivUnit As String, ByVal DedFamilyUnit As String, ByVal DedindivEOBID As String, ByVal DedFamilyEOBID As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim ErrMsg, InsDedPlnAccID As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If

        Try
            con.Open()
            If Mode = "INSERT" Or Mode = "UPDATE" Then
                query = " BEGIN " & _
                             " IF :P_MODE = 'INSERT' THEN " & _
                                " INSERT INTO  " & _
                                    " plan_accumulators ( " & _
                                        " accr_typ_id " & _
                                        " , period " & _
                                        " , individual_amt " & _
                                        " , family_amt " & _
                                        " , no_of_family_members " & _
                                        " , individual_unit " & _
                                        " , family_unit " & _
                                        " , family_eob_id " & _
                                        " , acc_id " & _
                                        " , indiv_eob_id " & _
                                        " , pln_clm_info_id " & _
                                        " ) " & _
                               " VALUES " & _
                                    " ( " & _
                                    " :P_ACCR_TYP_ID " & _
                                    " , :P_PERIOD " & _
                                    " , :P_INDIVIDUAL_AMT " & _
                                    " , :P_FAMILY_AMT " & _
                                    " , :P_NO_OF_FAMILY_MEMBERS " & _
                                    " , :P_INDIVIDUAL_UNIT " & _
                                    " , :P_FAMILY_UNIT " & _
                                    " , :P_FAMILY_EOB_ID " & _
                                    " , :P_ACC_ID " & _
                                    " , :P_INDIV_EOB_ID " & _
                                    " , :P_PLN_CLM_INFO_ID	 " & _
                                    " )  " & _
                                " RETURNING " & _
                                    " pln_acc_id " & _
                                 " INTO " & _
                                    " :P_PLN_ACC_ID ; " & _
                             " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                " UPDATE " & _
                                    " plan_accumulators  " & _
                                " SET " & _
                                   " accr_typ_id 	   	= :P_ACCR_TYP_ID " & _
                                   " , period		   	= :P_PERIOD " & _
                                   " , individual_amt  	   	= :P_INDIVIDUAL_AMT " & _
                                   " , family_amt	   	= :P_FAMILY_AMT " & _
                                   " , no_of_family_members	= :P_NO_OF_FAMILY_MEMBERS " & _
                                   " , individual_unit		= :P_INDIVIDUAL_UNIT " & _
                                   " , family_unit		= :P_FAMILY_UNIT " & _
                                   " , family_eob_id		= :P_FAMILY_EOB_ID " & _
                                   " , acc_id	  		= :P_ACC_ID " & _
                                   " , indiv_eob_id 	  	= :P_INDIV_EOB_ID " & _
                                " WHERE " & _
                                    " pln_acc_id = :P_PLN_ACC_ID ; " & _
                               " END IF; " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                                " EXCEPTION " & _
                                    " WHEN OTHERS THEN " & _
                                        " :P_MESSAGE := 'ERROR IN MNG_DED_PLAN_ACCUM - ' || SQLERRM ; " & _
                                        " ROLLBACK; " & _
                            " END; "

                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
                cmd.Parameters.Add("P_PLN_CLM_INFO_ID", OracleType.Number, 10).Value = plnClmInfoID
                cmd.Parameters.Add("P_PERIOD", OracleType.Number, 5).Value = IIf(Dedperiod <> "", Dedperiod, DBNull.Value)
                cmd.Parameters.Add("P_INDIVIDUAL_AMT", OracleType.Number, 14).Value = IIf(DedindivAmt <> "", DedindivAmt, DBNull.Value)
                cmd.Parameters.Add("P_FAMILY_AMT", OracleType.Number, 14).Value = IIf(DedFamilyAmt <> "", DedFamilyAmt, DBNull.Value)
                cmd.Parameters.Add("P_NO_OF_FAMILY_MEMBERS", OracleType.Number, 14).Value = IIf(DedNoOfMem <> "", DedNoOfMem, DBNull.Value)
                cmd.Parameters.Add("P_INDIVIDUAL_UNIT", OracleType.Number, 5).Value = IIf(DedIndivUnit <> "", DedIndivUnit, DBNull.Value)
                cmd.Parameters.Add("P_FAMILY_UNIT", OracleType.Number, 5).Value = IIf(DedFamilyUnit <> "", DedFamilyUnit, DBNull.Value)
                cmd.Parameters.Add("P_ACC_ID", OracleType.Number, 10).Value = DedacumulatorID
                cmd.Parameters.Add("P_ACCR_TYP_ID", OracleType.Number, 10).Value = DedaccrTypID
                cmd.Parameters.Add("P_FAMILY_EOB_ID", OracleType.Number, 10).Value = IIf(DedFamilyEOBID <> "", DedFamilyEOBID, DBNull.Value)
                cmd.Parameters.Add("P_INDIV_EOB_ID", OracleType.Number, 10).Value = IIf(DedindivEOBID <> "", DedindivEOBID, DBNull.Value)
                InsDedPlnAccID = New OracleParameter("P_PLN_ACC_ID", OracleType.Number, 10)
                InsDedPlnAccID.Direction = ParameterDirection.InputOutput
                If DedplnAccID = "" Then
                    InsDedPlnAccID.Value = DBNull.Value
                Else
                    InsDedPlnAccID.Value = DedplnAccID
                End If
                cmd.Parameters.Add(InsDedPlnAccID)

                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                retVal = String.Format("{0}|{1}", ErrMsg.Value, InsDedPlnAccID.Value)
            End If

            If Mode = "DELETE" Then
                query = " DELETE FROM plan_accumulators WHERE pln_acc_id = " & DedplnAccID
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    ''Deductible Out Of Pocket
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetDeductibleOOP(ByVal sortExpression As String, ByVal plnAccID As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of DeductibleOutOfPocket)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daDedOOP As New OracleDataAdapter
        Dim dsDedOOP As New DataSet
        Dim DeductibleOutOfPocket As New DeductibleOutOfPocket
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim DeductibleOutOfPocketList As New System.Collections.Generic.List(Of DeductibleOutOfPocket)

        If HttpContext.Current.Session("username") Is Nothing Then
            DeductibleOutOfPocket = New DeductibleOutOfPocket
            DeductibleOutOfPocket.ErrMsg = "Session Expired"
            DeductibleOutOfPocketList.Add(DeductibleOutOfPocket)
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpressions = " ORDER BY seq "
        End If


        Try
            query = " SELECT     " & _
                        " 			q.*     " & _
                        " 			, Count(*) OVER()                                   HeaderCnt     " & _
                        " 			, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                     " FROM  	 " & _
                        " (   " & _
                            " SELECT " & _
                                     " pao.acc_oop_id		    DedAccOopId " & _
                                     " , pao.process_order		seq " & _
                                     " , pao.accrue_only_flag	AccrueOnlyFlag " & _
                                     " , pa.individual_amt		IndividualAmt " & _
                                     " , pa.family_amt		    familyAmt " & _
                                     " , aat.accr_typ_code		AccrualType " & _
                                     " , acc.acc_code		    OOP " & _
                                     " , pao.oop_pln_acc_id     DedoopPlnAccID" & _
                                " FROM " & _
                                     " plan_accum_oop	pao " & _
                                     " JOIN plan_accumulators	pa	ON (pa.pln_acc_id = pao.oop_pln_acc_id) " & _
                                     " JOIN accum_accrual_types	aat	ON(aat.accr_typ_id = pa.accr_typ_id) " & _
                                     " JOIN accumulators		acc       ON (acc.acc_id = pa.acc_id) " & _
                                " WHERE " & _
                                    " pao.pln_acc_id = " & plnAccID & _
                                " ORDER BY " & _
                                    " seq " & _
                                    " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            con.Open()
            cmd = New OracleCommand(query, con)
            daDedOOP.SelectCommand = cmd
            daDedOOP.Fill(dsDedOOP)

            For Each dr As DataRow In dsDedOOP.Tables(0).Rows
                DeductibleOutOfPocket = New DeductibleOutOfPocket
                DeductibleOutOfPocket.DedAccOopId = dr("DedAccOopId").ToString
                DeductibleOutOfPocket.DedoopPlnAccID = dr("DedoopPlnAccID").ToString
                DeductibleOutOfPocket.seq = dr("seq").ToString
                DeductibleOutOfPocket.IndividualAmt = String.Format("{0:n}", dr("IndividualAmt"))
                DeductibleOutOfPocket.familyAmt = String.Format("{0:n}", dr("familyAmt"))
                DeductibleOutOfPocket.AccrueOnlyFlag = dr("AccrueOnlyFlag").ToString
                DeductibleOutOfPocket.AccrualType = dr("AccrualType").ToString
                DeductibleOutOfPocket.OOP = dr("OOP").ToString
                DeductibleOutOfPocket.ErrMsg = "SUCCESS"
                DeductibleOutOfPocketList.Add(DeductibleOutOfPocket)
            Next
        Catch ex As Exception
            DeductibleOutOfPocket = New DeductibleOutOfPocket
            DeductibleOutOfPocket.ErrMsg = ex.Message.Replace("""", "'")
            DeductibleOutOfPocketList.Add(DeductibleOutOfPocket)
        Finally
            dsDedOOP.Clear()
            daDedOOP.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return DeductibleOutOfPocketList
    End Function

    Public Class DeductibleOutOfPocket
        Private _DedAccOopId As String
        Private _DedoopPlnAccID As String
        Private _seq As String
        Private _IndividualAmt As String
        Private _familyAmt As String
        Private _AccrueOnlyFlag As String
        Private _AccrualType As String
        Private _OOP As String
        Private _errMsg As String

        Public Property DedAccOopId() As String
            Get
                Return Me._DedAccOopId
            End Get
            Set(ByVal value As String)
                If Me._DedAccOopId <> value Then
                    Me._DedAccOopId = value
                End If
            End Set
        End Property

        Public Property DedoopPlnAccID() As String
            Get
                Return Me._DedoopPlnAccID
            End Get
            Set(ByVal value As String)
                If Me._DedoopPlnAccID <> value Then
                    Me._DedoopPlnAccID = value
                End If
            End Set
        End Property

        Public Property seq() As String
            Get
                Return Me._seq
            End Get
            Set(ByVal value As String)
                If Me._seq <> value Then
                    Me._seq = value
                End If
            End Set
        End Property

        Public Property IndividualAmt() As String
            Get
                Return Me._IndividualAmt
            End Get
            Set(ByVal value As String)
                If Me._IndividualAmt <> value Then
                    Me._IndividualAmt = value
                End If
            End Set
        End Property

        Public Property familyAmt() As String
            Get
                Return Me._familyAmt
            End Get
            Set(ByVal value As String)
                If Me._familyAmt <> value Then
                    Me._familyAmt = value
                End If
            End Set
        End Property

        Public Property AccrueOnlyFlag() As String
            Get
                Return Me._AccrueOnlyFlag
            End Get
            Set(ByVal value As String)
                If Me._AccrueOnlyFlag <> value Then
                    Me._AccrueOnlyFlag = value
                End If
            End Set
        End Property

        Public Property AccrualType() As String
            Get
                Return Me._AccrualType
            End Get
            Set(ByVal value As String)
                If Me._AccrualType <> value Then
                    Me._AccrualType = value
                End If
            End Set
        End Property

        Public Property OOP() As String
            Get
                Return Me._OOP
            End Get
            Set(ByVal value As String)
                If Me._OOP <> value Then
                    Me._OOP = value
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
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function DeductiblesOOPSave(ByVal Mode As String, ByVal DedaccOOPID As String, ByVal DedplnACCID As String, ByVal DedoopPlnACCID As String, ByVal Dedseq As String, ByVal DedaccrueFlag As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim ErrMsg, InsDedAccOOPID As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If

        Try
            con.Open()
            If Mode = "INSERT" Or Mode = "UPDATE" Then
                query = " BEGIN " & _
                             " IF :P_MODE = 'INSERT' THEN " & _
                                  " INSERT INTO  " & _
                                       " plan_accum_oop ( " & _
                                        " process_order " & _
                                        " , accrue_only_flag " & _
                                        " , pln_acc_id " & _
                                        " , oop_pln_acc_id " & _
                                        ")" & _
                                    " VALUES ( " & _
                                        " :P_PROCESS_ORDER " & _
                                        " , :P_ACCRUE_ONLY_FLAG " & _
                                        " , :P_PLN_ACC_ID " & _
                                        " , :P_OOP_PLN_ACC_ID " & _
                                        " )  " & _
                                       " RETURNING " & _
                                        " acc_oop_id " & _
                                       " INTO " & _
                                        " :P_ACC_OOP_ID ;	 " & _
                                 " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                      " UPDATE " & _
                                            " plan_accum_oop  " & _
                                      " SET " & _
                                           " process_order		= :P_PROCESS_ORDER " & _
                                           " , accrue_only_flag	= :P_ACCRUE_ONLY_FLAG " & _
                                      " WHERE " & _
                                            " acc_oop_id = :P_ACC_OOP_ID ; " & _
                             " END IF; " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                        " EXCEPTION " & _
                            " WHEN OTHERS THEN " & _
                                " :P_MESSAGE := 'ERROR IN MNG_DED_ACCUM_OOP - ' || SQLERRM ; " & _
                                " ROLLBACK; " & _
                        " END; "

                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
                cmd.Parameters.Add("P_PROCESS_ORDER", OracleType.Number, 3).Value = Dedseq
                cmd.Parameters.Add("P_ACCRUE_ONLY_FLAG", OracleType.VarChar, 1).Value = DedaccrueFlag
                cmd.Parameters.Add("P_PLN_ACC_ID", OracleType.Number, 10).Value = DedplnACCID
                cmd.Parameters.Add("P_OOP_PLN_ACC_ID", OracleType.Number, 10).Value = IIf(DedoopPlnACCID <> "", DedoopPlnACCID, DBNull.Value)
                InsDedAccOOPID = New OracleParameter("P_ACC_OOP_ID", OracleType.Number, 10)
                InsDedAccOOPID.Direction = ParameterDirection.InputOutput
                If DedaccOOPID = "" Then
                    InsDedAccOOPID.Value = DBNull.Value
                Else
                    InsDedAccOOPID.Value = DedaccOOPID
                End If
                cmd.Parameters.Add(InsDedAccOOPID)

                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                retVal = String.Format("{0}|{1}", ErrMsg.Value, InsDedAccOOPID.Value)
            End If

            If Mode = "DELETE" Then
                query = " DELETE FROM plan_accum_oop WHERE acc_oop_id  = " & DedaccOOPID
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    ''CoInsurance
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCoInsurance(ByVal sortExpression As String, ByVal plnClmInfoID As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CoInsurance)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daCoInsurance As New OracleDataAdapter
        Dim dsCoInsurance As New DataSet
        Dim CoInsurance As New CoInsurance
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim CoInsuranceList As New System.Collections.Generic.List(Of CoInsurance)

        If HttpContext.Current.Session("username") Is Nothing Then
            CoInsurance = New CoInsurance
            CoInsurance.ErrMsg = "Session Expired"
            CoInsuranceList.Add(CoInsurance)
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpressions = " ORDER BY Accumulator "
        End If

        Try
            query = " SELECT     " & _
                        " 			q.*     " & _
                        " 			, Count(*) OVER()                                   HeaderCnt     " & _
                        " 			, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                     " FROM  	 " & _
                        " (   " & _
                            " SELECT " & _
                                        "  pa.pln_acc_id		CoInsplnAccId " & _
                                        " , pa.accr_typ_id		accrTypId " & _
                                        " , pa.acc_id			accID " & _
                                        " , pa.indiv_eob_id		indivEOBId " & _
                                        " , pa.family_eob_id	famEOBId " & _
                                        " , pa.ine_id			ineId " & _
                                        " , DECODE ((pa.co_in_type), 'O','OOP Amount','C','Considered Amount')		Type " & _
                                        " , eci.eob_code        IndivEOB " & _
                                        " , eci.eob_comment		IndivEOBComment " & _
                                        " , ic.ine_code			InelCode " & _
                                        " , ic.ine_comment 		InelComment " & _
                                        " , aat.accr_typ_code	AccrualType " & _
                                        " , ecf.eob_code        FamilyEOB " & _
                                        " , ecf.eob_comment		FamilyEOBComment " & _
                                        " , a.acc_code			Accumulator " & _
                                " FROM " & _
                                        " plan_accumulators pa " & _
                                        " JOIN accum_accrual_types aat      ON (aat.accr_typ_id = pa.accr_typ_id) " & _
                                        " JOIN accumulators a               ON (a.acc_id = pa.acc_id) " & _
                                        " LEFT JOIN eob_comments eci        ON (eci.eob_id = pa.indiv_eob_id) " & _
                                        " LEFT JOIN ineligible_codes ic     ON (ic.ine_id = pa.ine_id) " & _
                                        " LEFT JOIN eob_comments ecf        ON (ecf.eob_id = pa.family_eob_id) " & _
                                " WHERE " & _
                                        " pln_clm_info_id = " & plnClmInfoID & _
                                        " AND EXISTS " & _
                                            " (SELECT " & _
                                                    "  1 " & _
                                            " FROM " & _
                                                    " accumulators a " & _
                                                    " JOIN accumulator_types at ON (at.acc_typ_id = a.acc_typ_id) " & _
                                            " WHERE " & _
                                                    " a.acc_id=pa.acc_id " & _
                                                    " and at.acc_typ_code = 'CO-INS' " & _
                                            " ) " & _
                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper


            con.Open()
            cmd = New OracleCommand(query, con)
            daCoInsurance.SelectCommand = cmd
            daCoInsurance.Fill(dsCoInsurance)

            For Each dr As DataRow In dsCoInsurance.Tables(0).Rows
                CoInsurance = New CoInsurance
                CoInsurance.CoInsplnAccId = dr("CoInsplnAccId").ToString
                CoInsurance.accrTypId = dr("accrTypId").ToString
                CoInsurance.accID = dr("accID").ToString
                CoInsurance.indivEOBId = dr("indivEOBId").ToString
                CoInsurance.famEOBId = dr("famEOBId").ToString
                CoInsurance.ineId = dr("ineId").ToString
                CoInsurance.Type = dr("Type").ToString
                CoInsurance.IndivEOB = dr("IndivEOB").ToString
                CoInsurance.IndivEOBComment = dr("IndivEOBComment").ToString
                CoInsurance.InelCode = dr("InelCode").ToString
                CoInsurance.InelComment = dr("InelComment").ToString
                CoInsurance.AccrualType = dr("AccrualType").ToString
                CoInsurance.FamilyEOB = dr("FamilyEOB").ToString
                CoInsurance.FamilyEOBComment = dr("FamilyEOBComment").ToString
                CoInsurance.Accumulator = dr("Accumulator").ToString
                CoInsurance.ErrMsg = "SUCCESS"
                CoInsuranceList.Add(CoInsurance)
            Next
        Catch ex As Exception
            CoInsurance = New CoInsurance
            CoInsurance.ErrMsg = ex.Message.Replace("""", "'")
            CoInsuranceList.Add(CoInsurance)
        Finally
            dsCoInsurance.Clear()
            daCoInsurance.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CoInsuranceList
    End Function

    Public Class CoInsurance
        Private _CoInsplnAccId As String
        Private _accrTypId As String
        Private _accID As String
        Private _indivEOBId As String
        Private _famEOBId As String
        Private _ineId As String
        Private _Type As String
        Private _IndivEOB As String
        Private _IndivEOBComment As String
        Private _InelCode As String
        Private _InelComment As String
        Private _AccrualType As String
        Private _FamilyEOB As String
        Private _FamilyEOBComment As String
        Private _Accumulator As String
        Private _errMsg As String

        Public Property CoInsplnAccId() As String
            Get
                Return Me._CoInsplnAccId
            End Get
            Set(ByVal value As String)
                If Me._CoInsplnAccId <> value Then
                    Me._CoInsplnAccId = value
                End If
            End Set
        End Property

        Public Property accrTypId() As String
            Get
                Return Me._accrTypId
            End Get
            Set(ByVal value As String)
                If Me._accrTypId <> value Then
                    Me._accrTypId = value
                End If
            End Set
        End Property

        Public Property accID() As String
            Get
                Return Me._accID
            End Get
            Set(ByVal value As String)
                If Me._accID <> value Then
                    Me._accID = value
                End If
            End Set
        End Property

        Public Property indivEOBId() As String
            Get
                Return Me._indivEOBId
            End Get
            Set(ByVal value As String)
                If Me._indivEOBId <> value Then
                    Me._indivEOBId = value
                End If
            End Set
        End Property

        Public Property famEOBId() As String
            Get
                Return Me._famEOBId
            End Get
            Set(ByVal value As String)
                If Me._famEOBId <> value Then
                    Me._famEOBId = value
                End If
            End Set
        End Property

        Public Property ineId() As String
            Get
                Return Me._ineId
            End Get
            Set(ByVal value As String)
                If Me._ineId <> value Then
                    Me._ineId = value
                End If
            End Set
        End Property

        Public Property Type() As String
            Get
                Return Me._Type
            End Get
            Set(ByVal value As String)
                If Me._Type <> value Then
                    Me._Type = value
                End If
            End Set
        End Property

        Public Property IndivEOB As String
            Get
                Return _IndivEOB
            End Get
            Set(ByVal value As String)
                If Me._IndivEOB <> value Then
                    Me._IndivEOB = value
                End If
            End Set
        End Property

        Public Property IndivEOBComment As String
            Get
                Return _IndivEOBComment
            End Get
            Set(ByVal value As String)
                If Me._IndivEOBComment <> value Then
                    Me._IndivEOBComment = value
                End If
            End Set
        End Property

        Public Property InelCode As String
            Get
                Return _InelCode
            End Get
            Set(ByVal value As String)
                If Me._InelCode <> value Then
                    Me._InelCode = value
                End If
            End Set
        End Property

        Public Property InelComment As String
            Get
                Return _InelComment
            End Get
            Set(ByVal value As String)
                If Me._InelComment <> value Then
                    Me._InelComment = value
                End If
            End Set
        End Property

        Public Property AccrualType As String
            Get
                Return _AccrualType
            End Get
            Set(ByVal value As String)
                If Me._AccrualType <> value Then
                    Me._AccrualType = value
                End If
            End Set
        End Property

        Public Property FamilyEOB As String
            Get
                Return _FamilyEOB
            End Get
            Set(ByVal value As String)
                If Me._FamilyEOB <> value Then
                    Me._FamilyEOB = value
                End If
            End Set
        End Property

        Public Property FamilyEOBComment As String
            Get
                Return _FamilyEOBComment
            End Get
            Set(ByVal value As String)
                If Me._FamilyEOBComment <> value Then
                    Me._FamilyEOBComment = value
                End If
            End Set
        End Property

        Public Property Accumulator As String
            Get
                Return _Accumulator
            End Get
            Set(ByVal value As String)
                If Me._Accumulator <> value Then
                    Me._Accumulator = value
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
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function CoInsSave(ByVal Mode As String, ByVal coInsPlnAccID As String, ByVal plnClmInfoID As String, ByVal coInsAccID As String, ByVal coInsAccrTypID As String, ByVal coInsType As String, ByVal coInsIneID As String, ByVal coInsIndivEOBID As String, ByVal coInsFamEOBID As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim ErrMsg, InsCoInsPlnAccID As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If

        Try
            con.Open()
            If Mode = "INSERT" Or Mode = "UPDATE" Then
                query = " BEGIN " & _
                             " IF :P_MODE = 'INSERT' THEN " & _
                                  " INSERT INTO " & _
                                   " plan_accumulators " & _
                                       " ( " & _
                                       " acc_id " & _
                                       " , accr_typ_id " & _
                                       " , pln_clm_info_id " & _
                                       " , co_in_type " & _
                                       " , indiv_eob_id " & _
                                       " , ine_id " & _
                                       " , family_eob_id " & _
                                       " ) " & _
                                  " VALUES " & _
                                       " ( " & _
                                       "   :P_ACC_ID " & _
                                       " , :P_ACCR_TYP_ID " & _
                                       " , :P_PLN_CLM_INFO_ID " & _
                                       " , :P_CO_IN_TYPE " & _
                                       " , :P_INDIV_EOB_ID " & _
                                       " , :P_INE_ID " & _
                                       " , :P_FAMILY_EOB_ID " & _
                                       " )  " & _
                                  " RETURNING " & _
                                        " pln_acc_id " & _
                                  " INTO " & _
                                        " :P_PLN_ACC_ID ; " & _
                             " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                  " UPDATE " & _
                                        " plan_accumulators " & _
                                  " SET " & _
                                       "   acc_id		  	= :P_ACC_ID " & _
                                       " , accr_typ_id		= :P_ACCR_TYP_ID " & _
                                       " , indiv_eob_id		= :P_INDIV_EOB_ID " & _
                                       " , ine_id		    = :P_INE_ID " & _
                                       " , family_eob_id	= :P_FAMILY_EOB_ID " & _
                                  " WHERE " & _
                                      " pln_acc_id 	= :P_PLN_ACC_ID ; " & _
                             " END IF; " & _
                                " :P_MESSAGE := 'SUCCESS' ; " & _
                            " EXCEPTION " & _
                                " WHEN OTHERS THEN " & _
                                    " :P_MESSAGE := 'ERR IN MNG_COIN_PLAN_ACCUM - ' || SQLERRM ; " & _
                                    " ROLLBACK; " & _
                        " END; "

                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
                cmd.Parameters.Add("P_ACC_ID", OracleType.Number, 10).Value = coInsAccID
                cmd.Parameters.Add("P_ACCR_TYP_ID", OracleType.Number, 10).Value = coInsAccrTypID
                cmd.Parameters.Add("P_PLN_CLM_INFO_ID", OracleType.Number, 10).Value = plnClmInfoID
                cmd.Parameters.Add("P_CO_IN_TYPE", OracleType.VarChar, 1).Value = coInsType
                cmd.Parameters.Add("P_INDIV_EOB_ID", OracleType.Number, 10).Value = IIf(coInsIndivEOBID <> "", coInsIndivEOBID, DBNull.Value)
                cmd.Parameters.Add("P_INE_ID", OracleType.Number, 10).Value = IIf(coInsIneID <> "", coInsIneID, DBNull.Value)
                cmd.Parameters.Add("P_FAMILY_EOB_ID", OracleType.Number, 10).Value = IIf(coInsFamEOBID <> "", coInsFamEOBID, DBNull.Value)

                InsCoInsPlnAccID = New OracleParameter("P_PLN_ACC_ID", OracleType.Number, 10)
                InsCoInsPlnAccID.Direction = ParameterDirection.InputOutput
                If coInsPlnAccID = "" Then
                    InsCoInsPlnAccID.Value = DBNull.Value
                Else
                    InsCoInsPlnAccID.Value = coInsPlnAccID
                End If
                cmd.Parameters.Add(InsCoInsPlnAccID)

                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                retVal = String.Format("{0}|{1}", ErrMsg.Value, InsCoInsPlnAccID.Value)
            End If

            If Mode = "DELETE" Then
                query = " DELETE FROM plan_accumulators where pln_acc_id  = " & coInsPlnAccID
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    '' CoInsurance Percentage
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCoInsurancePercentage(ByVal sortExpression As String, ByVal coInsplnAccID As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CoInsPercent)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daCoInsper As New OracleDataAdapter
        Dim dsCoInsper As New DataSet
        Dim CoInsPercent As New CoInsPercent
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim CoInsPercentList As New System.Collections.Generic.List(Of CoInsPercent)

        If HttpContext.Current.Session("username") Is Nothing Then
            CoInsPercent = New CoInsPercent
            CoInsPercent.ErrMsg = "Session Expired"
            CoInsPercentList.Add(CoInsPercent)
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpressions = " ORDER BY coInsPerSeq "
        End If

        Try
            query = " SELECT     " & _
                        " 			q.*     " & _
                        " 			, Count(*) OVER()                                   HeaderCnt     " & _
                        " 			, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                     " FROM  	 " & _
                        " (   " & _
                            " SELECT " & _
                                     "   coin_per_id		CoinPerId " & _
                                     " , process_order		coInsPerSeq " & _
                                     " , period		        Period " & _
                                     " , percent		    Percent " & _
                                     " , individual_amt	    IndividualAmt " & _
                                     " , family_amt		    familyAmt " & _
                                 " FROM " & _
                                     " plan_coin_percentages " & _
                                 " WHERE " & _
                                     " pln_acc_id = " & coInsplnAccID & _
                                 " ORDER BY " & _
                                     " process_order  " & _
                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            con.Open()
            cmd = New OracleCommand(query, con)
            daCoInsper.SelectCommand = cmd
            daCoInsper.Fill(dsCoInsper)

            For Each dr As DataRow In dsCoInsper.Tables(0).Rows
                CoInsPercent = New CoInsPercent
                CoInsPercent.CoinPerId = dr("CoinPerId").ToString
                CoInsPercent.coInsPerSeq = dr("coInsPerSeq").ToString
                CoInsPercent.IndividualAmt = String.Format("{0:n}", dr("IndividualAmt"))
                CoInsPercent.familyAmt = String.Format("{0:n}", dr("familyAmt"))
                CoInsPercent.Period = dr("Period").ToString
                CoInsPercent.Percent = String.Format("{0:n}", dr("Percent"))
                CoInsPercent.ErrMsg = "SUCCESS"
                CoInsPercentList.Add(CoInsPercent)

            Next
        Catch ex As Exception
            CoInsPercent = New CoInsPercent
            CoInsPercent.ErrMsg = ex.Message.Replace("""", "'")
            CoInsPercentList.Add(CoInsPercent)
        Finally
            dsCoInsper.Clear()
            daCoInsper.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CoInsPercentList
    End Function

    Public Class CoInsPercent
        Private _CoinPerId As String
        Private _coInsPerSeq As String
        Private _IndividualAmt As String
        Private _familyAmt As String
        Private _Period As String
        Private _Percent As String
        Private _errMsg As String

        Public Property CoinPerId() As String
            Get
                Return Me._CoinPerId
            End Get
            Set(ByVal value As String)
                If Me._CoinPerId <> value Then
                    Me._CoinPerId = value
                End If
            End Set
        End Property

        Public Property coInsPerSeq() As String
            Get
                Return Me._coInsPerSeq
            End Get
            Set(ByVal value As String)
                If Me._coInsPerSeq <> value Then
                    Me._coInsPerSeq = value
                End If
            End Set
        End Property

        Public Property IndividualAmt() As String
            Get
                Return Me._IndividualAmt
            End Get
            Set(ByVal value As String)
                If Me._IndividualAmt <> value Then
                    Me._IndividualAmt = value
                End If
            End Set
        End Property

        Public Property familyAmt() As String
            Get
                Return Me._familyAmt
            End Get
            Set(ByVal value As String)
                If Me._familyAmt <> value Then
                    Me._familyAmt = value
                End If
            End Set
        End Property

        Public Property Period() As String
            Get
                Return Me._Period
            End Get
            Set(ByVal value As String)
                If Me._Period <> value Then
                    Me._Period = value
                End If
            End Set
        End Property

        Public Property Percent() As String
            Get
                Return Me._Percent
            End Get
            Set(ByVal value As String)
                If Me._Percent <> value Then
                    Me._Percent = value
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
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function CoInsPercentageSave(ByVal Mode As String, ByVal coInPerID As String, ByVal coInsplnACCID As String, ByVal coInsPerSeq As String, ByVal coInsPer As String, ByVal coInsPercent As String, ByVal coInsPerIndivAmt As String, ByVal coInsPerFamAmt As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim ErrMsg, InsCoInPerID As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If

        Try
            con.Open()
            If Mode = "INSERT" Or Mode = "UPDATE" Then
                query = " BEGIN " & _
                             " IF :P_MODE = 'INSERT' THEN " & _
                                    " INSERT INTO " & _
                                        " plan_coin_percentages(  " & _
                                            " process_order " & _
                                        " , period " & _
                                        " , percent " & _
                                        " , individual_amt " & _
                                        " , family_amt " & _
                                        " , pln_acc_id " & _
                                        " ) " & _
                                    " VALUES " & _
                                        " ( " & _
                                        " :P_PROCESS_ORDER " & _
                                        " , :P_PERIOD " & _
                                        " , :P_PERCENT " & _
                                        " , :P_INDIVIDUAL_AMT  " & _
                                        " , :P_FAMILY_AMT " & _
                                        " , :P_PLN_ACC_ID " & _
                                        " ) " & _
                                    " RETURNING " & _
                                        " coin_per_id " & _
                                    " INTO " & _
                                        " :P_COIN_PER_ID ; " & _
                             " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                  " UPDATE " & _
                                        " plan_coin_percentages  " & _
                                  " SET " & _
                                       " process_order	 = :P_PROCESS_ORDER " & _
                                       " , period	 = :P_PERIOD " & _
                                       " , percent	 = :P_PERCENT " & _
                                       " , individual_amt = :P_INDIVIDUAL_AMT  " & _
                                       " , family_amt	 = :P_FAMILY_AMT " & _
                                  " WHERE " & _
                                   " coin_per_id = :P_COIN_PER_ID ; " & _
                             " END IF; " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                        " EXCEPTION " & _
                            " WHEN OTHERS THEN " & _
                                " :P_MESSAGE := 'ERROR IN MNG_PLAN_COIN_PERCENTAGES - ' || SQLERRM ; " & _
                                " ROLLBACK; " & _
                        " END; "

                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
                cmd.Parameters.Add("P_PROCESS_ORDER", OracleType.Number, 3).Value = coInsPerSeq
                cmd.Parameters.Add("P_PERIOD", OracleType.Number, 5).Value = IIf(coInsPer <> "", coInsPer, DBNull.Value)
                cmd.Parameters.Add("P_PERCENT", OracleType.Number, 10).Value = coInsPercent
                cmd.Parameters.Add("P_INDIVIDUAL_AMT", OracleType.Number, 14).Value = IIf(coInsPerIndivAmt <> "", coInsPerIndivAmt, DBNull.Value)
                cmd.Parameters.Add("P_FAMILY_AMT", OracleType.Number, 14).Value = IIf(coInsPerFamAmt <> "", coInsPerFamAmt, DBNull.Value)
                cmd.Parameters.Add("P_PLN_ACC_ID", OracleType.Number, 10).Value = IIf(coInsplnACCID <> "", coInsplnACCID, DBNull.Value)
                InsCoInPerID = New OracleParameter("P_COIN_PER_ID", OracleType.Number, 10)
                InsCoInPerID.Direction = ParameterDirection.InputOutput
                If coInPerID = "" Then
                    InsCoInPerID.Value = DBNull.Value
                Else
                    InsCoInPerID.Value = coInPerID
                End If
                cmd.Parameters.Add(InsCoInPerID)

                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                retVal = String.Format("{0}|{1}", ErrMsg.Value, InsCoInPerID.Value)
            End If

            If Mode = "DELETE" Then
                query = " DELETE FROM plan_coin_percentages WHERE coin_per_id  = " & coInPerID
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    '' CoInsurance Out Of Pocket
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCoInsuranceOutofPkt(ByVal sortExpression As String, ByVal coInsOOPplnAccID As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CoInsOutOfPocket)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daCoInsOOP As New OracleDataAdapter
        Dim dsCoInsOOP As New DataSet
        Dim CoInsOutOfPocket As New CoInsOutOfPocket
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim CoInsOutOfPocketList As New System.Collections.Generic.List(Of CoInsOutOfPocket)

        If HttpContext.Current.Session("username") Is Nothing Then
            CoInsOutOfPocket = New CoInsOutOfPocket
            CoInsOutOfPocket.ErrMsg = "Session Expired"
            CoInsOutOfPocketList.Add(CoInsOutOfPocket)
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpressions = " ORDER BY CoInsOOPSeq "
        End If

        Try
            query = " SELECT     " & _
                        " 			q.*     " & _
                        " 			, Count(*) OVER()                                   HeaderCnt     " & _
                        " 			, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                     " FROM  	 " & _
                        " (   " & _
                            " SELECT " & _
                                    "   pao.process_order		    CoInsOOPSeq " & _
                                    " , pao.accrue_only_flag		AccrOnly " & _
                                    " , pao.oop_pln_acc_id		    oopplnAccId " & _
                                    " , pao.acc_oop_id 		        coInsOOPAccOopId " & _
                                    " , pa.individual_amt		    IndividualAmt " & _
                                    " , pa.family_amt			    FamilyAmt " & _
                                    " , aat.accr_typ_code		    AccrualType " & _
                                    " , a.acc_code			        Oop " & _
                            " FROM " & _
                                " plan_accum_oop pao " & _
                                " JOIN plan_accumulators pa     ON (pa.pln_acc_id = pao.oop_pln_acc_id) " & _
                                " JOIN accum_accrual_types aat  ON (aat.accr_typ_id = pa.accr_typ_id) " & _
                                " JOIN accumulators a           ON (a.acc_id = pa.acc_id) " & _
                            " WHERE " & _
                                " pao.pln_acc_id = " & coInsOOPplnAccID & _
                            " ORDER BY " & _
                                " process_order " & _
                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            con.Open()
            cmd = New OracleCommand(query, con)
            daCoInsOOP.SelectCommand = cmd
            daCoInsOOP.Fill(dsCoInsOOP)

            For Each dr As DataRow In dsCoInsOOP.Tables(0).Rows
                CoInsOutOfPocket = New CoInsOutOfPocket
                CoInsOutOfPocket.coInsOOPAccOopId = dr("coInsOOPAccOopId").ToString
                CoInsOutOfPocket.oopplnAccId = dr("oopplnAccId").ToString
                CoInsOutOfPocket.CoInsOOPSeq = dr("CoInsOOPSeq").ToString
                CoInsOutOfPocket.IndividualAmt = String.Format("{0:n}", dr("IndividualAmt"))
                CoInsOutOfPocket.FamilyAmt = String.Format("{0:n}", dr("FamilyAmt"))
                CoInsOutOfPocket.AccrOnly = dr("AccrOnly").ToString
                CoInsOutOfPocket.AccrualType = dr("AccrualType").ToString
                CoInsOutOfPocket.Oop = dr("Oop").ToString
                CoInsOutOfPocket.ErrMsg = "SUCCESS"
                CoInsOutOfPocketList.Add(CoInsOutOfPocket)

            Next
        Catch ex As Exception
            CoInsOutOfPocket = New CoInsOutOfPocket
            CoInsOutOfPocket.ErrMsg = ex.Message.Replace("""", "'")
            CoInsOutOfPocketList.Add(CoInsOutOfPocket)
        Finally
            dsCoInsOOP.Clear()
            daCoInsOOP.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CoInsOutOfPocketList
    End Function

    Public Class CoInsOutOfPocket
        Private _coInsOOPAccOopId As String
        Private _oopplnAccId As String
        Private _CoInsOOPSeq As String
        Private _IndividualAmt As String
        Private _FamilyAmt As String
        Private _AccrOnly As String
        Private _AccrualType As String
        Private _Oop As String
        Private _errMsg As String

        Public Property coInsOOPAccOopId() As String
            Get
                Return Me._coInsOOPAccOopId
            End Get
            Set(ByVal value As String)
                If Me._coInsOOPAccOopId <> value Then
                    Me._coInsOOPAccOopId = value
                End If
            End Set
        End Property

        Public Property oopplnAccId() As String
            Get
                Return Me._oopplnAccId
            End Get
            Set(ByVal value As String)
                If Me._oopplnAccId <> value Then
                    Me._oopplnAccId = value
                End If
            End Set
        End Property

        Public Property CoInsOOPSeq() As String
            Get
                Return Me._CoInsOOPSeq
            End Get
            Set(ByVal value As String)
                If Me._CoInsOOPSeq <> value Then
                    Me._CoInsOOPSeq = value
                End If
            End Set
        End Property

        Public Property IndividualAmt() As String
            Get
                Return Me._IndividualAmt
            End Get
            Set(ByVal value As String)
                If Me._IndividualAmt <> value Then
                    Me._IndividualAmt = value
                End If
            End Set
        End Property

        Public Property FamilyAmt() As String
            Get
                Return Me._FamilyAmt
            End Get
            Set(ByVal value As String)
                If Me._FamilyAmt <> value Then
                    Me._FamilyAmt = value
                End If
            End Set
        End Property

        Public Property AccrOnly() As String
            Get
                Return Me._AccrOnly
            End Get
            Set(ByVal value As String)
                If Me._AccrOnly <> value Then
                    Me._AccrOnly = value
                End If
            End Set
        End Property

        Public Property AccrualType() As String
            Get
                Return Me._AccrualType
            End Get
            Set(ByVal value As String)
                If Me._AccrualType <> value Then
                    Me._AccrualType = value
                End If
            End Set
        End Property

        Public Property Oop() As String
            Get
                Return Me._Oop
            End Get
            Set(ByVal value As String)
                If Me._Oop <> value Then
                    Me._Oop = value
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
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function CoInsOOPSave(ByVal Mode As String, ByVal coInsAccOOPID As String, ByVal coInsplnACCID As String, ByVal coInsOOPSeq As String, ByVal coInsOOPID As String, ByVal coInsOopAccOnlyFlag As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim ErrMsg, InsCoInsAccOOPID As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If

        Try
            con.Open()
            If Mode = "INSERT" Or Mode = "UPDATE" Then
                query = " BEGIN " & _
                             " IF :P_MODE = 'INSERT' THEN " & _
                                  " INSERT INTO " & _
                                       " plan_accum_oop(  " & _
                                         " process_order	 " & _
                                        " , accrue_only_flag " & _
                                        " , oop_pln_acc_id " & _
                                        " , pln_acc_id " & _
                                        " ) " & _
                                       " VALUES	 " & _
                                        " ( " & _
                                        " :P_PROCESS_ORDER " & _
                                        " , :P_ACCRUE_ONLY_FLAG " & _
                                        " , :P_OOP_PLN_ACC_ID " & _
                                        " , :P_PLN_ACC_ID  " & _
                                        " ) " & _
                                   " RETURNING " & _
                                        " acc_oop_id " & _
                                   " INTO " & _
                                        " :P_ACC_OOP_ID ;	 " & _
                             " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                  " UPDATE " & _
                                        " plan_accum_oop " & _
                                  " SET " & _
                                       " process_order	 	= :P_PROCESS_ORDER " & _
                                       " , accrue_only_flag	= :P_ACCRUE_ONLY_FLAG " & _
                                  " WHERE " & _
                                       " acc_oop_id = :P_ACC_OOP_ID ; " & _
                             " END IF; " & _
                                " :P_MESSAGE := 'SUCCESS' ; " & _
                            " EXCEPTION " & _
                                " WHEN OTHERS THEN " & _
                                    " :P_MESSAGE := 'ERROR IN MNG_PLAN_COIN_PERCENTAGES - ' || SQLERRM ; " & _
                                    " ROLLBACK; " & _
                        " END; "

                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
                cmd.Parameters.Add("P_PROCESS_ORDER", OracleType.Number, 3).Value = coInsOOPSeq
                cmd.Parameters.Add("P_OOP_PLN_ACC_ID", OracleType.Number, 10).Value = coInsOOPID
                cmd.Parameters.Add("P_ACCRUE_ONLY_FLAG", OracleType.VarChar, 1).Value = coInsOopAccOnlyFlag
                cmd.Parameters.Add("P_PLN_ACC_ID", OracleType.Number, 10).Value = coInsplnACCID
                InsCoInsAccOOPID = New OracleParameter("P_ACC_OOP_ID", OracleType.Number, 10)
                InsCoInsAccOOPID.Direction = ParameterDirection.InputOutput
                If coInsAccOOPID = "" Then
                    InsCoInsAccOOPID.Value = DBNull.Value
                Else
                    InsCoInsAccOOPID.Value = coInsAccOOPID
                End If
                cmd.Parameters.Add(InsCoInsAccOOPID)

                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                retVal = String.Format("{0}|{1}", ErrMsg.Value, InsCoInsAccOOPID.Value)
            End If

            If Mode = "DELETE" Then
                query = " DELETE FROM plan_accum_oop WHERE acc_oop_id  = " & coInsAccOOPID
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    ''Allowed
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCopayAllowed(ByVal sortExpression As String, ByVal plnClmInfoID As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CopayAllowed)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAllowed As New OracleDataAdapter
        Dim dsAllowed As New DataSet
        Dim CopayAllowed As New CopayAllowed
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim CopayAllowedList As New System.Collections.Generic.List(Of CopayAllowed)

        If HttpContext.Current.Session("username") Is Nothing Then
            CopayAllowed = New CopayAllowed
            CopayAllowed.ErrMsg = "Session Expired"
            CopayAllowedList.Add(CopayAllowed)
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpressions = " ORDER BY period "
        End If

        Try
            query = " SELECT     " & _
                        " 			q.*     " & _
                        " 			, Count(*) OVER()                                   HeaderCnt     " & _
                        " 			, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                     " FROM  	 " & _
                        " (   " & _
                            " SELECT " & _
                               "  pa.pln_acc_id                 AllowedPlnAccID" & _
                               " , pa.period                    period" & _
                               " , pa.individual_amt            indivAmt" & _
                               " , aac.accr_typ_code            accTypCode" & _
                               " , a.acc_code                   accCode" & _
                               " , pa.acc_id                    accID" & _
                               " , pa.accr_typ_id               accrTypID" & _
                               " , pa.family_amt                 familyamt " & _
                               " , pa.no_of_family_members       familymembers " & _
                            " FROM " & _
                               " plan_accumulators pa " & _
                               " JOIN accum_accrual_types aac ON (aac.accr_typ_id = pa.accr_typ_id) " & _
                               " JOIN accumulators a ON (a.acc_id = pa.acc_id) " & _
                            " WHERE " & _
                               " pln_clm_info_id = " & plnClmInfoID & _
                               " AND EXISTS " & _
                                       " (SELECT " & _
                                               "  1 " & _
                                       " FROM " & _
                                               " accumulators a " & _
                                               " JOIN accumulator_types at ON (at.acc_typ_id = a.acc_typ_id) " & _
                                       " WHERE " & _
                                               " a.acc_id=pa.acc_id " & _
                                               " and acc_typ_code = 'ALLOWED' " & _
                                       " ) " & _
                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper


            con.Open()
            cmd = New OracleCommand(query, con)
            daAllowed.SelectCommand = cmd
            daAllowed.Fill(dsAllowed)

            For Each dr As DataRow In dsAllowed.Tables(0).Rows
                CopayAllowed = New CopayAllowed
                CopayAllowed.AllowedPlnAccID = dr("AllowedPlnAccID").ToString
                CopayAllowed.period = dr("period").ToString
                CopayAllowed.accTypCode = dr("accTypCode").ToString
                CopayAllowed.accCode = dr("accCode").ToString
                CopayAllowed.indivAmt = String.Format("{0:n}", dr("indivAmt"))
                CopayAllowed.familyamt = String.Format("{0:n}", dr("familyamt"))
                CopayAllowed.familymembers = dr("familymembers").ToString
                CopayAllowed.accID = dr("accID").ToString
                CopayAllowed.accrTypID = dr("accrTypID").ToString
                CopayAllowed.ErrMsg = "SUCCESS"
                CopayAllowedList.Add(CopayAllowed)
            Next
        Catch ex As Exception
            CopayAllowed = New CopayAllowed
            CopayAllowed.ErrMsg = ex.Message.Replace("""", "'")
            CopayAllowedList.Add(CopayAllowed)
        Finally
            dsAllowed.Clear()
            daAllowed.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CopayAllowedList
    End Function

    Public Class CopayAllowed
        Private _AllowedPlnAccID As String
        Private _period As String
        Private _accTypCode As String
        Private _accCode As String
        Private _indivAmt As String
        Private _familyamt As String
        Private _familymembers As String
        Private _accID As String
        Private _accrTypID As String
        Private _errMsg As String

        Public Property AllowedPlnAccID() As String
            Get
                Return Me._AllowedPlnAccID
            End Get
            Set(ByVal value As String)
                If Me._AllowedPlnAccID <> value Then
                    Me._AllowedPlnAccID = value
                End If
            End Set
        End Property

        Public Property period() As String
            Get
                Return Me._period
            End Get
            Set(ByVal value As String)
                If Me._period <> value Then
                    Me._period = value
                End If
            End Set
        End Property

        Public Property accTypCode() As String
            Get
                Return Me._accTypCode
            End Get
            Set(ByVal value As String)
                If Me._accTypCode <> value Then
                    Me._accTypCode = value
                End If
            End Set
        End Property

        Public Property accCode() As String
            Get
                Return Me._accCode
            End Get
            Set(ByVal value As String)
                If Me._accCode <> value Then
                    Me._accCode = value
                End If
            End Set
        End Property

        Public Property indivAmt() As String
            Get
                Return Me._indivAmt
            End Get
            Set(ByVal value As String)
                If Me._indivAmt <> value Then
                    Me._indivAmt = value
                End If
            End Set
        End Property

        Public Property accID() As String
            Get
                Return Me._accID
            End Get
            Set(ByVal value As String)
                If Me._accID <> value Then
                    Me._accID = value
                End If
            End Set
        End Property

        Public Property familymembers() As String
            Get
                Return Me._familymembers
            End Get
            Set(ByVal value As String)
                If Me._familymembers <> value Then
                    Me._familymembers = value
                End If
            End Set
        End Property
        Public Property familyamt() As String
            Get
                Return Me._familyamt
            End Get
            Set(ByVal value As String)
                If Me._familyamt <> value Then
                    Me._familyamt = value
                End If
            End Set
        End Property

        Public Property accrTypID() As String
            Get
                Return Me._accrTypID
            End Get
            Set(ByVal value As String)
                If Me._accrTypID <> value Then
                    Me._accrTypID = value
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
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function AllowedSave(ByVal Mode As String, ByVal allowPlnAccID As String, ByVal plnClmInfoID As String, ByVal allowAccID As String, ByVal allowAccrTypID As String, ByVal allowIndAmt As String, ByVal allowPer As String, ByVal allowFamilyAmt As String, ByVal allowFamilyMem As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim ErrMsg, InsAllowPlnAccID As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If

        Try
            con.Open()
            If Mode = "INSERT" Or Mode = "UPDATE" Then
                query = " BEGIN " & _
                             " IF :P_MODE = 'INSERT' THEN " & _
                                  " INSERT INTO " & _
                                       " plan_accumulators " & _
                                       " ( " & _
                                       " period " & _
                                       " , individual_amt " & _
                                       " , family_amt " & _
                                       " , no_of_family_members " & _
                                       " , acc_id " & _
                                       " , accr_typ_id " & _
                                       " , pln_clm_info_id " & _
                                       " ) " & _
                                  " VALUES " & _
                                       " ( " & _
                                       " :P_PERIOD " & _
                                       " , :P_INDIVIDUAL_AMT " & _
                                       " , :P_FAMILY_AMT " & _
                                       " , :P_NO_OF_FAMILY_MEMBERS " & _
                                       " , :P_ACC_ID " & _
                                       " , :P_ACCR_TYP_ID " & _
                                       " , :P_PLN_CLM_INFO_ID " & _
                                       " )  " & _
                                  " RETURNING " & _
                                    " pln_acc_id " & _
                                  " INTO " & _
                                    " :P_PLN_ACC_ID ; " & _
                             " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                  " UPDATE " & _
                                        " plan_accumulators " & _
                                  " SET " & _
                                       " period 		 = :P_PERIOD " & _
                                       " , individual_amt = :P_INDIVIDUAL_AMT " & _
                                       " , family_amt = :P_FAMILY_AMT " & _
                                       " , no_of_family_members = :P_NO_OF_FAMILY_MEMBERS " & _
                                       " , acc_id	 = :P_ACC_ID " & _
                                       " , accr_typ_id	 = :P_ACCR_TYP_ID " & _
                                  " WHERE " & _
                                     " pln_acc_id 	= :P_PLN_ACC_ID ; " & _
                               " END IF; " & _
                                    " :P_MESSAGE := 'SUCCESS' ; " & _
                                " EXCEPTION " & _
                                    " WHEN OTHERS THEN " & _
                                        " :P_MESSAGE := 'ERR IN MNG_ALLOWED_PLAN_ACCUMULATORS - ' || SQLERRM ; " & _
                                        " ROLLBACK; " & _
                                " END; "

                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
                cmd.Parameters.Add("P_PERIOD", OracleType.Number, 5).Value = IIf(allowPer <> "", allowPer, DBNull.Value)
                cmd.Parameters.Add("P_INDIVIDUAL_AMT", OracleType.Number, 14).Value = IIf(allowIndAmt <> "", allowIndAmt, DBNull.Value)
                cmd.Parameters.Add("P_FAMILY_AMT", OracleType.Number, 14).Value = IIf(allowFamilyAmt <> "", allowFamilyAmt, DBNull.Value)
                cmd.Parameters.Add("P_NO_OF_FAMILY_MEMBERS", OracleType.Number, 2).Value = IIf(allowFamilyMem <> "", allowFamilyMem, DBNull.Value)
                cmd.Parameters.Add("P_ACC_ID", OracleType.Number, 10).Value = allowAccID
                cmd.Parameters.Add("P_ACCR_TYP_ID", OracleType.Number, 10).Value = allowAccrTypID
                cmd.Parameters.Add("P_PLN_CLM_INFO_ID", OracleType.Number, 10).Value = plnClmInfoID
                InsAllowPlnAccID = New OracleParameter("P_PLN_ACC_ID", OracleType.Number, 10)
                InsAllowPlnAccID.Direction = ParameterDirection.InputOutput
                If allowPlnAccID = "" Then
                    InsAllowPlnAccID.Value = DBNull.Value
                Else
                    InsAllowPlnAccID.Value = allowPlnAccID
                End If
                cmd.Parameters.Add(InsAllowPlnAccID)

                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                retVal = String.Format("{0}|{1}", ErrMsg.Value, InsAllowPlnAccID.Value)
            End If

            If Mode = "DELETE" Then
                query = " DELETE FROM plan_accumulators where pln_acc_id   = " & allowPlnAccID
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    ''Max
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCopayMax(ByVal sortExpression As String, ByVal plnClmInfoID As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CopayMax)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daCopayMax As New OracleDataAdapter
        Dim dsCopayMax As New DataSet
        Dim CopayMax As New CopayMax
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim CopayMaxList As New System.Collections.Generic.List(Of CopayMax)

        If HttpContext.Current.Session("username") Is Nothing Then
            CopayMax = New CopayMax
            CopayMax.ErrMsg = "Session Expired"
            CopayMaxList.Add(CopayMax)
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpressions = " ORDER BY Per "
        End If

        Try
            query = " SELECT     " & _
                        " 			q.*     " & _
                        " 			, Count(*) OVER()                                   HeaderCnt     " & _
                        " 			, ROW_NUMBER() OVER ( " & l_sortExpressions & " )   rnum     " & _
                     " FROM  	 " & _
                        " (   " & _
                            " SELECT " & _
                                        " pa.period			    Per " & _
                                        " , pa.individual_amt		IndividualAmt " & _
                                        " , pa.family_amt			familyAmt " & _
                                        " , pa.individual_unit 	IndivUnit " & _
                                        " , pa.family_unit		    Familyunit " & _
                                        " , pa.no_of_family_members NoOfMembers " & _
                                        " , pa.pln_acc_id			MaxplnAccId " & _
                                        " , pa.accr_typ_id		    accTypId " & _
                                        " , pa.acc_id 			    accId " & _
                                        " , eci.eob_code           IndivEOB " & _
                                        " , eci.eob_comment		IndivEOBComment " & _
                                        " , ic.ine_code			InelCode " & _
                                        " , ic.ine_comment 		InelComment " & _
                                        " , aat.accr_typ_code		AccrualType " & _
                                        " , ecf.eob_code           FamilyEOB " & _
                                        " , ecf.eob_comment		FamilyEOBComment " & _
                                        " , a.acc_code			    Accumulator " & _
                                        " , pa.ine_id              ineID" & _
                                        " , pa.indiv_eob_id        indivEOBID" & _
                                        " , pa.family_eob_id       familyEOBID" & _
                                " FROM " & _
                                        " plan_accumulators pa " & _
                                        " JOIN accumulators a ON (a.acc_id = pa.acc_id) " & _
                                        " JOIN accum_accrual_types aat ON (aat.accr_typ_id = pa.accr_typ_id) " & _
                                        " LEFT JOIN eob_comments eci ON (eci.eob_id = pa.indiv_eob_id) " & _
                                        " LEFT JOIN ineligible_codes ic ON (ic.ine_id = pa.ine_id) " & _
                                        " LEFT JOIN eob_comments ecf ON (ecf.eob_id = pa.family_eob_id) " & _
                                " WHERE " & _
                                    " pln_clm_info_id = " & plnClmInfoID & _
                                    " AND EXISTS " & _
                                            " (SELECT " & _
                                                    " 1 " & _
                                            " FROM " & _
                                                    "  accumulators a " & _
                                                    " JOIN accumulator_types at ON (at.acc_typ_id = a.acc_typ_id) " & _
                                            " WHERE " & _
                                                    "  a.acc_id=pa.acc_id " & _
                                                    " and at.acc_typ_code = 'MAX' " & _
                                            " )  " & _
                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper


            con.Open()
            cmd = New OracleCommand(query, con)
            daCopayMax.SelectCommand = cmd
            daCopayMax.Fill(dsCopayMax)

            For Each dr As DataRow In dsCopayMax.Tables(0).Rows
                CopayMax = New CopayMax
                CopayMax.MaxplnAccId = dr("MaxplnAccId").ToString
                CopayMax.Per = dr("Per").ToString
                CopayMax.IndividualAmt = String.Format("{0:n}", dr("IndividualAmt"))
                CopayMax.familyAmt = String.Format("{0:n}", dr("familyAmt"))
                CopayMax.IndivUnit = dr("IndivUnit").ToString
                CopayMax.Familyunit = dr("Familyunit").ToString
                CopayMax.NoOfMembers = dr("NoOfMembers").ToString
                CopayMax.IndivEOB = dr("IndivEOB").ToString
                CopayMax.accId = dr("accId").ToString
                CopayMax.accTypId = dr("accTypId").ToString
                CopayMax.IndivEOBComment = dr("IndivEOBComment").ToString
                CopayMax.InelCode = dr("InelCode").ToString
                CopayMax.InelComment = dr("InelComment").ToString
                CopayMax.AccrualType = dr("AccrualType").ToString
                CopayMax.FamilyEOB = dr("FamilyEOB").ToString
                CopayMax.FamilyEOBComment = dr("FamilyEOBComment").ToString
                CopayMax.ineID = dr("ineID").ToString
                CopayMax.indivEOBID = dr("indivEOBID").ToString
                CopayMax.familyEOBID = dr("familyEOBID").ToString
                CopayMax.Accumulator = dr("Accumulator").ToString
                CopayMax.ErrMsg = "SUCCESS"
                CopayMaxList.Add(CopayMax)
            Next
        Catch ex As Exception
            CopayMax = New CopayMax
            CopayMax.ErrMsg = ex.Message.Replace("""", "'")
            CopayMaxList.Add(CopayMax)
        Finally
            dsCopayMax.Clear()
            daCopayMax.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CopayMaxList
    End Function

    Public Class CopayMax
        Private _MaxplnAccId As String
        Private _Per As String
        Private _IndividualAmt As String
        Private _familyAmt As String
        Private _IndivUnit As String
        Private _Familyunit As String
        Private _NoOfMembers As String
        Private _IndivEOB As String
        Private _accId As String
        Private _accTypId As String
        Private _IndivEOBComment As String
        Private _InelCode As String
        Private _InelComment As String
        Private _AccrualType As String
        Private _FamilyEOB As String
        Private _FamilyEOBComment As String
        Private _ineID As String
        Private _indivEOBID As String
        Private _familyEOBID As String
        Private _Accumulator As String
        Private _errMsg As String

        Public Property MaxplnAccId() As String
            Get
                Return Me._MaxplnAccId
            End Get
            Set(ByVal value As String)
                If Me._MaxplnAccId <> value Then
                    Me._MaxplnAccId = value
                End If
            End Set
        End Property

        Public Property Per() As String
            Get
                Return Me._Per
            End Get
            Set(ByVal value As String)
                If Me._Per <> value Then
                    Me._Per = value
                End If
            End Set
        End Property

        Public Property IndividualAmt() As String
            Get
                Return Me._IndividualAmt
            End Get
            Set(ByVal value As String)
                If Me._IndividualAmt <> value Then
                    Me._IndividualAmt = value
                End If
            End Set
        End Property

        Public Property familyAmt() As String
            Get
                Return Me._familyAmt
            End Get
            Set(ByVal value As String)
                If Me._familyAmt <> value Then
                    Me._familyAmt = value
                End If
            End Set
        End Property

        Public Property IndivUnit() As String
            Get
                Return Me._IndivUnit
            End Get
            Set(ByVal value As String)
                If Me._IndivUnit <> value Then
                    Me._IndivUnit = value
                End If
            End Set
        End Property

        Public Property Familyunit() As String
            Get
                Return Me._Familyunit
            End Get
            Set(ByVal value As String)
                If Me._Familyunit <> value Then
                    Me._Familyunit = value
                End If
            End Set
        End Property

        Public Property NoOfMembers() As String
            Get
                Return Me._NoOfMembers
            End Get
            Set(ByVal value As String)
                If Me._NoOfMembers <> value Then
                    Me._NoOfMembers = value
                End If
            End Set
        End Property

        Public Property IndivEOB As String
            Get
                Return _IndivEOB
            End Get
            Set(ByVal value As String)
                If Me._IndivEOB <> value Then
                    Me._IndivEOB = value
                End If
            End Set
        End Property

        Public Property accId As String
            Get
                Return _accId
            End Get
            Set(ByVal value As String)
                If Me._accId <> value Then
                    Me._accId = value
                End If
            End Set
        End Property

        Public Property accTypId As String
            Get
                Return _accTypId
            End Get
            Set(ByVal value As String)
                If Me._accTypId <> value Then
                    Me._accTypId = value
                End If
            End Set
        End Property

        Public Property IndivEOBComment As String
            Get
                Return _IndivEOBComment
            End Get
            Set(ByVal value As String)
                If Me._IndivEOBComment <> value Then
                    Me._IndivEOBComment = value
                End If
            End Set
        End Property

        Public Property InelCode As String
            Get
                Return _InelCode
            End Get
            Set(ByVal value As String)
                If Me._InelCode <> value Then
                    Me._InelCode = value
                End If
            End Set
        End Property

        Public Property InelComment As String
            Get
                Return _InelComment
            End Get
            Set(ByVal value As String)
                If Me._InelComment <> value Then
                    Me._InelComment = value
                End If
            End Set
        End Property

        Public Property AccrualType As String
            Get
                Return _AccrualType
            End Get
            Set(ByVal value As String)
                If Me._AccrualType <> value Then
                    Me._AccrualType = value
                End If
            End Set
        End Property

        Public Property FamilyEOB As String
            Get
                Return _FamilyEOB
            End Get
            Set(ByVal value As String)
                If Me._FamilyEOB <> value Then
                    Me._FamilyEOB = value
                End If
            End Set
        End Property

        Public Property FamilyEOBComment As String
            Get
                Return _FamilyEOBComment
            End Get
            Set(ByVal value As String)
                If Me._FamilyEOBComment <> value Then
                    Me._FamilyEOBComment = value
                End If
            End Set
        End Property

        Public Property ineID As String
            Get
                Return _ineID
            End Get
            Set(ByVal value As String)
                If Me._ineID <> value Then
                    Me._ineID = value
                End If
            End Set
        End Property

        Public Property indivEOBID As String
            Get
                Return _indivEOBID
            End Get
            Set(ByVal value As String)
                If Me._indivEOBID <> value Then
                    Me._indivEOBID = value
                End If
            End Set
        End Property

        Public Property familyEOBID As String
            Get
                Return _familyEOBID
            End Get
            Set(ByVal value As String)
                If Me._familyEOBID <> value Then
                    Me._familyEOBID = value
                End If
            End Set
        End Property

        Public Property Accumulator As String
            Get
                Return _Accumulator
            End Get
            Set(ByVal value As String)
                If Me._Accumulator <> value Then
                    Me._Accumulator = value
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
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function MaxSave(ByVal Mode As String, ByVal maxPlnAccID As String, ByVal plnClmInfoID As String, ByVal maxAccID As String, ByVal maxAccrTypID As String, ByVal maxPer As String, ByVal maxIndAmt As String, ByVal maxFamAmt As String, ByVal maxIndivUnit As String, ByVal maxFamUnit As String, ByVal maxNoofMem As String, ByVal maxIneId As String, ByVal maxIndivEOBId As String, ByVal maxFamEOBId As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim ErrMsg, InsMaxPlnAccID As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If

        Try
            con.Open()
            If Mode = "INSERT" Or Mode = "UPDATE" Then
                query = " BEGIN " & _
                             " IF :P_MODE = 'INSERT' THEN " & _
                                  " INSERT INTO  " & _
                                       " plan_accumulators ( " & _
                                            " period " & _
                                            " , individual_amt " & _
                                            " , family_amt " & _
                                            " , individual_unit " & _
                                            " , family_unit " & _
                                            " , no_of_family_members " & _
                                            " , indiv_eob_id " & _
                                            " , family_eob_id " & _
                                            " , ine_id " & _
                                            " , acc_id " & _
                                            " , accr_typ_id " & _
                                            " , pln_clm_info_id " & _
                                        " ) " & _
                                       " VALUES " & _
                                        " ( " & _
                                            " :P_PERIOD " & _
                                            " , :P_INDIVIDUAL_AMT " & _
                                            " , :P_FAMILY_AMT " & _
                                            " , :P_INDIVIDUAL_UNIT " & _
                                            " , :P_FAMILY_UNIT " & _
                                            " , :P_NO_OF_FAMILY_MEMBERS " & _
                                            " , :P_INDIV_EOB_ID " & _
                                            " , :P_FAMILY_EOB_ID " & _
                                            " , :P_INE_ID " & _
                                            " , :P_ACC_ID " & _
                                            " , :P_ACCR_TYP_ID " & _
                                            " , :P_PLN_CLM_INFO_ID " & _
                                        " )  " & _
                                   " RETURNING " & _
                                     " pln_acc_id " & _
                                   " INTO " & _
                                    " :P_PLN_ACC_ID ; " & _
                             " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                  " UPDATE " & _
                                       " plan_accumulators  " & _
                                  " SET " & _
                                       "   period			= :P_PERIOD " & _
                                       " , individual_amt	= :P_INDIVIDUAL_AMT " & _
                                       " , family_amt		= :P_FAMILY_AMT " & _
                                       " , individual_unit	= :P_INDIVIDUAL_UNIT " & _
                                       " , family_unit		= :P_FAMILY_UNIT " & _
                                       " , no_of_family_members	= :P_NO_OF_FAMILY_MEMBERS " & _
                                       " , indiv_eob_id		= :P_INDIV_EOB_ID " & _
                                       " , family_eob_id	= :P_FAMILY_EOB_ID " & _
                                       " , ine_id	 	    = :P_INE_ID  " & _
                                       " , acc_id	        = :P_ACC_ID " & _
                                       " , accr_typ_id	    = :P_ACCR_TYP_ID " & _
                                  " WHERE " & _
                                      " pln_acc_id = :P_PLN_ACC_ID ; " & _
                               " END IF; " & _
                                    " :P_MESSAGE := 'SUCCESS' ; " & _
                                " EXCEPTION " & _
                                    " WHEN OTHERS THEN " & _
                                        " :P_MESSAGE := ' ERROR IN MNG_MAX_PLAN_ACCUM - ' || SQLERRM ; " & _
                                        " ROLLBACK; " & _
                                " END; "

                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
                cmd.Parameters.Add("P_PERIOD", OracleType.Number, 5).Value = IIf(maxPer <> "", maxPer, DBNull.Value)
                cmd.Parameters.Add("P_INDIVIDUAL_AMT", OracleType.Number, 14).Value = IIf(maxIndAmt <> "", maxIndAmt, DBNull.Value)
                cmd.Parameters.Add("P_FAMILY_AMT", OracleType.Number, 14).Value = IIf(maxFamAmt <> "", maxFamAmt, DBNull.Value)
                cmd.Parameters.Add("P_ACC_ID", OracleType.Number, 10).Value = maxAccID
                cmd.Parameters.Add("P_ACCR_TYP_ID", OracleType.Number, 10).Value = maxAccrTypID
                cmd.Parameters.Add("P_INDIV_EOB_ID", OracleType.Number, 10).Value = IIf(maxIndivEOBId <> "", maxIndivEOBId, DBNull.Value)
                cmd.Parameters.Add("P_FAMILY_EOB_ID", OracleType.Number, 10).Value = IIf(maxFamEOBId <> "", maxFamEOBId, DBNull.Value)
                cmd.Parameters.Add("P_INE_ID", OracleType.Number, 10).Value = IIf(maxIneId <> "", maxIneId, DBNull.Value)
                cmd.Parameters.Add("P_INDIVIDUAL_UNIT", OracleType.Number, 10).Value = IIf(maxIndivUnit <> "", maxIndivUnit, DBNull.Value)
                cmd.Parameters.Add("P_FAMILY_UNIT", OracleType.Number, 10).Value = IIf(maxFamUnit <> "", maxFamUnit, DBNull.Value)
                cmd.Parameters.Add("P_PLN_CLM_INFO_ID", OracleType.Number, 10).Value = plnClmInfoID
                cmd.Parameters.Add("P_NO_OF_FAMILY_MEMBERS", OracleType.Number, 2).Value = IIf(maxNoofMem <> "", maxNoofMem, DBNull.Value)
                InsMaxPlnAccID = New OracleParameter("P_PLN_ACC_ID", OracleType.Number, 10)
                InsMaxPlnAccID.Direction = ParameterDirection.InputOutput
                If maxPlnAccID = "" Then
                    InsMaxPlnAccID.Value = DBNull.Value
                Else
                    InsMaxPlnAccID.Value = maxPlnAccID
                End If
                cmd.Parameters.Add(InsMaxPlnAccID)

                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                retVal = String.Format("{0}|{1}", ErrMsg.Value, InsMaxPlnAccID.Value)
            End If

            If Mode = "DELETE" Then
                query = " DELETE FROM plan_accumulators WHERE pln_acc_id   = " & maxPlnAccID
                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAllowAccmCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_ConnStr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim comboData As New RadComboBoxData

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        Dim query As String = " SELECT " & _
                                   "   a.acc_id " & _
                                   " , a.acc_code " & _
                                   " , a.description " & _
                            " FROM  " & _
                                    " accumulators a " & _
                                    " JOIN accumulator_types att ON (att.acc_typ_id = a.acc_typ_id)  " & _
                            " WHERE " & _
                                    " att.acc_typ_code = 'ALLOWED' " & _
                            " ORDER BY   " & _
                                    " a.acc_code "

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daAllowed As New OracleDataAdapter(cmd)
        Dim dtAllowed As New DataTable()
        Try
            con.Open()
            daAllowed.Fill(dtAllowed)
            For Each dtRow As DataRow In dtAllowed.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("acc_code").ToString()
                itemData.Value = dtRow("acc_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()

        Finally
            dtAllowed.Dispose()
            daAllowed.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetMaxAccmCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_ConnStr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim comboData As New RadComboBoxData

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        Dim query As String = " SELECT " & _
                                    " a.acc_id  " & _
                                    " , a.acc_code " & _
                                    " , a.description  " & _
                              " FROM  " & _
                                    " accumulators a  " & _
                                    " JOIN accumulator_types att ON (att.acc_typ_id= a.acc_typ_id)  " & _
                              " WHERE  " & _
                                    " att.acc_typ_code = 'MAX'  " & _
                              " ORDER BY  " & _
                                    " a.acc_code ASC "

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daMax As New OracleDataAdapter(cmd)
        Dim dtMax As New DataTable()
        Try
            con.Open()
            daMax.Fill(dtMax)
            For Each dtRow As DataRow In dtMax.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("acc_code").ToString()
                itemData.Value = dtRow("acc_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()

        Finally
            dtMax.Dispose()
            daMax.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCoInsAccmCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_ConnStr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim comboData As New RadComboBoxData

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        Dim query As String = " SELECT " & _
                                    "   a.acc_id " & _
                                    " , a.acc_code " & _
                                    " , a.description " & _
                            " FROM  " & _
                                    " accumulators a   " & _
                                    " JOIN accumulator_types att ON (att.acc_typ_id = a.acc_typ_id)  " & _
                            " WHERE  " & _
                                    " att.acc_typ_code = 'CO-INS' " & _
                            " ORDER BY   " & _
                                   " a.acc_code "

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daCoIns As New OracleDataAdapter(cmd)
        Dim dtCoIns As New DataTable()
        Try
            con.Open()
            daCoIns.Fill(dtCoIns)
            For Each dtRow As DataRow In dtCoIns.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("acc_code").ToString()
                itemData.Value = dtRow("acc_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()

        Finally
            dtCoIns.Dispose()
            daCoIns.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAccumulators(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_ConnStr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim comboData As New RadComboBoxData

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        Dim query As String = " SELECT " & _
                                        "   a.acc_id " & _
                                        " , a.acc_code " & _
                                        " , a.description " & _
                                " FROM  " & _
                                        " accumulators a  " & _
                                        " JOIN accumulator_types att ON (att.acc_typ_id = a.acc_typ_id)  " & _
                                " WHERE  " & _
                                        " att.acc_typ_code = 'CO-PAY' " & _
                                " ORDER BY " & _
                                        " a.acc_code ASC "

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daAccumulator As New OracleDataAdapter(cmd)
        Dim dtAccumulator As New DataTable()
        Try
            con.Open()
            daAccumulator.Fill(dtAccumulator)
            For Each dtRow As DataRow In dtAccumulator.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("acc_code").ToString()
                itemData.Value = dtRow("acc_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()

        Finally
            dtAccumulator.Dispose()
            daAccumulator.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAccrTypCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_ConnStr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim comboData As New RadComboBoxData

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        Dim query As String = " SELECT " & _
                                    "  aat.accr_typ_id " & _
                                    " , aat.accr_typ_code " & _
                                    " , aat.description " & _
                              " FROM  " & _
                                    " accum_accrual_types aat  " & _
                               " ORDER BY  " & _
                                    " aat.accr_typ_code ASC "

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daAccrType As New OracleDataAdapter(cmd)
        Dim dtAccrType As New DataTable()
        Try
            con.Open()
            daAccrType.Fill(dtAccrType)
            For Each dtRow As DataRow In dtAccrType.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("accr_typ_code").ToString()
                itemData.Value = dtRow("accr_typ_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()

        Finally
            dtAccrType.Dispose()
            daAccrType.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetEOBCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_ConnStr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim comboData As New RadComboBoxData

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        Dim query As String = " SELECT " & _
                                    "  e.eob_id " & _
                                    " ,e.eob_code " & _
                                    " ,e.eob_comment " & _
                              " FROM " & _
                                   " eob_comments e " & _
                              " ORDER BY " & _
                                   " e.eob_code ASC "

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daEOBCodes As New OracleDataAdapter(cmd)
        Dim dtEOBCodes As New DataTable()
        Try
            con.Open()
            daEOBCodes.Fill(dtEOBCodes)
            For Each dtRow As DataRow In dtEOBCodes.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("eob_code").ToString()
                itemData.Value = dtRow("eob_id").ToString()
                itemData.Attributes("eob_comment") = dtRow("eob_comment").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()

        Finally
            dtEOBCodes.Dispose()
            daEOBCodes.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetOOPCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_ConnStr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim comboData As New RadComboBoxData

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        Dim query As String = " SELECT " & _
                                        "  pa.pln_acc_id " & _
                                        " , pa.individual_amt " & _
                                        "  , pa.family_amt " & _
                                        " , a.acc_id " & _
                                        " , a.acc_code " & _
                                        " , a.description " & _
                                        " , aat.accr_typ_code " & _
                                " FROM  " & _
                                        " plan_accumulators         pa  " & _
                                        " JOIN accumulators         a   ON (a.acc_id = pa.acc_id) " & _
                                        " JOIN ACCUM_ACCRUAL_TYPES  aat ON (aat.accr_typ_id=pa.accr_typ_id) " & _
                                " WHERE  " & _
                                        " pa.pln_clm_info_id= " & context("pln_clm_info_id") & _
                                         " AND  " & _
                                            " EXISTS( " & _
                                                " SELECT 1 " & _
                                                " FROM  " & _
                                                    " accumulators                acc " & _
                                                    " JOIN  accumulator_types     att ON (att.acc_typ_id = acc.acc_typ_id) " & _
                                                " WHERE " & _
                                                    " acc.acc_id=pa.acc_id  " & _
                                                    " AND att.acc_typ_code = 'OOP' " & _
                                                " ) " & _
                                " ORDER BY   " & _
                                    " a.acc_code ASC "

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daOOPCodes As New OracleDataAdapter(cmd)
        Dim dtOOPCodes As New DataTable()
        Try
            con.Open()
            daOOPCodes.Fill(dtOOPCodes)
            For Each dtRow As DataRow In dtOOPCodes.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("acc_code").ToString()
                itemData.Value = dtRow("pln_acc_id").ToString()
                itemData.Attributes("individual_amt") = dtRow("individual_amt").ToString()
                itemData.Attributes("family_amt") = dtRow("family_amt").ToString()
                itemData.Attributes("accr_typ_code") = dtRow("accr_typ_code").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()

        Finally
            dtOOPCodes.Dispose()
            daOOPCodes.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetOOPAccmCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_ConnStr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim comboData As New RadComboBoxData

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        Dim query As String = " SELECT " & _
                                        "   a.acc_id " & _
                                        " , a.acc_code " & _
                                        " , a.description " & _
                                " FROM  " & _
                                        " accumulators a   " & _
                                        " JOIN accumulator_types att ON (att.acc_typ_id = a.acc_typ_id)  " & _
                                " WHERE  " & _
                                        " att.acc_typ_code = 'OOP' " & _
                                " ORDER BY  " & _
                                        " a.acc_code ASC "

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daOOPAccumulator As New OracleDataAdapter(cmd)
        Dim dtOOPAccumulator As New DataTable()
        Try
            con.Open()
            daOOPAccumulator.Fill(dtOOPAccumulator)
            For Each dtRow As DataRow In dtOOPAccumulator.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("acc_code").ToString()
                itemData.Value = dtRow("acc_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()

        Finally
            dtOOPAccumulator.Dispose()
            daOOPAccumulator.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetDedAccmCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_ConnStr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim comboData As New RadComboBoxData

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        Dim query As String = " SELECT " & _
                                    "   a.acc_id " & _
                                    " , a.acc_code " & _
                                    " , a.description " & _
                                " FROM  " & _
                                    " accumulators a  " & _
                                    " JOIN accumulator_types att ON (att.acc_typ_id = a.acc_typ_id) " & _
                                " WHERE  " & _
                                    " att.acc_typ_code = 'DED' " & _
                                " ORDER BY  " & _
                                    " a.acc_code ASC "

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daDedAccumulator As New OracleDataAdapter(cmd)
        Dim dtDedAccumulator As New DataTable()
        Try
            con.Open()
            daDedAccumulator.Fill(dtDedAccumulator)
            For Each dtRow As DataRow In dtDedAccumulator.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("acc_code").ToString()
                itemData.Value = dtRow("acc_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()

        Finally
            dtDedAccumulator.Dispose()
            daDedAccumulator.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    ''=================================Accumulator-Co-Pay-End=========================''

    ''================================= CutBack Modifier-Begin=========================''

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAccLvl(ByVal sortExpressions As String) As System.Collections.Generic.IList(Of AccLvl)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daAccLvl As New OracleDataAdapter
        Dim dsAccLvl As New DataSet()
        Dim AccLvlList As New System.Collections.Generic.List(Of AccLvl)
        Dim l_AccLvl As New AccLvl
        Dim query As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_AccLvl = New AccLvl
            l_AccLvl.ErrMsg = "Session Expired"
            AccLvlList.Add(l_AccLvl)
            Return AccLvlList
        End If

        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "acc_lvl_code ", sortExpressions)

        Try
            query = "SELECT " & _
                                    " q.* " & _
                                        " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " & _
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                    " FROM ( " & _
                            " SELECT " & _
                                    " al.acc_lvl_id " & _
                                    " , al.acc_lvl_code " & _
                                    " , al.description " & _
                            " FROM " & _
                                    " accrual_levels                al " & _
                            " ORDER BY " & _
                                    " al.acc_lvl_code " & _
                        " ) q "

            cmd = New OracleCommand(query, con)
            daAccLvl.SelectCommand = cmd
            daAccLvl.Fill(dsAccLvl)

            For Each drConInfo As DataRow In dsAccLvl.Tables(0).Rows
                l_AccLvl = New AccLvl
                l_AccLvl.acc_lvl_id = drConInfo("acc_lvl_id").ToString
                l_AccLvl.acc_lvl_code = drConInfo("acc_lvl_code").ToString
                l_AccLvl.description = drConInfo("description").ToString
                l_AccLvl.ErrMsg = "SUCCESS"
                AccLvlList.Add(l_AccLvl)
            Next
        Catch ex As Exception
            l_AccLvl = New AccLvl
            l_AccLvl.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AccLvlList.Add(l_AccLvl)
        Finally
            dsAccLvl.Clear()
            daAccLvl.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AccLvlList
    End Function

    Public Class AccLvl
        Private _acc_lvl_id As String
        Private _acc_lvl_code As String
        Private _description As String
        Private _errMsg As String

        Public Property acc_lvl_id() As String
            Get
                Return Me._acc_lvl_id
            End Get
            Set(ByVal value As String)
                If Me._acc_lvl_id <> value Then
                    Me._acc_lvl_id = value
                End If
            End Set
        End Property

        Public Property acc_lvl_code() As String
            Get
                Return Me._acc_lvl_code
            End Get
            Set(ByVal value As String)
                If Me._acc_lvl_code <> value Then
                    Me._acc_lvl_code = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCutbackMod(ByVal PlnClmID As String, ByVal AccLvlID As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CutBack)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daCutback As New OracleDataAdapter
        Dim dsCutback As New DataSet()
        Dim CutbackList As New System.Collections.Generic.List(Of CutBack)
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String
        Dim Cutback As New CutBack

        If HttpContext.Current.Session("username") Is Nothing Then
            Cutback = New CutBack
            Cutback.ErrMsg = "Session Expired"
            CutbackList.Add(Cutback)
            Return CutbackList
        End If

        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "mod_code ", sortExpressions)

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If PlnClmID = "" Then
            PlnClmID = "0"
        End If

        If AccLvlID = "" Then
            AccLvlID = "0"
        End If

        Try
            Dim query As String = "SELECT " & _
                                        " q.* " & _
                                        " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " & _
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                " FROM " & _
                                        " ( " & _
                                                " SELECT " & _
                                                                " cm.cut_mod_id " & _
                                                                " , cm.cut_percentage " & _
                                                                " , cm.mod_id " & _
                                                                " , cm.ine_id " & _
                                                                " , m.mod_code " & _
                                                                " , ic.ine_code " & _
                                                                " , ic.ine_comment  " & _
                                                " FROM " & _
                                                                " cutback_modifiers cm " & _
                                                                " JOIN modifiers m ON(m.mod_id=cm.mod_id) " & _
                                                                " JOIN ineligible_codes ic ON(ic.ine_id=cm.ine_id) " & _
                                                " WHERE " & _
                                                                " cm.acc_lvl_id= " & AccLvlID & _
                                                                " AND pln_clm_info_id= " & PlnClmID & _
                                                " ORDER BY " & _
                                                                " m.mod_code " & _
                                " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper
            cmd = New OracleCommand(query, con)
            daCutback.SelectCommand = cmd
            daCutback.Fill(dsCutback)

            For Each drCutback As DataRow In dsCutback.Tables(0).Rows
                Cutback = New CutBack
                Cutback.cut_mod_id = drCutback("cut_mod_id").ToString
                Cutback.cut_percentage = String.Format("{0:n}", drCutback("cut_percentage"))
                Cutback.mod_id = drCutback("mod_id").ToString
                Cutback.ine_id = drCutback("ine_id").ToString
                Cutback.mod_code = drCutback("mod_code").ToString
                Cutback.ine_code = drCutback("ine_code").ToString
                Cutback.ine_comment = drCutback("ine_comment").ToString
                Cutback.ErrMsg = "SUCCESS"
                CutbackList.Add(Cutback)
            Next
        Catch ex As Exception
            Cutback = New CutBack
            Cutback.ErrMsg = ex.Message.ToString
            CutbackList.Add(Cutback)
        Finally
            dsCutback.Clear()
            daCutback.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CutbackList
    End Function

    Public Class CutBack
        Private _cut_mod_id As String
        Private _cut_percentage As String
        Private _mod_id As String
        Private _ine_id As String
        Private _mod_code As String
        Private _ine_code As String
        Private _ine_comment As String
        Private _errMsg As String

        Public Property cut_mod_id() As String
            Get
                Return Me._cut_mod_id
            End Get
            Set(ByVal value As String)
                If Me._cut_mod_id <> value Then
                    Me._cut_mod_id = value
                End If
            End Set
        End Property

        Public Property cut_percentage() As String
            Get
                Return Me._cut_percentage
            End Get
            Set(ByVal value As String)
                If Me._cut_percentage <> value Then
                    Me._cut_percentage = value
                End If
            End Set
        End Property

        Public Property mod_id() As String
            Get
                Return Me._mod_id
            End Get
            Set(ByVal value As String)
                If Me._mod_id <> value Then
                    Me._mod_id = value
                End If
            End Set
        End Property

        Public Property ine_id() As String
            Get
                Return Me._ine_id
            End Get
            Set(ByVal value As String)
                If Me._ine_id <> value Then
                    Me._ine_id = value
                End If
            End Set
        End Property

        Public Property mod_code() As String
            Get
                Return Me._mod_code
            End Get
            Set(ByVal value As String)
                If Me._mod_code <> value Then
                    Me._mod_code = value
                End If
            End Set
        End Property

        Public Property ine_code() As String
            Get
                Return Me._ine_code
            End Get
            Set(ByVal value As String)
                If Me._ine_code <> value Then
                    Me._ine_code = value
                End If
            End Set
        End Property

        Public Property ine_comment() As String
            Get
                Return Me._ine_comment
            End Get
            Set(ByVal value As String)
                If Me._ine_comment <> value Then
                    Me._ine_comment = value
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
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageCutbackMod(ByVal l_CutModID As String, ByVal l_PlnclmInfoID As String, ByVal l_AcclvlID As String, ByVal l_ModID As String, ByVal l_IneID As String, ByVal l_CutPercent As String, ByVal Mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim CutModID As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            Dim query As String = " BEGIN " & _
                                        " IF :P_MODE = 'INSERT' THEN " & _
                                                " INSERT INTO " & _
                                                        " cutback_modifiers ( " & _
                                                                    " pln_clm_info_id " & _
                                                                    " , acc_lvl_id " & _
                                                                    " , mod_id " & _
                                                                    " , ine_id " & _
                                                                    " , cut_percentage " & _
                                                                  " ) " & _
                                                    " VALUES ( " & _
                                                                    " :P_PLN_CLM_INFO_ID " & _
                                                                    " , :P_ACC_LVL_ID " & _
                                                                    " , :P_MOD_ID " & _
                                                                    " , :P_INE_ID " & _
                                                                    " , :P_CUT_PERCENTAGE " & _
                                                                  " )  " & _
                                                " RETURNING cut_mod_id INTO :P_CUT_MOD_ID ; " & _
                                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                                " UPDATE " & _
                                                    " cutback_modifiers " & _
                                                " SET " & _
                                                    " ine_id = :P_INE_ID " & _
                                                    " , cut_percentage = :P_CUT_PERCENTAGE " & _
                                                " WHERE " & _
                                                    " cut_mod_id = :P_CUT_MOD_ID ; " & _
                                        " ELSIF :P_MODE = 'DELETE' THEN " & _
                                            " DELETE FROM cutback_modifiers WHERE cut_mod_id = :P_CUT_MOD_ID ; " & _
                                        " END IF ; " & _
                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                            " EXCEPTION " & _
                                " 	WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'ERR ==== ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            CutModID = New OracleParameter("P_CUT_MOD_ID", OracleType.Number, 10)
            CutModID.Direction = ParameterDirection.InputOutput
            If l_CutModID = "" Then
                CutModID.Value = DBNull.Value
            Else
                CutModID.Value = l_CutModID
            End If
            cmd.Parameters.Add(CutModID)
            cmd.Parameters.Add("P_PLN_CLM_INFO_ID", OracleType.VarChar, 10).Value = l_PlnclmInfoID
            cmd.Parameters.Add("P_ACC_LVL_ID", OracleType.VarChar, 10).Value = l_AcclvlID
            cmd.Parameters.Add("P_MOD_ID", OracleType.VarChar, 10).Value = l_ModID
            cmd.Parameters.Add("P_INE_ID", OracleType.VarChar, 10).Value = l_IneID
            cmd.Parameters.Add("P_CUT_PERCENTAGE", OracleType.VarChar, 10).Value = l_CutPercent
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = ErrMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = ErrMsg.Value.ToString + "|" + CutModID.Value.ToString
                Else
                    result = ErrMsg.Value.ToString + "|"
                End If
            End If

        Catch ex As Exception
            result = ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    ''================================= CutBack Modifier-End =========================''

    ''================================= Benefit Rules-Begin=========================''

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBenefitRules(ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of BenRule)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daBenRule As New OracleDataAdapter
        Dim dsBenRule As New DataSet()
        Dim BenRuleList As New System.Collections.Generic.List(Of BenRule)
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String
        Dim BenRule As New BenRule

        If HttpContext.Current.Session("username") Is Nothing Then
            BenRule = New BenRule
            BenRule.ErrMsg = "Session Expired"
            BenRuleList.Add(BenRule)
            Return BenRuleList
        End If

        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, " ben_rul_typ_code ", sortExpressions)

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        Try
            Dim query As String = "SELECT " & _
                                        " q.* " & _
                                        " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " & _
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                " FROM " & _
                                        " ( " & _
                                                " SELECT " & _
                                                                " brt.ben_rul_typ_id " & _
                                                                " , brt.ben_rul_typ_code " & _
                                                                " , brt.description " & _
                                                " FROM " & _
                                                                " benefit_rule_types brt " & _
                                                " ORDER BY " & _
                                                                " ben_rul_typ_code " & _
                                " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            daBenRule.SelectCommand = cmd
            daBenRule.Fill(dsBenRule)

            For Each drBenRule As DataRow In dsBenRule.Tables(0).Rows
                BenRule = New BenRule
                BenRule.ben_rul_typ_id = drBenRule("ben_rul_typ_id").ToString
                BenRule.ben_rul_typ_code = drBenRule("ben_rul_typ_code").ToString
                BenRule.description = drBenRule("description").ToString
                BenRule.ErrMsg = "SUCCESS"
                BenRuleList.Add(BenRule)
            Next
        Catch ex As Exception
            BenRule = New BenRule
            BenRule.ErrMsg = ex.Message.ToString
            BenRuleList.Add(BenRule)
        Finally
            dsBenRule.Clear()
            daBenRule.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return BenRuleList
    End Function

    Public Class BenRule
        Private _ben_rul_typ_id As String
        Private _ben_rul_typ_code As String
        Private _description As String
        Private _errMsg As String

        Public Property ben_rul_typ_id() As String
            Get
                Return Me._ben_rul_typ_id
            End Get
            Set(ByVal value As String)
                If Me._ben_rul_typ_id <> value Then
                    Me._ben_rul_typ_id = value
                End If
            End Set
        End Property

        Public Property ben_rul_typ_code() As String
            Get
                Return Me._ben_rul_typ_code
            End Get
            Set(ByVal value As String)
                If Me._ben_rul_typ_code <> value Then
                    Me._ben_rul_typ_code = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRanges(ByVal PlnClmID As String, ByVal BenRulTypID As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Ranges)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daRanges As New OracleDataAdapter
        Dim dsRanges As New DataSet()
        Dim RangesList As New System.Collections.Generic.List(Of Ranges)
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String
        Dim Ranges As New Ranges

        If HttpContext.Current.Session("username") Is Nothing Then
            Ranges = New Ranges
            Ranges.ErrMsg = "Session Expired"
            RangesList.Add(Ranges)
            Return RangesList
        End If

        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "range_from DESC, range_to DESC ", sortExpressions)

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If PlnClmID = "" Then
            PlnClmID = "0"
        End If

        If BenRulTypID = "" Then
            BenRulTypID = "0"
        End If

        Try
            Dim query As String = " SELECT " & _
                                            " br.ben_rul_id " & _
                                            " , br.range_from " & _
                                            " , br.range_to " & _
                                 " FROM " & _
                                            " benefit_rules br " & _
                                 " WHERE " & _
                                            " br.ben_rul_typ_id= " & BenRulTypID & _
                                            " AND br.pln_clm_info_id= " & PlnClmID & _
                                            l_filterExpression.ToUpper & _
                                 sortExpressions


            cmd = New OracleCommand(query, con)
            daRanges.SelectCommand = cmd
            daRanges.Fill(dsRanges)

            For Each drRanges As DataRow In dsRanges.Tables(0).Rows
                Ranges = New Ranges
                Ranges.ben_rul_id = drRanges("ben_rul_id").ToString
                Ranges.range_from = drRanges("range_from").ToString
                Ranges.range_to = drRanges("range_to").ToString
                Ranges.ErrMsg = "SUCCESS"
                RangesList.Add(Ranges)
            Next
        Catch ex As Exception
            Ranges = New Ranges
            Ranges.ErrMsg = ex.Message.ToString
            RangesList.Add(Ranges)
        Finally
            dsRanges.Clear()
            daRanges.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return RangesList
    End Function

    Public Class Ranges
        Private _ben_rul_id As String
        Private _range_from As String
        Private _range_to As String
        Private _errMsg As String

        Public Property ben_rul_id() As String
            Get
                Return Me._ben_rul_id
            End Get
            Set(ByVal value As String)
                If Me._ben_rul_id <> value Then
                    Me._ben_rul_id = value
                End If
            End Set
        End Property

        Public Property range_from() As String
            Get
                Return Me._range_from
            End Get
            Set(ByVal value As String)
                If Me._range_from <> value Then
                    Me._range_from = value
                End If
            End Set
        End Property

        Public Property range_to() As String
            Get
                Return Me._range_to
            End Get
            Set(ByVal value As String)
                If Me._range_to <> value Then
                    Me._range_to = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBenCode(ByVal BenRulID As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of BenCode)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daBenCode As New OracleDataAdapter
        Dim dsBenCode As New DataSet()
        Dim BenCodeList As New System.Collections.Generic.List(Of BenCode)
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String
        Dim BenCode As New BenCode

        If HttpContext.Current.Session("username") Is Nothing Then
            BenCode = New BenCode
            BenCode.ErrMsg = "Session Expired"
            BenCodeList.Add(BenCode)
            Return BenCodeList
        End If

        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, " bc.ben_code ", sortExpressions)

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If BenRulID = "" Then
            BenRulID = "0"
        End If

        Try
            Dim query As String = " SELECT " & _
                                            " brc.ben_rul_cod_id " & _
                                            " , brc.ben_id " & _
                                            " , bc.ben_code " & _
                                            " , bc.description " & _
                                 " FROM " & _
                                            " benefit_rule_codes brc " & _
                                            " JOIN benefit_codes bc ON (bc.ben_id=brc.ben_id)" & _
                                 " WHERE " & _
                                            " brc.ben_rul_id= " & BenRulID & _
                                           l_filterExpression.ToUpper & _
                                 sortExpressions


            cmd = New OracleCommand(query, con)
            daBenCode.SelectCommand = cmd
            daBenCode.Fill(dsBenCode)

            For Each drBenCode As DataRow In dsBenCode.Tables(0).Rows
                BenCode = New BenCode
                BenCode.ben_rul_cod_id = drBenCode("ben_rul_cod_id").ToString
                BenCode.ben_id = drBenCode("ben_id").ToString
                BenCode.ben_code = drBenCode("ben_code").ToString
                BenCode.description = drBenCode("description").ToString
                BenCode.ErrMsg = "SUCCESS"
                BenCodeList.Add(BenCode)
            Next
        Catch ex As Exception
            BenCode = New BenCode
            BenCode.ErrMsg = ex.Message.ToString
            BenCodeList.Add(BenCode)
        Finally
            dsBenCode.Clear()
            daBenCode.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return BenCodeList
    End Function

    Public Class BenCode
        Private _ben_rul_cod_id As String
        Private _ben_id As String
        Private _ben_code As String
        Private _description As String
        Private _errMsg As String

        Public Property ben_rul_cod_id() As String
            Get
                Return Me._ben_rul_cod_id
            End Get
            Set(ByVal value As String)
                If Me._ben_rul_cod_id <> value Then
                    Me._ben_rul_cod_id = value
                End If
            End Set
        End Property

        Public Property ben_id() As String
            Get
                Return Me._ben_id
            End Get
            Set(ByVal value As String)
                If Me._ben_id <> value Then
                    Me._ben_id = value
                End If
            End Set
        End Property

        Public Property ben_code() As String
            Get
                Return Me._ben_code
            End Get
            Set(ByVal value As String)
                If Me._ben_code <> value Then
                    Me._ben_code = value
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
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageRanges(ByVal l_BenRulID As String, ByVal l_BenRulTypID As String, ByVal l_PlnclmInfoID As String, ByVal l_RangeFrom As String, ByVal l_RangeTo As String, ByVal Mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim BenRulID As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            Dim query As String = " BEGIN " & _
                                        " IF :P_MODE = 'INSERT' THEN " & _
                                                " INSERT INTO " & _
                                                        " benefit_rules ( " & _
                                                                    " pln_clm_info_id " & _
                                                                    " , ben_rul_typ_id " & _
                                                                    " , range_from " & _
                                                                    " , range_to " & _
                                                                   " ) " & _
                                                    " VALUES ( " & _
                                                                    " :P_PLN_CLM_INFO_ID " & _
                                                                    " , :P_BEN_RUL_TYP_ID " & _
                                                                    " , :P_RANGE_FROM " & _
                                                                    " , :P_RANGE_TO " & _
                                                            " )  " & _
                                                " RETURNING ben_rul_id INTO :P_BEN_RUL_ID ; " & _
                                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                                " UPDATE " & _
                                                    " benefit_rules " & _
                                                " SET " & _
                                                    " range_from = :P_RANGE_FROM " & _
                                                    " , range_to = :P_RANGE_TO " & _
                                                " WHERE " & _
                                                    " ben_rul_id = :P_BEN_RUL_ID ; " & _
                                        " ELSIF :P_MODE = 'DELETE' THEN " & _
                                            " DELETE FROM benefit_rules WHERE ben_rul_id = :P_BEN_RUL_ID ; " & _
                                        " END IF ; " & _
                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                            " EXCEPTION " & _
                                " 	WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'ERR ==== ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            BenRulID = New OracleParameter("P_BEN_RUL_ID", OracleType.Number, 10)
            BenRulID.Direction = ParameterDirection.InputOutput
            If l_BenRulID = "" Then
                BenRulID.Value = DBNull.Value
            Else
                BenRulID.Value = l_BenRulID
            End If
            cmd.Parameters.Add(BenRulID)
            cmd.Parameters.Add("P_PLN_CLM_INFO_ID", OracleType.VarChar, 10).Value = l_PlnclmInfoID
            cmd.Parameters.Add("P_BEN_RUL_TYP_ID", OracleType.VarChar, 10).Value = l_BenRulTypID
            cmd.Parameters.Add("P_RANGE_FROM", OracleType.VarChar, 20).Value = l_RangeFrom
            cmd.Parameters.Add("P_RANGE_TO", OracleType.VarChar, 20).Value = l_RangeTo
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = ErrMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = ErrMsg.Value.ToString + "|" + BenRulID.Value.ToString
                Else
                    result = ErrMsg.Value.ToString + "|"
                End If
            End If

        Catch ex As Exception
            result = ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageBencode(ByVal l_BenRulCodID As String, ByVal l_BenRulID As String, ByVal l_BenID As String, ByVal Mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim BenRulCodID As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            Dim query As String = " BEGIN " & _
                                        " IF :P_MODE = 'INSERT' THEN " & _
                                                " INSERT INTO " & _
                                                        " benefit_rule_codes ( " & _
                                                                    " ben_rul_id " & _
                                                                    " , ben_id " & _
                                                                " ) " & _
                                                    " VALUES ( " & _
                                                                    " :P_BEN_RUL_ID " & _
                                                                    " , :P_BEN_ID " & _
                                                            " )  " & _
                                                " RETURNING ben_rul_cod_id INTO :P_BEN_RUL_COD_ID ; " & _
                                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                                " UPDATE " & _
                                                    " benefit_rule_codes " & _
                                                " SET " & _
                                                    " ben_id = :P_BEN_ID " & _
                                                " WHERE " & _
                                                    " ben_rul_cod_id = :P_BEN_RUL_COD_ID ; " & _
                                        " ELSIF :P_MODE = 'DELETE' THEN " & _
                                            " DELETE FROM benefit_rule_codes WHERE ben_rul_cod_id = :P_BEN_RUL_COD_ID ; " & _
                                        " END IF ; " & _
                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                            " EXCEPTION " & _
                                " 	WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'ERR ==== ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            BenRulCodID = New OracleParameter("P_BEN_RUL_COD_ID", OracleType.Number, 10)
            BenRulCodID.Direction = ParameterDirection.InputOutput
            If l_BenRulCodID = "" Then
                BenRulCodID.Value = DBNull.Value
            Else
                BenRulCodID.Value = l_BenRulCodID
            End If
            cmd.Parameters.Add(BenRulCodID)
            cmd.Parameters.Add("P_BEN_RUL_ID", OracleType.VarChar, 10).Value = l_BenRulID
            cmd.Parameters.Add("P_BEN_ID", OracleType.VarChar, 10).Value = l_BenID
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = ErrMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = ErrMsg.Value.ToString + "|" + BenRulCodID.Value.ToString
                Else
                    result = ErrMsg.Value.ToString + "|"
                End If
            End If

        Catch ex As Exception
            result = ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    ''================================= Benefit Rules-End=========================''
    ''================================= Benefits - Begin =========================''

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBenefit(ByVal pageIndex As Int32, ByVal pageSize As String, ByVal PlnClmID As String, ByVal AccLvlID As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Benefit)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daBenefit As New OracleDataAdapter
        Dim dsBenefit As New DataSet()
        Dim BenefitList As New System.Collections.Generic.List(Of Benefit)
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String
        Dim Benefit As New Benefit
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            Benefit = New Benefit
            Benefit.ErrMsg = "Session Expired"
            BenefitList.Add(Benefit)
            Return BenefitList
        End If

        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "ben_code ", sortExpressions)

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If PlnClmID = "" Then
            PlnClmID = "0"
        End If

        If AccLvlID = "" Then
            AccLvlID = "0"
        End If

        Try
            Dim query As String = "SELECT " & _
                                            " * " & _
                                " FROM " & _
                                        " ( " & _
                                            "SELECT " & _
                                                    " q.* " & _
                                                    " , Count(*) OVER() BenCodeCnt" & _
                                                    " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " & _
                                                    " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                            " FROM " & _
                                                    " ( " & _
                                                        " SELECT " & _
                                                                " pbc.pln_ben_id " & _
                                                                " , pbc.inel_amt_pay_percent " & _
                                                                " , bc.ben_code " & _
                                                                " , pbc.ben_id " & _
                                                                " , sch.sch_code " & _
                                                                " , pbc.sch_id " & _
                                                                " , sch.percentile " & _
                                                        " FROM " & _
                                                                " plan_benefit_codes		pbc " & _
                                                                " JOIN benefit_codes		bc	ON (bc.ben_id = pbc.ben_id) " & _
                                                                " JOIN schedules		sch	ON (sch.sch_id = pbc.sch_id) " & _
                                                        " WHERE " & _
                                                                " pbc.acc_lvl_id  =" & AccLvlID & _
                                                                " AND pbc.pln_clm_info_id = " & PlnClmID & _
                                                                l_filterExpression.ToUpper & _
                                                                sortExpressions & _
                                        " ) q  " & _
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)
            daBenefit.SelectCommand = cmd
            daBenefit.Fill(dsBenefit)

            For Each drBenefit As DataRow In dsBenefit.Tables(0).Rows
                Benefit = New Benefit
                Benefit.pln_ben_id = drBenefit("pln_ben_id").ToString
                Benefit.inel_amt_pay_percent = String.Format("{0:n}", drBenefit("inel_amt_pay_percent"))
                Benefit.ben_code = drBenefit("ben_code").ToString
                Benefit.ben_id = drBenefit("ben_id").ToString
                Benefit.sch_code = drBenefit("sch_code").ToString
                Benefit.sch_id = drBenefit("sch_id").ToString
                Benefit.percentile = String.Format("{0:n}", drBenefit("percentile"))
                Benefit.RowCount = drBenefit("BenCodeCnt").ToString
                Benefit.ErrMsg = "SUCCESS"
                BenefitList.Add(Benefit)
            Next
        Catch ex As Exception
            Benefit = New Benefit
            Benefit.ErrMsg = ex.Message.ToString
            BenefitList.Add(Benefit)
        Finally
            dsBenefit.Clear()
            daBenefit.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return BenefitList
    End Function

    Public Class Benefit
        Private _pln_ben_id As String
        Private _inel_amt_pay_percent As String
        Private _ben_code As String
        Private _ben_id As String
        Private _sch_code As String
        Private _sch_id As String
        Private _percentile As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property pln_ben_id() As String
            Get
                Return Me._pln_ben_id
            End Get
            Set(ByVal value As String)
                If Me._pln_ben_id <> value Then
                    Me._pln_ben_id = value
                End If
            End Set
        End Property

        Public Property inel_amt_pay_percent() As String
            Get
                Return Me._inel_amt_pay_percent
            End Get
            Set(ByVal value As String)
                If Me._inel_amt_pay_percent <> value Then
                    Me._inel_amt_pay_percent = value
                End If
            End Set
        End Property

        Public Property ben_code() As String
            Get
                Return Me._ben_code
            End Get
            Set(ByVal value As String)
                If Me._ben_code <> value Then
                    Me._ben_code = value
                End If
            End Set
        End Property

        Public Property ben_id() As String
            Get
                Return Me._ben_id
            End Get
            Set(ByVal value As String)
                If Me._ben_id <> value Then
                    Me._ben_id = value
                End If
            End Set
        End Property

        Public Property sch_code() As String
            Get
                Return Me._sch_code
            End Get
            Set(ByVal value As String)
                If Me._sch_code <> value Then
                    Me._sch_code = value
                End If
            End Set
        End Property

        Public Property sch_id() As String
            Get
                Return Me._sch_id
            End Get
            Set(ByVal value As String)
                If Me._sch_id <> value Then
                    Me._sch_id = value
                End If
            End Set
        End Property

        Public Property percentile() As String
            Get
                Return Me._percentile
            End Get
            Set(ByVal value As String)
                If Me._percentile <> value Then
                    Me._percentile = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageBenefit(ByVal l_PlnBenID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim PlnBenID As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            Dim query As String = " BEGIN " & _
                                        " DELETE FROM plan_benefit_codes WHERE pln_ben_id = :P_PLN_BEN_ID ; " & _
                                        ":P_MESSAGE := 'SUCCESS' ; " & _
                                " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                            "		:P_MESSAGE := 'ERROR IN DELETING PLAN_BENEFIT_CODES - ' || SQLERRM ; " & _
                                            "		ROLLBACK ;" & _
                                " END ;"
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_BEN_ID", OracleType.VarChar, 10).Value = l_PlnBenID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString
        Catch ex As Exception
            result = ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBenAccum(ByVal PageIndex As Int32, ByVal pageSize As String, ByVal PlnBenID As String, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Accum)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAccum As New OracleDataAdapter
        Dim dsAccum As New DataSet()
        Dim AccumList As New System.Collections.Generic.List(Of Accum)
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String
        Dim Accum As New Accum
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            Accum = New Accum
            Accum.ErrMsg = "Session Expired"
            AccumList.Add(Accum)
            Return AccumList
        End If

        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "processing_order ", sortExpressions)

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If PlnBenID = "" Then
            PlnBenID = "0"
        End If

        Try
            Dim query As String = "SELECT " & _
                                                " * " & _
                                     " FROM " & _
                                            " ( " & _
                                         " SELECT " & _
                                                  " q.* " & _
                                                  " , Count(*) OVER() AccumulatorCnt " & _
                                                  " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " & _
                                                  " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                          " FROM " & _
                                                  " ( " & _
                                                          " SELECT " & _
                                                                  "  pab.pln_acb_id " & _
                                                                  " , pab.pln_acc_id " & _
                                                                  " , pab.processing_order " & _
                                                                  " , pab.accrue_only_flag " & _
                                                                  " , pab.goto_processing_order_line " & _
                                                                  " , pab.goto_condition_flag " & _
                                                                  " , pa.period " & _
                                                                  " , pa.individual_amt " & _
                                                                  " , pa.individual_unit " & _
                                                                  " , pa.family_amt " & _
                                                                  " , pa.family_unit " & _
                                                                  " , pa.percent " & _
                                                                  " , aat.accr_typ_code " & _
                                                                  " , at.acc_typ_code " & _
                                                                  " , a.acc_code " & _
                                                                  " , ( " & _
                                                                  " SELECT " & _
                                                                   " DECODE(COUNT(*), 0, 'TRUE', 'FALSE') " & _
                                                                  " FROM " & _
                                                                   " plan_accumulator_benefits   pab1 " & _
                                                                          " JOIN plan_benefit_codes     pbc ON (pab1.pln_ben_id = pbc.pln_ben_id)	" & _
                                                                          " JOIN claim_details          cd  ON (pbc.pln_clm_info_id = cd.pln_clm_info_id) " & _
                                                                  " WHERE " & _
                                                                   " pab1.pln_acc_id = pab.pln_acc_id " & _
                                                                          " AND pbc.ben_id = cd.ben_id " & _
                                                                  " ) allow_edit_oop_code " & _
                                                          " FROM " & _
                                                                  "  plan_accumulator_benefits pab " & _
                                                                  "  JOIN plan_accumulators pa ON (pa.pln_acc_id = pab.pln_acc_id) " & _
                                                                  "  JOIN accum_accrual_types aat ON (aat.accr_typ_id = pa.accr_typ_id ) " & _
                                                                  "  JOIN accumulators a ON (a.acc_id=pa.acc_id) " & _
                                                                  "  JOIN accumulator_types at ON (at.acc_typ_id=a.acc_typ_id) " & _
                                                          " WHERE " & _
                                                                  " pab.pln_ben_id = " & PlnBenID & _
                                                          " ORDER BY " & _
                                                                  " pab.processing_order " & _
                                      " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmd = New OracleCommand(query, con)
            daAccum.SelectCommand = cmd
            daAccum.Fill(dsAccum)

            For Each drAccum As DataRow In dsAccum.Tables(0).Rows
                Accum = New Accum
                Accum.pln_acb_id = drAccum("pln_acb_id").ToString
                Accum.pln_acc_id = drAccum("pln_acc_id").ToString
                Accum.processing_order = drAccum("processing_order").ToString
                Accum.accrue_only_flag = drAccum("accrue_only_flag").ToString
                Accum.RowCount = drAccum("AccumulatorCnt").ToString
                If drAccum("goto_processing_order_line").ToString <> "" Then
                    Accum.goto_processing_order_line = drAccum("goto_processing_order_line").ToString
                Else
                    Accum.goto_processing_order_line = " "
                End If

                Accum.goto_condition_flag = drAccum("goto_condition_flag").ToString
                If drAccum("period").ToString <> "" Then
                    Accum.period = drAccum("period").ToString
                Else
                    Accum.period = " "
                End If
                If drAccum("individual_amt").ToString <> "" Then
                    Accum.individual_amt = String.Format("{0:n}", drAccum("individual_amt"))
                Else
                    Accum.individual_amt = " "
                End If
                If drAccum("individual_unit").ToString <> "" Then
                    Accum.individual_unit = drAccum("individual_unit").ToString
                Else
                    Accum.individual_unit = " "
                End If
                If drAccum("family_amt").ToString <> "" Then
                    Accum.family_amt = String.Format("{0:n}", drAccum("family_amt"))
                Else
                    Accum.family_amt = " "
                End If
                If drAccum("family_unit").ToString <> "" Then
                    Accum.family_unit = drAccum("family_unit").ToString
                Else
                    Accum.family_unit = " "
                End If
                If drAccum("percent").ToString <> "" Then
                    Accum.percent = drAccum("percent").ToString
                Else
                    Accum.percent = " "
                End If
                Accum.accr_typ_code = drAccum("accr_typ_code").ToString
                Accum.allow_edit_oop_code = drAccum("allow_edit_oop_code").ToString
                Accum.acc_typ_code = drAccum("acc_typ_code").ToString
                Accum.acc_code = drAccum("acc_code").ToString
                Accum.ErrMsg = "SUCCESS"
                AccumList.Add(Accum)
            Next

        Catch ex As Exception
            Accum = New Accum
            Accum.ErrMsg = ex.Message.ToString
            AccumList.Add(Accum)
        Finally
            dsAccum.Clear()
            daAccum.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return AccumList
    End Function

    Public Class Accum
        Private _pln_acb_id As String
        Private _pln_acc_id As String
        Private _processing_order As String
        Private _accrue_only_flag As String
        Private _goto_processing_order_line As String
        Private _goto_condition_flag As String
        Private _period As String
        Private _individual_amt As String
        Private _individual_unit As String
        Private _family_amt As String
        Private _family_unit As String
        Private _percent As String
        Private _accr_typ_code As String
        Private _acc_typ_code As String
        Private _allow_edit_oop_code As String
        Private _acc_code As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property pln_acb_id() As String
            Get
                Return Me._pln_acb_id
            End Get
            Set(ByVal value As String)
                If Me._pln_acb_id <> value Then
                    Me._pln_acb_id = value
                End If
            End Set
        End Property

        Public Property pln_acc_id() As String
            Get
                Return Me._pln_acc_id
            End Get
            Set(ByVal value As String)
                If Me._pln_acc_id <> value Then
                    Me._pln_acc_id = value
                End If
            End Set
        End Property

        Public Property processing_order() As String
            Get
                Return Me._processing_order
            End Get
            Set(ByVal value As String)
                If Me._processing_order <> value Then
                    Me._processing_order = value
                End If
            End Set
        End Property

        Public Property accrue_only_flag() As String
            Get
                Return Me._accrue_only_flag
            End Get
            Set(ByVal value As String)
                If Me._accrue_only_flag <> value Then
                    Me._accrue_only_flag = value
                End If
            End Set
        End Property

        Public Property goto_processing_order_line() As String
            Get
                Return Me._goto_processing_order_line
            End Get
            Set(ByVal value As String)
                If Me._goto_processing_order_line <> value Then
                    Me._goto_processing_order_line = value
                End If
            End Set
        End Property

        Public Property goto_condition_flag() As String
            Get
                Return Me._goto_condition_flag
            End Get
            Set(ByVal value As String)
                If Me._goto_condition_flag <> value Then
                    Me._goto_condition_flag = value
                End If
            End Set
        End Property

        Public Property period() As String
            Get
                Return Me._period
            End Get
            Set(ByVal value As String)
                If Me._period <> value Then
                    Me._period = value
                End If
            End Set
        End Property

        Public Property individual_amt() As String
            Get
                Return Me._individual_amt
            End Get
            Set(ByVal value As String)
                If Me._individual_amt <> value Then
                    Me._individual_amt = value
                End If
            End Set
        End Property

        Public Property individual_unit() As String
            Get
                Return Me._individual_unit
            End Get
            Set(ByVal value As String)
                If Me._individual_unit <> value Then
                    Me._individual_unit = value
                End If
            End Set
        End Property

        Public Property family_amt() As String
            Get
                Return Me._family_amt
            End Get
            Set(ByVal value As String)
                If Me._family_amt <> value Then
                    Me._family_amt = value
                End If
            End Set
        End Property

        Public Property family_unit() As String
            Get
                Return Me._family_unit
            End Get
            Set(ByVal value As String)
                If Me._family_unit <> value Then
                    Me._family_unit = value
                End If
            End Set
        End Property

        Public Property percent() As String
            Get
                Return Me._percent
            End Get
            Set(ByVal value As String)
                If Me._percent <> value Then
                    Me._percent = value
                End If
            End Set
        End Property

        Public Property accr_typ_code() As String
            Get
                Return Me._accr_typ_code
            End Get
            Set(ByVal value As String)
                If Me._accr_typ_code <> value Then
                    Me._accr_typ_code = value
                End If
            End Set
        End Property

        Public Property acc_typ_code() As String
            Get
                Return Me._acc_typ_code
            End Get
            Set(ByVal value As String)
                If Me._acc_typ_code <> value Then
                    Me._acc_typ_code = value
                End If
            End Set
        End Property

        Public Property allow_edit_oop_code() As String
            Get
                Return Me._allow_edit_oop_code
            End Get
            Set(ByVal value As String)
                If Me._allow_edit_oop_code <> value Then
                    Me._allow_edit_oop_code = value
                End If
            End Set
        End Property

        Public Property acc_code() As String
            Get
                Return Me._acc_code
            End Get
            Set(ByVal value As String)
                If Me._acc_code <> value Then
                    Me._acc_code = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function insert_update_delete_accumulator(ByVal BenAccumXml As String, ByVal plnBenID As String, ByVal plnAcbID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, AccumulatorID As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            Dim query As String = " DECLARE " & _
                                        " l_plan_acc_ben_xml    CLOB := :P_PLAN_ACC_BEN_XML ; " & _
                " BEGIN " & _
                " FOR pln_ben_rec IN " & _
                                " (  SELECT " & _
                                                   " TRIM(EXTRACTVALUE(VALUE(X), '/PLAN_ACC_REC/PLN_ACB_ID'))                                                                                 pln_acb_id " & _
                                                 " , TRIM(EXTRACTVALUE(VALUE(X), '/PLAN_ACC_REC/PLN_ACC_ID'))                                                                                   pln_acc_id " & _
                                                 " , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X), '/PLAN_ACC_REC/PROCESSING_ORDER')))          processing_order " & _
                                                 " , TRIM(EXTRACTVALUE(VALUE(X), '/PLAN_ACC_REC/ACCRUE_ONLY_FLAG'))                                                                    accrue_only_flag " & _
                                                 " , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X), '/PLAN_ACC_REC/GOTO_PROCESSING_ORDER_LINE'))) goto_processing_order_line " & _
                                                 " , TRIM(EXTRACTVALUE(VALUE(X), '/PLAN_ACC_REC/GOTO_CONDITION_FLAG'))                                                                           goto_condition_flag " & _
                                           " , TRIM(EXTRACTVALUE(VALUE(X), '/PLAN_ACC_REC/MODE'))                                                                                          Acc_mode " & _
                                   " FROM " & _
                                                " TABLE ( XMLSEQUENCE(XMLTYPE(l_plan_acc_ben_xml). extract ('/PLAN_ACC_BEN/PLAN_ACC_REC'))) X   " & _
                                                " ) " & _
                                 " LOOP " & _
                                 " IF  pln_ben_rec.Acc_mode = 'INSERT' THEN " & _
                                                 " INSERT INTO " & _
                                                                " plan_accumulator_benefits " & _
                                                                                " (   processing_order " & _
                                                                                 "  , pln_acc_id " & _
                                                                                  " , pln_ben_id " & _
                                                                                 "  , accrue_only_flag " & _
                                                                                  " , goto_processing_order_line " & _
                                                                                  " , goto_condition_flag  ) " & _
                                                 " VALUES " & _
                                                                                " (    pln_ben_rec.processing_order " & _
                                                                                   " , pln_ben_rec.pln_acc_id " & _
                                                                                  "  , :P_PLN_BEN_ID " & _
                                                                                   " , pln_ben_rec.accrue_only_flag " & _
                                                                                   " , pln_ben_rec.goto_processing_order_line " & _
                                                                                   " , pln_ben_rec.goto_condition_flag " & _
                                                                               "  )  " & _
                                                " RETURNING pln_acb_id INTO :P_PLN_ACB_ID ; " & _
                                            " ELSIF pln_ben_rec.Acc_mode = 'UPDATE' THEN " & _
                                                 " UPDATE " & _
                                                                " plan_accumulator_benefits " & _
                                                " SET " & _
                                                                " processing_order                             = pln_ben_rec.processing_order " & _
                                                                " , accrue_only_flag                           = pln_ben_rec.accrue_only_flag " & _
                                                                " , goto_processing_order_line                 = pln_ben_rec.goto_processing_order_line " & _
                                                                " , pln_acc_id                                 = pln_ben_rec.pln_acc_id " & _
                                                                " , goto_condition_flag                        = pln_ben_rec.goto_condition_flag " & _
                                               "  WHERE " & _
                                                                " pln_acb_id = pln_ben_rec.pln_acb_id ;  " & _
                                                                " :P_PLN_ACB_ID := pln_ben_rec.pln_acb_id ;" & _
                                " ELSIF pln_ben_rec.Acc_mode = 'DELETE' THEN " & _
                                                " DELETE FROM plan_accumulator_benefits WHERE pln_acb_id = pln_ben_rec.pln_acb_id ; " & _
                                " END IF; " & _
                                " END LOOP ; " & _
                                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                " EXCEPTION   " & _
     " WHEN OTHERS THEN " & _
                                  " :P_MESSAGE := 'ERROR IN INSERTING/UPDATING PLAN_ACCUMULATOR_BENEFITS - ' || SQLERRM ; " & _
                                  " ROLLBACK ; " & _
                                " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_BEN_ID", OracleType.Number, 10).Value = IIf(plnBenID = "", DBNull.Value, plnBenID)
            cmd.Parameters.Add("P_PLAN_ACC_BEN_XML", OracleType.Clob).Value = IIf(BenAccumXml = "", DBNull.Value, BenAccumXml)
            cmd.Parameters.Add("P_PLN_ACB_ID", OracleType.Number, 10).Value = IIf(plnAcbID = "", DBNull.Value, plnAcbID)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            AccumulatorID = New OracleParameter("P_PLN_ACB_ID", OracleType.Number, 10)
            AccumulatorID.Direction = Data.ParameterDirection.InputOutput
            cmd.Parameters.Add(AccumulatorID)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = ErrMsg.Value.ToString + "|" + AccumulatorID.Value.ToString
            End If
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function allow_edit_oop_acc_code(ByVal PlnAccID As Integer) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim pMessage, pValue As New OracleParameter
        Dim result As String = ""
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try

            Dim sQuery As String = " DECLARE " & _
                                                " l_cnt   NUMBER      :=  0; " & _
                                    " BEGIN " & _
                                            " IF :P_PLN_ACC_ID IS NULL THEN " & _
                                            " :P_VALUE :='TRUE'; " & _
                                            " :P_MESSAGE := 'SUCCESS' ; " & _
                                            " RETURN ; " & _
                                            " END IF; " & _
                                        " SELECT " & _
                                            " COUNT(*) " & _
                                        " INTO " & _
                                            " l_cnt  " & _
                                        " FROM " & _
                                            " plan_accum_oop              pao  " & _
                                            " , plan_accumulator_benefits pab " & _
                                            " , plan_benefit_codes        pbc " & _
                                            " , claim_details             cd " & _
                                        " WHERE " & _
                                            " pao.oop_pln_acc_id = :P_PLN_ACC_ID " & _
                                            " AND pao.pln_acc_id = pab.pln_acc_id " & _
                                            " AND pab.pln_ben_id = pbc.pln_ben_id " & _
                                            " AND pbc.ben_id = cd.ben_id " & _
                                            " AND pbc.pln_clm_info_id = cd.pln_clm_info_id ; " & _
                                    " IF l_cnt > 0 THEN " & _
                                            " :P_VALUE :='FALSE'; " & _
                                    " ELSE " & _
                                            " :P_VALUE :='TRUE'; " & _
                                    " END IF; " & _
                                            " :P_MESSAGE := 'SUCCESS' ; " & _
                                    " EXCEPTION  " & _
                                                " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := 'Error: ' || SQLERRM  ;  " & _
                                    " END; "
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_ACC_ID", OracleType.Number, 50).Value = PlnAccID
            pMessage = New OracleParameter("P_MESSAGE", OracleType.Char, 1200)
            pMessage.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pMessage)
            pValue = New OracleParameter("P_VALUE", OracleType.Char, 1200)
            pValue.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pValue)
            cmd.ExecuteNonQuery()
            con.Close()
            cmd.Dispose()
            pMessage.Value = pMessage.Value.ToString().Trim()
            pValue.Value = pValue.Value.ToString().Trim()
            If pMessage.Value.ToString = "SUCCESS" Then
                result = pMessage.Value.ToString + "|" + pValue.Value.ToString
            Else
                result = pMessage.Value.ToString
            End If

        Catch ex As Exception
            result = ex.Message.ToString.Remove("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function allow_edit_acc_code(ByVal PlnAccID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim pMessage, pValue As New OracleParameter
        Dim result As String = ""
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            Dim sQuery As String = " DECLARE " & _
                                              " l_cnt   NUMBER      :=  0; " & _
                                    " BEGIN " & _
                                            " IF :P_PLN_ACC_ID IS NULL THEN " & _
                                                    " :P_VALUE :='TRUE'; " & _
                                                    " :P_MESSAGE := 'SUCCESS' ; " & _
                                                    " RETURN ; " & _
                                            " END IF; " & _
                                             " SELECT " & _
                                                " COUNT(*) " & _
                                            " INTO " & _
                                                " l_cnt   " & _
                                            " FROM   " & _
                                                " plan_accumulator_benefits   pab " & _
                                                " , plan_benefit_codes        pbc " & _
                                                " , claim_details             cd " & _
                                            "  WHERE " & _
                                                " pab.pln_acc_id = :P_PLN_ACC_ID " & _
                                                " AND pab.pln_ben_id = pbc.pln_ben_id " & _
                                                " AND pbc.ben_id = cd.ben_id " & _
                                                " AND pbc.pln_clm_info_id = cd.pln_clm_info_id ; " & _
                                    " IF l_cnt > 0 THEN " & _
                                            " :P_VALUE :='FALSE'; " & _
                                    " ELSE " & _
                                            " :P_VALUE :='TRUE'; " & _
                                    " END IF; " & _
                                            " :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION  " & _
                                " WHEN OTHERS THEN " & _
                                " :P_MESSAGE := 'Error: ' || SQLERRM  ;  " & _
                    " END; "
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_ACC_ID", OracleType.Number, 50).Value = PlnAccID
            pMessage = New OracleParameter("P_MESSAGE", OracleType.Char, 1200)
            pMessage.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pMessage)
            pValue = New OracleParameter("P_VALUE", OracleType.Char, 1200)
            pValue.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pValue)
            cmd.ExecuteNonQuery()
            con.Close()
            cmd.Dispose()
            pMessage.Value = pMessage.Value.ToString().Trim()
            pValue.Value = pValue.Value.ToString().Trim()
            If pMessage.Value.ToString = "SUCCESS" Then
                result = pMessage.Value.ToString + "|" + pValue.Value.ToString
            Else
                result = pMessage.Value.ToString
            End If

        Catch ex As Exception
            result = ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function CopyBenefit(ByVal l_AcclvlID As String, ByVal l_DestAcclvlID As String, ByVal l_PlnclmInfoID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim PlnBenID As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            Dim query As String = " DECLARE " & _
                                        " l_dest_pln_ben_id NUMBER(10) ; " & _
                                    " BEGIN " & _
                                        " FOR rec IN ( " & _
                                                " SELECT " & _
                                                        " pbc.pln_ben_id " & _
                                                        " , pbc.sch_id " & _
                                                        " , pbc.ben_id " & _
                                                        " , pbc.pln_clm_info_id " & _
                                                        " , pbc.ine_id " & _
                                                        " , pbc.inel_amt_pay_percent " & _
                                                " FROM " & _
                                                        " plan_benefit_codes	pbc " & _
                                                " WHERE " & _
                                                        " pbc.acc_lvl_id = :P_ACC_LVL_ID " & _
                                                        " AND pbc.pln_clm_info_id = :P_PLN_CLM_INFO_ID " & _
                                                        " AND NOT EXISTS " & _
                                                            " (  " & _
                                                            " SELECT  " & _
                                                            " 1 " & _
                                                            " FROM " & _
                                                            " plan_benefit_codes	dest_pbc " & _
                                                            " WHERE " & _
                                                            " dest_pbc.acc_lvl_id = :P_DEST_ACC_LVL_ID " & _
                                                            " AND dest_pbc.ben_id = pbc.ben_id " & _
                                                            " AND dest_pbc.pln_clm_info_id = pbc.pln_clm_info_id " & _
                                                    " ) " & _
                                        " ) LOOP " & _
                                        " INSERT INTO  " & _
                                                " plan_benefit_codes( " & _
                                                        " acc_lvl_id " & _
                                                        " , sch_id " & _
                                                        " , ben_id " & _
                                                        " , pln_clm_info_id " & _
                                                        " , ine_id " & _
                                                        " , inel_amt_pay_percent " & _
                                                        " ) " & _
                                        " VALUES( " & _
                                                    " :P_DEST_ACC_LVL_ID " & _
                                                    " , rec.sch_id " & _
                                                    " , rec.ben_id " & _
                                                    " , rec.pln_clm_info_id " & _
                                                    " , rec.ine_id " & _
                                                    " , rec.inel_amt_pay_percent " & _
                                                    " )  " & _
                                        " RETURNING " & _
                                            " pln_ben_id " & _
                                        " INTO  " & _
                                            " l_dest_pln_ben_id ; " & _
                                        "  " & _
                                        " INSERT INTO  " & _
                                                " plan_accumulator_benefits " & _
                                                        " ( " & _
                                                            " processing_order " & _
                                                            " , pln_acc_id " & _
                                                            " , pln_ben_id " & _
                                                            " , accrue_only_flag " & _
                                                            " , goto_processing_order_line " & _
                                                            " , goto_condition_flag " & _
                                                        " ) " & _
                                                        " SELECT " & _
                                                            " processing_order " & _
                                                            " , pln_acc_id " & _
                                                            " , l_dest_pln_ben_id " & _
                                                            " , accrue_only_flag " & _
                                                            " , goto_processing_order_line " & _
                                                            " , goto_condition_flag " & _
                                        " FROM " & _
                                            " plan_accumulator_benefits pab " & _
                                        " WHERE " & _
                                            " pln_ben_id = rec.pln_ben_id ; " & _
                                        "  " & _
                                        " END LOOP ; " & _
                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                                    " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                        " :P_MESSAGE := SQLERRM ; " & _
                                    " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_DEST_ACC_LVL_ID", OracleType.VarChar, 10).Value = l_DestAcclvlID
            cmd.Parameters.Add("P_PLN_CLM_INFO_ID", OracleType.VarChar, 10).Value = l_PlnclmInfoID
            cmd.Parameters.Add("P_ACC_LVL_ID", OracleType.VarChar, 10).Value = l_AcclvlID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString
        Catch ex As Exception
            result = ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBenefitLevel(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If context("AccLvlID").ToString <> "" Then

            query = " SELECT " & _
                            " al.acc_lvl_id " & _
                            " , al.acc_lvl_code " & _
                            " , description " & _
                    " FROM " & _
                            " accrual_levels	al	 " & _
                    "  WHERE " & _
                            " acc_lvl_id NOT IN (SELECT acc_lvl_id FROM accrual_levels WHERE acc_lvl_id = " & context("AccLvlID") & ") " & _
                    " ORDER BY " & _
                            " al.acc_lvl_code  "


            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daBenCls As New OracleDataAdapter(cmd)
            Dim dtBenCls As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daBenCls.Fill(dtBenCls)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtBenCls.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("acc_lvl_id").ToString()
                    itemData.Text = dtRow("acc_lvl_code").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtBenCls.Dispose()
                daBenCls.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function BenefitInsrtUpdate(ByVal PlnBenXML As String, ByVal l_PlnclmInfoID As String, ByVal l_AcclvlID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, BenefitsID As OracleParameter
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim query As String = " DECLARE " & _
                                        " l_plan_ben_xml    CLOB := :P_PLAN_BEN_CODES_XML ; " & _
                                    " BEGIN " & _
                                    " FOR ben_rec IN( " & _
                                            " SELECT " & _
                                            " TRIM(EXTRACTVALUE(VALUE(X), '/PLAN_BENEFIT_CODE/SCH_ID'))	    					sch_id " & _
                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/PLAN_BENEFIT_CODE/PLN_BEN_ID'))	    					pln_ben_id " & _
                                            " , TRIM(EXTRACTVALUE(VALUE(X), '/PLAN_BENEFIT_CODE/BEN_ID'))	    					ben_id " & _
                                            " , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X), '/PLAN_BENEFIT_CODE/INEL_AMT_PAY_PERCENT')))	inel_amt_pay_percent " & _
                                            " FROM " & _
                                            " TABLE(XMLSEQUENCE(XMLTYPE(l_plan_ben_xml).EXTRACT('/PLAN_BEN_CODES/PLAN_BENEFIT_CODE')))	X " & _
                                            " ) " & _
                                    " LOOP " & _
                                            " IF ben_rec.pln_ben_id IS NULL THEN " & _
                                                    " INSERT INTO " & _
                                                        "  plan_benefit_codes( " & _
                                                        " acc_lvl_id " & _
                                                        " , sch_id " & _
                                                        " , ben_id " & _
                                                        " , pln_clm_info_id " & _
                                                        " , inel_amt_pay_percent " & _
                                                    " ) " & _
                                                    " VALUES( " & _
                                                        " :P_ACC_LVL_ID " & _
                                                        " , ben_rec.sch_id " & _
                                                        " , ben_rec.ben_id " & _
                                                        " , :P_PLN_CLM_INFO_ID " & _
                                                        " , ben_rec.inel_amt_pay_percent " & _
                                                    " )  " & _
                                                    " RETURNING pln_ben_id INTO :P_PLN_BEN_ID ; " & _
                                           " ELSE " & _
                                                " UPDATE " & _
                                                    " plan_benefit_codes " & _
                                                " SET " & _
                                                    " acc_lvl_id 		= :P_ACC_LVL_ID " & _
                                                    " , sch_id		= ben_rec.sch_id " & _
                                                    " , inel_amt_pay_percent	= ben_rec.inel_amt_pay_percent " & _
                                                " WHERE " & _
                                                    " pln_ben_id = ben_rec.pln_ben_id ;  " & _
                                                    " :P_PLN_BEN_ID := ben_rec.pln_ben_id ;" & _
                                           " END IF ; " & _
                                    " END LOOP ; " & _
                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'ERROR IN INSERTING/UPDATING PLAN_BENEFIT_CODES - ' || SQLERRM ; " & _
                                        " ROLLBACK ; " & _
                                " END ;"
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLAN_BEN_CODES_XML", OracleType.Clob).Value = PlnBenXML
            cmd.Parameters.Add("P_PLN_CLM_INFO_ID", OracleType.VarChar, 10).Value = l_PlnclmInfoID
            cmd.Parameters.Add("P_ACC_LVL_ID", OracleType.VarChar, 10).Value = l_AcclvlID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            BenefitsID = New OracleParameter("P_PLN_BEN_ID", OracleType.Number, 10)
            BenefitsID.Direction = Data.ParameterDirection.InputOutput
            cmd.Parameters.Add(BenefitsID)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = ErrMsg.Value.ToString + "|" + BenefitsID.Value.ToString
            End If
        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result

    End Function

    ''================================= Benefits - End=========================''

    Protected Sub rgCoPay_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCoPay.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgCoPay.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Co-Pay"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgCoPayOOP_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCoPayOOP.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgCoPayOOP.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Out Of Pocket"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgOutOfPocket_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgOutOfPocket.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgOutOfPocket.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Out Of Pocket"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgDeductibles_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDeductibles.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgDeductibles.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Deductible"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgDedOOP_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDedOOP.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgDedOOP.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Out Of Pocket"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgCoInsurance_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCoInsurance.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgCoInsurance.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Co-Insurance"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgPercentages_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPercentages.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgPercentages.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Percentage"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgCoinOOP_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCoinOOP.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgCoinOOP.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Out Of Pocket"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgAllowed_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAllowed.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgAllowed.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Allowed"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgMax_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgMax.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgMax.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Max"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgBenefits_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBenefits.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgBenefits.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("tdAddNewRecord"), HtmlTableCell).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Benefits"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgAccumulator_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAccumulator.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgAccumulator.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("tdAddNewRecord"), HtmlTableCell).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Accumulator"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("ibAccSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbAccSaveChanges"), LinkButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibAccCancelChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbAccCancelChanges"), LinkButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgCutBackMod_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCutBackMod.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgCutBackMod.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Cutback Modifiers"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgBenefitCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBenefitCodes.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Benefit Codes"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgRanges_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgRanges.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgRanges.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Ranges"
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgIneligibility_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgIneligibility.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgIneligibility.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Style.Add("display", "none")
        End If
    End Sub
End Class
