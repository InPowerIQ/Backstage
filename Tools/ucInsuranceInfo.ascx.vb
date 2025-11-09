
''==========================================================================================
'' Purpose :  To Show Insurance details grid,CarrierInfo,Policy Info,Subscriber Info
''
'' Assign the values to following Parameters
''      
''      hfSelectedGrpID - Assign GroupID
''      hfAddInsurance  - Assign Add Insurance option or not
''      hfStudentid      - Assign Student id
''      hfClaimSource    - Assign Source ADS,PM,COUNSEL,EXTERNAL,EMR

'' Following UserControl are used in this page
'''' ucSearchInsuranceCarrier

''================================================================================================
'' Modification History
''-------------------------------------------------------------------------------------------------
''  Who                 When                    What
''-------------------------------------------------------------------------------------------------
'' Vigneshwari,       16-Mar-2015                 Initial
''
'' Vigneshwari        08-Sep-2015                 Add,Delete Insurance attachment
''
'' Vigneshwari        18-Sep-2015                 Added new parameters when delete Student insurance
''
'' Prasanna           23-Sep-2015                 Changed Cancel command from Delete Command.
'' 
'' Jeyashree          24-Sep-2015                 Added Close Action  
''
'' Vigneshwari        24-Sep-2015                 Added StuReltoIns Self Default set Subscriber details
''
'' Vigneshwari        25-Sep-2015                 Added Billing options
''
'' Vigneshwari        02-Oct-2015                 Change Entity PMModel to InsuranceInfoModel
''
'' Prasanna           22-Oct-2015                 Object Reference error fixed while selecting insurance record.
''
'' Vigneshwari        02-Nov-2015                IF billing method None save in student_insurance_info table,not allow to edit 
''                                                insurance carrier details Bill_thorugh_amd_flag = 'N'
'' Vigneshwari        13-Nov-2015                 Added deleted option Yes or No,Change the Error messages to alert
''
'' Vigneshwari        10-Dec-2015                 Added new Column External Car ID  
''
'' Vigneshwari        12-Dec-2015                 Change Parameter value "" to DBNULL.value for PTY_ID IN UpdateInsuranceCard
''
'' Vigneshwari        08-Feb-2016                 Show Carrier information from  pm_insurance_carriers or insurance_carriers table
''                                                Added link button Carrier Info Displayed to Client
''
'' Jaiyanthi          09-Mar-2016                 Changed Caption as SSN instead of ID for PRIMARY_SSSN_ID Column.
''
'' Jeyashreee         05-May-2016                 To restrict numbers in state, city textbox and alphabet in zip textbox  
''
'' Jaiyanthi          14-Jul-2016                 Exposed Gender in Subscriber Info.
''
'' Jaiyanthi          12-Sep-2016                 Exposed Softcare Mapped Carrier and Local Carrier in Carrier Info.
''
'' Prem               12-Sep-2016                 Flag Add Recongized by carrier.
''
'' Balkis             12-Oct-2016                 Added imgInsInfoEDIReport_Click - To Show EDI Rejected Reasons Report.
''                                                Expose VOI History.
''
'' P.Nandhini,        18-Apr-2018                 Made changes to show self pay reason dropdown, if the billing method is 'SELFPAY'.
'' Balkis
''
'' Santhi             28-Jun-2018                 Added code for sending email while getting error in student updation.  
''
'' Meenakshi          29-Jun-2018                Changed subscriber and Insurance carrier state textbox to radcombobox  and added notes
''
'' Karthik            13-Aug-2018                Fixed issue with button click if no records in insurance grid.
''
'' Malathy            30-Oct-2018                Insurance front and back card attchment size changed from 4MB to 300KB
''
'' Rubina A           12-Sep-2019                Changed error message in EDSUpdatePayerID_Updated() on stu_id updation.
''
'' Rubina A           16-Sep-2019                To set combobox(rcbEditPrimState, rcbState) value as empty when the item is not found.  
''
'' Balabhuvana        12-Nov-2019                To add the chkSendOnsetDate checkbox for Initial Injury Date.
''
'' Balabhuvana      25-Nov-2019                  To add the chkInsSendOnsetDate checkbox while adding insurance.
''
'' K. Jusmitha      31-Mar-2020                  To check additional conditions before setting a value for dropdown.
''
'' Anusha S         02-Apr-2020                 Changed OracleOutputParameter datatype from Varchar to Char for Cloud migration and Ctrl KD 
''
'' Deepika G        24-Apr-2020                 Changed the value of P_SENDER from "noreply@YourDomain.com" to "no-reply@YourDomain.com"
''
'' Divyaeswari R    17-Feb-2021                 EDI_271 report Calling path via ReportsWS webservice.
''--------------------------------------------------------------------------------------------------

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO

Partial Class Tools_ucInsuranceInfo
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim con, conBillThroughAMD, conAttach As New OracleConnection
    Dim cmd, cmdBillThroughAMD, cmdAttach As OracleCommand
    Dim l_BillThroughAmd As String
    Dim file_name As String
    Dim desc As String
    Dim attTypeId As String
    Dim Report_file_name, ErrMsg, stuInsInfoId, l_errMsg As OracleParameter
    Dim StudentName, InsInfoId, IndexChanged As String
    Dim l_BillingMethod As String = ""
    Dim ReportsWSObj As New ReportsWS.wsTelerikReport
    Dim wsBackstage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        EDSUpdatePayerID.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "InsuranceInfoModel")
        EDSInsurancedetails.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "InsuranceInfoModel")
        sdsImgDetails.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsReasonCodes.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsInsState.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsInsCarrierState.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsPMSystem.asmx"))

        If hfShowExternal.Value = "Yes" Then
            rgInsurance.MasterTableView.GetColumn("STU_INS_INFO_ID").Display = True
        Else
            rgInsurance.MasterTableView.GetColumn("STU_INS_INFO_ID").Display = False
        End If


        ''To find bill_through_amd_flag 
        If hfSelectedGrpID.Value <> "" Then

            Try
                conBillThroughAMD = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))



                Dim BillThroughAMD As String = "  SELECT " &
                                                     "  BILL_THROUGH_AMD_FLAG " &
                                               " FROM " &
                                                      " group_amd_billing_info " &
                                                " WHERE GRP_ID = " & hfSelectedGrpID.Value
                '                                       

                conBillThroughAMD.Open()
                cmdBillThroughAMD = New OracleCommand(BillThroughAMD, conBillThroughAMD)

                l_BillThroughAmd = cmdBillThroughAMD.ExecuteScalar()

            Catch ex As Exception
                lblError.Text = "Problem in getting Bill through Flag"

            Finally
                cmdBillThroughAMD.Dispose()
                conBillThroughAMD.Close()
            End Try

        End If

        If l_BillThroughAmd = "Y" Then
            TryCast(ucInsuranceCarrier.FindControl("hfBillThroughAMD"), HiddenField).Value = "Y"
        End If
        If l_BillThroughAmd = "N" Then
            TryCast(ucInsuranceCarrier.FindControl("hfBillThroughAMD"), HiddenField).Value = "N"
        End If


        hfStuInsInfoID.Value = ""

        lblError.Text = ""


        '' Added by Vigneshwari on 25-Sep-2015 - based on claim source show billing options

        If hfClaimSource.Value = "EXTERNAL" Or hfClaimSource.Value = "PM" Or hfClaimSource.Value = "EMR" Then
            tdAthletic.Style.Add("display", "none")
            tdAthleticOption.Style.Add("display", "none")
            fsADS.Style.Add("display", "none")
            tdCoun.Style.Add("display", "none")
            tdCounOption.Style.Add("display", "none")
            fsCounsel.Style.Add("display", "none")
            tdPM.Style.Add("display", "inline")
            tdPMOption.Style.Add("display", "inline")
            fsPM.Style.Add("display", "inline")

        ElseIf hfClaimSource.Value = "ADS" Then
            tdAthletic.Style.Add("display", "inline")
            tdAthleticOption.Style.Add("display", "inline")
            fsADS.Style.Add("display", "inline")
            tdCoun.Style.Add("display", "none")
            tdCounOption.Style.Add("display", "none")
            fsCounsel.Style.Add("display", "none")
            tdPM.Style.Add("display", "none")
            tdPMOption.Style.Add("display", "none")
            fsPM.Style.Add("display", "none")

        ElseIf hfClaimSource.Value = "COUNSEL" Then
            tdAthletic.Style.Add("display", "none")
            tdAthleticOption.Style.Add("display", "none")
            fsADS.Style.Add("display", "none")
            tdCoun.Style.Add("display", "inline")
            tdCounOption.Style.Add("display", "inline")
            fsCounsel.Style.Add("display", "inline")
            tdPM.Style.Add("display", "none")
            tdPMOption.Style.Add("display", "none")
            fsPM.Style.Add("display", "none")
        Else
            tdAthletic.Style.Add("display", "inline")
            tdAthleticOption.Style.Add("display", "inline")
            fsADS.Style.Add("display", "inline")
            tdCoun.Style.Add("display", "inline")
            tdCounOption.Style.Add("display", "inline")
            fsCounsel.Style.Add("display", "inline")
            tdPM.Style.Add("display", "inline")
            tdPMOption.Style.Add("display", "inline")
            fsPM.Style.Add("display", "inline")
        End If

        If rcbBillPM.SelectedValue = "SELFPAY" Then
            tdPMReason.Style.Add("display", "")
            tdPMSelfpayReason.Style.Add("display", "")
        Else
            tdPMReason.Style.Add("display", "none")
            tdPMSelfpayReason.Style.Add("display", "none")
        End If

        If rcbBillADS.SelectedValue = "SELFPAY" Then
            tdAthleteReason.Style.Add("display", "")
            tdAthSelfpayReason.Style.Add("display", "")
        Else
            tdAthleteReason.Style.Add("display", "none")
            tdAthSelfpayReason.Style.Add("display", "none")
        End If

        If rcbBillCOUNSEL.SelectedValue = "SELFPAY" Then
            tdCounselSelfPay.Style.Add("display", "")
            tdCounselSelfPayRea.Style.Add("display", "")
        Else
            tdCounselSelfPay.Style.Add("display", "none")
            tdCounselSelfPayRea.Style.Add("display", "none")
        End If

        GetEnabledAMDBilling()

    End Sub

    ''To check billing method

    Private Sub GetEnabledAMDBilling()

        If hfSelectedGrpID.Value <> "" Then
            '   Getting port_user_id from given username
            Try

                con = New OracleConnection(l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db")))

                '   Opening the connections
                Dim sQuery As String
                sQuery = "SELECT ads_pkg.amd_billing_enabled(" & hfSelectedGrpID.Value & ") FROM dual "
                con.Open()
                cmd = New OracleCommand(sQuery, con)

                l_BillingMethod = cmd.ExecuteScalar()

                cmd.Dispose()
                con.Close()
            Catch ex As Exception
                lblError.Text = "Problem in getting AMD Billing record. Please contact Administrator."
            Finally
                '   Closing the connection if connection state is open
                If CBool(con.State) Then
                    cmd.Dispose()
                    con.Close()
                End If
            End Try

        End If
    End Sub


    Protected Sub EDSInsurancedetails_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles EDSInsurancedetails.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.STU_ID=" & If(hfStudentid.Value = "", "0", hfStudentid.Value)
    End Sub

    Protected Sub rgInsurance_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInsurance.ItemCommand


        If e.CommandName = "InitInsert" Then
            rdfUpdatePayer.IsItemInserted = True
            hfPMInsCarID.Value = ""
            hfInsCarID.Value = ""
            hfAmdExtLookupID.Value = ""
            hfStuInsInfoID.Value = ""
            rdfUpdatePayer.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgInsurance.ClientSettings.Selecting.AllowRowSelect = False
            rgInsurance.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgInsurance.ClientSettings.Selecting.AllowRowSelect = True
            rgInsurance.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "RowClick" Then

            hfStudentName.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PRIMARY_INSURED_FIRST_NAME") + " " + e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PRIMARY_INSURED_NAME")
            hfStuInsInfoID.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("STU_INS_INFO_ID").ToString

            rdfUpdatePayer.IsItemInserted = False
            rdfUpdatePayer.Rebind()

        End If

        If e.CommandName = "Delete" Then
            InsInfoId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("STU_INS_INFO_ID").ToString
            ''Delete attachment
            Delete("DELETE", "", "", "", "", "", "", "", "", "", "", "", "", InsInfoId, "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "")
            hfStuInsInfoID.Value = ""
        End If

    End Sub

    Protected Sub rgInsurance_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInsurance.ItemDataBound

        Dim cmdItem As GridCommandItem = DirectCast(rgInsurance.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)

        ''Visible false AddNewRecord button based on hfAddInsurance Value

        If hfAddInsurance.Value <> "Yes" Then
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
            lnkinsBtn.OnClientClick = "return false"
            lnkinsBtn.Text = "Insurance Details"
        Else
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = True
        End If

        If hfAddInsurance.Value = "Yes" Then

            rgInsurance.MasterTableView.GetColumn("PAYER_ID").Visible = False
        Else

            rgInsurance.MasterTableView.GetColumn("PAYER_ID").Visible = True
        End If


        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)


            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                lnkinsBtn.Text = "Edit Insurance Details"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted = True And e.Item.IsInEditMode Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                lnkinsBtn.Text = "Add Insurance Details"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(e.Item.FindControl("lnkFrontImg"), LinkButton).Visible = False
                DirectCast(e.Item.FindControl("lnkBackImg"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgInsurance.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("EditCommandColumn").FindControl("CancelButton"), ImageButton).Visible = False
            End If

            If rgInsurance.MasterTableView.IsItemInserted Then

                imgEdit.Visible = False
            End If

            If rgInsurance.EditIndexes.Count > 0 Or rgInsurance.MasterTableView.IsItemInserted Then


                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteColumn").Controls(0), ImageButton).Visible = False
                End If


            End If


            If Not e.Item.IsInEditMode Then
                GetAttachOfStuInsInfo(rgInsurance.MasterTableView.DataKeyValues(e.Item.ItemIndex)("STU_INS_INFO_ID"), DirectCast(e.Item.FindControl("lnkFrontImg"), LinkButton), DirectCast(e.Item.FindControl("lnkBackImg"), LinkButton))
            End If

        End If
    End Sub

    Protected Sub rgInsurance_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgInsurance.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgInsurance_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgInsurance.ItemInserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgInsurance_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgInsurance.ItemUpdated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgInsurance_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgInsurance.PreRender
        Dim cmdItem As GridCommandItem = DirectCast(rgInsurance.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)

        ''Visible false AddNewRecord button when no student selected

        If hfStudentid.Value = "" Then
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
            lnkinsBtn.OnClientClick = "return false"
            lnkinsBtn.Text = "Insurance Details"
        End If

        ''Default select first item in rgInsurance
        If hfStuInsInfoID.Value <> "" Then
            rgInsurance.MasterTableView.FindItemByKeyValue("STU_INS_INFO_ID", Convert.ToInt32(hfStuInsInfoID.Value)).Selected = True
            rgInsurance.MasterTableView.FindItemByKeyValue("STU_INS_INFO_ID", Convert.ToInt32(hfStuInsInfoID.Value)).FireCommandEvent("RowClick", "")

        Else

            If rgInsurance.Items.Count > 0 And rgInsurance.EditIndexes.Count = 0 And Not rgInsurance.MasterTableView.IsItemInserted And rgInsurance.SelectedIndexes.Count = 0 Then
                rgInsurance.Items(0).Selected = True
                rgInsurance.SelectedIndexes.Add(0)
                rgInsurance.Items(0).FireCommandEvent("RowClick", "")
            End If

        End If


        If rgInsurance.EditIndexes.Count > 0 Then
            rgInsurance.EditItems(0).Selected = True
            rgInsurance.EditItems(0).FireCommandEvent("RowClick", "")
        End If

        If rgInsurance.EditIndexes.Count = 1 Or rgInsurance.MasterTableView.IsItemInserted Then
            rgInsurance.ClientSettings.Selecting.AllowRowSelect = False
            rgInsurance.ClientSettings.EnablePostBackOnRowClick = False
        End If

    End Sub

    Protected Sub rdfUpdatePayer_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfUpdatePayer.ItemCommand

        ''When cancel raddataform 
        If e.CommandName = "Cancel" Then
            rgInsurance.MasterTableView.IsItemInserted = False
            rgInsurance.Rebind()
        End If

        If e.CommandName = "Edit" Then
            If TypeOf e.DataFormItem Is RadDataFormEditableItem Then
                Dim insertitem As RadDataFormEditableItem = DirectCast(e.DataFormItem, RadDataFormEditableItem)
                Dim rauInsFrontImage As RadAsyncUpload = TryCast(e.DataFormItem.FindControl("rauInsFrontImage"), RadAsyncUpload)
                Dim rauInsBackImage As RadAsyncUpload = TryCast(e.DataFormItem.FindControl("rauInsBackImage"), RadAsyncUpload)

                If rgInsurance.MasterTableView.GetSelectedItems(0).FindControl("lnkFrontImg").Visible = True Then
                    rauInsFrontImage.Localization.Select = "Change Image"
                End If

                If rgInsurance.MasterTableView.GetSelectedItems(0).FindControl("lnkBackImg").Visible = True Then
                    rauInsBackImage.Localization.Select = "Change Image"
                End If

            End If
        End If


        If e.CommandName = "PerformInsert" Then
            If TypeOf e.DataFormItem Is RadDataFormInsertItem Then
                Dim insertitem As RadDataFormInsertItem = DirectCast(e.DataFormItem, RadDataFormInsertItem)
                Dim rauInsFrontImage As RadAsyncUpload = TryCast(e.DataFormItem.FindControl("rauInsFrontImage"), RadAsyncUpload)
                Dim rauInsBackImage As RadAsyncUpload = TryCast(e.DataFormItem.FindControl("rauInsBackImage"), RadAsyncUpload)
                Dim hfFrontImgType As HiddenField = TryCast(e.DataFormItem.FindControl("hfFrontImgType"), HiddenField)
                Dim hfBackImgType As HiddenField = TryCast(e.DataFormItem.FindControl("hfBackImgType"), HiddenField)
                Dim hfFrontAttID As HiddenField = TryCast(e.DataFormItem.FindControl("hfFrontAttID"), HiddenField)
                Dim tdBackAsync As HtmlTableCell = TryCast(e.DataFormItem.FindControl("tdBackAsync"), HtmlTableCell)
                Dim tdImgBack As HtmlTableCell = TryCast(e.DataFormItem.FindControl("tdImgBack"), HtmlTableCell)
                Dim tdFrontAsync As HtmlTableCell = TryCast(e.DataFormItem.FindControl("tdFrontAsync"), HtmlTableCell)
                Dim hfBackAttID As HiddenField = TryCast(e.DataFormItem.FindControl("hfBackAttID"), HiddenField)
                Dim tdImgFront As HtmlTableCell = TryCast(e.DataFormItem.FindControl("tdImgFront"), HtmlTableCell)
                Dim rtbInsFrontDesc As RadTextBox = TryCast(e.DataFormItem.FindControl("rtbInsFrontDesc"), RadTextBox)
                Dim rtbInsBackDesc As RadTextBox = TryCast(e.DataFormItem.FindControl("rtbInsBackDesc"), RadTextBox)

                '' save Insurance Front image

                If hfFrontImgType.Value <> "" Then
                    Attachments(hfFrontAttID.Value)
                    attTypeId = getAttTypeId("INS_FRONT")
                    hfFrontImage.Value = "Y"
                    hfUploadCount.Value = "Y"          '' based on upload count when save student insurance set Insurance Card Flag Y/N
                    hfFrontAttachID.Value = attTypeId
                    hfFrontFile.Value = file_name
                    hfFrontDesc.Value = rtbInsFrontDesc.Text
                    tdFrontAsync.Style.Add("display", "")
                    tdImgFront.Style.Add("display", "none")
                Else

                    If rauInsFrontImage.UploadedFiles.Count > 0 Then
                        attTypeId = getAttTypeId("INS_FRONT")
                        hfFrontAttachID.Value = attTypeId
                        'Save insurance card Front and back image
                        hfUploadCount.Value = "Y"
                        hfFrontImage.Value = "Y"
                        saveInsurnaceImage(rauInsFrontImage.UploadedFiles.Item(0).FileName, rauInsFrontImage.UploadedFiles.Item(0), attTypeId, "INS_FRONT", "INSERT")
                        hfFrontFile.Value = file_name
                        hfFrontDesc.Value = desc
                    Else

                        hfUploadCount.Value = "N"
                        hfFrontImage.Value = "N"

                    End If

                End If

                '' save Insurance Back Image
                If hfBackImgType.Value <> "" Then
                    Attachments(hfBackAttID.Value)
                    attTypeId = getAttTypeId("INS_BACK")
                    hfBackAttachID.Value = attTypeId
                    hfBackImage.Value = "Y"
                    hfBackFile.Value = file_name
                    hfBackDesc.Value = rtbInsBackDesc.Text
                    hfUploadCount.Value = "Y"
                    tdBackAsync.Style.Add("display", "")
                    tdImgBack.Style.Add("display", "none")
                Else
                    If rauInsBackImage.UploadedFiles.Count > 0 Then
                        hfUploadCount.Value = "Y"
                        attTypeId = getAttTypeId("INS_BACK")
                        hfBackAttachID.Value = attTypeId
                        hfBackImage.Value = "Y"

                        'Save insurance card Front and back image
                        saveInsurnaceImage(rauInsBackImage.UploadedFiles.Item(0).FileName, rauInsBackImage.UploadedFiles.Item(0), attTypeId, "INS_BACK", "INSERT")
                        hfBackFile.Value = file_name
                        hfBackDesc.Value = desc

                    Else
                        hfBackImage.Value = "N"
                        hfUploadCount.Value = "N"

                    End If
                End If
            End If
        End If

        If e.CommandName = "Update" Then
            If TypeOf e.DataFormItem Is RadDataFormEditableItem Then
                Dim insertitem As RadDataFormEditableItem = DirectCast(e.DataFormItem, RadDataFormEditableItem)
                Dim rauInsFrontImage As RadAsyncUpload = TryCast(e.DataFormItem.FindControl("rauInsFrontImage"), RadAsyncUpload)
                Dim rauInsBackImage As RadAsyncUpload = TryCast(e.DataFormItem.FindControl("rauInsBackImage"), RadAsyncUpload)
                Dim hfFrontImgType As HiddenField = TryCast(e.DataFormItem.FindControl("hfFrontImgType"), HiddenField)
                Dim hfBackImgType As HiddenField = TryCast(e.DataFormItem.FindControl("hfBackImgType"), HiddenField)
                Dim hfFrontAttID As HiddenField = TryCast(e.DataFormItem.FindControl("hfFrontAttID"), HiddenField)
                Dim tdBackAsync As HtmlTableCell = TryCast(e.DataFormItem.FindControl("tdBackAsync"), HtmlTableCell)
                Dim tdImgBack As HtmlTableCell = TryCast(e.DataFormItem.FindControl("tdImgBack"), HtmlTableCell)
                Dim tdFrontAsync As HtmlTableCell = TryCast(e.DataFormItem.FindControl("tdFrontAsync"), HtmlTableCell)
                Dim hfBackAttID As HiddenField = TryCast(e.DataFormItem.FindControl("hfBackAttID"), HiddenField)
                Dim tdImgFront As HtmlTableCell = TryCast(e.DataFormItem.FindControl("tdImgFront"), HtmlTableCell)
                Dim rtbInsFrontDesc As RadTextBox = TryCast(e.DataFormItem.FindControl("rtbInsFrontDesc"), RadTextBox)
                Dim rtbInsBackDesc As RadTextBox = TryCast(e.DataFormItem.FindControl("rtbInsBackDesc"), RadTextBox)
                Dim rcbdelete As RadComboBox = TryCast(e.DataFormItem.FindControl("rcbDelete"), RadComboBox)

                '' Attach Insurance front image
                ''  select lookup image
                If hfFrontImgType.Value <> "" Then
                    Attachments(hfFrontAttID.Value)
                    attTypeId = getAttTypeId("INS_FRONT")
                    hfFrontImage.Value = "Y"
                    hfFrontAttachID.Value = attTypeId
                    hfFrontFile.Value = file_name
                    hfFrontDesc.Value = rtbInsFrontDesc.Text
                    tdFrontAsync.Style.Add("display", "")
                    tdImgFront.Style.Add("display", "none")
                Else

                    If rauInsFrontImage.UploadedFiles.Count > 0 Then
                        attTypeId = getAttTypeId("INS_FRONT")
                        hfFrontAttachID.Value = attTypeId
                        hfFrontImage.Value = "Y"
                        hfUploadCount.Value = "Y"
                        saveInsurnaceImage(rauInsFrontImage.UploadedFiles.Item(0).FileName, rauInsFrontImage.UploadedFiles.Item(0), attTypeId, "INS_FRONT", "UPDATE")
                        hfFrontFile.Value = file_name
                        hfFrontDesc.Value = desc
                    Else
                        hfFrontImage.Value = "N"
                        hfUploadCount.Value = "N"
                    End If
                End If


                ''Attach InsuranceBack Image

                If hfBackImgType.Value <> "" Then
                    Attachments(hfBackAttID.Value)
                    attTypeId = getAttTypeId("INS_BACK")
                    hfBackAttachID.Value = attTypeId
                    hfBackImage.Value = "Y"
                    hfBackFile.Value = file_name
                    hfBackDesc.Value = rtbInsBackDesc.Text
                    tdBackAsync.Style.Add("display", "")
                    tdImgBack.Style.Add("display", "none")
                Else

                    If rauInsBackImage.UploadedFiles.Count > 0 Then
                        hfUploadCount.Value = "Y"
                        attTypeId = getAttTypeId("INS_BACK")
                        hfBackAttachID.Value = attTypeId
                        hfBackImage.Value = "Y"
                        'Save insurance card  back image
                        saveInsurnaceImage(rauInsBackImage.UploadedFiles.Item(0).FileName, rauInsBackImage.UploadedFiles.Item(0), attTypeId, "INS_BACK", "UPDATE")
                        hfBackFile.Value = file_name
                        hfBackDesc.Value = desc
                    Else

                        hfUploadCount.Value = "N"
                        hfBackImage.Value = "N"

                    End If
                End If
            End If
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Then
            rgInsurance.Rebind()

        End If

        If e.CommandName = "PerformInsert" Then
            EDSUpdatePayerID.InsertParameters("COUNSELING_CARRIER_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("chkInsCounsCarrier"), CheckBox).Checked, "Y", "N")
            EDSUpdatePayerID.InsertParameters("PRE_AUTH_REQ_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("chkInsAuth"), CheckBox).Checked, "Y", "N")
            EDSUpdatePayerID.InsertParameters("REFERRAL_REQ_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("chkInsReff"), CheckBox).Checked, "Y", "N")
            EDSUpdatePayerID.InsertParameters("ONSET_DATE_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("chkInsSendOnsetDate"), CheckBox).Checked, "Y", "N")
        End If

        If e.CommandName = "Update" Then

            EDSUpdatePayerID.UpdateParameters("COUNSELING_CARRIER_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("chkEditCounsCarrier"), CheckBox).Checked, "Y", "N")
            EDSUpdatePayerID.UpdateParameters("PRE_AUTH_REQ_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("chkAuth"), CheckBox).Checked, "Y", "N")
            EDSUpdatePayerID.UpdateParameters("REFERRAL_REQ_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("chkReff"), CheckBox).Checked, "Y", "N")
            EDSUpdatePayerID.UpdateParameters("ONSET_DATE_FLAG").DefaultValue = IIf(TryCast(e.DataFormItem.FindControl("chkSendOnsetDate"), CheckBox).Checked, "Y", "N")
            If (TryCast(e.DataFormItem.FindControl("rcbDelete"), RadComboBox)).SelectedValue = "Y" Then
                EDSUpdatePayerID.UpdateParameters("DELETE_FLAG").DefaultValue = "Y"
            Else

                EDSUpdatePayerID.UpdateParameters("DELETE_FLAG").DefaultValue = "N"

            End If
        End If
        If e.CommandName = "Delete" Then

            Dim DataformItem As RadDataFormDataItem = DirectCast(e.DataFormItem, RadDataFormDataItem)
            InsInfoId = DataformItem.GetDataKeyValue("STU_INS_INFO_ID")
            ''Delete Attachment 


            Delete("DELETE", "", "", "", "", "", "", "", "", "", "", "", "", InsInfoId, "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "")
            rgInsurance.Rebind()
            hfStuInsInfoID.Value = ""


        End If
    End Sub

    Protected Sub rdfUpdatePayer_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfUpdatePayer.ItemCreated

        ''Visible false PayerID column 
        If hfAddInsurance.Value = "Yes" Then

            If TypeOf e.Item Is RadDataFormEmptyDataItem Then
                Dim emptyitem As RadDataFormEmptyDataItem = DirectCast(e.Item, RadDataFormEmptyDataItem)
                TryCast(emptyitem.FindControl("tdEmpytyPayer"), HtmlTableCell).Visible = False
                TryCast(emptyitem.FindControl("tdEmptyPayerID"), HtmlTableCell).Visible = False


            End If
            If TypeOf e.Item Is RadDataFormInsertItem Then
                Dim insertitem As RadDataFormInsertItem = DirectCast(e.Item, RadDataFormInsertItem)
                Dim rauInsFrontImage As RadAsyncUpload = TryCast(e.Item.FindControl("rauInsFrontImage"), RadAsyncUpload)
                Dim rauInsBackImage As RadAsyncUpload = TryCast(e.Item.FindControl("rauInsBackImage"), RadAsyncUpload)

                TryCast(insertitem.FindControl("tdInsPayerID"), HtmlTableCell).Visible = False
                TryCast(insertitem.FindControl("tdInsPayer"), HtmlTableCell).Visible = False


                TryCast(insertitem.FindControl("rtbInsInsurance"), RadTextBox).Focus()

            End If


            If TypeOf e.Item Is RadDataFormInsertItem AndAlso e.Item.IsInEditMode Then
                Dim edititem As RadDataFormInsertItem = DirectCast(e.Item, RadDataFormInsertItem)

                If l_BillThroughAmd = "N" Then
                    TryCast(edititem.FindControl("lblEditCarAddress1"), Label).Text = ""
                    TryCast(edititem.FindControl("rfvEditCarAddress1"), RequiredFieldValidator).Enabled = False
                    TryCast(edititem.FindControl("lblReqInsCity"), Label).Text = ""
                    TryCast(edititem.FindControl("rfvInsCity"), RequiredFieldValidator).Enabled = False
                    TryCast(edititem.FindControl("lblReqInsZip"), Label).Text = ""
                    TryCast(edititem.FindControl("rfvInsZip"), RequiredFieldValidator).Enabled = False
                    TryCast(edititem.FindControl("rfvInsState"), RequiredFieldValidator).Enabled = False
                    TryCast(edititem.FindControl("lblInsCarState"), Label).Text = ""
                Else
                    TryCast(edititem.FindControl("lblEditCarAddress1"), Label).Text = "*"
                    TryCast(edititem.FindControl("rfvEditCarAddress1"), RequiredFieldValidator).Enabled = True
                    TryCast(edititem.FindControl("lblReqInsCity"), Label).Text = "*"
                    TryCast(edititem.FindControl("rfvInsCity"), RequiredFieldValidator).Enabled = True
                    TryCast(edititem.FindControl("lblReqInsZip"), Label).Text = "*"
                    TryCast(edititem.FindControl("rfvInsZip"), RequiredFieldValidator).Enabled = True
                    TryCast(edititem.FindControl("rfvInsState"), RequiredFieldValidator).Enabled = True
                    TryCast(edititem.FindControl("lblInsCarState"), Label).Text = "*"

                End If
                If l_BillingMethod = "FALSE" Then
                    TryCast(rdfUpdatePayer.InsertItem.FindControl("imgSearchRecord"), ImageButton).Visible = False
                    TryCast(rdfUpdatePayer.InsertItem.FindControl("rtbInsInsurance"), RadTextBox).Enabled = True
                    TryCast(rdfUpdatePayer.InsertItem.FindControl("rtbInsAddress1"), RadTextBox).Enabled = True
                    TryCast(rdfUpdatePayer.InsertItem.FindControl("rtbInsAddress2"), RadTextBox).Enabled = True
                    TryCast(rdfUpdatePayer.InsertItem.FindControl("rtbInsCity"), RadTextBox).Enabled = True
                    TryCast(rdfUpdatePayer.InsertItem.FindControl("rcbInsState"), RadComboBox).Enabled = True
                    TryCast(rdfUpdatePayer.InsertItem.FindControl("rtbInsZip"), RadTextBox).Enabled = True

                    TryCast(rdfUpdatePayer.InsertItem.FindControl("rfvInsurancecarrier"), RequiredFieldValidator).Enabled = True

                    TryCast(rdfUpdatePayer.InsertItem.FindControl("lblEditCarAddress1"), Label).Text = "*"
                    TryCast(rdfUpdatePayer.InsertItem.FindControl("lblReqInsCity"), Label).Text = "*"
                    TryCast(rdfUpdatePayer.InsertItem.FindControl("lblInsCarState"), Label).Text = "*"
                    TryCast(rdfUpdatePayer.InsertItem.FindControl("lblReqInsZip"), Label).Text = "*"

                    TryCast(rdfUpdatePayer.InsertItem.FindControl("rfvEditCarAddress1"), RequiredFieldValidator).Enabled = True
                    TryCast(rdfUpdatePayer.InsertItem.FindControl("rfvInsCity"), RequiredFieldValidator).Enabled = True
                    TryCast(rdfUpdatePayer.InsertItem.FindControl("rfvInsState"), RequiredFieldValidator).Enabled = True
                    TryCast(rdfUpdatePayer.InsertItem.FindControl("rfvInsZip"), RequiredFieldValidator).Enabled = True


                End If

            Else

            End If
        End If
    End Sub

    Protected Sub rdfUpdatePayer_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfUpdatePayer.ItemDataBound

        ''Visible false PayerID column in CallFire and Claims Inbox
        If hfAddInsurance.Value = "Yes" Then

            If TypeOf e.Item Is RadDataFormEditableItem AndAlso e.Item.IsInEditMode Then
                Dim edititem As RadDataFormEditableItem = DirectCast(e.Item, RadDataFormEditableItem)
                TryCast(edititem.FindControl("tdEditpayerid"), HtmlTableCell).Visible = False
                TryCast(edititem.FindControl("tdEditPayer"), HtmlTableCell).Visible = False
            End If

        End If
        If hfAddInsurance.Value = "Yes" Then
            If TypeOf e.Item Is RadDataFormEmptyItem AndAlso e.Item.IsInEditMode Then
                Dim insertitem As RadDataFormEmptyItem = DirectCast(e.Item, RadDataFormEmptyItem)
                TryCast(insertitem.FindControl("tdEmpytyPayer"), HtmlTableCell).Visible = False
                TryCast(insertitem.FindControl("tdEmptyPayerID"), HtmlTableCell).Visible = False
            End If

        End If


        ''set focus 
        If hfAddInsurance.Value = "Yes" Then
            If TypeOf e.Item Is RadDataFormDataItem Then

                If TypeOf e.Item Is RadDataFormEditableItem AndAlso e.Item.IsInEditMode And Not rdfUpdatePayer.IsItemInserted Then
                    Dim edititem As RadDataFormEditableItem = DirectCast(e.Item, RadDataFormEditableItem)
                    Dim rtbInsInsurance As RadTextBox = TryCast(edititem.FindControl("rtbEmployer"), RadTextBox)
                    rtbInsInsurance.Focus()

                End If
            End If
        Else
            If TypeOf e.Item Is RadDataFormDataItem Then

                If TypeOf e.Item Is RadDataFormEditableItem AndAlso e.Item.IsInEditMode And Not rdfUpdatePayer.IsItemInserted Then
                    Dim edititem As RadDataFormEditableItem = DirectCast(e.Item, RadDataFormEditableItem)
                    Dim rtbPayerID As RadTextBox = TryCast(edititem.FindControl("rtbPayerID"), RadTextBox)
                    rtbPayerID.Focus()

                End If
            End If
        End If



        If TypeOf e.Item Is RadDataFormEditableItem AndAlso e.Item.IsInEditMode Then
            Dim edititem As RadDataFormEditableItem = DirectCast(e.Item, RadDataFormEditableItem)



            If TryCast(edititem.FindControl("rcbDelete"), RadComboBox).SelectedValue = "Y" Then
                TryCast(edititem.FindControl("rcbDelete"), RadComboBox).Enabled = False
            Else
                TryCast(edititem.FindControl("rcbDelete"), RadComboBox).Enabled = True
            End If

            If TryCast(edititem.FindControl("rcbEditRel"), RadComboBox).SelectedValue = "SELF" Then
                TryCast(edititem.FindControl("rtbEditInsFirstName"), RadTextBox).Enabled = False
                TryCast(edititem.FindControl("rtbEditLastName"), RadTextBox).Enabled = False
                TryCast(edititem.FindControl("rtbEditssn"), RadTextBox).Enabled = False
                TryCast(edititem.FindControl("rtbEditAdd1"), RadTextBox).Enabled = False
                TryCast(edititem.FindControl("rcbEditGender"), RadComboBox).Enabled = False
                TryCast(edititem.FindControl("rtbEditAdd2"), RadTextBox).Enabled = False
                TryCast(edititem.FindControl("rdpEditPrimaryDOB"), RadDatePicker).Enabled = False
                TryCast(edititem.FindControl("rtbEditPrimCity"), RadTextBox).Enabled = False
                TryCast(edititem.FindControl("rcbEditPrimState"), RadComboBox).Enabled = False
                TryCast(edititem.FindControl("rtbEditZip"), RadTextBox).Enabled = False

            End If

            ' Added By meenakshi for setting combobox value on 06-july-2018 - Begin
            If e.Item.IsInEditMode AndAlso e.Item.OwnerDataForm.IsItemInserted = False Then
                Dim rdfitem As RadDataFormDataItem = TryCast(e.Item, RadDataFormItem)
                If Not DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).PRIMARY_STATE Is Nothing Then
                    Dim rcbPrimState As RadComboBox = TryCast(rdfitem.FindControl("rcbEditPrimState"), RadComboBox)
                    If Not rcbPrimState.FindItemByText(DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).PRIMARY_STATE) Is Nothing Then
                        rcbPrimState.SelectedValue = DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).PRIMARY_STATE
                        rcbPrimState.Text = DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).PRIMARY_STATE
                    Else
                        rcbPrimState.SelectedValue = ""
                        rcbPrimState.Text = ""
                    End If

                End If

                '' Added By Rubina A on 16-Sep-2019 - To set combobox(rcbEditPrimState, rcbState) value as empty when the item is not found .
                Dim rcbState As RadComboBox = TryCast(rdfitem.FindControl("rcbState"), RadComboBox)
                If DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).INS_CAR_ID Is Nothing And DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).PM_INS_CAR_ID Is Nothing Then
                    If Not DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).STATE Is Nothing Then
                        If Not rcbState.FindItemByValue(DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).STATE) Is Nothing Then
                            rcbState.SelectedValue = DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).STATE
                            rcbState.Text = DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).STATE
                        Else
                            rcbState.SelectedValue = ""
                            rcbState.Text = ""
                        End If
                    End If
                ElseIf DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).PM_INS_CAR_ID Is Nothing Then
                    If Not DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).INSURANCE_CARRIERS.STATE Is Nothing Then
                        If Not rcbState.FindItemByValue(DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).INSURANCE_CARRIERS.STATE) Is Nothing Then
                            rcbState.SelectedValue = DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).INSURANCE_CARRIERS.STATE
                            rcbState.Text = DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).INSURANCE_CARRIERS.STATE
                        Else
                            rcbState.SelectedValue = ""
                            rcbState.Text = ""
                        End If
                    End If
                Else
                    If Not DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).PM_INSURANCE_CARRIERS.ADDR_STATE Is Nothing Then
                        If Not rcbState.FindItemByValue(DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).PM_INSURANCE_CARRIERS.ADDR_STATE) Is Nothing Then
                            rcbState.SelectedValue = DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).PM_INSURANCE_CARRIERS.ADDR_STATE
                            rcbState.Text = DirectCast(rdfitem.DataItem, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).PM_INSURANCE_CARRIERS.ADDR_STATE
                        Else
                            rcbState.SelectedValue = ""
                            rcbState.Text = ""
                        End If
                    End If
                End If

            End If
            ' Added By meenakshi for setting combobox value on 06-july-2018 - End


        End If
        If e.Item.IsInEditMode And Not rdfUpdatePayer.IsItemInserted Then
            Dim rauInsFrontImage As RadAsyncUpload = TryCast(e.Item.FindControl("rauInsFrontImage"), RadAsyncUpload)
            Dim lnkDeleteFront As LinkButton = TryCast(e.Item.FindControl("lnkDeleteFront"), LinkButton)
            Dim lnkDeleteBack As LinkButton = TryCast(e.Item.FindControl("lnkDeleteBack"), LinkButton)

            '' Change Caption ChnageImage/Add Image of InsFront based on View link button in rgInsurance

            If rgInsurance.MasterTableView.GetSelectedItems(0).FindControl("lnkFrontImg").Visible = True Then
                rauInsFrontImage.Localization.Select = "Change Image"
                TryCast(e.Item.FindControl("tdDelFront"), HtmlTableCell).Style.Add("display", "")
                lnkDeleteFront.Visible = True
            Else
                rauInsFrontImage.Localization.Select = "Add Image"
                lnkDeleteFront.Visible = False
            End If

            '' Change Caption ChnageImage/Add Image of InsFront based on View link button in rgInsurance

            Dim rauInsBackImage As RadAsyncUpload = TryCast(e.Item.FindControl("rauInsBackImage"), RadAsyncUpload)

            If rgInsurance.MasterTableView.GetSelectedItems(0).FindControl("lnkBackImg").Visible = True Then
                rauInsBackImage.Localization.Select = "Change Image"
                TryCast(e.Item.FindControl("tdDelBack"), HtmlTableCell).Style.Add("display", "")
                lnkDeleteBack.Visible = True
            Else
                rauInsBackImage.Localization.Select = "Add Image"
                lnkDeleteBack.Visible = False
            End If
        End If

    End Sub

    Protected Sub rdfUpdatePayer_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfUpdatePayer.ItemInserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
        hfFrontImage.Value = "N"
        hfBackImage.Value = "N"
    End Sub

    Protected Sub rdfUpdatePayer_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfUpdatePayer.ItemUpdated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If

            hfFrontImage.Value = "N"
            hfBackImage.Value = "N"
        End If

    End Sub

    Protected Sub rdfUpdatePayer_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfUpdatePayer.PreRender
        If IndexChanged <> "True" Then
            If rdfUpdatePayer.Items.Count > 0 Then
                rdfUpdatePayer.Items(0).FireCommandEvent("Edit", "")

                rdfUpdatePayer.Rebind()
            Else
                rdfUpdatePayer.Rebind()

            End If
        End If

        getBillPayOption()
    End Sub

    Protected Sub EDSUpdatePayerID_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSUpdatePayerID.Deleted
        If e.Exception Is Nothing Then
            hfStuInsInfoID.Value = ""
            rgInsurance.Rebind()
        Else
            e.ExceptionHandled = True
            RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
        End If

    End Sub

    Protected Sub EDSUpdatePayerID_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSUpdatePayerID.Inserted
        If e.Exception Is Nothing Then
            hfStuInsInfoID.Value = TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).STU_INS_INFO_ID

            '' attach insurance card for stu_ins_info_id
            If attTypeId <> Nothing Then
                If hfFrontImage.Value = "Y" Then
                    attTypeId = hfFrontAttachID.Value
                    attachInsuranceCard(attTypeId, hfFrontFile.Value, hfFrontDesc.Value, TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).STU_INS_INFO_ID)
                End If
                If hfBackImage.Value = "Y" Then
                    attTypeId = hfBackAttachID.Value
                    attachInsuranceCard(attTypeId, hfBackFile.Value, hfBackDesc.Value, TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).STU_INS_INFO_ID)
                End If

            End If

            rgInsurance.MasterTableView.IsItemInserted = False
            rgInsurance.Rebind()


        Else
            e.ExceptionHandled = True
            RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))

        End If

    End Sub

    Protected Sub EDSUpdatePayerID_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSUpdatePayerID.Updated
        If e.Exception Is Nothing Then
            hfStuInsInfoID.Value = TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).STU_INS_INFO_ID

            'Update Student insurance card image
            If attTypeId <> Nothing Then
                If hfFrontImage.Value = "Y" Then
                    attTypeId = hfFrontAttachID.Value
                    UpdateInsuranceCard(attTypeId, hfFrontFile.Value, hfFrontDesc.Value, TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).STU_INS_INFO_ID)
                End If
                If hfBackImage.Value = "Y" Then
                    attTypeId = hfBackAttachID.Value
                    UpdateInsuranceCard(attTypeId, hfBackFile.Value, hfBackDesc.Value, TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).STU_INS_INFO_ID)
                End If

            End If

            rgInsurance.Rebind()

        Else
            e.ExceptionHandled = True
            If e.Exception.InnerException.Message.Contains("CANNOT UPDATE STU_ID") Then
                SendEmail("YourContact@YourDomain.com", "Insurance Info Error: Stu_id Updation", "Page Name: " + Parent.Page.AppRelativeVirtualPath + ", Environment: " + Session("login_db"))
            End If
            RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
        End If

    End Sub

    Private Sub SendEmail(ByVal recipient As String, ByVal subject As String, ByVal message As String)
        Try
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            con.Open()
            cmd = New OracleCommand("ECS_PKG.ECS_EMAIL", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_SENDER", OracleType.VarChar, 250).Value = "no-reply@YourDomain.com"
            cmd.Parameters.Add("P_RECIPIENT", OracleType.VarChar, 250).Value = recipient
            cmd.Parameters.Add("P_SUBJECT", OracleType.VarChar, 250).Value = subject
            cmd.Parameters.Add("P_Msg", OracleType.Clob).Value = message
            cmd.ExecuteNonQuery()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub EDSUpdatePayerID_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles EDSUpdatePayerID.Inserting

        If hfInsCarID.Value = "" And hfAmdExtLookupID.Value = "" And hfPMInsCarID.Value = "" Then

            Dim l_insertItem As RadDataFormInsertItem = rdfUpdatePayer.InsertItem
            Dim l_amd_ext_car_look_id As OracleParameter
            Dim l_errMsg As OracleParameter

            Try
                con = New OracleConnection(l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db")))

                Dim l_query As String = " DECLARE " &
                                                " l_amd_ext_car_look_id NUMBER := NULL ; " &
                                        " BEGIN " &
                                                    " /* Check whether this group is amd billing group */" &
                                                    " IF ads_pkg.amd_billing_enabled(:P_GRP_ID) = ecs_pkg.const_true THEN " &
                                                    "   /* Create a record in amd_ext_carr_lookup */ " &
                                                    "   SELECT cla_amd_ext_car_look_seq.nextval INTO l_amd_ext_car_look_id FROM dual ; " &
                                                    "   /* Insert */ " &
                                                    "   INSERT INTO amd_ext_carr_lookup " &
                                                                        " ( amd_ext_car_look_id " &
                                                                        " , carrier_name " &
                                                                        " , address_1 " &
                                                                        " , address_2 " &
                                                                        " , city " &
                                                                        " , state " &
                                                                        " , zip " &
                                                                        " , grp_id) " &
                                                                        " VALUES " &
                                                                        " ( l_amd_ext_car_look_id " &
                                                                        " , :P_CARRIER_NAME " &
                                                                        " , :P_ADDRESS_1 " &
                                                                        " , :P_ADDRESS_2 " &
                                                                        " , :P_CITY " &
                                                                        " , :P_STATE " &
                                                                        " , :P_ZIP " &
                                                                        " , :P_GRP_ID) ; " &
                                                    " END IF ; " &
                                                    " /* Now assign the new id to the student insurance info record */ " &
                                                    " :P_AMD_EXT_CAR_LOOK_ID := l_amd_ext_car_look_id ; " &
                                                    " :P_MESSAGE := 'SUCCESS' ;" &
                                                    " EXCEPTION " &
                                                    " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := SQLERRM; " &
                                                    " ROLLBACK; " &
                                        " END; "
                con.Open()
                cmd = New OracleCommand(l_query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_CARRIER_NAME", OracleType.VarChar, 60).Value = TryCast(l_insertItem.FindControl("rtbInsInsurance"), RadTextBox).Text.ToUpper
                cmd.Parameters.Add("P_ADDRESS_1", OracleType.VarChar, 60).Value = TryCast(l_insertItem.FindControl("rtbInsAddress1"), RadTextBox).Text.ToUpper
                cmd.Parameters.Add("P_ADDRESS_2", OracleType.VarChar, 60).Value = TryCast(l_insertItem.FindControl("rtbInsAddress2"), RadTextBox).Text.ToUpper
                cmd.Parameters.Add("P_CITY", OracleType.VarChar, 40).Value = TryCast(l_insertItem.FindControl("rtbInsCity"), RadTextBox).Text.ToUpper
                cmd.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = TryCast(l_insertItem.FindControl("rcbInsState"), RadComboBox).Text
                cmd.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = TryCast(l_insertItem.FindControl("rtbInsZip"), RadTextBox).Text
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = hfSelectedGrpID.Value

                l_amd_ext_car_look_id = New OracleParameter("P_AMD_EXT_CAR_LOOK_ID", OracleType.Number, 10)
                l_amd_ext_car_look_id.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_amd_ext_car_look_id)

                l_errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                l_errMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_errMsg)

                cmd.ExecuteNonQuery()

                l_errMsg.Value = l_errMsg.Value.ToString().Trim()       '' Added by Anusha S On 02-Apr-2020
                If l_errMsg.Value = "SUCCESS" Then
                    hfAmdExtLookupID.Value = l_amd_ext_car_look_id.Value.ToString
                Else
                    lblError.Text = l_errMsg.Value.ToString

                End If
            Catch ex As Exception
                lblError.Text = ex.Message
                e.Cancel = True

                e.ExceptionHandled = True
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        If hfInsCarID.Value = "" Then
            TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).INS_CAR_ID = Nothing
        Else
            TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).INS_CAR_ID = hfInsCarID.Value
        End If

        If hfAmdExtLookupID.Value = "" Then
            TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).AMD_EXT_CAR_LOOK_ID = Nothing
        Else
            TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).AMD_EXT_CAR_LOOK_ID = hfAmdExtLookupID.Value
        End If


        If hfPMInsCarID.Value = "" Then
            TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).PM_INS_CAR_ID = Nothing
        Else
            TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).PM_INS_CAR_ID = hfPMInsCarID.Value
        End If

        Dim l_StudentInsuranceInfo = TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO)

        If l_StudentInsuranceInfo.PRIMARY_ADDRESS_1 <> Nothing Then
            l_StudentInsuranceInfo.PRIMARY_ADDRESS_1 = l_StudentInsuranceInfo.PRIMARY_ADDRESS_1.ToUpper
        End If

        If l_StudentInsuranceInfo.PRIMARY_ADDRESS_2 <> Nothing Then
            l_StudentInsuranceInfo.PRIMARY_ADDRESS_2 = l_StudentInsuranceInfo.PRIMARY_ADDRESS_2.ToUpper
        End If

        If l_StudentInsuranceInfo.PRIMARY_CITY <> Nothing Then
            l_StudentInsuranceInfo.PRIMARY_CITY = l_StudentInsuranceInfo.PRIMARY_CITY.ToUpper
        End If

        If l_StudentInsuranceInfo.PRIMARY_STATE <> Nothing Then
            l_StudentInsuranceInfo.PRIMARY_STATE = hfInsSubState.Value
        End If
        If hfUploadCount.Value = "Y" Then
            TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).INSURANCE_CARD_FLAG = "Y"
        Else
            TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).INSURANCE_CARD_FLAG = "N"
        End If
        TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).HIPAA_FERPA_RELEASE_FLAG = "N"
        TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).MEDICAL_RELEASE_SIGNED_FLAG = "N"
        TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).MEDICAL_RELEASE_REJECTED_FLAG = "N"
    End Sub

    Protected Sub EDSUpdatePayerID_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles EDSUpdatePayerID.Updating
        Dim l_StudentInsuranceInfo = TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO)

        If TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).AMD_EXT_CAR_LOOK_ID Is Nothing And TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).INS_CAR_ID Is Nothing And TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).PM_INS_CAR_ID Is Nothing Then




            Dim l_insertItem As RadDataFormEditableItem = rdfUpdatePayer.Items(0)
            Dim l_amd_ext_car_look_id As OracleParameter
            Dim l_errMsg As OracleParameter

            Try
                con = New OracleConnection(l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db")))

                Dim l_query As String = " DECLARE " &
                                                " l_amd_ext_car_look_id NUMBER := NULL ; " &
                                        " BEGIN " &
                                                    "/* Check whether this group is amd billing group */" &
                                                    " IF ads_pkg.amd_billing_enabled(:P_GRP_ID) = ecs_pkg.const_true THEN " &
                                                    "   /* Create a record in amd_ext_carr_lookup */ " &
                                                    "   SELECT cla_amd_ext_car_look_seq.nextval INTO l_amd_ext_car_look_id FROM dual ; " &
                                                    "   /* Insert */ " &
                                                    "   INSERT INTO amd_ext_carr_lookup " &
                                                                        " ( amd_ext_car_look_id " &
                                                                        " , carrier_name " &
                                                                        " , address_1 " &
                                                                        " , address_2 " &
                                                                        " , city " &
                                                                        " , state " &
                                                                        " , zip " &
                                                                        " , grp_id) " &
                                                                        " VALUES " &
                                                                        " ( l_amd_ext_car_look_id " &
                                                                        " , :P_CARRIER_NAME " &
                                                                        " , :P_ADDRESS_1 " &
                                                                        " , :P_ADDRESS_2 " &
                                                                        " , :P_CITY " &
                                                                        " , :P_STATE " &
                                                                        " , :P_ZIP " &
                                                                        " , :P_GRP_ID) ; " &
                                                    " END IF ; " &
                                                    " /* Now assign the new id to the student insurance info record */ " &
                                                    " :P_AMD_EXT_CAR_LOOK_ID := l_amd_ext_car_look_id ; " &
                                                    " :P_MESSAGE := 'SUCCESS' ;" &
                                                    " EXCEPTION " &
                                                    " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := SQLERRM; " &
                                                    " ROLLBACK; " &
                                        " END; "
                con.Open()
                cmd = New OracleCommand(l_query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_CARRIER_NAME", OracleType.VarChar, 60).Value = TryCast(l_insertItem.FindControl("rtbInsurance"), RadTextBox).Text.ToUpper
                cmd.Parameters.Add("P_ADDRESS_1", OracleType.VarChar, 60).Value = TryCast(l_insertItem.FindControl("rtbAddress1"), RadTextBox).Text.ToUpper
                cmd.Parameters.Add("P_ADDRESS_2", OracleType.VarChar, 60).Value = TryCast(l_insertItem.FindControl("rtbAddress2"), RadTextBox).Text.ToUpper
                cmd.Parameters.Add("P_CITY", OracleType.VarChar, 40).Value = TryCast(l_insertItem.FindControl("rtbEmptyCity"), RadTextBox).Text.ToUpper
                cmd.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = TryCast(l_insertItem.FindControl("rcbState"), RadComboBox).Text
                cmd.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = TryCast(l_insertItem.FindControl("rtbZip"), RadTextBox).Text
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = hfSelectedGrpID.Value

                l_amd_ext_car_look_id = New OracleParameter("P_AMD_EXT_CAR_LOOK_ID", OracleType.Number, 10)
                l_amd_ext_car_look_id.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_amd_ext_car_look_id)

                l_errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                l_errMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_errMsg)

                cmd.ExecuteNonQuery()

                l_errMsg.Value = l_errMsg.Value.ToString().Trim()                '' Added by Anusha S On 02-Apr-2020
                If l_errMsg.Value = "SUCCESS" Then

                    hfAmdExtLookupID.Value = l_amd_ext_car_look_id.Value.ToString

                Else
                    lblError.Text = l_errMsg.Value.ToString
                    e.Cancel = True
                End If

            Catch ex As Exception
                lblError.Text = ex.Message
                e.Cancel = True
            Finally
                cmd.Dispose()
                con.Close()
            End Try


            If hfAmdExtLookupID.Value = "" Then
                TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).AMD_EXT_CAR_LOOK_ID = Nothing
            Else
                TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).AMD_EXT_CAR_LOOK_ID = hfAmdExtLookupID.Value
            End If


        End If
        'Added by Meenakshi on 05-july-2018 - Begin
        If rdfUpdatePayer.Items.Count > 0 Then
            If TryCast(rdfUpdatePayer.Items(0).FindControl("rcbEditPrimState"), RadComboBox).Text = "" Then
                TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).PRIMARY_STATE = Nothing
            Else
                TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).PRIMARY_STATE = TryCast(rdfUpdatePayer.Items(0).FindControl("rcbEditPrimState"), RadComboBox).Text
            End If
            If TryCast(rdfUpdatePayer.Items(0).FindControl("rcbState"), RadComboBox).Text = "" Then
                TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).STATE = Nothing
            Else
                TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).STATE = TryCast(rdfUpdatePayer.Items(0).FindControl("rcbState"), RadComboBox).Text
            End If
        End If
        'Added by Meenakshi on 05-july-2018 - End


        If l_StudentInsuranceInfo.PRIMARY_ADDRESS_1 <> Nothing Then
            l_StudentInsuranceInfo.PRIMARY_ADDRESS_1 = l_StudentInsuranceInfo.PRIMARY_ADDRESS_1.ToUpper
        End If

        If l_StudentInsuranceInfo.PRIMARY_ADDRESS_2 <> Nothing Then
            l_StudentInsuranceInfo.PRIMARY_ADDRESS_2 = l_StudentInsuranceInfo.PRIMARY_ADDRESS_2.ToUpper
        End If

        If l_StudentInsuranceInfo.PRIMARY_CITY <> Nothing Then
            l_StudentInsuranceInfo.PRIMARY_CITY = l_StudentInsuranceInfo.PRIMARY_CITY.ToUpper
        End If

        If l_StudentInsuranceInfo.PRIMARY_STATE <> Nothing Then
            l_StudentInsuranceInfo.PRIMARY_STATE = l_StudentInsuranceInfo.PRIMARY_STATE.ToUpper
        End If


        hfStuInsInfoID.Value = TryCast(e.Entity, StuInsuranceInfoModel.STUDENT_INSURANCE_INFO).STU_INS_INFO_ID
    End Sub

    Public Sub GetAttachOfStuInsInfo(ByVal l_stu_ins_info_id As String, ByVal lnkFront As LinkButton, ByVal lnkBack As LinkButton)
        Dim l_attIDs As String = ""
        Dim drAttach As OracleDataReader
        con = New OracleConnection(l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db")))
        Try

            cmd = New OracleCommand(String.Format(" SELECT * FROM " &
                                                    " ( " &
                                                        " SELECT " &
                                                            " att.att_id " &
                                                            " , atype.att_typ_code  " &
                                                        " FROM  " &
                                                            " attachments		att  " &
                                                            " JOIN attachment_types 	atype ON ( atype.att_typ_id = att.att_typ_id )  " &
                                                        " WHERE  " &
                                                            " att.stu_ins_info_id = {0} " &
                                                            " AND atype.att_typ_code IN ('INS_FRONT', 'INS_BACK') " &
                                                    " ) " &
                                                    " PIVOT ( " &
                                                        " MAX(att_id) " &
                                                    " FOR " &
                                                        " att_typ_code IN ('INS_FRONT'AS INS_FRONT, 'INS_BACK' AS INS_BACK) " &
                                                    " ) ", l_stu_ins_info_id), con)
            con.Open()
            drAttach = cmd.ExecuteReader()
            If drAttach.HasRows Then
                drAttach.Read()
                lnkFront.Visible = (drAttach("INS_FRONT").ToString <> "")
                lnkFront.Attributes.Add("Att_ID", drAttach("INS_FRONT").ToString)

                lnkBack.Visible = (drAttach("INS_BACK").ToString <> "")
                lnkBack.Attributes.Add("Att_ID", drAttach("INS_BACK").ToString)
                drAttach.Close()
            End If

            drAttach.Dispose()
        Catch ex As Exception
        Finally
            drAttach.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    '' To view attachment when click View link button
    Private Sub ViewAttachments(ByVal att_id As String)
        Dim _FileName As String
        Dim Report_file_name As New OracleParameter
        Try
            'Open Database Connecton
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db")))
            con.Open()
            'Call Oracle Store Procedure to retrieve attachments
            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            'Set the INPUT and OUTPUT Parameters
            cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 45).Value = att_id
            Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            Report_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Report_file_name)
            cmd.ExecuteNonQuery()
            Report_file_name.Value = Report_file_name.Value.ToString().Trim()                '' Added by Anusha S On 02-Apr-2020
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            _FileName = Server.MapPath("EmptyFile.txt")
        Finally
            cmd.Dispose()
            'Close database connections
            con.Close()
        End Try

        If File.Exists(Session("blob_dir") & Report_file_name.Value) Then
            _FileName = Report_file_name.Value
        Else
            _FileName = Server.MapPath("EmptyFile.txt")
        End If

        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & _FileName)
        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(_FileName, 4)) = ".PDF" Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(Session("blob_dir") & Report_file_name.Value) Then
            Response.TransmitFile(Session("blob_dir") & Report_file_name.Value)
        End If
        Response.End()
    End Sub

    Protected Sub lnkImg_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        ViewAttachments(TryCast(sender, LinkButton).Attributes("Att_ID"))
    End Sub

    ''function to Get att_typ_id for att_typ_code

    Private Function getAttTypeId(ByVal typCode As String) As String
        Dim attachQuery As String
        Dim l_att_typ_id As String = ""

        Try
            conAttach = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            conAttach.Open()
            attachQuery = "SELECT " &
                                " att_typ_id " &
                           " FROM " &
                                " attachment_types " &
                           "WHERE " &
                                " att_typ_code = '" & typCode & "' "

            cmdAttach = New OracleCommand(attachQuery, conAttach)
            Dim dr As OracleDataReader
            dr = cmdAttach.ExecuteReader()
            If dr.HasRows Then
                While dr.Read
                    l_att_typ_id = dr(0).ToString
                End While
                dr.Close()
            Else
                lblError.Text = "Error in processing image. Please contact Administrator"
            End If

        Catch ex As Exception
            lblError.Text = "Error in processing image. Please contact Administrator"
        Finally
            cmdAttach.Dispose()
            conAttach.Close()
        End Try
        ViewState("att_typ_id") = l_att_typ_id
        Return l_att_typ_id
    End Function

    'Save insurance card Front and back image
    Private Sub saveInsurnaceImage(ByVal attfileName As String, ByVal attFile As UploadedFile, ByVal attTypeId As String, ByVal imgType As String, ByVal attachType As String)
        Dim fName As String = attfileName
        Dim nRandom As Random = New Random(DateTime.Now.Millisecond)
        Dim fileName() As String = fName.Split("\")
        file_name = fileName(fileName.Length - 1)
        Dim extFileName() As String = file_name.Split(".")
        Dim nRandomNext As String = nRandom.Next
        Dim emp_name As String = hfStudentName.Value
        Dim empName() As String = emp_name.Split(" ")
        file_name = imgType & "_" & empName(empName.Length - 1) & "_" & nRandomNext & "." & extFileName(extFileName.Length - 1)
        Dim uploadAttachFile As UploadedFile = attFile
        Dim strFilePath As String = Session("blob_dir") & file_name
        uploadAttachFile.SaveAs(strFilePath, True)
        desc = imgType & "-" & StudentName

    End Sub

    '' attach insurance card for stu_ins_info_id
    Private Sub attachInsuranceCard(ByVal attTypeId As String, ByVal fileName As String, ByVal desc As String, ByVal stuInsInfoId As String)
        Try
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            con.Open()
            'Call Oracle Store Procedure to import Attachments
            cmd = New OracleCommand("att_pkg.import_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            'Set the INPUT and OUTPUT Parameters
            cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar, 60).Value = fileName
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = desc
            cmd.Parameters.Add("P_ATT_TYP_ID", OracleType.Number, 10).Value = attTypeId
            cmd.Parameters.Add("P_STU_INS_INFO_ID", OracleType.Number, 10).Value = stuInsInfoId
            cmd.ExecuteNonQuery()
            cmd.Dispose()
            con.Close()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
            ''lblError.Text = "Error in Attaching Insurance Card Front Image, Please contact Administrator"
        Finally
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try
    End Sub

    'Update Student insurance card image
    Private Sub UpdateInsuranceCard(ByVal attTypeId As String, ByVal fileName As String, ByVal desc As String, ByVal stuInsInfoId As String)
        Try
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            con.Open()
            cmd = New OracleCommand("ATT_PKG.UPDATE_ATTACHMENT", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar, 60).Value = fileName
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = desc
            cmd.Parameters.Add("P_ATT_TYP_ID", OracleType.Number, 10).Value = attTypeId
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = DBNull.Value
            cmd.Parameters.Add("P_STU_INS_INFO_ID", OracleType.Number, 10).Value = stuInsInfoId
            cmd.ExecuteNonQuery()
            cmd.Dispose()
            con.Close()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
            'lblError.Text = "Error in Attaching Insurance Card  Image, Please contact Administrator"
        Finally
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try
    End Sub

    '' get file_name of the att_id

    Private Sub Attachments(ByVal att_id As String)

        Try
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            'Open Database Connecton
            con.Open()
            'Call Oracle Store Procedure to retrieve attachments
            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            'Set the INPUT and OUTPUT Parameters
            cmd.Parameters.Add("P_ATT_ID", OracleType.Number, 10).Value = att_id
            Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            Report_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Report_file_name)

            cmd.ExecuteNonQuery()
            Report_file_name.Value = Report_file_name.Value.ToString().Trim()            '' Added by Anusha S On 02-Apr-2020
            file_name = Report_file_name.Value
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "script", "<script type = 'text/javascript'>alert(Problem in generation report. Please contact administrator);</script>", False)
        Finally
            cmd.Dispose()
            'Close database connections
            con.Close()
        End Try
    End Sub

    Protected Sub rgDownload_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDownload.ItemCommand
        If e.CommandName = "ViewImage" Then
            ViewAttachments(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("att_id").ToString())
        End If
    End Sub


    Protected Sub EDSUpdatePayerID_Deleting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles EDSUpdatePayerID.Deleting

        Delete("DELETE", "", "", "", "", "", "", "", "", "", "", "", "", InsInfoId, "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "")
    End Sub

    '' Call this procedure to delete Student Insurance

    Private Sub Delete(ByVal flag As String, ByVal prtbinscar As String, ByVal ppolicyn As String, ByVal rdpPdob As String, ByVal pexpd As String, ByVal pssn_n As String, ByVal prtbprimaryinsn As String, ByVal prtbpempr As String, ByVal pcomb As String, ByVal pgrpno As String, ByVal pchb1_text As String, ByVal pchb2_text As String, ByVal pchb3_text As String, ByVal STU_INS_INFO_ID As String, ByVal pAddr1 As String, ByVal pAddr2 As String, ByVal pCity As String, ByVal pState As String, ByVal pZip As String, ByVal insCarID As String, ByVal pryaddr1 As String, ByVal pryaddr2 As String, ByVal pryCity As String, ByVal pryState As String, ByVal pryzip As String, ByVal prystuRel As String, ByVal amdExtLookupId As String, ByVal counselCarrier As String, ByVal inseffdate As String, ByVal subsFName As String, ByVal gender As String, ByVal Carrierph As String, ByVal copay As String, ByVal coinsurance As String, ByVal deductible As String, ByVal hfPMInsCarId As String, ByVal StatusPhone As String, ByVal PreAuth As String, ByVal PreAuthReq As String, ByVal RefReqFlag As String)
        Try
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

            con.Open()

            cmd = New OracleCommand("ADS_PKG.PORTAL_ADD_INS_INFO", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_POLICY_NUMBER", OracleType.VarChar, 30).Value = ppolicyn
            If rdpPdob = "" Then
                cmd.Parameters.Add("P_BIRTH_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_BIRTH_DATE", OracleType.DateTime).Value = ""
            End If
            If pexpd = "" Then
                cmd.Parameters.Add("P_EXP_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_EXP_DATE", OracleType.DateTime).Value = ""
            End If
            cmd.Parameters.Add("P_INSURANCE_CATEGORY", OracleType.VarChar, 10).Value = pcomb
            cmd.Parameters.Add("P_INSURANCE_CARRIER", OracleType.VarChar, 60).Value = prtbinscar
            cmd.Parameters.Add("P_EMPLOYER", OracleType.VarChar, 60).Value = prtbpempr
            cmd.Parameters.Add("P_GROUP_NUMBER", OracleType.VarChar, 30).Value = pgrpno
            cmd.Parameters.Add("P_INSURED_NAME", OracleType.VarChar, 60).Value = prtbprimaryinsn
            cmd.Parameters.Add("P_SSN_ID", OracleType.VarChar, 20).Value = pssn_n
            cmd.Parameters.Add("P_STU_ID", OracleType.VarChar, 10).Value = ""
            cmd.Parameters.Add("P_INS_CARD", OracleType.VarChar, 1).Value = pchb1_text
            cmd.Parameters.Add("P_HIPAA_RELEASE", OracleType.VarChar, 1).Value = pchb2_text
            cmd.Parameters.Add("P_MED_SIGNED", OracleType.VarChar, 1).Value = pchb3_text
            cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.Number, 10).Value = DBNull.Value
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 45).Value = flag
            cmd.Parameters.Add("P_INS_CAR_ID", OracleType.VarChar, 10).Value = insCarID
            cmd.Parameters.Add("P_PM_INS_CAR_ID", OracleType.VarChar, 10).Value = hfPMInsCarId
            cmd.Parameters.Add("P_ADDRESS_1", OracleType.VarChar, 60).Value = pAddr1
            cmd.Parameters.Add("P_ADDRESS_2", OracleType.VarChar, 60).Value = pAddr2
            cmd.Parameters.Add("P_CITY", OracleType.VarChar, 40).Value = pCity
            cmd.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = pState
            cmd.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = pZip
            cmd.Parameters.Add("P_STU_RELATIONSHIP_TO_INSURED", OracleType.VarChar, 240).Value = prystuRel
            cmd.Parameters.Add("P_PRIMARY_ADDRESS_1", OracleType.VarChar, 60).Value = pryaddr1
            cmd.Parameters.Add("P_PRIMARY_ADDRESS_2", OracleType.VarChar, 60).Value = pryaddr2
            cmd.Parameters.Add("P_PRIMARY_CITY", OracleType.VarChar, 40).Value = pryCity
            cmd.Parameters.Add("P_PRIMARY_STATE", OracleType.VarChar, 2).Value = pryState
            cmd.Parameters.Add("P_PRIMARY_ZIP", OracleType.VarChar, 10).Value = pryzip
            cmd.Parameters.Add("P_AMD_EXT_CAR_LOOK_ID", OracleType.VarChar, 10).Value = amdExtLookupId
            cmd.Parameters.Add("P_COUNSELING_CARRIER_FLAG", OracleType.VarChar, 1).Value = counselCarrier
            cmd.Parameters.Add("P_PRIMARY_INSURED_FIRST_NAME", OracleType.VarChar, 60).Value = subsFName
            If inseffdate = "" Then
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = CDate(inseffdate)
            End If
            cmd.Parameters.Add("P_PRIMARY_GENDER", OracleType.VarChar, 1).Value = gender
            cmd.Parameters.Add("P_CARRIER_PHONE", OracleType.VarChar, 80).Value = Carrierph
            cmd.Parameters.Add("P_CO_PAY", OracleType.VarChar, 30).Value = copay
            cmd.Parameters.Add("P_CO_INSURANCE", OracleType.VarChar, 30).Value = coinsurance
            cmd.Parameters.Add("P_DEDUCTIBLE", OracleType.VarChar, 30).Value = deductible

            cmd.Parameters.Add("P_STATUS_PHONE", OracleType.VarChar, 80).Value = StatusPhone
            cmd.Parameters.Add("P_PRE_AUTH_PHONE", OracleType.VarChar, 80).Value = PreAuth
            cmd.Parameters.Add("P_PRE_AUTH_REQ_FLAG", OracleType.VarChar, 1).Value = PreAuthReq
            cmd.Parameters.Add("P_REFERRAL_REQ_FLAG", OracleType.VarChar, 1).Value = RefReqFlag
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            stuInsInfoId = New OracleParameter("P_STU_INS_INFO_ID", OracleType.Char, 20)         '' Added by Anusha S On 02-Apr-2020
            stuInsInfoId.Direction = Data.ParameterDirection.InputOutput
            stuInsInfoId.Value = STU_INS_INFO_ID
            cmd.Parameters.Add(stuInsInfoId)
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            stuInsInfoId.Value = stuInsInfoId.Value.ToString().Trim()                '' Added by Anusha S On 02-Apr-2020
            cmd.Dispose()
            con.Close()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                If ErrMsg.Value = "CLAIM_EXISTS" Then
                    lblError.Text = "A claim is filed using this Insurance Information. Can not be deleted"
                ElseIf ErrMsg.Value = "VOI_EXISTS" Then
                    lblError.Text = "Verification History record found. Can not be deleted"  'Jaiyanthi added on 15-Sep-2016
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
                End If

                lblError.Visible = True
            Else
                lblError.Text = ""
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))

        Finally
            '   Checking with connection. If it is open the close the connection.
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()

            End If
        End Try
    End Sub

    Protected Sub lnkDeleteFront(ByVal sender As Object, ByVal e As System.EventArgs)
        DeleteAttachment("INS_FRONT")
    End Sub

    Protected Sub lnkDeleteBack(ByVal sender As Object, ByVal e As System.EventArgs)
        DeleteAttachment("INS_BACK")
    End Sub

    '' Delete Attachment Based on AttachmentType(INS_FRONT/INS_BACK)
    Private Sub DeleteAttachment(ByVal AttType As String)
        attTypeId = getAttTypeId(AttType)
        Try
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db")))

            Dim l_query As String = " DECLARE " &
                   " l_att_id NUMBER ; " &
                  " BEGIN " &
                   " BEGIN " &
                    " SELECT  " &
                     " att_id " &
                    " INTO " &
                     " l_att_id  " &
                    " FROM " &
                     " attachments " &
                    " WHERE " &
                     " stu_ins_info_id = :P_STU_INS_INFO_ID  " &
                     " AND att_typ_id = :P_ATT_TYP_ID ; " &
                   " EXCEPTION " &
                    " WHEN NO_DATA_FOUND THEN " &
                     " l_att_id := NULL ; " &
                   " END ;" &
                   " IF l_att_id IS NOT NULL THEN " &
                    " att_pkg.delete_attachment(l_att_id, :P_MESSAGE) ; " &
                " ELSE" &
                    " :P_MESSAGE := 'ATT ID IS NULL FOR STU : ' || :P_STU_INS_INFO_ID || '  AND TYPE : ' || :P_ATT_TYP_ID   ;" &
                   " END IF ;" &
                                    " EXCEPTION " &
                   " WHEN OTHERS THEN " &
                    " :P_MESSAGE := 'ERROR IN DELETING ATTACHMENT : ' || SQLERRM ; " &
                    " ROLLBACK ;  " &
                  " END ;"
            con.Open()
            cmd = New OracleCommand(l_query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_STU_INS_INFO_ID", OracleType.Number, 10).Value = rgInsurance.MasterTableView.GetSelectedItems(0).GetDataKeyValue("STU_INS_INFO_ID")
            cmd.Parameters.Add("P_ATT_TYP_ID", OracleType.Number, 10).Value = attTypeId


            l_errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            l_errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_errMsg)

            cmd.ExecuteNonQuery()
            l_errMsg.Value = l_errMsg.Value.ToString().Trim()            '' Added by Anusha S On 02-Apr-2020
            If l_errMsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(l_errMsg.Value.ToString.Replace("""", "'"))

            Else
                If AttType = "INS_FRONT" Then
                    hfFrontDelete.Value = "Y"
                Else
                    hfBackDelete.Value = "Y"
                End If

                rgInsurance.DataBind()
            End If

        Catch ex As Exception
            lblError.Text = ex.Message

        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rgRwImgDetails_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRwImgDetails.ItemCommand
        If e.CommandName = "View" Then
            ViewAttachments(rgRwImgDetails.MasterTableView.DataKeyValues(e.Item.ItemIndex)("att_id").ToString())
        End If
    End Sub

    Protected Sub Cancel_Click(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim params As String() = {"CLOSE"}
        Page.GetType().InvokeMember("CloseAction", Reflection.BindingFlags.InvokeMethod, Nothing, Me.Page, params)
    End Sub

    '' Added by Vigneshwari on 24-Sep-2015
    '' Commented by Balkis on 24-Apr-2018
    'Protected Sub rcbBillPayOption_OnSelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
    '    IndexChanged = "True"
    '    If hfStudentid.Value <> "" Then
    '        Dim ChagedBillApp As String = TryCast(sender, RadComboBox).ID.Replace("rcbBill", "")
    '        If rcbBillCOUNSEL.SelectedValue = "SELFPAY" Then
    '            tdCounselSelfPay.Style.Add("display", "inline")
    '            tdCounselSelfPayRea.Style.Add("display", "inline")
    '        Else
    '            tdCounselSelfPay.Style.Add("display", "none")
    '            tdCounselSelfPayRea.Style.Add("display", "none")
    '        End If
    '        If rcbBillADS.SelectedValue = "SELFPAY" Then
    '            tdAthleteReason.Style.Add("display", "inline")
    '            tdAthSelfpayReason.Style.Add("display", "inline")
    '        Else
    '            tdAthleteReason.Style.Add("display", "none")
    '            tdAthSelfpayReason.Style.Add("display", "none")
    '        End If
    '        If rcbBillPM.SelectedValue = "SELFPAY" Then
    '            tdPMReason.Style.Add("display", "inline")
    '            tdPMSelfpayReason.Style.Add("display", "inline")
    '        Else
    '            tdPMReason.Style.Add("display", "none")
    '            tdPMSelfpayReason.Style.Add("display", "none")
    '        End If


    '        Try
    '            con = New OracleConnection(l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db")))
    '            con.Open()
    '            cmd = New OracleCommand("STU_PKG.MNG_STU_BILL_PAY_OPT", con)
    '            cmd.CommandType = Data.CommandType.StoredProcedure
    '            cmd.Parameters.Add("P_APP_NAME", OracleType.VarChar, 60).Value = ChagedBillApp
    '            cmd.Parameters.Add("P_STU_ID", OracleType.VarChar, 60).Value = hfStudentid.Value
    '            cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.VarChar, 60).Value = DBNull.Value
    '            cmd.Parameters.Add("P_BILL_PAY_OPTION", OracleType.VarChar, 10).Value = IIf(TryCast(sender, RadComboBox).Text = "Bill Insurance", "INSURANCE", "SELFPAY")
    '            If ChagedBillApp = "ADS" Then
    '                If rcbBillADS.SelectedValue = "SELFPAY" Then
    '                    rcbAthSelfPayReason.FindItemByText("OTHERS").Selected = True
    '                    cmd.Parameters.Add("P_SELFPAY_REA_ID", OracleType.Number, 10).Value = rcbAthSelfPayReason.SelectedValue
    '                Else
    '                    cmd.Parameters.Add("P_SELFPAY_REA_ID", OracleType.Number, 10).Value = DBNull.Value
    '                End If
    '            End If
    '            If ChagedBillApp = "PM" Then
    '                If rcbBillPM.SelectedValue = "SELFPAY" Then
    '                    rcbPMSelfPayReason.FindItemByText("OTHERS").Selected = True
    '                    cmd.Parameters.Add("P_SELFPAY_REA_ID", OracleType.Number, 10).Value = rcbPMSelfPayReason.SelectedValue
    '                Else
    '                    cmd.Parameters.Add("P_SELFPAY_REA_ID", OracleType.Number, 10).Value = DBNull.Value
    '                End If
    '            End If
    '            If ChagedBillApp = "COUNSEL" Then
    '                If rcbBillCOUNSEL.SelectedValue = "SELFPAY" Then
    '                    rcbCounselSelfPayReason.FindItemByText("OTHERS").Selected = True
    '                    cmd.Parameters.Add("P_SELFPAY_REA_ID", OracleType.Number, 10).Value = rcbCounselSelfPayReason.SelectedValue
    '                Else
    '                    cmd.Parameters.Add("P_SELFPAY_REA_ID", OracleType.Number, 10).Value = DBNull.Value
    '                End If
    '            End If
    '            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 250)
    '            ErrMsg.Direction = Data.ParameterDirection.Output
    '            cmd.Parameters.Add(ErrMsg)
    '            cmd.ExecuteNonQuery()
    '            cmd.Dispose()
    '            con.Close()
    '            If ErrMsg.Value <> "SUCCESS" Then
    '                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.ToString.Replace("""", "'"))

    '            End If
    '            getBillPayOption()
    '        Catch ex As Exception
    '            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))

    '        Finally
    '            If CBool(con.State) Then
    '                cmd.Dispose()
    '                con.Close()
    '            End If
    '        End Try
    '    End If
    'End Sub

    Private Sub getBillPayOption()

        rcbBillADS.ClearSelection()
        rcbBillCOUNSEL.ClearSelection()
        rcbBillPM.ClearSelection()
        rcbPMSelfPayReason.ClearSelection()
        rcbCounselSelfPayReason.ClearSelection()
        rcbAthSelfPayReason.ClearSelection()

        If hfStudentid.Value <> "" Then
            Try
                con = New OracleConnection(l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db")))
                Dim dtBillOption As New Data.DataTable
                con.Open()
                Dim sQuery As String = "SELECT " &
                                                                        " pm_bill_pay_option " &
                                                                        " ,coun_bill_pay_option " &
                                                                        " ,ads_bill_pay_option " &
                                                                        " ,pm_selfpay_rea_id " &
                                                                        " ,coun_selfpay_rea_id " &
                                                                        " ,ads_selfpay_rea_id " &
                                                       " FROM " &
                                                                        " students " &
                                                     " WHERE " &
                                                                        " stu_id =" & hfStudentid.Value
                cmd = New OracleCommand(sQuery, con)
                dtBillOption.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
                cmd.ExecuteReader()
                rcbBillADS.SelectedValue = dtBillOption.Rows(0)("ads_bill_pay_option").ToString()
                rcbBillPM.SelectedValue = dtBillOption.Rows(0)("pm_bill_pay_option").ToString()
                rcbBillCOUNSEL.SelectedValue = dtBillOption.Rows(0)("coun_bill_pay_option").ToString()
                If (dtBillOption.Rows(0)("pm_selfpay_rea_id").ToString() <> "") Then
                    rcbPMSelfPayReason.SelectedValue = dtBillOption.Rows(0)("pm_selfpay_rea_id").ToString()
                End If
                If (dtBillOption.Rows(0)("coun_selfpay_rea_id").ToString() <> "") Then
                    rcbCounselSelfPayReason.SelectedValue = dtBillOption.Rows(0)("coun_selfpay_rea_id").ToString()
                End If
                If (dtBillOption.Rows(0)("ads_selfpay_rea_id").ToString() <> "") Then
                    rcbAthSelfPayReason.SelectedValue = dtBillOption.Rows(0)("ads_selfpay_rea_id").ToString()
                End If
                cmd.Dispose()
                con.Close()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))

            Finally
                If CBool(con.State) Then
                    cmd.Dispose()
                    con.Close()
                End If
            End Try
            If rcbBillPM.SelectedValue = "SELFPAY" Then
                tdPMReason.Style.Add("display", "")
                tdPMSelfpayReason.Style.Add("display", "")
            Else
                tdPMReason.Style.Add("display", "none")
                tdPMSelfpayReason.Style.Add("display", "none")
            End If

            If rcbBillADS.SelectedValue = "SELFPAY" Then
                tdAthleteReason.Style.Add("display", "")
                tdAthSelfpayReason.Style.Add("display", "")
            Else
                tdAthleteReason.Style.Add("display", "none")
                tdAthSelfpayReason.Style.Add("display", "none")
            End If

            If rcbBillCOUNSEL.SelectedValue = "SELFPAY" Then
                tdCounselSelfPay.Style.Add("display", "")
                tdCounselSelfPayRea.Style.Add("display", "")
            Else
                tdCounselSelfPay.Style.Add("display", "none")
                tdCounselSelfPayRea.Style.Add("display", "none")
            End If
        End If
    End Sub

    ' Added by Balkis on 12-Oct-2016 - To show EDI Rejected Reasons Report
    ''Added by Divyaeswari R on 17-Feb-2021 for changing Report calling path via ReportsWS webservice.
    Protected Sub imgInsInfoEDIReport_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs)
        Dim ParamList As String
        Dim OutFileName As String = ""
        ParamList = "+P_EDI_VOI_WORK_QUE_ID=" & hfInsInfoHisEDIWorkQueID.Value

        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "EDI_271", ParamList, "pdf")
        If OutFileName.Split("|")(0) = "SUCCESS" Then
            wsBackstage.ShowBlobDirFile(OutFileName.Split("|")(1))
        Else
            RadAjaxManager.GetCurrent(Me.Page).Alert(OutFileName.Split("|")(1))
        End If
    End Sub

    Protected Sub rcbPMSelfPayReason_OnSelectedIndexChanged(ByVal snder As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbPMSelfPayReason.SelectedIndexChanged
        If hfStudentid.Value <> "" Then
            If rcbPMSelfPayReason.SelectedValue <> "" Then
                stuBillPayOption("PM", rcbBillPM, rcbPMSelfPayReason)
            Else
                getBillPayOption()
            End If
        End If
    End Sub

    Protected Sub rcbAthSelfPayReason_OnSelectedIndexChanged(ByVal snder As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbAthSelfPayReason.SelectedIndexChanged
        If hfStudentid.Value <> "" Then
            If rcbAthSelfPayReason.SelectedValue <> "" Then
                stuBillPayOption("ADS", rcbBillADS, rcbAthSelfPayReason)
            Else
                getBillPayOption()
            End If
        End If
    End Sub

    Protected Sub rcbCounselSelfPayReason_OnSelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbCounselSelfPayReason.SelectedIndexChanged
        If hfStudentid.Value <> "" Then
            If rcbCounselSelfPayReason.SelectedValue <> "" Then
                stuBillPayOption("COUNSEL", rcbBillCOUNSEL, rcbCounselSelfPayReason)
            Else
                getBillPayOption()
            End If
        End If
    End Sub

    Private Sub stuBillPayOption(ByVal ChagedBillApp As String, ByVal rcbBillOption As RadComboBox, ByVal rcbSelfPayReason As RadComboBox)
        Try
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db")))
            con.Open()
            cmd = New OracleCommand("STU_PKG.MNG_STU_BILL_PAY_OPT", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_APP_NAME", OracleType.VarChar, 60).Value = ChagedBillApp
            cmd.Parameters.Add("P_STU_ID", OracleType.VarChar, 60).Value = hfStudentid.Value
            cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.VarChar, 60).Value = DBNull.Value
            cmd.Parameters.Add("P_BILL_PAY_OPTION", OracleType.VarChar, 10).Value = IIf(rcbBillOption.Text = "Bill Insurance", "INSURANCE", "SELFPAY")
            cmd.Parameters.Add("P_SELFPAY_REA_ID", OracleType.Number, 10).Value = rcbSelfPayReason.SelectedValue

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            cmd.Dispose()
            con.Close()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()                '' Added by Anusha S On 02-Apr-2020
            If ErrMsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.ToString.Replace("""", "'"))

            End If
            getBillPayOption()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))

        Finally
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try
    End Sub

    Protected Sub rbBillPayOption_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbBillADS.Click, rbBillCOUNSEL.Click, rbBillPM.Click
        IndexChanged = "True"
        If hfStudentid.Value <> "" Then
            Dim ChagedBillApp As String = TryCast(sender, RadButton).ID.Replace("rbBill", "")
            If rcbBillCOUNSEL.SelectedValue = "SELFPAY" Then
                tdCounselSelfPay.Style.Add("display", "")
                tdCounselSelfPayRea.Style.Add("display", "")
            Else
                tdCounselSelfPay.Style.Add("display", "none")
                tdCounselSelfPayRea.Style.Add("display", "none")
            End If
            If rcbBillADS.SelectedValue = "SELFPAY" Then
                tdAthleteReason.Style.Add("display", "")
                tdAthSelfpayReason.Style.Add("display", "")
            Else
                tdAthleteReason.Style.Add("display", "none")
                tdAthSelfpayReason.Style.Add("display", "none")
            End If
            If rcbBillPM.SelectedValue = "SELFPAY" Then
                tdPMReason.Style.Add("display", "")
                tdPMSelfpayReason.Style.Add("display", "")
            Else
                tdPMReason.Style.Add("display", "none")
                tdPMSelfpayReason.Style.Add("display", "none")
            End If


            Try
                con = New OracleConnection(l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db")))
                con.Open()
                cmd = New OracleCommand("STU_PKG.MNG_STU_BILL_PAY_OPT", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_APP_NAME", OracleType.VarChar, 60).Value = ChagedBillApp
                cmd.Parameters.Add("P_STU_ID", OracleType.VarChar, 60).Value = hfStudentid.Value
                cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.VarChar, 60).Value = DBNull.Value
                cmd.Parameters.Add("P_BILL_PAY_OPTION", OracleType.VarChar, 10).Value = "INSURANCE"
                cmd.Parameters.Add("P_SELFPAY_REA_ID", OracleType.Number, 10).Value = DBNull.Value
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                cmd.Dispose()
                con.Close()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()                    '' Added by Anusha S On 02-Apr-2020
                If ErrMsg.Value <> "SUCCESS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
                End If
                getBillPayOption()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))

            Finally
                If CBool(con.State) Then
                    cmd.Dispose()
                    con.Close()
                End If
            End Try
        End If
    End Sub
End Class
