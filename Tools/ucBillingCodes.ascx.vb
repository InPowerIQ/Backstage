'=====================================================================================
'' Purpose : Add and Edit Billing Codes For Claim Correction in AR

''   Who                    When                    What  
'' ----------              -------------            -------
'' Kavikumar                17-Mar-2016             Initial
''
''
''=====================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient

Partial Class Tools_ucBillingCodes
    Inherits System.Web.UI.UserControl
    Dim cptValue As String
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim ErrMsg, l_FV_Code, l_FU_code, l_hpi, l_ROS, l_hist, l_vital, l_exam, l_examsec, l_subFV, l_subFU, l_objFV, l_objFU As OracleParameter
    Dim drDiagnosis, drBillHCValue As OracleDataReader
    Dim l_testing, l_Query As String
    Dim lnkinsBtn As LinkButton
    Dim l_constr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        sdsBilling.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsBillAction.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        rwBillingCodes.VisibleOnPageLoad = False
        If Page.Request.Params("__EVENTTARGET") IsNot Nothing Then

            If (Page.Request.Params("__EVENTTARGET").Contains("ucARQueue$btnBilCode") Or Page.Request.Params("__EVENTTARGET").Contains("rgBilling")) And Not Page.Request.Params("__EVENTTARGET").Contains("rbSave") Then
                If hfAppSource.Value <> "" Then


                    If hfAppSource.Value = "EMR" Then
                        l_Query = " SELECT " & _
                                        " a.hc_id " & _
                                        " , a.appt_id " & _
                                        " , pv.status visit_status" & _
                                   " FROM " & _
                                        " pm_visits         pv  " & _
                                        " JOIN appointments a  ON ( a.appt_id = pv.appt_id ) " & _
                                   " WHERE " & _
                                        " pv.pm_visit_id  = " & hfSourceKeyID.Value

                    ElseIf hfAppSource.Value = "COUNSEL" Then
                        l_Query = " SELECT " & _
                                        " a.hc_id " & _
                                        " , a.appt_id " & _
                                        " , cv.visit_status visit_status" & _
                                  " FROM " & _
                                        " counseling_visits cv " & _
                                        " JOIN appointments a  ON ( a.appt_id = cv.appt_id ) " & _
                                  " WHERE " & _
                                        " cv.coun_visit_id = " & hfSourceKeyID.Value & ""
                    ElseIf hfAppSource.Value = "PM" Then
                        l_Query = " SELECT " & _
                                     " appt.hc_id " & _
                                     " , appt.appt_id " & _
                                     " , appt.appointment_status   visit_status " & _
                               " FROM " & _
                                     " appointments appt " & _
                               " WHERE " & _
                                     " appt.appt_id = " & hfSourceKeyID.Value & ""


                    ElseIf hfAppSource.Value = "EXTERNAL" Then
                        l_Query = " SELECT " & _
                                     " ech.hc_id " & _
                                     " , ech.ext_clm_hdr_id appt_id" & _
                                     " , '' visit_status " & _
                               " FROM " & _
                                     " external_claim_hdrs ech " & _
                               " WHERE " & _
                                     " ech.ext_clm_hdr_id = " & hfSourceKeyID.Value & ""


                    ElseIf hfAppSource.Value = "ADS" Then
                        l_Query = " SELECT " & _
                                     " ech.hc_id " & _
                                     " , ech.amd_trmt_hdr_id appt_id" & _
                                       " , '' visit_status " & _
                               " FROM " & _
                                     " amd_claim_hdrs ech " & _
                               " WHERE " & _
                                     " ech.amd_trmt_hdr_id = " & hfSourceKeyID.Value & ""
                    End If


                    Try
                        con.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
                        con.Open()
                        cmd = New OracleCommand(l_Query, con)
                        drBillHCValue = cmd.ExecuteReader()
                        If drBillHCValue.HasRows Then
                            drBillHCValue.Read()
                            hfHcIdBC.Value = drBillHCValue("hc_id").ToString
                            hfApptId.Value = drBillHCValue("appt_id").ToString
                            hfNoShowFlag.Value = drBillHCValue("visit_status").ToString
                            drBillHCValue.Close()
                        End If
                        drBillHCValue.Dispose()


                    Catch ex As Exception
                        RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                    Finally

                        If CBool(con.State) Then
                            cmd.Dispose()
                            con.Close()
                        End If
                    End Try

                    If hfAppSource.Value = "EMR" Then
                        trBilling.Style.Add("display", "inline")
                        GetDxCodes()
                        GetProcedureCodes()
                    ElseIf hfAppSource.Value = "PM" Then
                        trBilling.Style.Add("display", "inline")
                        GetDxCodes()
                        GetProcedureCodes()

                    ElseIf hfAppSource.Value = "COUNSEL" Then
                        trBilling.Style.Add("display", "inline")
                        If hfCounGrpAppt.Value = "Y" Then
                            trBilling.Style.Add("display", "none")

                            If hfCounUserEdit.Value = "True" Then
                                'rgBillingDesc.MasterTableView.GetColumn("ExpandColumn").Visible = False
                                'rgBillingDesc.MasterTableView.GetColumn("EditCommandColumn").Visible = True
                                'rgBillingDesc.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.Top
                            Else
                                'rgBillingDesc.MasterTableView.GetColumn("ExpandColumn").Visible = True
                                'rgBillingDesc.MasterTableView.GetColumn("EditCommandColumn").Visible = False
                                'rgBillingDesc.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
                            End If
                        Else
                            If hfCounUserEdit.Value <> "True" Then
                                trBilling.Style.Add("display", "none")
                                Dim ucClientCF As Web.UI.UserControl = DirectCast(Page.LoadControl("ucViewBillingCodes.ascx"), Web.UI.UserControl)
                                TryCast(ucClientCF.FindControl("hfSourcekeyIDCF"), HiddenField).Value = hfSourceKeyID.Value
                                TryCast(ucClientCF.FindControl("hfBillingExpanded"), HiddenField).Value = "True"
                                TryCast(ucClientCF.FindControl("hfAppSourceCF"), HiddenField).Value = "COUNSEL"
                                TryCast(ucClientCF.FindControl("hfBillStuIDCF"), HiddenField).Value = hfBillStuId.Value
                                TryCast(ucClientCF.FindControl("hfICDType"), HiddenField).Value = hfICDType.Value
                                TryCast(ucClientCF.FindControl("trBackCF"), HtmlTableRow).Visible = False

                            Else
                                GetDxCodes()
                                GetProcedureCodes()
                            End If
                        End If


                    ElseIf hfAppSource.Value = "EXTERNAL" Then
                        trBilling.Style.Add("display", "inline")
                        GetDxCodes()
                        GetProcedureCodes()


                    ElseIf hfAppSource.Value = "ADS" Then
                        trBilling.Style.Add("display", "inline")
                        GetDxCodes()
                        GetProcedureCodes()
                    End If
                    If hfClmIdTxnIdRespID.Value.Split("|").Length = 3 Then
                        'sdsBillAction.SelectParameters("P_TXN_ID").DefaultValue = hfClmIdTxnIdRespID.Value.Split("|")(1)

                        'rcbBillAction.DataSourceID = sdsBillAction.ID
                        'rcbBillAction.DataBind()
                    End If

                    If hfAction.Value <> "" Then
                        If hfAction.Value.Split("|")(1) <> "Select" And hfAction.Value.Split("|")(1) <> "" Then

                            If rcbBillAction.FindItemByValue(hfAction.Value.Split("|")(0).ToString) IsNot Nothing Then
                                rcbBillAction.FindItemByValue(hfAction.Value.Split("|")(0).ToString).Selected = True
                            End If
                        End If

                        rtbPayerControlnum.Text = hfAction.Value.Split("|")(2)
                    End If
                End If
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

    Protected Sub rcbBillAction_ItemsRequested(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemsRequestedEventArgs) Handles rcbBillAction.ItemsRequested
        sdsBillAction.SelectParameters("P_TXN_ID").DefaultValue = hfARTxnID.Value
        rcbBillAction.DataSourceID = sdsBillAction.ID
        rcbBillAction.DataBind()
    End Sub

    Protected Sub GetDxCodes()
        Dim whereQuery As String = ""

        If hfAppSource.Value = "EMR" Then
            whereQuery = " JOIN pm_visits    pv ON ( pv.pm_visit_id = pvdc.pm_visit_id ) " & _
                         " JOIN appointments a  ON ( a.appt_id = pv.appt_id ) " & _
                         " WHERE " & _
                                 " pvdc.pm_visit_id  = " & hfSourceKeyID.Value

        ElseIf hfAppSource.Value = "COUNSEL" Then
            whereQuery = " JOIN counseling_visits cv ON ( cv.coun_visit_id = pvdc.coun_visit_id ) " & _
                         " JOIN appointments      a  ON ( a.appt_id = cv.appt_id ) " & _
                         " WHERE " & _
                               "pvdc.coun_visit_id = " & hfSourceKeyID.Value & "  AND  pvdc.stu_id = " & hfBillStuId.Value
        ElseIf hfAppSource.Value = "PM" Then
            whereQuery = " JOIN appointments a ON ( a.appt_id = pvdc.appt_id ) " & _
                         " WHERE " & _
                             " pvdc.appt_id  = " & hfSourceKeyID.Value


        ElseIf hfAppSource.Value = "EXTERNAL" Then
            whereQuery = " JOIN external_claim_hdrs    ech ON ( ech.ext_clm_hdr_id = pvdc.ext_clm_hdr_id ) " & _
                       " WHERE " & _
                                 " pvdc.ext_clm_hdr_id  = " & hfSourceKeyID.Value

        ElseIf hfAppSource.Value = "ADS" Then
            whereQuery = " JOIN amd_claim_hdrs a ON ( a.amd_trmt_hdr_id = pvdc.amd_trmt_hdr_id ) " & _
                    " WHERE " & _
                            " pvdc.amd_trmt_hdr_id = " & hfSourceKeyID.Value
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
            con.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            con.Open()

            cmd = New OracleCommand(" SELECT " & _
                                        " pvdc.pm_visit_dx_code_id " & _
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_1, " & hfHcIdBC.Value & ", 'Y', '" & hfICDType.Value & "')  dxCode1 " & _
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_2, " & hfHcIdBC.Value & ", 'Y', '" & hfICDType.Value & "')   dxCode2 " & _
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_3, " & hfHcIdBC.Value & ", 'Y', '" & hfICDType.Value & "')   dxCode3 " & _
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_4, " & hfHcIdBC.Value & ", 'Y', '" & hfICDType.Value & "')   dxCode4 " & _
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_5, " & hfHcIdBC.Value & ", 'Y', '" & hfICDType.Value & "')   dxCode5 " & _
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_6, " & hfHcIdBC.Value & ", 'Y', '" & hfICDType.Value & "')   dxCode6 " & _
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_7, " & hfHcIdBC.Value & ", 'Y', '" & hfICDType.Value & "')   dxCode7 " & _
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_8, " & hfHcIdBC.Value & ", 'Y', '" & hfICDType.Value & "')   dxCode8 " & _
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_9, " & hfHcIdBC.Value & ", 'Y', '" & hfICDType.Value & "')   dxCode9 " & _
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_10, " & hfHcIdBC.Value & ", 'Y', '" & hfICDType.Value & "')   dxCode10 " & _
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_11, " & hfHcIdBC.Value & ", 'Y', '" & hfICDType.Value & "')   dxCode11 " & _
                                        " , pm_pkg.get_visit_dx_desc(pvdc.dx_code_12, " & hfHcIdBC.Value & ", 'Y', '" & hfICDType.Value & "')   dxCode12 " & _
                                        " , pvdc.dx_Code_1 Dx1Value " & _
                                        " , pvdc.dx_Code_2 Dx2Value " & _
                                        " , pvdc.dx_Code_3 Dx3Value " & _
                                        " , pvdc.dx_Code_4 Dx4Value " & _
                                        " , pvdc.dx_Code_5 Dx5Value " & _
                                        " , pvdc.dx_Code_6 Dx6Value " & _
                                        " , pvdc.dx_Code_7 Dx7Value " & _
                                        " , pvdc.dx_Code_8 Dx8Value " & _
                                        " , pvdc.dx_Code_9 Dx9Value " & _
                                        " , pvdc.dx_Code_10 Dx10Value " & _
                                        " , pvdc.dx_Code_11 Dx11Value " & _
                                        " , pvdc.dx_Code_12 Dx12Value " & _
                                        " , DECODE(pvdc.accident_flag, 'Y', 'TRUE', 'N', 'FALSE') accident_flag " & _
                                        " , pvdc.accident_date " & _
                                   " FROM " & _
                                        " pm_visit_dx_codes pvdc  " & _
                                         whereQuery, con)

            drDiagnosis = cmd.ExecuteReader

            If drDiagnosis.HasRows Then
                drDiagnosis.Read()
                hfDxMode.Value = "UPDATE"
                If drDiagnosis("pm_visit_dx_code_id").ToString <> "" Then
                    hfDxId.Value = drDiagnosis("pm_visit_dx_code_id").ToString
                    Dim dx1 As New RadComboBoxItem()
                    If drDiagnosis("dxCode1").ToString <> "" Then
                        dx1.Text = drDiagnosis("dxCode1").ToString
                    Else
                        rcbDiagnosis1.Text = ""
                    End If

                    dx1.Value = drDiagnosis("Dx1Value").ToString
                    dx1.Selected = True
                    rcbDiagnosis1.Items.Add(dx1)
                    rcbDiagnosis2.Enabled = True
                    'rcbDiagnosis1.Attributes.Add("EnableControl", rcbDiagnosis2.ClientID)
                Else
                    rcbDiagnosis1.Text = ""
                End If

                If drDiagnosis("dxCode2").ToString <> "" Then
                    Dim dx2 As New RadComboBoxItem()
                    If drDiagnosis("dxCode2").ToString <> "" Then
                        dx2.Text = drDiagnosis("dxCode2").ToString
                    Else
                        rcbDiagnosis2.Text = ""
                    End If
                    dx2.Value = drDiagnosis("Dx2Value").ToString
                    dx2.Selected = True
                    rcbDiagnosis2.Items.Add(dx2)
                    rcbDiagnosis3.Enabled = True
                    'rcbDiagnosis2.Attributes.Add("EnableControl", rcbDiagnosis3.ClientID)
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
                    'rcbDiagnosis3.Attributes.Add("EnableControl", rcbDiagnosis4.ClientID)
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
                    'rcbDiagnosis4.Attributes.Add("EnableControl", rcbDiagnosis5.ClientID)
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
                    'rcbDiagnosis5.Attributes.Add("EnableControl", rcbDiagnosis6.ClientID)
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
                    'rcbDiagnosis6.Attributes.Add("EnableControl", rcbDiagnosis7.ClientID)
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
                    'rcbDiagnosis7.Attributes.Add("EnableControl", rcbDiagnosis8.ClientID)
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
                    'rcbDiagnosis8.Attributes.Add("EnableControl", rcbDiagnosis9.ClientID)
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
                    'rcbDiagnosis9.Attributes.Add("EnableControl", rcbDiagnosis10.ClientID)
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
                    ' rcbDiagnosis10.Attributes.Add("EnableControl", rcbDiagnosis11.ClientID)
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
                    'rcbDiagnosis11.Attributes.Add("EnableControl", rcbDiagnosis12.ClientID)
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

                drDiagnosis.Close()
            Else
                hfDxMode.Value = "INSERT"
                hfDxId.Value = "0"
            End If
            drDiagnosis.Dispose()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub GetProcedureCodes()
        Dim Query As String = ""
        Try

            If hfAppSource.Value = "EMR" Then

                Query = " JOIN pm_visits pv ON ( pv.pm_visit_id = pvpc.pm_visit_id ) " & _
                                                " JOIN appointments a ON ( a.appt_id = pv.appt_id ) " & _
                                    " WHERE " & _
                                                " pvpc.pm_visit_id  = " & hfSourceKeyID.Value

            ElseIf hfAppSource.Value = "COUNSEL" Then
                Query = " JOIN Counseling_visits cv ON ( cv.coun_visit_id = pvpc.coun_visit_id ) " & _
                                                " JOIN appointments a ON ( a.appt_id = cv.appt_id ) " & _
                                    " WHERE " & _
                                            "pvpc.coun_visit_id = " & hfSourceKeyID.Value & "  AND  pvpc.stu_id = " & hfBillStuId.Value
            ElseIf hfAppSource.Value = "PM" Then
                Query = " JOIN appointments a ON ( a.appt_id = pvpc.appt_id ) " & _
                                " WHERE " & _
                                     " pvpc.appt_id  = " & hfSourceKeyID.Value


            ElseIf hfAppSource.Value = "EXTERNAL" Then
                Query = " JOIN external_claim_hdrs    ech ON ( ech.ext_clm_hdr_id = pvpc.ext_clm_hdr_id ) " & _
                           " WHERE " & _
                                     " pvpc.ext_clm_hdr_id  = " & hfSourceKeyID.Value


            ElseIf hfAppSource.Value = "ADS" Then
                Query = " JOIN amd_claim_hdrs a ON ( a.amd_trmt_hdr_id = pvpc.amd_trmt_hdr_id ) " & _
                        " WHERE " & _
                                " pvpc.amd_trmt_hdr_id = " & hfSourceKeyID.Value

            End If

            sdsBilling.SelectCommand = " SELECT " & _
                                                     " pm_pkg.get_visit_prc_desc(pvpc.prc_code," & hfHcIdBC.Value & ", 'Y') prcCode " & _
                                                     " , pvpc.prc_code " & _
                                                     " , pvpc.mod_code " & _
                                                     " , pvpc.units " & _
                                                     " , pvpc.dx_sequence " & _
                                                     " , pvpc.coun_visit_id " & _
                                                     " , pvpc.pm_visit_proc_id " & _
                                                     " , pvpc.amount_charged  " & _
                                                     " , pvpc.mod_code_2 " & _
                                                     " , pvpc.mod_code_3 " & _
                                                     " , pvpc.mod_code_4 " & _
                                                     " , DECODE (pvpc.exclude_flag, 'Y', 'TRUE', 'N', 'FALSE')  exclude_flag   " & _
                                                     " , pm_pkg.get_visit_modifiers ( pvpc.pm_visit_proc_id ) modCode " & _
                                                     " , (SELECT pcpc.ama_flag FROM pm_center_proc_codes pcpc WHERE UPPER(pcpc.prc_code) = UPPER(pvpc.prc_code) and pcpc.hc_id = " & hfHcIdBC.Value & " ) ama_flag " & _
                                        " FROM " & _
                                                     "  pm_visit_proc_codes pvpc " & _
                                                        Query & _
                                        " ORDER BY" & _
                                                     "  pvpc.prc_code"
            ''    rgBilling.Rebind()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        End Try
    End Sub

    Protected Sub rgBilling_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBilling.ItemDataBound
        Dim cmdItem As GridCommandItem
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgEdit As ImageButton


            If e.Item.IsInEditMode Then
                cmdItem = DirectCast(rgBilling.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                lnkinsBtn = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit Procedure Code : " + cptValue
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
                lnkinsBtn.Style.Add("Cursor", "none")

                Dim chkEdiExclude As CheckBox = CType(editItem.FindControl("chkEdiExclude"), CheckBox)
                Dim rtbDiagSeq As RadTextBox = TryCast(editItem.FindControl("rtbDiagSeq"), RadTextBox)
                Dim cusDiagSeq As CustomValidator = TryCast(editItem.FindControl("cusDiagSeq"), CustomValidator)
                Dim rcbProcCode As RadComboBox = CType(editItem.FindControl("rcbProcCode"), RadComboBox)
                Dim rcbModifier1 As RadComboBox = CType(editItem.FindControl("rcbModifier1"), RadComboBox)
                Dim rcbModifier2 As RadComboBox = CType(editItem.FindControl("rcbModifier2"), RadComboBox)
                Dim rcbModifier3 As RadComboBox = CType(editItem.FindControl("rcbModifier3"), RadComboBox)
                Dim rcbModifier4 As RadComboBox = CType(editItem.FindControl("rcbModifier4"), RadComboBox)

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

                '  TryCast(editItem.FindControl("rntbCharge"), RadNumericTextBox).Text = TryCast(editItem.FindControl("hfCharge"), HiddenField).Value
            End If

            If e.Item.ItemType = GridItemType.EditItem Or (rgBilling.MasterTableView.IsItemInserted And e.Item.ItemType = GridItemType.EditItem) Or e.Item.IsInEditMode Then

                If rgBilling.MasterTableView.IsItemInserted Then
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

            End If

        End If

    End Sub

    Protected Sub rgBilling_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBilling.ItemCommand
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)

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
                    l_units = Convert.ToInt32(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("units").ToString)
                    l_modCode_1 = ""
                    l_modCode_2 = ""
                    l_modCode_3 = ""
                    l_modCode_4 = ""
                    l_dxSequence = ""
                    l_charge = Convert.ToInt32(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("amount_charged").ToString)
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

            Insert_Update_EMRProcCodes(l_flag, l_pmVisitPrcId, l_prcCode, l_units, l_modCode_1, l_modCode_2, l_modCode_3, l_modCode_4, _
                                          l_exclude_flag, l_charge, l_dxSequence, lblError)

            If l_testing <> "SUCCESS" Then
                e.Canceled = True
            End If

        ElseIf e.CommandName = "Edit" Then
            If TypeOf e.Item Is GridDataItem Then
                Dim lblCPTCode As Label = TryCast(dataItem.FindControl("lblCPTCode"), Label)
                cptValue = lblCPTCode.Text
            End If
        End If

        If hfCounGrpAppt.Value = "Y" And hfAppSource.Value = "COUNSEL" Then
            GetDxCodes()
            GetProcedureCodes()

        End If
    End Sub

    Protected Sub Insert_Update_EMRProcCodes(ByVal l_flag As String, ByVal l_pmVisitPrcId As String, ByVal l_prcCode As String, ByVal l_units As String, _
                                             ByVal l_modCode_1 As String, ByVal l_modCode_2 As String, ByVal l_modCode_3 As String, ByVal l_modCode_4 As String, _
                                             ByVal l_excludeflag As String, ByVal l_charge As String, ByVal l_dxSequence As String, ByRef lbl_testing As Label)

        Dim hfValues As String() = hfClmIdTxnIdRespID.Value.Split("|")

        Try
            con.Open()
            'cmd = New OracleCommand("pm_ar_pkg.mng_ar_proc_codes", con)
            'cmd.CommandType = CommandType.StoredProcedure

            'cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = l_flag
            'cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 30).Value = hfValues(0)
            'cmd.Parameters.Add("P_DX_SEQUENCE", OracleType.VarChar, 30).Value = l_dxSequence

            'cmd.Parameters.Add("P_DX_CODE_1", OracleType.VarChar, 10).Value = rcbDiagnosis1.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_2", OracleType.VarChar, 10).Value = rcbDiagnosis2.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_3", OracleType.VarChar, 10).Value = rcbDiagnosis3.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_4", OracleType.VarChar, 10).Value = rcbDiagnosis4.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_5", OracleType.VarChar, 10).Value = rcbDiagnosis5.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_6", OracleType.VarChar, 10).Value = rcbDiagnosis6.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_7", OracleType.VarChar, 10).Value = rcbDiagnosis7.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_8", OracleType.VarChar, 10).Value = rcbDiagnosis8.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_9", OracleType.VarChar, 10).Value = rcbDiagnosis9.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_10", OracleType.VarChar, 10).Value = rcbDiagnosis10.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_11", OracleType.VarChar, 10).Value = rcbDiagnosis11.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_12", OracleType.VarChar, 10).Value = rcbDiagnosis12.SelectedValue

            'cmd.Parameters.Add("P_PROC_CODE", OracleType.VarChar, 10).Value = l_prcCode
            'cmd.Parameters.Add("P_MOD_CODE", OracleType.VarChar, 10).Value = l_modCode_1
            'cmd.Parameters.Add("P_MOD_CODE2", OracleType.VarChar, 10).Value = l_modCode_2
            'cmd.Parameters.Add("P_MOD_CODE3", OracleType.VarChar, 10).Value = l_modCode_3
            'cmd.Parameters.Add("P_MOD_CODE4", OracleType.VarChar, 10).Value = l_modCode_4

            'cmd.Parameters.Add("P_EXCLUDE_FLAG", OracleType.VarChar, 1).Value = l_excludeflag
            'cmd.Parameters.Add("P_UNITS", OracleType.Number, 10).Value = l_units
            'cmd.Parameters.Add("P_AMOUNT", OracleType.Number, 13).Value = l_charge
            'cmd.Parameters.Add("P_PM_VISIT_PROC_ID", OracleType.Number, 10).Value = l_pmVisitPrcId
            'cmd.Parameters.Add("P_ICD_TYPE", OracleType.VarChar, 10).Value = hfICDType.Value

            'ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 500)
            'ErrMsg.Direction = ParameterDirection.Output
            'cmd.Parameters.Add(ErrMsg)

            'cmd.ExecuteNonQuery()

            l_testing = ErrMsg.Value

            If ErrMsg.Value <> "SUCCESS" Then

                If ErrMsg.Value = "DX_CODE_1_SEQ_EXISTS" Or ErrMsg.Value = "DX_CODE_1_REQUIRED" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Cannot remove Primary Diagnosis, since it exists in Billing Procedure code")

                ElseIf ErrMsg.Value = "DX_CODE_2_SEQ_EXISTS" Or ErrMsg.Value = "DX_CODE_2_REQUIRED" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Cannot remove Diagnosis 2, since it exists in Billing Procedure code")

                ElseIf ErrMsg.Value = "DX_CODE_3_SEQ_EXISTS" Or ErrMsg.Value = "DX_CODE_3_REQUIRED" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Cannot remove Diagnosis 3, since it exists in Billing Procedure code")

                ElseIf ErrMsg.Value = "DX_CODE_4_SEQ_EXISTS" Or ErrMsg.Value = "DX_CODE_4_REQUIRED" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Cannot remove Diagnosis 4, since it exists in Billing Procedure code")

                ElseIf ErrMsg.Value = "DX_CODE_5_SEQ_EXISTS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Cannot remove Diagnosis 5, since it exists in Billing Procedure code")

                ElseIf ErrMsg.Value = "DX_CODE_6_SEQ_EXISTS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Cannot remove Diagnosis 6, since it exists in Billing Procedure code")

                ElseIf ErrMsg.Value = "DX_CODE_7_SEQ_EXISTS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Cannot remove Diagnosis 7, since it exists in Billing Procedure code")

                ElseIf ErrMsg.Value = "DX_CODE_8_SEQ_EXISTS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Cannot remove Diagnosis 8, since it exists in Billing Procedure code")

                ElseIf ErrMsg.Value = "DX_CODE_9_SEQ_EXISTS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Cannot remove Diagnosis 9, since it exists in Billing Procedure code")

                ElseIf ErrMsg.Value = "DX_CODE_10_SEQ_EXISTS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Cannot remove Diagnosis 10, since it exists in Billing Procedure code")

                ElseIf ErrMsg.Value = "DX_CODE_11_SEQ_EXISTS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Cannot remove Diagnosis 11, since it exists in Billing Procedure code")

                ElseIf ErrMsg.Value = "DX_CODE_12_SEQ_EXISTS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Cannot remove Diagnosis 12, since it exists in Billing Procedure code")
                Else
                    If l_flag = "DELETE" Then
                        RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in deleting Procedure Codes. Please contact Administrator")
                    Else
                        RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.ToString)
                    End If
                End If

            End If

        Catch ex As Exception

            If l_flag = "DELETE" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message)
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message)
            End If

        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub rbSave_Click(sender As Object, e As System.EventArgs) Handles rbSave.Click
        insert_Update_EMRDxCodes()
    End Sub

    Protected Sub insert_Update_EMRDxCodes()
        Dim hfValues As String() = hfClmIdTxnIdRespID.Value.Split("|")
        Try
            con.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            con.Open()
            'cmd = New OracleCommand("PM_AR_PKG.MNG_AR_DX_CODES", con)
            'cmd.CommandType = CommandType.StoredProcedure
            'cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = hfValues(0)
            'cmd.Parameters.Add("P_ICD_TYPE", OracleType.VarChar, 10).Value = hfICDType.Value

            'cmd.Parameters.Add("P_NOTES", OracleType.VarChar, 4000).Value = rtbClaimNotes.Text
            'cmd.Parameters.Add("P_THIS_CLM_NOTES", OracleType.VarChar, 4000).Value = rtbThisClaimNotes.Text

            'cmd.Parameters.Add("P_PM_AR_Q_TXN_ID", OracleType.Number, 10).Value = hfValues(1)
            'cmd.Parameters.Add("P_AR_RESP_ID", OracleType.Number, 10).Value = hfValues(2)
            'cmd.Parameters.Add("P_AR_ACTION_ID", OracleType.Number, 10).Value = rcbBillAction.SelectedValue
            'cmd.Parameters.Add("P_CORRECTED_FLAG", OracleType.VarChar, 10).Value = IIf(cbBCCorrected.Checked, "Y", "N")
            'cmd.Parameters.Add("P_CORRECTED_NOTES", OracleType.VarChar, 100).Value = rtbBCCorrectedNotes.Text
            'cmd.Parameters.Add("P_CLM_PAYER_CTRL_NUM", OracleType.VarChar, 100).Value = rtbPayerControlnum.Text

            'cmd.Parameters.Add("P_DX_CODE_1", OracleType.VarChar, 10).Value = rcbDiagnosis1.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_2", OracleType.VarChar, 10).Value = rcbDiagnosis2.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_3", OracleType.VarChar, 10).Value = rcbDiagnosis3.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_4", OracleType.VarChar, 10).Value = rcbDiagnosis4.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_5", OracleType.VarChar, 10).Value = rcbDiagnosis5.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_6", OracleType.VarChar, 10).Value = rcbDiagnosis6.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_7", OracleType.VarChar, 10).Value = rcbDiagnosis7.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_8", OracleType.VarChar, 10).Value = rcbDiagnosis8.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_9", OracleType.VarChar, 10).Value = rcbDiagnosis9.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_10", OracleType.VarChar, 10).Value = rcbDiagnosis10.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_11", OracleType.VarChar, 10).Value = rcbDiagnosis11.SelectedValue
            'cmd.Parameters.Add("P_DX_CODE_12", OracleType.VarChar, 10).Value = rcbDiagnosis12.SelectedValue

            'ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 500)
            'ErrMsg.Direction = ParameterDirection.Output
            'cmd.Parameters.Add(ErrMsg)
            'cmd.ExecuteNonQuery()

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
            lblError.Text = ex.Message.ToString + "Problem in Saving Diagnosis Codes. Please contact Administrator"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        If ErrMsg.Value = "SUCCESS" Then
            '' GetDxCodes()
            ''  rwBillingCodes.VisibleOnPageLoad = False
            rtbBCCorrectedNotes.Text = ""
            rtbClaimNotes.Text = ""
            rtbPayerControlnum.Text = ""
            rtbThisClaimNotes.Text = ""
            cbBCCorrected.Checked = False
            Dim params As String() = {"BIllRefresh"}
            Page.GetType().InvokeMember("RefreshGrid", Reflection.BindingFlags.InvokeMethod, Nothing, Me.Page, params)
        End If
    End Sub
End Class
