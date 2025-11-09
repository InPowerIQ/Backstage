''==================================================================================================
''   Who                                    When                 What  
'' ---------------------------------        -----------          -------
'' Ashok, Vignesh
'' Poorna, Sruthi, Jusmitha                 08-06-2021           Initial 
''==================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Configuration
Imports System.Web.UI.WebControls
Imports System
Imports System.Web.UI
Imports System.IO

Partial Class Tools_ucKAMSClients
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString
    Dim l_testing, l_Query As String
    Dim cmd As New OracleCommand
    Dim drDiagnosis, drBillHCValue As OracleDataReader
    Dim ErrMsg As OracleParameter
    Dim FileName As New OracleParameter
    Dim con As New OracleConnection
    Dim lnkinsBtn As LinkButton
    Dim cmdItem As GridCommandItem
    Dim cptValue As String
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsBilling.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsReasonCodes.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPMSystem.asmx"))
        InitializeControls()
        EnableDisableControls()


        If Page.IsPostBack Then
            If (hfClaimId.Value <> "") Then
                rdpAccidentDate.MaxDate = Date.Today
                l_Query = " SELECT " &
                            " ech.hc_id " &
                            " , ech.amd_trmt_hdr_id     trmt_id" &
                            " , ech.patient_name        patient_name " &
                            " , ech.student_id          student_id " &
                            " , TO_CHAR(ech.pat_dob,'MM-DD-YYYY')              pat_dob " &
                            " , '' visit_status " &
                            " , TO_CHAR(ech.dos,'MM-DD-YYYY') dos " &
                            " , pr.first_name || ' ' || pr.name  pm_res_name " &
                            " , ath.pm_res_id " &
                   " FROM " &
                         " amd_claim_hdrs ech " &
                         " JOIN amd_treatment_hdrs ath On (ath.amd_trmt_hdr_id = ech.amd_trmt_hdr_id) " &
                         " JOIN pm_resources pr On (pr.pm_res_id = ath.pm_res_id) " &
                   " WHERE " &
                         " ech.amd_clm_hdr_id = :P_AMD_CLM_HDR_ID"

                Try
                    con.Open()
                    cmd = New OracleCommand(l_Query, con)
                    cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = hfClaimId.Value
                    drBillHCValue = cmd.ExecuteReader()
                    If drBillHCValue.HasRows Then
                        drBillHCValue.Read()
                        lblStuText.Text = drBillHCValue("patient_name").ToString
                        lblID.Text = drBillHCValue("student_id").ToString
                        lblStudentDOB.Text = drBillHCValue("pat_dob").ToString
                        lblClaimNumber.Text = hfClaimId.Value
                        lblApptDate.Text = hfAssessDate.Value
                        hfTrmtId.Value = drBillHCValue("trmt_id").ToString
                        hfNoShowFlag.Value = drBillHCValue("visit_status").ToString
                        lblHcName.Text = hfHcName.Value
                        rcbSupervising.SelectedValue = drBillHCValue("pm_res_id").ToString
                        rcbSupervising.Text = drBillHCValue("pm_res_name").ToString
                        drBillHCValue.Close()
                    End If
                    drBillHCValue.Dispose()
                Catch ex As Exception
                    lblError.Text = "Problem in retrieving details. Please contact Administrator"
                Finally
                    '   Closing the connection if it is open state.
                    If CBool(con.State) Then
                        cmd.Dispose()
                        con.Close()
                    End If
                End Try
            Else
                lblStuText.Text = hfStudentName.Value
                lblID.Text = hfStudentId.Value
                lblStudentDOB.Text = hfDOB.Value
                lblHcName.Text = hfHcName.Value
                lblApptDate.Text = hfAssessDate.Value
                hfTrmtId.Value = ""
            End If
            tblAccident.Style.Add("display", "inline")
            If (hfDxMode.Value = "") Then
                GetDxCodes()
                GetProcedureCodes()
                EnableDisableControls()
            End If
            imgSearchDx1.Attributes.Add("onclick", String.Format("javascript:return imgSearchDx_OnClientClick('{0}');", rcbDiagnosis1.ClientID))
            imgSearchDx2.Attributes.Add("onclick", String.Format("javascript:return imgSearchDx_OnClientClick('{0}');", rcbDiagnosis2.ClientID))
            imgSearchDx3.Attributes.Add("onclick", String.Format("javascript:return imgSearchDx_OnClientClick('{0}');", rcbDiagnosis3.ClientID))
            imgSearchDx4.Attributes.Add("onclick", String.Format("javascript:return imgSearchDx_OnClientClick('{0}');", rcbDiagnosis4.ClientID))
            imgSearchDx5.Attributes.Add("onclick", String.Format("javascript:return imgSearchDx_OnClientClick('{0}');", rcbDiagnosis5.ClientID))
            imgSearchDx6.Attributes.Add("onclick", String.Format("javascript:return imgSearchDx_OnClientClick('{0}');", rcbDiagnosis6.ClientID))
            imgSearchDx7.Attributes.Add("onclick", String.Format("javascript:return imgSearchDx_OnClientClick('{0}');", rcbDiagnosis7.ClientID))
            imgSearchDx8.Attributes.Add("onclick", String.Format("javascript:return imgSearchDx_OnClientClick('{0}');", rcbDiagnosis8.ClientID))
            imgSearchDx9.Attributes.Add("onclick", String.Format("javascript:return imgSearchDx_OnClientClick('{0}');", rcbDiagnosis9.ClientID))
            imgSearchDx10.Attributes.Add("onclick", String.Format("javascript:return imgSearchDx_OnClientClick('{0}');", rcbDiagnosis10.ClientID))
            imgSearchDx11.Attributes.Add("onclick", String.Format("javascript:return imgSearchDx_OnClientClick('{0}');", rcbDiagnosis11.ClientID))
            imgSearchDx12.Attributes.Add("onclick", String.Format("javascript:return imgSearchDx_OnClientClick('{0}');", rcbDiagnosis12.ClientID))
        End If
    End Sub
    Protected Sub InitializeControls()
        lblStuText.Text = ""
        lblID.Text = ""
        lblStudentDOB.Text = ""
        lblClaimNumber.Text = ""
        lblApptDate.Text = ""
        hfNoShowFlag.Value = ""
        lblHcName.Text = ""
        lblError.Text = ""
        If (hfDxMode.Value = "") Then
            rcbDiagnosis1.SelectedValue = ""
            rcbDiagnosis1.Text = ""
            rcbDiagnosis2.SelectedValue = ""
            rcbDiagnosis2.Text = ""
            rcbDiagnosis3.SelectedValue = ""
            rcbDiagnosis3.Text = ""
            rcbDiagnosis4.SelectedValue = ""
            rcbDiagnosis4.Text = ""
            rcbDiagnosis5.SelectedValue = ""
            rcbDiagnosis5.Text = ""
            rcbDiagnosis6.SelectedValue = ""
            rcbDiagnosis6.Text = ""
            rcbDiagnosis7.SelectedValue = ""
            rcbDiagnosis7.Text = ""
            rcbDiagnosis8.SelectedValue = ""
            rcbDiagnosis8.Text = ""
            rcbDiagnosis9.SelectedValue = ""
            rcbDiagnosis9.Text = ""
            rcbDiagnosis10.SelectedValue = ""
            rcbDiagnosis10.Text = ""
            rcbDiagnosis11.SelectedValue = ""
            rcbDiagnosis11.Text = ""
            rcbDiagnosis12.SelectedValue = ""
            rcbDiagnosis12.Text = ""
            rcbSupervising.SelectedValue = ""
            rcbSupervising.Text = ""
            chkAccident.Checked = False
            rdpAccidentDate.DbSelectedDate = DBNull.Value
            rgBilling.MasterTableView.IsItemInserted = False
            rgBilling.EditIndexes.Clear()
            rgBilling.Rebind()
        End If
    End Sub
    Protected Sub EnableDisableControls()
        If (hfKamsStatus.Value = "COMPLETED") Then
            rcbSupervising.Enabled = False
            chkAccident.Enabled = False
            rdpAccidentDate.Enabled = False
            rcbDiagnosis1.Enabled = False
            rcbDiagnosis2.Enabled = False
            rcbDiagnosis3.Enabled = False
            rcbDiagnosis4.Enabled = False
            rcbDiagnosis5.Enabled = False
            rcbDiagnosis6.Enabled = False
            rcbDiagnosis7.Enabled = False
            rcbDiagnosis8.Enabled = False
            rcbDiagnosis9.Enabled = False
            rcbDiagnosis10.Enabled = False
            rcbDiagnosis11.Enabled = False
            rcbDiagnosis12.Enabled = False
            imgSearchDx1.Visible = False
            imgSearchDx2.Visible = False
            imgSearchDx3.Visible = False
            imgSearchDx4.Visible = False
            imgSearchDx5.Visible = False
            imgSearchDx6.Visible = False
            imgSearchDx7.Visible = False
            imgSearchDx8.Visible = False
            imgSearchDx9.Visible = False
            imgSearchDx10.Visible = False
            imgSearchDx11.Visible = False
            imgSearchDx12.Visible = False
            rbSave.Visible = False
            rbCancel.Visible = False
            lblDxMessage.Visible = False
            imgSearchDxView.Visible = False
            rbMore1.Visible = False
            imgGem1.Visible = False
            rbComplete.Visible = False
        Else
            rcbSupervising.Enabled = True
            chkAccident.Enabled = True
            rdpAccidentDate.Enabled = True
            rcbDiagnosis1.Enabled = True
            rcbDiagnosis2.Enabled = True
            rcbDiagnosis3.Enabled = True
            rcbDiagnosis4.Enabled = True
            rcbDiagnosis5.Enabled = True
            rcbDiagnosis6.Enabled = True
            rcbDiagnosis7.Enabled = True
            rcbDiagnosis8.Enabled = True
            rcbDiagnosis9.Enabled = True
            rcbDiagnosis10.Enabled = True
            rcbDiagnosis11.Enabled = True
            rcbDiagnosis12.Enabled = True
            imgSearchDx1.Visible = True
            imgSearchDx2.Visible = True
            imgSearchDx3.Visible = True
            imgSearchDx4.Visible = True
            imgSearchDx5.Visible = True
            imgSearchDx6.Visible = True
            imgSearchDx7.Visible = True
            imgSearchDx8.Visible = True
            imgSearchDx9.Visible = True
            imgSearchDx10.Visible = True
            imgSearchDx11.Visible = True
            imgSearchDx12.Visible = True
            rbSave.Visible = True
            rbCancel.Visible = True
            lblDxMessage.Visible = True
            imgSearchDxView.Visible = True
            rbMore1.Visible = True
            imgGem1.Visible = True
            rbComplete.Visible = True
        End If
    End Sub
    Protected Sub GetDxCodes()
        Dim whereQuery As String = ""
        Dim accidentQuery As String = ""
        If hfTrmtId.Value <> "" Then
            accidentQuery = " , a.accident_flag, a.accident_date "
            whereQuery = " JOIN amd_claim_hdrs a ON ( a.amd_trmt_hdr_id = pvdc.amd_trmt_hdr_id ) " &
                    " WHERE " &
                        " pvdc.amd_trmt_hdr_id = :P_AMD_TRMT_HDR_ID"
        Else
            whereQuery = " WHERE " &
                            " pvdc.stu_id = :P_STU_ID "
        End If

        Try
            rcbDiagnosis1.Items.Clear()
            rcbDiagnosis2.Items.Clear()
            rcbDiagnosis3.Items.Clear()
            rcbDiagnosis4.Items.Clear()
            rcbDiagnosis5.Items.Clear()
            rcbDiagnosis6.Items.Clear()
            rcbDiagnosis7.Items.Clear()
            rcbDiagnosis8.Items.Clear()
            rcbDiagnosis9.Items.Clear()
            rcbDiagnosis10.Items.Clear()
            rcbDiagnosis11.Items.Clear()
            rcbDiagnosis12.Items.Clear()
            con.Open()
            cmd = New OracleCommand(" SELECT " &
                                        " pvdc.pm_visit_dx_code_id " &
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_1, :P_HC_ID, 'Y', :P_ICD_TYPE)  dxCode1 " &
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_2, :P_HC_ID, 'Y', :P_ICD_TYPE)   dxCode2 " &
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_3, :P_HC_ID, 'Y', :P_ICD_TYPE)   dxCode3 " &
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_4, :P_HC_ID, 'Y', :P_ICD_TYPE)   dxCode4 " &
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_5, :P_HC_ID, 'Y', :P_ICD_TYPE)   dxCode5 " &
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_6, :P_HC_ID, 'Y', :P_ICD_TYPE)   dxCode6 " &
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_7, :P_HC_ID, 'Y', :P_ICD_TYPE)   dxCode7 " &
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_8, :P_HC_ID, 'Y', :P_ICD_TYPE)   dxCode8 " &
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_9, :P_HC_ID, 'Y', :P_ICD_TYPE)   dxCode9 " &
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_10, :P_HC_ID, 'Y', :P_ICD_TYPE)   dxCode10 " &
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_11, :P_HC_ID, 'Y', :P_ICD_TYPE)   dxCode11 " &
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_12, :P_HC_ID, 'Y', :P_ICD_TYPE)   dxCode12 " &
                                        " , pvdc.dx_Code_1 Dx1Value " &
                                        " , pvdc.dx_Code_2 Dx2Value " &
                                        " , pvdc.dx_Code_3 Dx3Value " &
                                        " , pvdc.dx_Code_4 Dx4Value " &
                                        " , pvdc.dx_Code_5 Dx5Value " &
                                        " , pvdc.dx_Code_6 Dx6Value " &
                                        " , pvdc.dx_Code_7 Dx7Value " &
                                        " , pvdc.dx_Code_8 Dx8Value " &
                                        " , pvdc.dx_Code_9 Dx9Value " &
                                        " , pvdc.dx_Code_10 Dx10Value " &
                                        " , pvdc.dx_Code_11 Dx11Value " &
                                        " , pvdc.dx_Code_12 Dx12Value " &
                                        accidentQuery &
                                   " FROM " &
                                        " pm_visit_dx_codes pvdc  " &
                                        whereQuery, con)

            cmd.Parameters.Add("P_HC_ID", OracleType.Number, 10).Value = IIf(String.IsNullOrEmpty(hfHcId.Value), DBNull.Value, hfHcId.Value)
            cmd.Parameters.Add("P_ICD_TYPE", OracleType.VarChar, 10).Value = hfICDType.Value
            If hfTrmtId.Value <> "" Then
                cmd.Parameters.Add("P_AMD_TRMT_HDR_ID", OracleType.Number, 10).Value = IIf(String.IsNullOrEmpty(hfTrmtId.Value), DBNull.Value, hfTrmtId.Value)
            Else
                cmd.Parameters.Add("P_STU_ID", OracleType.Number, 10).Value = IIf(String.IsNullOrEmpty(hfBillStuId.Value), DBNull.Value, hfBillStuId.Value)
            End If
            drDiagnosis = cmd.ExecuteReader
            If drDiagnosis.HasRows Then
                drDiagnosis.Read()
                hfDxMode.Value = "UPDATE"
                If drDiagnosis("pm_visit_dx_code_id").ToString <> "" Then
                    hfDxId.Value = drDiagnosis("pm_visit_dx_code_id").ToString
                    Dim dx1 As New RadComboBoxItem()
                    dx1.Text = drDiagnosis("dxCode1").ToString
                    dx1.Value = drDiagnosis("Dx1Value").ToString
                    dx1.Selected = True
                    rcbDiagnosis1.Items.Add(dx1)
                    rcbDiagnosis2.Enabled = True
                Else
                    rcbDiagnosis1.Text = ""
                End If
                If drDiagnosis("dxCode2").ToString <> "" Then
                    Dim dx2 As New RadComboBoxItem()
                    dx2.Text = drDiagnosis("dxCode2").ToString
                    dx2.Value = drDiagnosis("Dx2Value").ToString
                    dx2.Selected = True
                    rcbDiagnosis2.Items.Add(dx2)
                    rcbDiagnosis3.Enabled = True
                Else
                    rcbDiagnosis2.Text = ""
                End If
                If drDiagnosis("dxCode3").ToString <> "" Then
                    Dim dx3 As New RadComboBoxItem()
                    dx3.Text = drDiagnosis("dxCode3").ToString
                    dx3.Value = drDiagnosis("Dx3Value").ToString
                    dx3.Selected = True
                    rcbDiagnosis3.Items.Add(dx3)
                    rcbDiagnosis4.Enabled = True
                Else
                    rcbDiagnosis3.Text = ""
                End If
                If drDiagnosis("dxCode4").ToString <> "" Then
                    Dim dx4 As New RadComboBoxItem()
                    dx4.Text = drDiagnosis("dxCode4").ToString
                    dx4.Value = drDiagnosis("Dx4Value").ToString
                    dx4.Selected = True
                    rcbDiagnosis4.Items.Add(dx4)
                    rcbDiagnosis5.Enabled = True
                Else
                    rcbDiagnosis4.Text = ""
                End If
                If drDiagnosis("dxCode5").ToString <> "" Then
                    trDx5to6.Style.Add("display", "")
                    trDx7to8.Style.Add("display", "")
                    Dim dx5 As New RadComboBoxItem()
                    dx5.Text = drDiagnosis("dxCode5").ToString
                    dx5.Value = drDiagnosis("Dx5Value").ToString
                    dx5.Selected = True
                    rcbDiagnosis5.Items.Add(dx5)
                    rcbDiagnosis6.Enabled = True
                Else
                    rcbDiagnosis5.Text = ""
                End If
                If drDiagnosis("dxCode6").ToString <> "" Then
                    Dim dx6 As New RadComboBoxItem()
                    dx6.Text = drDiagnosis("dxCode6").ToString
                    dx6.Value = drDiagnosis("Dx6Value").ToString         '
                    dx6.Selected = True
                    rcbDiagnosis6.Items.Add(dx6)
                    rcbDiagnosis7.Enabled = True
                Else
                    rcbDiagnosis6.Text = ""
                End If
                If drDiagnosis("dxCode7").ToString <> "" Then
                    Dim dx7 As New RadComboBoxItem()
                    dx7.Text = drDiagnosis("dxCode7").ToString
                    dx7.Value = drDiagnosis("Dx7Value").ToString
                    dx7.Selected = True
                    rcbDiagnosis7.Items.Add(dx7)
                    rcbDiagnosis8.Enabled = True
                Else
                    rcbDiagnosis4.Text = ""
                End If
                If drDiagnosis("dxCode8").ToString <> "" Then
                    Dim dx8 As New RadComboBoxItem()
                    dx8.Text = drDiagnosis("dxCode8").ToString
                    dx8.Value = drDiagnosis("Dx8Value").ToString
                    dx8.Selected = True
                    rcbDiagnosis8.Items.Add(dx8)
                    rcbDiagnosis9.Enabled = True
                Else
                    rcbDiagnosis8.Text = ""
                End If
                If drDiagnosis("dxCode9").ToString <> "" Then
                    trDx9to10.Style.Add("display", "")
                    trDx11to12.Style.Add("display", "")
                    rbMore1.Style.Add("display", "none")
                    Dim dx9 As New RadComboBoxItem()
                    dx9.Text = drDiagnosis("dxCode9").ToString
                    dx9.Value = drDiagnosis("Dx9Value").ToString
                    dx9.Selected = True
                    rcbDiagnosis9.Items.Add(dx9)
                    rcbDiagnosis10.Enabled = True
                Else
                    rcbDiagnosis9.Text = ""
                End If
                If drDiagnosis("dxCode10").ToString <> "" Then
                    Dim dx10 As New RadComboBoxItem()
                    dx10.Text = drDiagnosis("dxCode10").ToString
                    dx10.Value = drDiagnosis("Dx10Value").ToString
                    dx10.Selected = True
                    rcbDiagnosis10.Items.Add(dx10)
                    rcbDiagnosis11.Enabled = True
                Else
                    rcbDiagnosis10.Text = ""
                End If
                If drDiagnosis("dxCode11").ToString <> "" Then
                    Dim dx11 As New RadComboBoxItem()
                    dx11.Text = drDiagnosis("dxCode11").ToString
                    dx11.Value = drDiagnosis("Dx11Value").ToString
                    dx11.Selected = True
                    rcbDiagnosis11.Items.Add(dx11)
                    rcbDiagnosis12.Enabled = True
                Else
                    rcbDiagnosis11.Text = ""
                End If
                If drDiagnosis("dxCode12").ToString <> "" Then
                    Dim dx12 As New RadComboBoxItem()
                    dx12.Text = drDiagnosis("dxCode12").ToString
                    dx12.Value = drDiagnosis("Dx12Value").ToString
                    dx12.Selected = True
                    rcbDiagnosis12.Items.Add(dx12)
                Else
                    rcbDiagnosis12.Text = ""
                End If
                If (drDiagnosis("accident_flag").ToString = "Y") Then
                    chkAccident.Checked = True
                Else
                    chkAccident.Checked = False
                End If

                If (drDiagnosis("accident_date").ToString <> "") Then
                    rdpAccidentDate.SelectedDate = Convert.ToDateTime(drDiagnosis("accident_date").ToString)
                Else
                    rdpAccidentDate.DbSelectedDate = DBNull.Value
                End If

                drDiagnosis.Close()
            Else
                hfDxMode.Value = "INSERT"
                hfDxId.Value = "0"
            End If
            drDiagnosis.Dispose()
        Catch ex As Exception
            lblError.Text = "Problem In retrieving Diagnosis Codes. Please contact Administrator"
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub
    Protected Sub GetProcedureCodes()
        Dim Query As String = ""
        Try
            sdsBilling.SelectParameters.Clear()
            sdsBilling.SelectParameters.Add("P_HC_ID", hfHcId.Value)
            If hfTrmtId.Value <> "" Then
                sdsBilling.SelectParameters.Add("P_AMD_TRMT_HDR_ID", hfTrmtId.Value)
                Query = " JOIN amd_claim_hdrs a On ( a.amd_trmt_hdr_id = pvpc.amd_trmt_hdr_id ) " &
                            " WHERE " &
                                     " pvpc.amd_trmt_hdr_id = :P_AMD_TRMT_HDR_ID"
            Else
                Query = " WHERE 2 = 1"
            End If
            sdsBilling.SelectCommand = " SELECT " &
                                                     " pm_pkg.get_visit_prc_desc(pvpc.prc_code,:P_HC_ID, 'Y') prcCode " &
                                                     " , pvpc.prc_code " &
                                                     " , pvpc.mod_code " &
                                                     " , pvpc.units " &
                                                     " , pvpc.dx_sequence " &
                                                     " , pvpc.coun_visit_id " &
                                                     " , pvpc.pm_visit_proc_id " &
                                                     " , pvpc.amount_charged  " &
                                                     " , pvpc.mod_code_2 " &
                                                     " , pvpc.mod_code_3 " &
                                                     " , pvpc.mod_code_4 " &
                                                     " , DECODE (pvpc.exclude_flag, 'Y', 'TRUE', 'N', 'FALSE')  exclude_flag   " &
                                                     " , pm_pkg.get_visit_modifiers ( pvpc.pm_visit_proc_id ) modCode " &
                                                     " , (SELECT pcpc.ama_flag FROM pm_center_proc_codes pcpc WHERE UPPER(pcpc.prc_code) = UPPER(pvpc.prc_code) and pcpc.hc_id = :P_HC_ID ) ama_flag " &
                                                     " , (SELECT DISTINCT amd.amd_writeoff_code FROM amd_claim_details amd WHERE pvpc.pm_visit_proc_id = amd.pm_visit_proc_id) code" &
                                        " FROM " &
                                                     "  pm_visit_proc_codes pvpc " &
                                                     Query &
                                        " ORDER BY" &
                                                 "  pvpc.prc_code"

            rgBilling.DataSourceID = sdsBilling.ID
            rgBilling.Rebind()
            rwKAMSQueue.Visible = True
            rwKAMSQueue.VisibleOnPageLoad = True
        Catch ex As Exception
            lblError.Text = "Problem in retrieving Procedure Codes. Please contact Administrator"
        End Try
    End Sub
    Protected Sub rgBilling_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBilling.ItemCommand
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)

        If e.CommandName = "Edit" Then
            hfPmVisitProcId.Value = Convert.ToInt32(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pm_visit_proc_id").ToString)
        ElseIf e.CommandName = "InitInsert" Then
            hfPmVisitProcId.Value = 0
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_prcCode As String = ""
            Dim l_modCode_1 As String = ""
            Dim l_modCode_2 As String = ""
            Dim l_modCode_3 As String = ""
            Dim l_modCode_4 As String = ""
            Dim l_charge As String = ""
            Dim l_exclude_flag As String = ""
            Dim l_dxSequence As String = ""
            Dim l_flag As String = ""
            Dim l_units As String = ""
            Dim l_pmVisitPrcId As String = ""
            Dim lblValidate As Label = TryCast(editItem.FindControl("lblValidate"), Label)
            Dim l_excludeReasonCodes As String = ""

            If e.CommandName = "PerformInsert" Then
                l_flag = "INSERT"
                l_pmVisitPrcId = 0
                l_prcCode = TryCast(editItem.FindControl("rcbProcCode"), RadComboBox).SelectedValue
                l_units = TryCast(editItem.FindControl("rntbQuantity"), RadNumericTextBox).Text
                l_modCode_1 = TryCast(editItem.FindControl("rcbModifier1"), RadComboBox).SelectedValue
                l_modCode_2 = TryCast(editItem.FindControl("rcbModifier2"), RadComboBox).SelectedValue
                l_modCode_3 = TryCast(editItem.FindControl("rcbModifier3"), RadComboBox).SelectedValue
                l_modCode_4 = TryCast(editItem.FindControl("rcbModifier4"), RadComboBox).SelectedValue
                l_dxSequence = TryCast(editItem.FindControl("rtbDiagSeq"), RadTextBox).Text
                l_charge = TryCast(editItem.FindControl("rntbCharge"), RadNumericTextBox).Text
                If TryCast(editItem.FindControl("chkEdiExclude"), CheckBox).Checked = False Then
                    l_exclude_flag = "N"
                Else
                    l_exclude_flag = "Y"
                End If
                If (TryCast(editItem.FindControl("rcbReasonCodes"), RadComboBox).Text <> "") Then
                    l_excludeReasonCodes = TryCast(editItem.FindControl("rcbReasonCodes"), RadComboBox).Text
                Else
                    l_excludeReasonCodes = ""
                End If
            Else
                If e.CommandName = "Update" Then
                    l_flag = "UPDATE"
                    l_pmVisitPrcId = Convert.ToInt32(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pm_visit_proc_id").ToString)
                    l_prcCode = TryCast(editItem.FindControl("rcbProcCode"), RadComboBox).SelectedValue
                    l_units = TryCast(editItem.FindControl("rntbQuantity"), RadNumericTextBox).Text
                    l_modCode_1 = TryCast(editItem.FindControl("rcbModifier1"), RadComboBox).SelectedValue
                    l_modCode_2 = TryCast(editItem.FindControl("rcbModifier2"), RadComboBox).SelectedValue
                    l_modCode_3 = TryCast(editItem.FindControl("rcbModifier3"), RadComboBox).SelectedValue
                    l_modCode_4 = TryCast(editItem.FindControl("rcbModifier4"), RadComboBox).SelectedValue
                    l_dxSequence = TryCast(editItem.FindControl("rtbDiagSeq"), RadTextBox).Text
                    l_charge = TryCast(editItem.FindControl("rntbCharge"), RadNumericTextBox).Text
                    If (TryCast(editItem.FindControl("rcbReasonCodes"), RadComboBox).Text <> "") Then
                        l_excludeReasonCodes = TryCast(editItem.FindControl("rcbReasonCodes"), RadComboBox).Text
                    Else
                        l_excludeReasonCodes = ""
                    End If
                    If TryCast(editItem.FindControl("chkEdiExclude"), CheckBox).Checked = False Then
                        l_exclude_flag = "N"
                    Else
                        l_exclude_flag = "Y"
                    End If
                End If
                If e.CommandName = "Delete" Then
                    l_flag = "DELETE"
                    l_pmVisitPrcId = Convert.ToInt32(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pm_visit_proc_id").ToString)
                    l_prcCode = ""
                    l_units = ""
                    l_modCode_1 = ""
                    l_modCode_2 = ""
                    l_modCode_3 = ""
                    l_modCode_4 = ""
                    l_dxSequence = ""
                    l_charge = ""
                End If
            End If
            If l_modCode_1 = "0" Then
                l_modCode_1 = ""
            End If
            If l_modCode_2 = "0" Then
                l_modCode_2 = ""
            End If
            If l_modCode_3 = "0" Then
                l_modCode_3 = ""
            End If
            If l_modCode_4 = "0" Then
                l_modCode_4 = ""
            End If

            Insert_Update_ADSProcCodes(l_flag, l_pmVisitPrcId, l_prcCode, l_units, l_modCode_1, l_modCode_2, l_modCode_3, l_modCode_4,
                                            l_exclude_flag, l_charge, l_dxSequence, l_excludeReasonCodes)
            If l_testing <> "SUCCESS" Then
                e.Canceled = True
            End If
        ElseIf e.CommandName = "Edit" Then
            If TypeOf e.Item Is GridDataItem Then
                Dim lblCPTCode As Label = TryCast(dataItem.FindControl("lblCPTCode"), Label)
                cptValue = lblCPTCode.Text
            End If
        End If
        rwKAMSQueue.Visible = True
        rwKAMSQueue.VisibleOnPageLoad = True
        GetProcedureCodes()
    End Sub
    Protected Sub Insert_Update_ADSProcCodes(ByVal l_flag As String, ByVal l_pmVisitPrcId As String, ByVal l_prcCode As String, ByVal l_units As String, ByVal l_modCode_1 As String, ByVal l_modCode_2 As String, ByVal l_modCode_3 As String, ByVal l_modCode_4 As String, ByVal l_excludeflag As String, ByVal l_charge As String, ByVal l_dxSequence As String, ByVal l_ExcludeReasonCodes As String)
        If (hfTrmtId.Value = "") Then
            add_ads_manual_claims()
        End If
        Try
            con.Open()
            cmd = New OracleCommand("ads_pkg.MNG_ADS_PROC_CODE", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_PM_VISIT_PROC_ID", OracleType.VarChar, 10).Value = l_pmVisitPrcId
            cmd.Parameters.Add("P_AMD_TRMT_HDR_ID", OracleType.Number, 10).Value = hfTrmtId.Value
            cmd.Parameters.Add("P_DX_SEQUENCE", OracleType.VarChar, 30).Value = l_dxSequence
            cmd.Parameters.Add("P_PRC_CODE", OracleType.VarChar, 10).Value = l_prcCode
            cmd.Parameters.Add("P_MOD_CODE", OracleType.VarChar, 10).Value = l_modCode_1
            cmd.Parameters.Add("P_UNITS", OracleType.VarChar, 10).Value = l_units
            cmd.Parameters.Add("P_AMOUNT_CHARGED", OracleType.VarChar, 13).Value = l_charge
            cmd.Parameters.Add("P_MOD_CODE_2", OracleType.VarChar, 10).Value = l_modCode_2
            cmd.Parameters.Add("P_MOD_CODE_3", OracleType.VarChar, 10).Value = l_modCode_3
            cmd.Parameters.Add("P_MOD_CODE_4", OracleType.VarChar, 10).Value = l_modCode_4
            cmd.Parameters.Add("P_EXCLUDE_FLAG", OracleType.VarChar, 1).Value = l_excludeflag
            cmd.Parameters.Add("P_DX_CODE_1", OracleType.VarChar, 10).Value = rcbDiagnosis1.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_2", OracleType.VarChar, 10).Value = rcbDiagnosis2.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_3", OracleType.VarChar, 10).Value = rcbDiagnosis3.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_4", OracleType.VarChar, 10).Value = rcbDiagnosis4.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_5", OracleType.VarChar, 10).Value = rcbDiagnosis5.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_6", OracleType.VarChar, 10).Value = rcbDiagnosis6.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_7", OracleType.VarChar, 10).Value = rcbDiagnosis7.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_8", OracleType.VarChar, 10).Value = rcbDiagnosis8.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_9", OracleType.VarChar, 10).Value = rcbDiagnosis9.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_10", OracleType.VarChar, 10).Value = rcbDiagnosis10.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_11", OracleType.VarChar, 10).Value = rcbDiagnosis11.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_12", OracleType.VarChar, 10).Value = rcbDiagnosis12.SelectedValue
            cmd.Parameters.Add("P_ICD_TYPE", OracleType.VarChar, 10).Value = hfICDType.Value
            If chkAccident.Checked = True Then
                cmd.Parameters.Add("P_ACCIDENT_FLAG", OracleType.VarChar, 1).Value = "Y"
            Else
                cmd.Parameters.Add("P_ACCIDENT_FLAG", OracleType.VarChar, 1).Value = "N"
            End If
            If rdpAccidentDate.SelectedDate.ToString = "" Then
                cmd.Parameters.Add("P_ACCIDENT_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ACCIDENT_DATE", OracleType.DateTime).Value = CDate(rdpAccidentDate.SelectedDate.ToString)
            End If
            cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.Number, 10).Value = DBNull.Value
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = l_flag
            cmd.Parameters.Add("P_EXCL_REA_CODE", OracleType.VarChar, 10).Value = l_ExcludeReasonCodes
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 1000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            l_testing = ErrMsg.Value
            If ErrMsg.Value <> "SUCCESS" Then
                If ErrMsg.Value = "DX_CODE_1_SEQ_EXISTS" Or ErrMsg.Value = "DX_CODE_1_REQUIRED" Then
                    lblError.Text = "Cannot remove Primary Diagnosis, since it exists In Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_2_SEQ_EXISTS" Or ErrMsg.Value = "DX_CODE_2_REQUIRED" Then
                    lblError.Text = "Cannot remove Diagnosis 2, since it exists In Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_3_SEQ_EXISTS" Or ErrMsg.Value = "DX_CODE_3_REQUIRED" Then
                    lblError.Text = "Cannot remove Diagnosis 3, since it exists In Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_4_SEQ_EXISTS" Or ErrMsg.Value = "DX_CODE_4_REQUIRED" Then
                    lblError.Text = "Cannot remove Diagnosis 4, since it exists In Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_5_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 5, since it exists In Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_6_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 6, since it exists In Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_7_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 7, since it exists In Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_8_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 8, since it exists In Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_9_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 9, since it exists In Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_10_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 10, since it exists In Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_11_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 11, since it exists In Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_12_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 12, since it exists in Billing Procedure code"
                ElseIf ErrMsg.Value = "COMPLETED_CLAIM_REF_EXISTS" Then
                    lblError.Text = "Claim process completed. Cannot delete Procedure Code."
                Else
                    If l_flag = "DELETE" Then
                        lblError.Text = "Problem in deleting Procedure Codes. Please contact Administrator"
                    Else
                        lblError.Text = ErrMsg.Value.ToString + "Problem in saving Procedure Codes. Please contact Administrator"
                    End If
                End If
            End If
        Catch ex As Exception
            If l_flag = "DELETE" Then
                lblError.Text = "Problem in deleting Procedure Codes. Please contact Administrator"
            Else
                lblError.Text = "Problem in saving Procedure Codes. Please contact Administrator"
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    Protected Sub rgBilling_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBilling.ItemDataBound
        If rgBilling.MasterTableView.DataSourceCount = 0 Then
            If (hfKamsStatus.Value = "COMPLETED") Then
                cmdItem = DirectCast(rgBilling.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                lnkinsBtn = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = ""
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "text")
            End If
        End If
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgEdit As ImageButton
            If (hfKamsStatus.Value = "COMPLETED") Then
                TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton).Visible = False
                TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                cmdItem = DirectCast(rgBilling.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                lnkinsBtn = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = ""
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "text")
            End If
            If e.Item.IsInEditMode Then
                cmdItem = DirectCast(rgBilling.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                lnkinsBtn = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit Procedure Code :  " + cptValue
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "text")
            Else
                TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete the {0} details?');", TryCast(dataItem.FindControl("lblCPTCode"), Label).Text)
            End If
            'Hide Edit and Delete buttons in edit and insert mode
            If rgBilling.EditIndexes.Count > 0 Or rgBilling.MasterTableView.IsItemInserted Then
                imgEdit = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            If e.Item.OwnerTableView.IsItemInserted Then
                cmdItem = DirectCast(rgBilling.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                lnkinsBtn = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Procedure Code"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "none")
            End If
        ElseIf TypeOf e.Item Is GridEditableItem Then
            Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            If (editItem.IsInEditMode And editItem.OwnerTableView.IsItemInserted = False) Then
                cmdItem = DirectCast(rgBilling.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                lnkinsBtn = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = ""
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "text")

                Dim chkEdiExclude As CheckBox = CType(editItem.FindControl("chkEdiExclude"), CheckBox)
                Dim rtbDiagSeq As RadTextBox = TryCast(editItem.FindControl("rtbDiagSeq"), RadTextBox)
                Dim cusDiagSeq As CustomValidator = TryCast(editItem.FindControl("cusDiagSeq"), CustomValidator)
                Dim rcbProcCode As RadComboBox = CType(editItem.FindControl("rcbProcCode"), RadComboBox)
                Dim rcbModifier1 As RadComboBox = CType(editItem.FindControl("rcbModifier1"), RadComboBox)
                Dim rcbModifier2 As RadComboBox = CType(editItem.FindControl("rcbModifier2"), RadComboBox)
                Dim rcbModifier3 As RadComboBox = CType(editItem.FindControl("rcbModifier3"), RadComboBox)
                Dim rcbModifier4 As RadComboBox = CType(editItem.FindControl("rcbModifier4"), RadComboBox)
                Dim rcbExcludeReasonCodes As RadComboBox = CType(editItem.FindControl("rcbReasonCodes"), RadComboBox)

                If CType(editItem.FindControl("hfAMAFlag"), HiddenField).Value = "N" Then
                    chkEdiExclude.Enabled = False
                    rtbDiagSeq.ReadOnly = True
                    cusDiagSeq.Enabled = False
                Else
                    chkEdiExclude.Enabled = True
                    rtbDiagSeq.ReadOnly = False
                    cusDiagSeq.Enabled = True
                End If
                If DataBinder.Eval(e.Item.DataItem, "prc_code").ToString <> "" Then
                    Dim prcCod As New RadComboBoxItem()
                    prcCod.Text = DataBinder.Eval(e.Item.DataItem, "prc_code").ToString
                    prcCod.Value = DataBinder.Eval(e.Item.DataItem, "prc_code").ToString
                    rcbProcCode.Items.Add(prcCod)
                    prcCod.DataBind()
                    rcbProcCode.SelectedValue = DataBinder.Eval(e.Item.DataItem, "prc_code").ToString
                End If
                If DataBinder.Eval(e.Item.DataItem, "mod_code").ToString <> "" Then
                    Dim modifier1 As New RadComboBoxItem()
                    modifier1.Text = DataBinder.Eval(e.Item.DataItem, "mod_code").ToString
                    modifier1.Value = DataBinder.Eval(e.Item.DataItem, "mod_code").ToString
                    rcbModifier1.Items.Add(modifier1)
                    modifier1.DataBind()
                    rcbModifier1.SelectedValue = DataBinder.Eval(e.Item.DataItem, "mod_code").ToString
                End If
                If DataBinder.Eval(e.Item.DataItem, "mod_code_2").ToString <> "" Then
                    Dim modifier2 As New RadComboBoxItem()
                    modifier2.Text = DataBinder.Eval(e.Item.DataItem, "mod_code_2").ToString
                    modifier2.Value = DataBinder.Eval(e.Item.DataItem, "mod_code_2").ToString
                    rcbModifier2.Items.Add(modifier2)
                    modifier2.DataBind()
                    rcbModifier2.SelectedValue = DataBinder.Eval(e.Item.DataItem, "mod_code_2").ToString
                End If
                If DataBinder.Eval(e.Item.DataItem, "mod_code_3").ToString <> "" Then
                    Dim modifier3 As New RadComboBoxItem()
                    modifier3.Text = DataBinder.Eval(e.Item.DataItem, "mod_code_3").ToString
                    modifier3.Value = DataBinder.Eval(e.Item.DataItem, "mod_code_3").ToString
                    rcbModifier3.Items.Add(modifier3)
                    modifier3.DataBind()
                    rcbModifier3.SelectedValue = DataBinder.Eval(e.Item.DataItem, "mod_code_3").ToString
                End If
                If DataBinder.Eval(e.Item.DataItem, "mod_code_4").ToString <> "" Then
                    Dim modifier4 As New RadComboBoxItem()
                    modifier4.Text = DataBinder.Eval(e.Item.DataItem, "mod_code_4").ToString
                    modifier4.Value = DataBinder.Eval(e.Item.DataItem, "mod_code_4").ToString
                    rcbModifier4.Items.Add(modifier4)
                    modifier4.DataBind()
                    rcbModifier4.SelectedValue = DataBinder.Eval(e.Item.DataItem, "mod_code_4").ToString
                End If
                If DataBinder.Eval(e.Item.DataItem, "code").ToString <> "" Then
                    Dim ReasonCode As New RadComboBoxItem()
                    ReasonCode.Text = DataBinder.Eval(e.Item.DataItem, "code").ToString
                    ReasonCode.Value = DataBinder.Eval(e.Item.DataItem, "code").ToString
                    rcbExcludeReasonCodes.Items.Add(ReasonCode)
                    ReasonCode.DataBind()
                    rcbExcludeReasonCodes.SelectedValue = DataBinder.Eval(e.Item.DataItem, "code").ToString
                End If
                TryCast(editItem.FindControl("rntbCharge"), RadNumericTextBox).Text = TryCast(editItem.FindControl("hfCharge"), HiddenField).Value
            End If

            If e.Item.ItemType = GridItemType.EditItem Or (rgBilling.MasterTableView.IsItemInserted And e.Item.ItemType = GridItemType.EditItem) Or e.Item.IsInEditMode Then
                If rgBilling.MasterTableView.IsItemInserted Then
                    cmdItem = DirectCast(rgBilling.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                    lnkinsBtn = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                    lnkinsBtn.Text = "Add Procedure Code"
                    lnkinsBtn.OnClientClick = "return false"
                    lnkinsBtn.Style.Add("Cursor", "text")
                    Dim rtbDiagSeq As RadTextBox = TryCast(e.Item.FindControl("rtbDiagSeq"), RadTextBox)
                    If rcbDiagnosis4.SelectedValue <> "" Then
                        rtbDiagSeq.Text = "1,2,3,4"
                    ElseIf rcbDiagnosis3.SelectedValue <> "" Then
                        rtbDiagSeq.Text = "1,2,3"
                    ElseIf rcbDiagnosis2.SelectedValue <> "" Then
                        rtbDiagSeq.Text = "1,2"
                    ElseIf rcbDiagnosis1.SelectedValue <> "" Then
                        rtbDiagSeq.Text = "1"
                    End If
                    TryCast(e.Item.FindControl("rntbQuantity"), RadNumericTextBox).Text = 1
                    If hfNoShowFlag.Value = "NO_SHOW" Then
                        TryCast(e.Item.FindControl("imgSearchProcCode"), ImageButton).Visible = False
                    End If
                End If
                hfExcludeFlag.Value = CType(editItem.FindControl("chkEdiExclude"), CheckBox).Checked
                If TryCast(e.Item.FindControl("chkEdiExclude"), CheckBox).Checked = True Then
                    TryCast(e.Item.FindControl("chkEdiExclude"), CheckBox).Enabled = False
                Else
                    TryCast(e.Item.FindControl("chkEdiExclude"), CheckBox).Enabled = True

                End If
                TryCast(e.Item.FindControl("rcbReasonCodes"), RadComboBox).Style.Add("display", "")

            End If
        End If
    End Sub

    Protected Sub rbSave_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSave.Click
        If rcbDiagnosis1.SelectedValue <> "" Then
            rfvDiagnosisCodes.IsValid = True
        End If
        If (hfDxMode.Value = "INSERT") Then
            add_ads_manual_claims()
        End If
        insert_Update_ADSDxCodes()
        rgBilling.MasterTableView.IsItemInserted = False
        rgBilling.EditIndexes.Clear()
        rgBilling.Rebind()
        GetDxCodes()
        GetProcedureCodes()
        EnableDisableControls()
        trDx5to6.Style.Add("display", "none")
        trDx7to8.Style.Add("display", "none")
        trDx9to10.Style.Add("display", "none")
        trDx11to12.Style.Add("display", "none")
        rbMore1.Style.Add("display", "")
        If rcbDiagnosis9.SelectedValue <> "" And rcbDiagnosis5.SelectedValue <> "" Then
            trDx5to6.Style.Add("display", "")
            trDx7to8.Style.Add("display", "")
            trDx9to10.Style.Add("display", "")
            trDx11to12.Style.Add("display", "")
            rbMore1.Style.Add("display", "none")
        ElseIf rcbDiagnosis5.SelectedValue <> "" Then
            trDx5to6.Style.Add("display", "")
            trDx7to8.Style.Add("display", "")
        End If
    End Sub

    Protected Sub insert_Update_ADSDxCodes()
        Try
            con.Open()
            cmd = New OracleCommand("ads_pkg.mng_ads_dx_code", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_PM_VISIT_DX_CODE_ID", OracleType.VarChar, 10).Value = hfDxId.Value
            cmd.Parameters.Add("P_DX_CODE_1", OracleType.VarChar, 10).Value = rcbDiagnosis1.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_2", OracleType.VarChar, 10).Value = rcbDiagnosis2.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_3", OracleType.VarChar, 10).Value = rcbDiagnosis3.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_4", OracleType.VarChar, 10).Value = rcbDiagnosis4.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_5", OracleType.VarChar, 10).Value = rcbDiagnosis5.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_6", OracleType.VarChar, 10).Value = rcbDiagnosis6.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_7", OracleType.VarChar, 10).Value = rcbDiagnosis7.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_8", OracleType.VarChar, 10).Value = rcbDiagnosis8.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_9", OracleType.VarChar, 10).Value = rcbDiagnosis9.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_10", OracleType.VarChar, 10).Value = rcbDiagnosis10.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_11", OracleType.VarChar, 10).Value = rcbDiagnosis11.SelectedValue
            cmd.Parameters.Add("P_DX_CODE_12", OracleType.VarChar, 10).Value = rcbDiagnosis12.SelectedValue
            cmd.Parameters.Add("P_ICD_TYPE", OracleType.VarChar, 10).Value = hfICDType.Value
            cmd.Parameters.Add("P_AMD_TRMT_HDR_ID", OracleType.Number, 10).Value = hfTrmtId.Value
            cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.Number, 10).Value = DBNull.Value
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = hfDxMode.Value
            If chkAccident.Checked = True Then
                cmd.Parameters.Add("P_ACCIDENT_FLAG", OracleType.VarChar, 1).Value = "Y"
            Else
                cmd.Parameters.Add("P_ACCIDENT_FLAG", OracleType.VarChar, 1).Value = "N"
            End If
            If rdpAccidentDate.SelectedDate.ToString = "" Then
                cmd.Parameters.Add("P_ACCIDENT_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ACCIDENT_DATE", OracleType.DateTime).Value = CDate(rdpAccidentDate.SelectedDate.ToString)
            End If
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 1000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                If ErrMsg.Value = "DX_CODE_1_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Primary Diagnosis, since it exists in Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_2_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 2, since it exists in Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_3_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 3, since it exists in Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_4_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 4, since it exists in Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_5_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 5, since it exists in Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_6_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 6, since it exists in Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_7_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 7, since it exists in Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_8_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 8, since it exists in Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_9_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 9, since it exists in Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_10_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 10, since it exists in Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_11_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 11, since it exists in Billing Procedure code"
                ElseIf ErrMsg.Value = "DX_CODE_12_SEQ_EXISTS" Then
                    lblError.Text = "Cannot remove Diagnosis 12, since it exists in Billing Procedure code"
                Else
                    lblError.Text = ErrMsg.Value.ToString + "Problem in Saving Diagnosis Codes. Please contact Administrator"
                End If
            End If
        Catch ex As Exception
            lblError.Text = ex.Message + "Trmt hdr Id" + hfTrmtId.Value
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        If ErrMsg.Value = "SUCCESS" Then
            GetDxCodes()
            EnableDisableControls()
        End If
    End Sub

    Protected Sub rbCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCancel.Click
        GetDxCodes()
    End Sub
    Protected Sub imgAttachments_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim strFilePath = Session("blob_dir")
        Dim _FileName As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 10).Value = hfattid.Value
            FileName = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            FileName.Direction = ParameterDirection.Output
            cmd.Parameters.Add(FileName)
            cmd.ExecuteNonQuery()
            FileName.Value = FileName.Value.ToString.Trim()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            _FileName = Server.MapPath("EmptyFile.txt")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        If File.Exists(strFilePath & FileName.Value) Then
            _FileName = FileName.Value
        Else
            _FileName = Server.MapPath("EmptyFile.txt")
        End If
        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & _FileName)
        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(FileName.Value, 4)) = ".PDF" Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(Session("blob_dir") & FileName.Value) Then
            Response.TransmitFile(Session("blob_dir") & FileName.Value)
        End If
        Response.End()
    End Sub
    Protected Sub add_ads_manual_claims()
        Dim ErrMsg, amd_clm_hdr_id, amd_trmt_hdr_id As New OracleParameter
        Dim lblBillingErrMsg As String
        Try
            con.Open()
            cmd = New OracleCommand("amd_clm_pkg.add_ads_manual_claim", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_DOS", OracleType.DateTime).Value = hfAssessDate.Value
            cmd.Parameters.Add("P_PM_RES_ID", OracleType.Number, 10).Value = rcbSupervising.SelectedValue
            cmd.Parameters.Add("P_STU_ID", OracleType.Number, 10).Value = hfBillStuId.Value
            cmd.Parameters.Add("P_KAMS_ASSESSMENT_ID", OracleType.Number, 10).Value = hfKamsId.Value
            amd_clm_hdr_id = New OracleParameter("P_AMD_CLM_HDR_ID", OracleType.Number, 10)
            amd_clm_hdr_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(amd_clm_hdr_id)

            amd_trmt_hdr_id = New OracleParameter("P_AMD_TRMT_HDR_ID", OracleType.Number, 10)
            amd_trmt_hdr_id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(amd_trmt_hdr_id)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                lblClaimNumber.Text = amd_clm_hdr_id.Value
                hfClaimId.Value = amd_clm_hdr_id.Value
                hfTrmtId.Value = amd_trmt_hdr_id.Value
            End If
        Catch ex As Exception
            lblError.Text = ex.Message + "Trmt hdr Id" + hfTrmtId.Value
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
End Class
