<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReconcileBill.aspx.vb"
    Inherits="Reconciliation_ReconcileBillNew" %>

<%@ Register Src="~/Tools/ucReconcileBillNew.ascx" TagName="ucReconcileBill" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucReconciliationGroup.ascx" TagName="ucReconciliationGroup"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .RadGrid .rgBatchChanged
        {
            text-transform: uppercase !important;
        }
    </style>
</head>
<body>
    <form id="fmReconcileBill" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmReconcileBill" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpReconBill" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramReconBill" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblReconcileBill">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblReconcileBill" LoadingPanelID="ralpReconBill" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbReconcileBill" runat="server">
            <script type="text/javascript">
                var SaveClick = "Yes";
                var alertFlag = "YES";
                var IsInsert = false;
                var LeftClick = "N";
                var Coverage = "", PlanType = "", SSN = "";
                var currentEditRow;
                var ErrorFlag = "N";
                var updateErrorFlag = "N";
                var nextRowFlag = "N";
                var TotRec = 0;
                var NewRecLength = "";
                var sortExpressionsAsSQLDet, filterExpressionsAsSQLDet;
                var EcsBillFlag = "Y";
                var DetailXml = "";
                userDeletedFlag = "Y";
                var CurrentPageSize = "";
                var selFirstDtlFlag = "Y";
                var focusFlag = "N";
                var pageIndexChangeFlag = "N";
                var CurrentPageIndex = "";
                var updateChangeModeFlag = "N";
                var selectedBilRecDtlID = "";
                var InsModeFlag = "N";                
                function pageLoad() {                   
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    if ($telerik.findElement($find("<%= rgBilRecDetails.ClientID %>").get_element(), "lnkDetShowFilter").innerHTML == "Hide Filter") {
                        $telerik.findElement($find("<%= rgBilRecDetails.ClientID %>").get_element(), "lnkDetShowFilter").click();
                    }
                }

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function imgFind_OnClientClick(sender) {                    
                    if ($find("rgBilRecDetails").get_masterTableView().get_dataItems().length != 0) {
                        //insert & update to check condition
                        if (($find("rgBilRecDetails").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView()) == true) || (document.getElementById("<%= hfOldStatus.ClientID %>").value != $find("<%= rcbStatusED.ClientID %>").get_value())) {
                            alert("Please save or cancel the changes.");
                            return false;
                        }                       
                    }                   
                    //To clear footer items and record text
                    document.getElementById("<%= lblTotRec.ClientID %>").innerHTML = "";
                    $telerik.findElement(document, "lblFooterEcsBillAmt").innerHTML = "";
                    $telerik.findElement(document, "lblFooterCarPayAmt").innerHTML = "";
                    $telerik.findElement(document, "lblFooterEcsRecAmt").innerHTML = "";
                    $find("<%= ucReconcileBill.ClientID %>_rwFindReconGroup_C_rgReconcileGroup").get_masterTableView().set_currentPageIndex(0);
                    ucSearchReconGroupResult();
                    hdrCtrlsEnable();
                    hdrCtrlsVisible();
                    return false;                   
                }

                function hdrCtrlsVisible() {
                    document.getElementById("<%= imgbtnAdd.ClientID %>").style.visibility = "";
                    $find("<%= rbSave.ClientID %>").get_element().style.display = "none";
                    $find("<%= rbUpdate.ClientID %>").get_element().style.display = "";
                    $find("<%= rbDelete.ClientID %>").set_visible(true);
                }

                function imgbtnAdd_OnClientClick(sender) {
                    if ($find("rgBilRecDetails").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("rgBilRecDetails").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView()) == true) || (document.getElementById("<%= hfOldStatus.ClientID %>").value != $find("<%= rcbStatusED.ClientID %>").get_value())) {
                            alert("Please save or cancel the changes.");
                            return false;
                        }
                        else {
                            $find("<%= ralpReconBill.ClientID %>").show("<%= tblReconcileBill.ClientID %>");
                            document.getElementById("<%= ucReconciliationGroup.ClientID %>" + "_hfBillReconcile").value = "Y";
                            //To clear footer items and record text
                            document.getElementById("<%= lblTotRec.ClientID %>").innerHTML = "";
                            $telerik.findElement(document, "lblFooterEcsBillAmt").innerHTML = "";
                            $telerik.findElement(document, "lblFooterCarPayAmt").innerHTML = "";
                            $telerik.findElement(document, "lblFooterEcsRecAmt").innerHTML = "";
                            document.getElementById("<%= cbAuditIT.ClientID %>").checked = false;
                            clearHdrItems();
                            EmptyDetailGrid();
                            hdrCtrlsEnable();
                            document.getElementById("<%= imgbtnAdd.ClientID %>").style.visibility = "hidden";
                            $find("<%=ucReconciliationGroup.ClientID %>" + "_rcbGroup").enable();
                            $find("<%= rcbCarrierIT.ClientID %>").enable();
                            EcsBillFlag = "Y";
                            $find("<%= rdpECSBilDateIT.ClientID%>").set_enabled(true);
                            $find("<%= rcbStatusED.ClientID%>").findItemByValue("NEW").select();
                            document.getElementById("<%= hfOldStatus.ClientID %>").value = "";
                            $find("<%= rcbStatusED.ClientID%>").findItemByValue("PAID").disable();
                            $find("<%= rbSave.ClientID %>").get_element().style.display = "";
                            $find("<%= rbUpdate.ClientID %>").get_element().style.display = "none";
                            $find("<%= rbDelete.ClientID %>").set_visible(false);

                            wsBackStage.GetServerCurrentDate(GetServerCurrentDateSuccess, GetServerCurrentDateFailure)

                            function GetServerCurrentDateSuccess(result) {
                                EcsBillFlag = "N";
                                $find("<%= rdpECSBilDateIT.ClientID %>").set_selectedDate(new Date(result.getFullYear(), result.getMonth(), 1));
                                $find("<%= rdpCarBilDateED.ClientID %>").set_selectedDate(new Date(result.getFullYear(), result.getMonth(), 1));
                                EcsBillFlag = "Y";
                                $find("<%= ralpReconBill.ClientID %>").hide("<%= tblReconcileBill.ClientID %>");
                            }

                            function GetServerCurrentDateFailure(result) {
                                $find("<%= rdpECSBilDateIT.ClientID %>").set_selectedDate("");
                                $find("<%= rdpCarBilDateED.ClientID %>").set_selectedDate("");
                                $find("<%= ralpReconBill.ClientID %>").hide("<%= tblReconcileBill.ClientID %>");
                                alert(result.get_message());
                            }
                            EcsBillFlag = "N";
                            return false;
                        }
                    }
                    else {
                        $find("<%= ralpReconBill.ClientID %>").show("<%= tblReconcileBill.ClientID %>");
                        document.getElementById("<%= ucReconciliationGroup.ClientID %>" + "_hfBillReconcile").value = "Y";
                        //To clear footer items and record text
                        document.getElementById("<%= lblTotRec.ClientID %>").innerHTML = "";
                        $telerik.findElement(document, "lblFooterEcsBillAmt").innerHTML = "";
                        $telerik.findElement(document, "lblFooterCarPayAmt").innerHTML = "";
                        $telerik.findElement(document, "lblFooterEcsRecAmt").innerHTML = "";
                        clearHdrItems();
                        EmptyDetailGrid();
                        hdrCtrlsEnable();
                        document.getElementById("<%= imgbtnAdd.ClientID %>").style.visibility = "hidden";
                        $find("<%=ucReconciliationGroup.ClientID %>" + "_rcbGroup").enable();
                        $find("<%= rcbCarrierIT.ClientID %>").enable();
                        EcsBillFlag = "Y";
                        $find("<%= rdpECSBilDateIT.ClientID%>").set_enabled(true);
                        $find("<%= rcbStatusED.ClientID%>").findItemByValue("NEW").select();
                        $find("<%= rcbStatusED.ClientID%>").findItemByValue("PAID").disable();
                        $find("<%= rbSave.ClientID %>").get_element().style.display = "";
                        $find("<%= rbUpdate.ClientID %>").get_element().style.display = "none";
                        $find("<%= rbDelete.ClientID %>").set_visible(false);

                        wsBackStage.GetServerCurrentDate(GetServerCurrentDateSuccess, GetServerCurrentDateFailure)

                        function GetServerCurrentDateSuccess(result) {
                            EcsBillFlag = "N";
                            $find("<%= rdpECSBilDateIT.ClientID %>").set_selectedDate(new Date(result.getFullYear(), result.getMonth(), 1));
                            $find("<%= rdpCarBilDateED.ClientID %>").set_selectedDate(new Date(result.getFullYear(), result.getMonth(), 1));
                            EcsBillFlag = "Y";
                            $find("<%= ralpReconBill.ClientID %>").hide("<%= tblReconcileBill.ClientID %>");
                        }

                        function GetServerCurrentDateFailure(result) {
                            $find("<%= rdpECSBilDateIT.ClientID %>").set_selectedDate("");
                            $find("<%= rdpCarBilDateED.ClientID %>").set_selectedDate("");
                            $find("<%= ralpReconBill.ClientID %>").hide("<%= tblReconcileBill.ClientID %>");
                            alert(result.get_message());
                        }
                        EcsBillFlag = "N";
                        return false;
                    }
                }

                function hdrCtrlsEnable() {
                    $find("<%= rcbStatusED.ClientID %>").enable();
                    $find("<%= rntCarBilAmtED.ClientID %>").get_element().readOnly = false;
                    $find("<%= rtbCarRefNoED.ClientID %>").get_element().readOnly = false;
                    document.getElementById("<%= cbAuditIT.ClientID %>").disabled = false;
                    $find("<%= rdpCarBilDateED.ClientID %>").set_enabled(true);
                    $find("<%= rdpECSBilDateIT.ClientID %>").set_enabled(true);
                    $find("<%= rcbAddressED.ClientID %>").enable();
                    $find("<%= rbUpdate.ClientID %>").set_enabled(true);
                    $find("<%= rbCancel.ClientID %>").set_enabled(true);
                    $find("<%= rbDelete.ClientID %>").set_enabled(true);
                }

                function hdrCtrlsDisable() {
                    $find("<%=ucReconciliationGroup.ClientID %>" + "_rcbGroup").disable();
                    $find("<%= rcbCarrierIT.ClientID %>").disable();
                    $find("<%= rcbStatusED.ClientID %>").disable();
                    $find("<%= rntCarBilAmtED.ClientID %>").get_element().readOnly = true;
                    $find("<%= rtbCarRefNoED.ClientID %>").get_element().readOnly = true;
                    document.getElementById("<%= cbAuditIT.ClientID %>").disabled = true;
                    $find("<%= rdpCarBilDateED.ClientID %>").set_enabled(false);
                    $find("<%= rdpECSBilDateIT.ClientID %>").set_enabled(false);
                    $find("<%= rcbAddressED.ClientID %>").disable();
                    $find("<%= rbUpdate.ClientID %>").set_enabled(false);
                    $find("<%= rbCancel.ClientID %>").set_enabled(false);
                    $find("<%= rbDelete.ClientID %>").set_enabled(false);
                }

                function ucSearchReconGroupReturn(GrpNum, GrpID, BillRecHdrID, Name, ECSBillDate, Status, AuditFlag, CarBillDate, CarBillNum, CarBillAmt, Carrier, CarPtyID, AddID, CarRefNo, AudFlag, PayAmtType, CarPayID) {
                    $find("<%= ralpReconBill.ClientID %>").show("<%= tblReconcileBill.ClientID %>");
                    document.getElementById("<%= hfBilRecHdrID.ClientID %>").value = BillRecHdrID;
                    document.getElementById('<%= hfInsCarPtyID.ClientID %>').value = CarPtyID;
                    document.getElementById('<%= hfBilRecGrpID.ClientID %>').value = GrpID;
                    document.getElementById('<%= hfAddID.ClientID %>').value = AddID;
                    document.getElementById('<%= hfCarPayID.ClientID %>').value = CarPayID;
                    $find("<%=ucReconciliationGroup.ClientID %>" + "_rcbGroup").disable();
                    $find("<%=ucReconciliationGroup.ClientID %>" + "_rcbGroup").set_text(GrpNum);
                    $find("<%= rtbGroupED.ClientID%>").set_value(Name);
                    $find("<%= rcbCarrierIT.ClientID %>").set_text(Carrier);
                    $find("<%= rcbCarrierIT.ClientID %>").set_value(CarPtyID);
                    $find("<%= rcbCarrierIT.ClientID %>").disable();
                    EcsBillFlag = "N";
                    $find("<%= rdpECSBilDateIT.ClientID %>").set_selectedDate(new Date(ECSBillDate));
                    EcsBillFlag = "Y";
                    $find("<%= rdpECSBilDateIT.ClientID %>").set_enabled(false);
                    $find("<%= rcbStatusED.ClientID%>").findItemByValue(Status).select();
                    document.getElementById("<%= hfOldStatus.ClientID %>").value = Status;
                    $find("<%= rcbStatusED.ClientID%>").findItemByValue("PAID").disable();
                    $find("<%= rdpCarBilDateED.ClientID%>").set_selectedDate(new Date(CarBillDate));
                    $find("<%= rntCarBilAmtED.ClientID%>").set_value(CarBillAmt);
                    $find("<%= rtbCarRefNoED.ClientID%>").set_value(CarRefNo);
                    $find("<%= rtbMatchBillED.ClientID%>").set_value(PayAmtType);
                    $find("<%= rcbAddressED.ClientID%>").requestItems();
                    $find("<%= rcbAddressED.ClientID%>").set_value(AddID);
                    if (AudFlag == "Y") {
                        document.getElementById("<%= cbAuditIT.ClientID %>").checked = true;
                    }
                    else {
                        document.getElementById("<%= cbAuditIT.ClientID %>").checked = false;
                    }
                    PageMethods.GetAddresses(AddID, CarPtyID, GetAddressSuccess, GetAddressFailure)
                    function GetAddressSuccess(result) {                      
                        if (result.split("~")[0] != "SUCCESS") {
                            if (result != "") {
                                alert(result);
                            }
                        }
                        else {
                            $find("<%= rcbAddressED.ClientID%>").set_value(result.split("~")[1]);
                            $find("<%= rcbAddressED.ClientID%>").set_text(result.split("~")[2]);


                            // ' --------- Update received amount in details Started -----------'
                            if ($find("<%= rcbStatusED.ClientID%>").get_value() == "RECONCILED") {
                                UpdRecAmtDet();
                            }
                            else {

                                var grid = $find("<%= rgBilRecDetails.ClientID %>");
                                var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                                var last_name = $telerik.findElement(filterRow[0], "last_name");
                                var first_name = $telerik.findElement(filterRow[0], "first_name");
                                var ecs_bill_amt = $telerik.findElement(filterRow[0], "ecs_bill_amt");
                                var carrier_payable_amt = $telerik.findElement(filterRow[0], "carrier_payable_amt");
                                var ecs_coverage = $telerik.findElement(filterRow[0], "ecs_coverage");
                                var ecs_plan_type = $telerik.findElement(filterRow[0], "ecs_plan_type");
                                var SSN = $telerik.findElement(filterRow[0], "SSN");
                                var bil_rec_chg_code = $telerik.findElement(filterRow[0], "bil_rec_chg_code");
                                var recon_comment = $telerik.findElement(filterRow[0], "recon_comment");
                                var rcbECSCobraFlag = $telerik.findElement(filterRow[0], "rcbECSCobraFlag");
                                var ecs_salary = $telerik.findElement(filterRow[0], "ecs_salary");
                                var ecs_benefit_volume = $telerik.findElement(filterRow[0], "ecs_benefit_volume");
                                var ecs_bill_type = $telerik.findElement(filterRow[0], "ecs_bill_type");
                                var ecs_bill_period_from = $telerik.findElement(filterRow[0], "ecs_bill_period_from");
                                var ecs_bill_period_upto = $telerik.findElement(filterRow[0], "ecs_bill_period_upto");
                                var ecs_received_amt = $telerik.findElement(filterRow[0], "ecs_received_amt");
                                var user_action_status = $telerik.findElement(filterRow[0], "user_action_status");
                                var user_record_action = $telerik.findElement(filterRow[0], "user_record_action");

                                grid.get_masterTableView().get_filterExpressions().clear();

                                last_name.value = "";
                                first_name.value = "";
                                ecs_bill_amt.value = "";
                                carrier_payable_amt.value = "";
                                ecs_coverage.value = "";
                                ecs_plan_type.value = "";
                                SSN.value = "";
                                bil_rec_chg_code.value = "";
                                recon_comment.value = "";
                                if (rcbECSCobraFlag.value != "All")
                                    rcbECSCobraFlag.findItemByText("All").select();
                                ecs_salary.value = "";
                                ecs_benefit_volume.value = "";
                                ecs_bill_type.value = "";
                                ecs_bill_period_from.value = "";
                                ecs_bill_period_upto.value = "";
                                ecs_received_amt.value = "";
                                user_action_status.value = "";
                                user_record_action.value = "";
                                BindBillDetails();
                                return false;
                            }
                        }
                    }
                    function GetAddressFailure(result) {
                        alert(result.get_message());
                    }
                }

                // ' --------- Update received amount in details Started -----------'

                function UpdRecAmtDet() {
                    var BilRecHdrID = document.getElementById("<%= hfBilRecHdrID.ClientID %>").value;
                    PageMethods.UpdRecAmtDetails(BilRecHdrID, UpdRecAmtDetailsSuccess, UpdRecAmtDetailsFailure)

                    function UpdRecAmtDetailsSuccess(result) {
                        if (result.split("|")[0] != "SUCCESS") {
                            alert(result.split("|")[1]);
                        }
                        else {
                            BindBillDetails();
                        }
                    }

                    function UpdRecAmtDetailsFailure(result) {
                        alert(result.get_message());
                    }
                }

                // ' --------- Update received amount in details End -----------'

                function clearHdrItems() {
                    document.getElementById("<%= hfBilRecHdrID.ClientID %>").value = "";
                    document.getElementById('<%= hfInsCarPtyID.ClientID %>').value = "";
                    document.getElementById('<%= hfBilRecGrpID.ClientID %>').value = "";
                    document.getElementById('<%= hfAddID.ClientID %>').value = "";
                    document.getElementById('<%= hfCarPayID.ClientID %>').value = "";
                    $find("<%=ucReconciliationGroup.ClientID %>" + "_rcbGroup").clearSelection("");
                    $find("<%=ucReconciliationGroup.ClientID %>" + "_rcbGroup").clearItems();
                    $find("<%= rtbGroupED.ClientID%>").set_value("");
                    $find("<%= rcbStatusED.ClientID%>").clearSelection("");
                    $find("<%= rcbCarrierIT.ClientID %>").clearSelection("");
                    $find("<%= rcbCarrierIT.ClientID %>").clearItems();
                    $find("<%= rcbStatusED.ClientID%>").set_value("");
                    $find("<%= rntCarBilAmtED.ClientID%>").set_value("");
                    $find("<%= rtbCarRefNoED.ClientID%>").set_value("");
                    $find("<%= rtbMatchBillED.ClientID%>").set_value("");
                    $find("<%= rcbAddressED.ClientID%>").clearSelection("");
                    $find("<%= rcbAddressED.ClientID%>").clearItems();
                }

                function EmptyDetailGrid() {
                    var rgBilRecDetails = $find("<%= rgBilRecDetails.ClientID%>").get_masterTableView();
                    rgBilRecDetails.set_virtualItemCount(0);
                    rgBilRecDetails.set_dataSource(new Array());
                    rgBilRecDetails.dataBind();
                    if ($find("<%= rlbReconcileBill.ClientID %>") != null) {
                        ClearBatchEditingChanges($find("<%= rgBilRecDetails.ClientID %>"));
                    }
                    var scrollArea = $find("<%= rgBilRecDetails.ClientID %>").GridDataDiv;
                    scrollArea.style.height = "40px"
                }

                function BindBillDetails() {
                    var rgBilRecDetails = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView();
                    var BilRecHdrID = document.getElementById("<%= hfBilRecHdrID.ClientID %>").value;
                    rgBilRecDetails.clearSelectedItems();

                    var grid = $find("<%= rgBilRecDetails.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    var last_name = $telerik.findElement(filterRow[0], "last_name");
                    var first_name = $telerik.findElement(filterRow[0], "first_name");
                    var ecs_bill_amt = $telerik.findElement(filterRow[0], "ecs_bill_amt");
                    var carrier_payable_amt = $telerik.findElement(filterRow[0], "carrier_payable_amt");
                    var ecs_coverage = $telerik.findElement(filterRow[0], "ecs_coverage");
                    var ecs_plan_type = $telerik.findElement(filterRow[0], "ecs_plan_type");
                    var SSN = $telerik.findElement(filterRow[0], "SSN");
                    var bil_rec_chg_code = $telerik.findElement(filterRow[0], "bil_rec_chg_code");
                    var recon_comment = $telerik.findElement(filterRow[0], "recon_comment");
                    var rcbECSCobraFlag = $telerik.findElement(filterRow[0], "rcbECSCobraFlag");
                    var ecs_salary = $telerik.findElement(filterRow[0], "ecs_salary");
                    var ecs_benefit_volume = $telerik.findElement(filterRow[0], "ecs_benefit_volume");
                    var ecs_bill_type = $telerik.findElement(filterRow[0], "ecs_bill_type");
                    var ecs_bill_period_from = $telerik.findElement(filterRow[0], "ecs_bill_period_from");
                    var ecs_bill_period_upto = $telerik.findElement(filterRow[0], "ecs_bill_period_upto");
                    var ecs_received_amt = $telerik.findElement(filterRow[0], "ecs_received_amt");
                    var user_action_status = $telerik.findElement(filterRow[0], "user_action_status");
                    var user_record_action = $telerik.findElement(filterRow[0], "user_record_action");

                    var sortExpressions = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_sortExpressions();
                    var filterExpressions = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_filterExpressions();

                    sortExpressionsAsSQLDet = sortExpressions.toString();
                    filterExpressionsAsSQLDet = filterExpressions.toString();
                    ClearBatchEditingChanges($find("<%= rgBilRecDetails.ClientID %>"));
                    var pageIndex = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_currentPageIndex();
                    var pageSize = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_pageSize();
                    DeleteNegativeIndexItem($find("<%= rgBilRecDetails.ClientID %>"));
                    document.getElementById("<%= lblTotRec.ClientID %>").innerHTML = "";
                    $telerik.findElement(document, "lblFooterEcsBillAmt").innerHTML = "";
                    $telerik.findElement(document, "lblFooterCarPayAmt").innerHTML = "";
                    $telerik.findElement(document, "lblFooterEcsRecAmt").innerHTML = "";
                    PageMethods.ShowBillDetails(InsModeFlag, selectedBilRecDtlID, BilRecHdrID, pageIndex, pageSize, sortExpressionsAsSQLDet, filterExpressionsAsSQLDet, filterExpressions.toList(), ShowBillDetailsSuccess, ShowBillDetailsFailure)
                }

                function ShowBillDetailsSuccess(result) {
                    var rgBilRecDetails = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {                            
                            document.getElementById("<%= hfBilDetailCount.ClientID %>").value = result[0].RowCount;
                            rgBilRecDetails.set_virtualItemCount(result[0].RowCount);
                            rgBilRecDetails.set_dataSource(result);
                            rgBilRecDetails.dataBind();                            
                            if (result[0].currentPageIndex > 0) {
                                pageIndexChangeFlag = "Y";                                
                                document.getElementsByClassName("rgWrap rgNumPart")[1].firstElementChild.children[result[0].currentPageIndex].click();
                            }
                            pageIndexChangeFlag = "N";
                            document.getElementById("<%= hfBilDtlId.ClientID %>").value = "";
                            selectedBilRecDtlID = "";
                            InsModeFlag = "N";
                            rgBilRecDetails_OnGridCreated($find("<%= rgBilRecDetails.ClientID %>"), '');
                            CurrentPageSize = (parseInt(rgBilRecDetails.get_currentPageIndex()) * parseInt(rgBilRecDetails.get_pageSize()));
                            if (selFirstDtlFlag == "Y") {
                                rgBilRecDetails.clearSelectedItems();
                                rgBilRecDetails.selectItem(rgBilRecDetails.get_dataItems()[0].get_element());
                            }
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        document.getElementById("<%= hfBilDetailCount.ClientID %>").value = "";
                        $find("<%= ralpReconBill.ClientID %>").hide("<%= tblReconcileBill.ClientID %>");
                        EmptyDetailGrid();
                    }
                    selFirstDtlFlag = "Y";
                    $find("<%= ralpReconBill.ClientID %>").hide("<%= tblReconcileBill.ClientID %>");
                }
                function ShowBillDetailsFailure(result) {
                    $find("<%= ralpReconBill.ClientID %>").hide("<%= tblReconcileBill.ClientID %>");
                    alert(result.get_message());
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    var rtbGroupED = $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rtbGroupED"));
                    if (sender.get_selectedItem() != null) {
                        var cbgrpName = sender.get_selectedItem().get_attributes().getAttribute("name");
                        rtbGroupED.set_value(cbgrpName);
                        document.getElementById("<%= hfInsBilRecGrpID.ClientID %>").value = sender.get_value();

                        document.getElementById('<%= hfInsCarPtyID.ClientID %>').value = "";
                        $find("<%= rcbCarrierIT.ClientID %>").clearSelection("");
                        $find("<%= rcbCarrierIT.ClientID %>").clearItems();

                        $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rcbStatusED")).findItemByValue("NEW").select();

                        wsBackStage.GetServerCurrentDate(GetServerCurrentDateSuccess, GetServerCurrentDateFailure)

                        function GetServerCurrentDateSuccess(result) {
                            EcsBillFlag = "N";
                            $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rdpECSBilDateIT")).set_selectedDate(new Date(result.getFullYear(), result.getMonth(), 1));
                            $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rdpCarBilDateED")).set_selectedDate(new Date(result.getFullYear(), result.getMonth(), 1));
                            EcsBillFlag = "Y";
                        }

                        function GetServerCurrentDateFailure(result) {
                            $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rdpECSBilDateIT")).set_selectedDate("");
                            $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rdpCarBilDateED")).set_selectedDate("");
                            alert(result.get_message());
                        }

                        document.getElementById('<%= hfCarPayID.ClientID %>').value = "";
                        $find("<%= rtbMatchBillED.ClientID%>").set_value("");
                        document.getElementById(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "cbAuditIT")).checked = false;
                        $find("<%= rntCarBilAmtED.ClientID%>").set_value("");
                        $find("<%= rtbCarRefNoED.ClientID%>").set_value("");
                        $find("<%= rcbAddressED.ClientID%>").clearSelection("");
                        $find("<%= rcbAddressED.ClientID%>").clearItems();
                        document.getElementById('<%= hfAddID.ClientID %>').value = "";
                    }
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        var rtbGroupED = $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rtbGroupED"));
                        var rcbCarrierIT = $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rcbCarrierIT"));
                        rtbGroupED.set_value("");
                        rcbCarrierIT.clearItems();
                        rcbCarrierIT.set_value("");
                        rcbCarrierIT.clearSelection();
                        document.getElementById("<%= hfInsBilRecGrpID.ClientID %>").value = "";
                        document.getElementById("<%= hfInsCarPtyID.ClientID %>").value = "";
                        document.getElementById("<%= hfCarPayID.ClientID %>").value = "";

                        wsBackStage.GetServerCurrentDate(GetServerCurrentDateSuccess, GetServerCurrentDateFailure)

                        function GetServerCurrentDateSuccess(result) {
                            EcsBillFlag = "N";
                            $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rdpECSBilDateIT")).set_selectedDate(new Date(result.getFullYear(), result.getMonth(), 1));
                            $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rdpCarBilDateED")).set_selectedDate(new Date(result.getFullYear(), result.getMonth(), 1));
                            EcsBillFlag = "Y";
                        }

                        function GetServerCurrentDateFailure(result) {
                            $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rdpECSBilDateIT")).set_selectedDate("");
                            $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rdpCarBilDateED")).set_selectedDate("");
                            alert(result.get_message());
                        }

                        $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rcbStatusED")).findItemByValue("NEW").select();

                        $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rtbMatchBillED")).set_value("");
                        document.getElementById(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "cbAuditIT")).checked = false;
                        $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rntCarBilAmtED")).set_value("");
                        $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rtbCarRefNoED")).set_value("");

                        $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rcbAddressED")).clearSelection("");
                        $find(sender.get_id().replace("ucReconciliationGroup_rcbGroup", "rcbAddressED")).clearItems();
                        document.getElementById("<%= hfAddID.ClientID %>").value = "";

                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbChgReason_OnClientKeyPressing(sender, args) {
                    // If use the down arrow this combo will open
                    if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                        sender.showDropDown();
                    }
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }                        
                    }
                }

                function rcbStatus_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbAddressED_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById("<%= hfAddID.ClientID %>").value = sender.get_value();
                    }
                }

                function rcbAddressED_OnClientDropDownClosed(sender, args) {
                    if (sender.get_selectedItem() == null) {
                        document.getElementById("<%= hfAddID.ClientID %>").value = "";
                    }
                }

                function rcbAddressED_OnClientItemsRequesting(sender, args) {
                    if ($find(sender.get_id().replace("rcbAddressED", "rcbCarrierIT")).get_value() == "") {
                        alert("Please select a Carrier");
                        args.set_cancel(true);
                    }
                    else {
                        args.get_context()["CarPtyID"] = document.getElementById('<%= hfInsCarPtyID.ClientID %>').value;
                        args.get_context()["P_ADD_ID"] = document.getElementById('<%= hfAddID.ClientID %>').value;
                    }
                }


                function rcbCarrierIT_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find(sender.get_id().replace("rcbCarrierIT", "rcbAddressED")).clearSelection("");
                        $find(sender.get_id().replace("rcbCarrierIT", "rcbAddressED")).clearItems();
                        document.getElementById("<%= hfInsCarPtyID.ClientID %>").value = sender.get_value();
                        document.getElementById("<%= hfCarPayID.ClientID %>").value = "";
                        $find(sender.get_id().replace("rcbCarrierIT", "rtbMatchBillED")).set_value("");
                    }
                }

                function rcbCarrierIT_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rcbAddressED.ClientID %>").clearSelection("");
                        $find("<%= rcbAddressED.ClientID %>").clearItems();
                        //                        $find(sender.get_id().replace("rcbCarrierIT", "rcbAddressED")).clearSelection("");
                        //                        $find(sender.get_id().replace("rcbCarrierIT", "rcbAddressED")).clearItems();
                        document.getElementById("<%= hfInsCarPtyID.ClientID %>").value = "";
                        document.getElementById('<%= hfCarPayID.ClientID %>').value = "";
                        $find("<%= rtbMatchBillED.ClientID%>").set_value("");
                    }
                }

                function rcbCarrierIT_OnClientItemsRequesting(sender, args) {
                    if ($find(sender.get_id().replace("rcbCarrierIT", "ucReconciliationGroup_rcbGroup")).get_value() == "") {
                        alert("Please select a Group");
                        args.set_cancel(true);
                    }
                    else {
                        args.get_context()["GrpID"] = $find(sender.get_id().replace("rcbCarrierIT", "ucReconciliationGroup_rcbGroup")).get_value();
                        args.get_context()["match"] = sender.get_text();
                    }
                }


                function rcbCarrierIT_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.get_items().getItem(0);
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert("Session Expired");
                                return false;
                            }
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbAddressED_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.get_items().getItem(0);
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert("Session Expired");
                                return false;
                            }
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rbDelete_OnClientClicking(sender, args) {
                    if (($find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView()) == true)) {
                        alert("Please save or cancel the changes.");
                        args.set_cancel(true);
                    }
                    else {
                        if (!confirm("Are you sure you want to delete this Bill Reconciliation?")) {
                            return false;
                        }
                        else {
                            $find("<%=ralpReconBill.ClientID %>").show("<%=tblReconcileBill.ClientID %>");
                            var BilRecHdrID = document.getElementById("<%= hfBilRecHdrID.ClientID %>").value;
                            var CarBillDate = "";
                            var CarBilNum = "";
                            var CarPolNum = "";
                            var EcsBillDate = "";
                            var HdrStaus = "";
                            var HdrGrpId = "";
                            var HdrCarPtyId = "";
                            var HdrCarPayId = "";
                            var CarBillAmt = "";
                            var CarBilDueDate = "";
                            var CarRefNo = "";
                            var HdrAddId = "";
                            var AudFlag = "";
                            var Mode = "DELETE";
                            PageMethods.InsUpdDelHdrs(BilRecHdrID, CarBillDate, CarBilNum, CarPolNum, EcsBillDate, HdrStaus, HdrGrpId, HdrCarPtyId, HdrCarPayId, CarBillAmt, CarBilDueDate, CarRefNo, HdrAddId, AudFlag, Mode, DeleteHdrsSuccess, DeleteHdrsFailure)
                            function DeleteHdrsSuccess(result) {
                                if (result.split("|")[0] != "SUCCESS") {
                                    alert(result);
                                    $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                                }
                                else {
                                    clearHdrItems();
                                    hdrCtrlsDisable();
                                    EmptyDetailGrid();
                                    $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                                }
                            }
                        }
                    }
                    function DeleteHdrsFailure(result) {
                        alert(result.get_message());
                        $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                    }
                }

                function rgBilRecDetails_OnGridCreated(sender, args) {
                    if (document.getElementById("<%= hfBilRecHdrID.ClientID %>").value == "") {
                        EmptyDetailGrid()
                    }
                    else {
                        var browserWinHeight;
                        if (typeof (window.innerWidth) == 'number') {
                            //Non-IE                  
                            browserWinHeight = window.innerHeight;
                        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            //IE 6+ in 'standards compliant mode'                   
                            browserWinHeight = document.documentElement.clientHeight;
                        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            //IE 4 compatible                  
                            browserWinHeight = document.body.clientHeight;
                        }
                        var otherCtrlHt = 350;
                        var decideHt = browserWinHeight - otherCtrlHt;

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";

                        }
                        if (sender != undefined) {

                            var frozenScroll = $get(sender.get_id() + "_Frozen");
                            var allColumns = sender.get_masterTableView().get_columns();
                            var scrollLeftOffset = 0;
                            var allColumnsWidth = new Array;

                            for (var i = 0; i < allColumns.length; i++) {
                                allColumnsWidth[i] = allColumns[i].get_element().offsetWidth;
                            }

                            $get(sender.get_id() + "_GridData").onscroll = function (e) {
                                for (var i = 0; i < allColumns.length; i++) {
                                    if (!allColumns[i].get_visible()) {
                                        scrollLeftOffset += allColumnsWidth[i];
                                    }
                                }
                                var thisScrollLeft = this.scrollLeft;
                                this.scrollLeft = 0;
                                if (thisScrollLeft > 0) {
                                    if ($find("rgBilRecDetails").GridDataDiv.clientWidth > 1000) {
                                        frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 200;
                                    }
                                    else {
                                        frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 330;
                                    }

                                }
                                scrollLeftOffset = 0;
                            }
                        }
                    }
                    if ($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rdpECSBilDateIT_OnValueChanging(sender, args) {
                    if (EcsBillFlag == "Y") {
                        if (document.getElementById("<%=hfInsCarPtyID.ClientID %>").value == "") {
                            alert("Please select carrier");
                            EcsBillFlag = "Y";
                            args.set_cancel(true);
                        }
                    }
                }

                function rdpECSBilDateIT_OnValueChanged(sender, args) {
                    if (EcsBillFlag == "Y") {
                        var GrpID = document.getElementById("<%=hfInsBilRecGrpID.ClientID %>").value;
                        var CarPtyID = document.getElementById("<%=hfInsCarPtyID.ClientID %>").value;
                        if (sender.get_selectedDate() != null) {
                            var ECSBildate = sender.get_selectedDate().format("dd-MMM-yyyy");
                            $find("<%= rdpCarBilDateED.ClientID %>").set_selectedDate(new Date(sender.get_selectedDate().getFullYear(), sender.get_selectedDate().getMonth(), sender.get_selectedDate().getDate())); 
                            PageMethods.GetBillReconValues(GrpID, CarPtyID, ECSBildate, GetBillReconSuccess, GetBillReconFailure)
                            function GetBillReconSuccess(result) {
                                if (result != "SUCCESS") {
                                    $find(sender.get_id().replace("rdpECSBilDateIT_dateInput", "rtbMatchBillED")).set_value("");
                                    document.getElementById("<%= hfCarPayID.ClientID %>").value = "";
                                    alert(result);
                                }
                                else {
                                    PageMethods.GetPayAmtType(GrpID, CarPtyID, ECSBildate, GetPayAmtSuccess, GetPayAmtFailure)
                                    function GetPayAmtSuccess(result) {
                                        if (result.split("|")[0] != "SUCCESS") {
                                            $find(sender.get_id().replace("rdpECSBilDateIT_dateInput", "rtbMatchBillED")).set_value("");
                                            document.getElementById("<%= hfCarPayID.ClientID %>").value = "";
                                            alert(result);
                                        }
                                        else {
                                            $find(sender.get_id().replace("rdpECSBilDateIT_dateInput", "rtbMatchBillED")).set_value(result.split("|")[2]);
                                            document.getElementById("<%= hfCarPayID.ClientID %>").value = result.split("|")[1];
                                        }

                                    }
                                    function GetPayAmtFailure(result) {
                                        alert(result.get_message());
                                    }
                                }
                            }

                            function GetBillReconFailure(result) {
                                alert(result.get_message());
                            }
                        }
                    }
                }

                function rbSave_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgrdfReconcileBill")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        var rcbCarrierIT = $find(sender.get_id().replace("rbSave", "rcbCarrierIT"));
                        var rcbAddressED = $find(sender.get_id().replace("rbSave", "rcbAddressED"));
                        var rcbGroup = $find(sender.get_id().replace("rbSave", "ucReconciliationGroup_rcbGroup"));
                        if ($find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes.");
                            args.set_cancel(true);
                        }
                        if (rcbGroup.get_value() == "") {
                            alert("Please select a Group");
                            return false;
                        }
                        else if (rcbCarrierIT.get_value() == "") {
                            alert("Please select a Carrier");
                            return false;
                        }
                        else if (rcbAddressED.get_value() == "") {
                            alert("Please select Payable To");
                            return false;
                        }
                        if (SaveClick == "Yes") {
                            if (args.get_commandName() == "PerformInsert") {
                                document.getElementById("<%= hfOldStatus.ClientID %>").value = $find("<%= rcbStatusED.ClientID %>").get_value();
                                $find("<%=ralpReconBill.ClientID %>").show("<%=tblReconcileBill.ClientID %>");
                                var GrpID = document.getElementById("<%=hfInsBilRecGrpID.ClientID %>").value;
                                var CarPtyID = document.getElementById("<%=hfInsCarPtyID.ClientID %>").value;
                                var ECSBildate = $find(sender.get_id().replace("rbSave", "rdpECSBilDateIT")).get_selectedDate().format("dd-MMM-yyyy");
                                if (GrpID != "") {
                                    args.set_cancel(true);
                                    PageMethods.GetBillReconValues(GrpID, CarPtyID, ECSBildate, GetBillReconSuccess, GetBillReconFailure)
                                    function GetBillReconSuccess(result) {
                                        if (result != "SUCCESS") {
                                            $find(sender.get_id().replace("rbSave", "rtbMatchBillED")).set_value("");
                                            document.getElementById("<%= hfCarPayID.ClientID %>").value = "";
                                            alert(result);
                                            $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                                        }
                                        else {
                                            PageMethods.GetPayAmtType(GrpID, CarPtyID, ECSBildate, GetPayAmtSuccess, GetPayAmtFailure)
                                            function GetPayAmtSuccess(result) {
                                                if (result.split("|")[0] != "SUCCESS") {
                                                    $find(sender.get_id().replace("rbSave", "rtbMatchBillED")).set_value("");
                                                    document.getElementById("<%= hfCarPayID.ClientID %>").value = "";
                                                    alert(result);
                                                    $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                                                }
                                                else {
                                                    $find(sender.get_id().replace("rbSave", "rtbMatchBillED")).set_value(result.split("|")[2]);
                                                    document.getElementById("<%= hfCarPayID.ClientID %>").value = result.split("|")[1];
                                                    SaveClick = "No";
                                                    $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                                                    //                                                sender.click();
                                                    // ********** Save Bill Hdrs Start **********************
                                                    var CarBillDate = $find("<%= rdpCarBilDateED.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                                                    var CarBilNum = "";
                                                    var CarPolNum = "";
                                                    var EcsBillDate = $find("<%= rdpECSBilDateIT.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                                                    var HdrStaus = $find("<%= rcbStatusED.ClientID %>").get_value();
                                                    var HdrGrpId = document.getElementById("<%= hfInsBilRecGrpID.ClientID %>").value;
                                                    var HdrCarPtyId = document.getElementById("<%= hfInsCarPtyID.ClientID %>").value;
                                                    var HdrCarPayId = document.getElementById("<%= hfCarPayID.ClientID %>").value;
                                                    var CarBillAmt = $find("<%= rntCarBilAmtED.ClientID %>").get_value();
                                                    var CarBilDueDate = "";
                                                    var CarRefNo = $find("<%= rtbCarRefNoED.ClientID %>").get_value();
                                                    var HdrAddId = $find("<%= rcbAddressED.ClientID %>").get_value();
                                                    var AudFlag = document.getElementById("<%= cbAuditIT.ClientID %>").checked;
                                                    var BilRecHdrId = "";
                                                    var Mode = "INSERT";
                                                    PageMethods.InsUpdDelHdrs(BilRecHdrId, CarBillDate, CarBilNum, CarPolNum, EcsBillDate, HdrStaus, HdrGrpId, HdrCarPtyId, HdrCarPayId, CarBillAmt, CarBilDueDate, CarRefNo, HdrAddId, AudFlag, Mode, SaveHdrsSuccess, SaveHdrsFailure)
                                                    function SaveHdrsSuccess(result) {
                                                        if (result.split("|")[0] != "SUCCESS") {
                                                            alert(result);
                                                            document.getElementById("<%= hfBilRecHdrID.ClientID %>").value = "";
                                                            $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                                                        }
                                                        else {
                                                            $find("<%=ucReconciliationGroup.ClientID %>" + "_rcbGroup").disable();
                                                            $find("<%= rcbCarrierIT.ClientID %>").disable();
                                                            $find("<%= rdpECSBilDateIT.ClientID %>").set_enabled(false);
                                                            document.getElementById("<%= hfBilRecHdrID.ClientID %>").value = result.split("|")[1];
                                                            // ********** Save Bill Hdrs End ********************

                                                            // ********** Pop up Details Record start ***************
                                                            var BillHdrsID = document.getElementById("<%= hfBilRecHdrID.ClientID %>").value;
                                                            PageMethods.PopDetails(BillHdrsID, PopDetailsSuccess, PopDetailsFailure)
                                                            function PopDetailsSuccess(result) {
                                                                if (result != "SUCCESS") {
                                                                    alert(result);
                                                                }
                                                                else {
                                                                    $find("<%=ralpReconBill.ClientID %>").show("<%=tblReconcileBill.ClientID %>");
                                                                    BindBillDetails();
                                                                    hdrCtrlsEnable();
                                                                    hdrCtrlsVisible();
                                                                    $find("<%= rdpECSBilDateIT.ClientID %>").set_enabled(false);
                                                                    $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                                                                }
                                                            }
                                                            function PopDetailsFailure(result) {
                                                                alert(result.get_message());
                                                                $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().set_dataSource("");
                                                                EmptyDetailGrid();
                                                                $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                                                            }
                                                            // ********** Pop up Details Record End ***************
                                                        }
                                                    }
                                                    function SaveHdrsFailure(result) {
                                                        alert(result.get_message());
                                                        $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                                                    }
                                                    SaveClick = "Yes";
                                                }
                                            }
                                            function GetPayAmtFailure(result) {
                                                alert(result.get_message());
                                                $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                                            }
                                        }
                                    }

                                    function GetBillReconFailure(result) {
                                        alert(result.get_message());
                                        $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                                    }
                                }
                            }
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function SummaryHistory_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfBilRecHdrID.ClientID %>").value == "") {
                        alert("Please select a Bill Hdr.");
                        args.set_cancel(true);
                    }
                    if ($find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel the changes.");
                        args.set_cancel(true);
                    }
                }

                function rbHistory_OnClientClicked(sender, args) {
                    if (($find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView()) == true) || (document.getElementById("<%= hfOldStatus.ClientID %>").value != $find("<%= rcbStatusED.ClientID %>").get_value())) {
                        alert("Please save or cancel the changes.");
                        return false;
                    }
                    $find("<% =ralpReconBill.ClientID  %>").show("<%= tblReconcileBill.ClientID %>");
                    var BilRecHdrId = document.getElementById("<%= hfBilRecHdrID.ClientID %>").value;
                    PageMethods.GetHistory(BilRecHdrId, GetHistorySuccess, GetHistoryFailure);
                    return false;
                }

                function GetHistorySuccess(result) {
                    var rgBillReconHistory = $find("<%= rgBillReconHistory.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgBillReconHistory.set_dataSource(result);
                            rgBillReconHistory.dataBind();

                            rgBillReconHistory.get_dataItems()[0].set_selected(true);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        $find("<% =ralpReconBill.ClientID  %>").hide("<%= tblReconcileBill.ClientID %>");
                        rgBillReconHistory.set_dataSource(new Array());
                        rgBillReconHistory.dataBind();
                    }
                    $find("rwBillReconHistory").show();
                    rgBillReconHistory_OnGridCreated($find("<%= rgBillReconHistory.ClientID %>"), '');
                    $find("<% =ralpReconBill.ClientID  %>").hide("<%= tblReconcileBill.ClientID %>");
                }

                function GetHistoryFailure(result) {
                    $find("<% =ralpReconBill.ClientID  %>").hide("<%= tblReconcileBill.ClientID %>");
                    alert(result.get_message());
                }

                function rgBillReconHistory_OnCommand(sender, args) {
                }

                function rbTotals_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfBilRecHdrID.ClientID %>").value == "") {
                        alert("Please select a Bill Hdr.");
                        args.set_cancel(true);
                    }
                    if (($find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView()) == true) || (document.getElementById("<%= hfOldStatus.ClientID %>").value != $find("<%= rcbStatusED.ClientID %>").get_value())) {
                        alert("Please save or cancel the changes.");
                        args.set_cancel(true);
                    }
                }

                function rbTotals_OnClientClicked(sender, args) {
                    if (($find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView()) == true)) {
                        alert("Please save or cancel the changes.");
                        return false;
                    }
                    var BilRecHdrId = document.getElementById("<%= hfBilRecHdrID.ClientID %>").value;
                    $find("<%=ralpReconBill.ClientID %>").show("<%=tblReconcileBill.ClientID %>");

                    PageMethods.DetTotals(BilRecHdrId, DetTotalsSuccess, DetTotalsFailure)
                    function DetTotalsSuccess(result) {
                        var rgTotalbyPlan = $find("<%= rgTotalbyPlan.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgTotalbyPlan.set_virtualItemCount(result[0].RowCount);
                                rgTotalbyPlan.set_dataSource(result);
                                rgTotalbyPlan.dataBind();
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                            BindTotalbyPlanEmptyGrid();
                        }
                        $find("<%= rwTotalbyPlan.ClientID %>").show();
                        rgTotalbyPlan_OnGridCreated($find("<%= rgTotalbyPlan.ClientID %>"), '');
                        $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");

                    }

                    function DetTotalsFailure(result) {
                        alert(result.get_message());
                    }
                }

                function BindTotalbyPlanEmptyGrid() {
                    var rgTotalbyPlan = $find("<%= rgTotalbyPlan.ClientID%>").get_masterTableView();
                    rgTotalbyPlan.set_virtualItemCount(0);
                    rgTotalbyPlan.set_dataSource(new Array());
                    rgTotalbyPlan.dataBind();

                    var scrollArea = $find("<%= rgTotalbyPlan.ClientID %>").GridDataDiv;
                    scrollArea.style.height = "30px"
                }

                function rgBillReconHistory_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    if (sender.get_masterTableView() != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (scrollArea != null) {
                            if (500 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = 500 + "px";
                            }
                        }
                    }

                }

                function rgBillSummary_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (320 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = 320 + "px";
                    }
                }

                function rwBillReconHistory_OnClientShow(sender, args) {
                    rgBillReconHistory_OnGridCreated($find("<%= rgBillReconHistory.ClientID %>"), '')
                }

                function rwDetailSummary_OnClientShow(sender, args) {
                    rgBillSummary_OnGridCreated($find("<%= rgBillSummary.ClientID %>"), '')
                }

                function rwTotalbyPlan_OnClientShow(sender, args) {
                    rgTotalbyPlan_OnGridCreated($find("<%= rgTotalbyPlan.ClientID %>"), '');
                    $find("<%= rwTotalbyPlan.ClientID %>").set_height(document.getElementById("<%= tbTotbyPlan.ClientID %>").clientHeight + 50);
                }

                function rgVoluntaryProduct_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    if (sender.get_masterTableView() != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (scrollArea != null) {
                            if (500 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = 150 + "px";
                            }
                        }
                    }
                }

                function rwVoluntaryProduct_OnClientShow(sender, args) {
                    rgVoluntaryProduct_OnGridCreated($find("<%= rgVoluntaryProduct.ClientID %>"), '')
                }

                function rgDivisionBreakUp_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    if (sender.get_masterTableView() != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (scrollArea != null) {
                            if (500 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = 150 + "px";
                            }
                        }
                    }
                }

                function rwDivisionBreakup_OnClientShow(sender, args) {
                    rgDivisionBreakUp_OnGridCreated($find("<%= rgDivisionBreakUp.ClientID %>"), '')
                }

                function rgTotalbyPlan_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (scrollArea != null) {
                        if (150 > dataHeight) {
                            scrollArea.style.height = dataHeight + 30 + "px";
                        }
                        else {
                            scrollArea.style.height = 150 + "px";
                        }
                    }
                }

                function rgTotalbyPlan_OnCommand(sender, args) {
                }

                function rbUpdate_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgrdfReconcileBill")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        if (document.getElementById('<%= hfAddID.ClientID %>').value == "") {
                            alert("Please select Payable To");
                            args.set_cancel(true);
                        }

                        else if (($find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes.");
                            args.set_cancel(true);
                        }
                        else {
                            // ********** Update Bill Hdrs Start **********************
                            document.getElementById("<%= hfOldStatus.ClientID %>").value = $find("<%= rcbStatusED.ClientID %>").get_value();
                            $find("<%=ralpReconBill.ClientID %>").show("<%=tblReconcileBill.ClientID %>");
                            var CarBillDate = $find("<%= rdpCarBilDateED.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                            var CarBilNum = "";
                            var CarPolNum = "";
                            var EcsBillDate = $find("<%= rdpECSBilDateIT.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                            var HdrStaus = $find("<%= rcbStatusED.ClientID %>").get_value();
                            var HdrGrpId = document.getElementById("<%= hfBilRecGrpID.ClientID %>").value;
                            var HdrCarPtyId = document.getElementById("<%= hfInsCarPtyID.ClientID %>").value;
                            var HdrCarPayId = document.getElementById("<%= hfCarPayID.ClientID %>").value;
                            var CarBillAmt = $find("<%= rntCarBilAmtED.ClientID %>").get_value();
                            var CarBilDueDate = "";
                            var CarRefNo = $find("<%= rtbCarRefNoED.ClientID %>").get_value();
                            var HdrAddId = document.getElementById('<%= hfAddID.ClientID %>').value;
                            var AudFlag = document.getElementById("<%= cbAuditIT.ClientID %>").checked;
                            var BilRecHdrId = document.getElementById("<%= hfBilRecHdrID.ClientID %>").value;
                            var Mode = "UPDATE";
                            PageMethods.InsUpdDelHdrs(BilRecHdrId, CarBillDate, CarBilNum, CarPolNum, EcsBillDate, HdrStaus, HdrGrpId, HdrCarPtyId, HdrCarPayId, CarBillAmt, CarBilDueDate, CarRefNo, HdrAddId, AudFlag, Mode, SaveHdrsSuccess, SaveHdrsFailure)
                            function SaveHdrsSuccess(result) {
                                if (result.split("|")[0] != "SUCCESS") {
                                    alert(result);
                                    $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                                }
                                else {
                                    // ' --------- Update received amount in details Started -----------'
                                    if (HdrStaus == "RECONCILED") {
                                        UpdRecAmtDet();
                                    }
                                    // ' --------- Update received amount in details End -----------'
                                    else {
                                        BindBillDetails();
                                    }
                                    $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                                }
                            }
                        }

                        // ********** Update Bill Hdrs End **********************
                    }
                    function SaveHdrsFailure(result) {
                        alert(result.get_message());
                        $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                    }
                }

                function rbCancel_OnClientClicking(sender, args) {
                    if ($find("rgBilRecDetails").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("rgBilRecDetails").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView()) == true)) {
                            alert("Please save or cancel the changes.");
                            return false;
                        }
                        else {
                            //To clear footer items and record text
                            document.getElementById("<%= lblTotRec.ClientID %>").innerHTML = "";
                            $telerik.findElement(document, "lblFooterEcsBillAmt").innerHTML = "";
                            $telerik.findElement(document, "lblFooterCarPayAmt").innerHTML = "";
                            $telerik.findElement(document, "lblFooterEcsRecAmt").innerHTML = "";
                            document.getElementById("<%= hfOldStatus.ClientID %>").value = "";
                            clearHdrItems();
                            hdrCtrlsDisable();
                            hdrCtrlsVisible();
                            EmptyDetailGrid();
                        }
                    }
                    else {
                        //To clear footer items and record text
                        document.getElementById("<%= lblTotRec.ClientID %>").innerHTML = "";
                        $telerik.findElement(document, "lblFooterEcsBillAmt").innerHTML = "";
                        $telerik.findElement(document, "lblFooterCarPayAmt").innerHTML = "";
                        $telerik.findElement(document, "lblFooterEcsRecAmt").innerHTML = "";
                        clearHdrItems();
                        hdrCtrlsDisable();
                        hdrCtrlsVisible();
                        EmptyDetailGrid();
                    }
                }

                function BillDetAddNewRecordButton_OnClientClick(sender) {
                    var rgBilRecDetails = $find("<%= rgBilRecDetails.ClientID %>");
                    if (document.getElementById("<%= hfBilRecHdrID.ClientID %>").value == "") {
                        alert("Please select a group");
                        return false;
                    }
                    //                    else if ($telerik.$(rgBilRecDetails.get_element()).find(".rgFilterRow").length > 0) {
                    //                        alert("Please Hide Filter");
                    //                        return false;
                    //                    }
                    else {
                        LeftClick = "Y";
                        IsInsert = true;
                        rgBilRecDetails.get_batchEditingManager().addNewRecord(rgBilRecDetails.get_masterTableView());
                        rgBilRecDetails.get_masterTableView().getCellByColumnUniqueName(rgBilRecDetails.get_masterTableView().get_dataItems()[0], "first_name").style.backgroundColor = "";
                        rgBilRecDetails.get_masterTableView().getCellByColumnUniqueName(rgBilRecDetails.get_masterTableView().get_dataItems()[0], "last_name").style.backgroundColor = "";
                        LeftClick = "N";
                        return false;
                    }
                }

                function ibSaveChanges_OnClientClick() {
                    var rgBilRecDetails = $find("<%= rgBilRecDetails.ClientID %>");
                    var result;
                    if (rgBilRecDetails.get_batchEditingManager().hasChanges(rgBilRecDetails.get_masterTableView()) == true) {
                        var rgBilRecDetailsHasChanges = rgBilRecDetails.get_batchEditingManager().hasChanges(rgBilRecDetails.get_masterTableView());
                        if (rgBilRecDetailsHasChanges == true) {
                            var selectedItem = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0];
                            result = FormDetailsXml();
                            var BilRecHdrId = document.getElementById("<%= hfBilRecHdrID.ClientID %>").value;
                            var BilRecDtlId = "";
                            var DelFlag = 'N';                                                        
                            $find("<%=ralpReconBill.ClientID %>").show("<%=tblReconcileBill.ClientID %>");
                            selFirstDtlFlag = "Y";
                            PageMethods.InsUpdDelDetails(BilRecHdrId, BilRecDtlId, DelFlag, "<bil_recon>" + DetailXml + "</bil_recon>", InsUpdDelDetailsSuccess, InsUpdDelDetailsFailure)
                        }
                    }
                    else {
                        alert("No Changes to save");
                        return false;
                    }
                    return false;
                }

                function InsUpdDelDetailsSuccess(result) {
                    result = result.split("|");
                    if (result[0] != "SUCCESS") {
                        alert(result[0]);
                        $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                        return false;
                    }
                    else {
                        ClearBatchEditingChanges($find("<%= rgBilRecDetails.ClientID %>"));
                        document.getElementById("<%= hfBilDtlId.ClientID %>").value = result[1];
                        CurrentPageIndex = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_currentPageIndex();
                        if (CurrentPageIndex > 0 && updateChangeModeFlag == "Y") {
                            pageIndexChangeFlag = "Y";
                        }
                        BindBillDetails();
                    }
                    updateChangeModeFlag = "N";
                }

                function InsUpdDelDetailsFailure(result) {
                    alert(result.get_message());
                    updateChangeModeFlag = "N";
                    $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                }

                function FormDetailsXml() {
                    var result;
                    DetailXml = "";
                    var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                    // Update Items
                    var rlbReconcileBill = $find("<%= rlbReconcileBill.ClientID %>");
                    var listBoxItemCnt = rlbReconcileBill.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCnt; listItemIndex++) {
                        var lastName, firstName, reconComment;
                        var item = rlbReconcileBill.getItem(listItemIndex);

                        lastName = item.get_text().split("|")[0].replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                        firstName = item.get_text().split("|")[1].replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                        reconComment = item.get_text().split("|")[7].replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });

                        AppendDetailXml(item.get_value(), item.get_text().split("|")[4], item.get_text().split("|")[5], lastName, firstName, item.get_text().split("|")[3], item.get_text().split("|")[2].replace(",", ''), item.get_text().split("|")[9], item.get_text().split("|")[8], reconComment, item.get_text().split("|")[6], 'UPDATE');
                    }
                    // Insert Items
                    var masterTableView = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView();
                    var rgBilRecDetails = $find("<%= rgBilRecDetails.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var bil_rec_dtl_id, last_name, first_name, carrier_payable_amt, ecs_coverage, ecs_plan_type, SSN, bil_rec_chg_id, recon_comment, user_action_status, user_record_action;
                            var bil_rec_dtl_id_cell, last_name_cell, first_name_cell, carrier_payable_amt_cell, ecs_coverage_cell, ecs_plan_type_cell, SSN_cell, bil_rec_chg_id_cell, recon_comment_cell, user_action_status_cell, user_record_action_cell;
                            //                            bil_rec_dtl_id_cell = dataItem.get_cell("bil_rec_dtl_id");
                            //                            bil_rec_dtl_id = rgBilRecDetails.get_batchEditingManager().getCellValue(bil_rec_dtl_id_cell);
                            last_name_cell = dataItem.get_cell("last_name");
                            last_name = rgBilRecDetails.get_batchEditingManager().getCellValue(last_name_cell).replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                            first_name_cell = dataItem.get_cell("first_name");
                            first_name = rgBilRecDetails.get_batchEditingManager().getCellValue(first_name_cell).replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                            carrier_payable_amt_cell = dataItem.get_cell("carrier_payable_amt");
                            carrier_payable_amt = rgBilRecDetails.get_batchEditingManager().getCellValue(carrier_payable_amt_cell);
                            ecs_coverage_cell = dataItem.get_cell("ecs_coverage");
                            ecs_coverage = rgBilRecDetails.get_batchEditingManager().getCellValue(ecs_coverage_cell);
                            ecs_plan_type_cell = dataItem.get_cell("ecs_plan_type");
                            ecs_plan_type = rgBilRecDetails.get_batchEditingManager().getCellValue(ecs_plan_type_cell);
                            SSN_cell = dataItem.get_cell("SSN");
                            SSN = rgBilRecDetails.get_batchEditingManager().getCellValue(SSN_cell);
                            bil_rec_chg_id_cell = dataItem.get_cell("bil_rec_chg_id");
                            bil_rec_chg_id = rgBilRecDetails.get_batchEditingManager().getCellValue(bil_rec_chg_id_cell);
                            recon_comment_cell = dataItem.get_cell("recon_comment");
                            recon_comment = rgBilRecDetails.get_batchEditingManager().getCellValue(recon_comment_cell).replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                            user_action_status_cell = dataItem.get_cell("user_action_status");
                            user_action_status = rgBilRecDetails.get_batchEditingManager().getCellValue(user_action_status_cell);
                            user_record_action_cell = dataItem.get_cell("user_record_action");
                            user_record_action = rgBilRecDetails.get_batchEditingManager().getCellValue(user_record_action_cell);

                            AppendDetailXml("", ecs_plan_type, SSN, last_name, first_name, ecs_coverage, carrier_payable_amt.replace(",", ''), user_record_action, user_action_status, recon_comment, bil_rec_chg_id, 'INSERT');
                        }
                        else
                            break;
                    }
                }

                function AppendDetailXml(bil_rec_dtl_id, ecs_plan_type, ssn, last_name, first_name, ecs_coverage, carrier_payable_amt, user_record_action, user_action_status, recon_comment, bil_rec_chg_id, mode) {
                    DetailXml = DetailXml + "<bil_rec_dtl><dtl_mode>" + mode + "</dtl_mode>";
                    DetailXml = DetailXml + "<bil_rec_dtl_id>" + bil_rec_dtl_id + "</bil_rec_dtl_id>";
                    DetailXml = DetailXml + "<ecs_plan_type>" + ecs_plan_type + "</ecs_plan_type>";
                    DetailXml = DetailXml + "<ssn>" + ssn + "</ssn>";
                    DetailXml = DetailXml + "<last_name>" + last_name + "</last_name>";
                    DetailXml = DetailXml + "<first_name>" + first_name + "</first_name>";
                    DetailXml = DetailXml + "<ecs_coverage>" + ecs_coverage + "</ecs_coverage>";
                    DetailXml = DetailXml + "<carrier_payable_amt>" + carrier_payable_amt + "</carrier_payable_amt>";
                    DetailXml = DetailXml + "<user_record_action>" + user_record_action + "</user_record_action>";
                    DetailXml = DetailXml + "<user_action_status>" + user_action_status + "</user_action_status>";
                    DetailXml = DetailXml + "<recon_comment>" + recon_comment + "</recon_comment>";
                    DetailXml = DetailXml + "<bil_rec_chg_id>" + bil_rec_chg_id + "</bil_rec_chg_id></bil_rec_dtl>";
                    if (mode == "DELETE") {
                        updateChangeModeFlag = "Y";
                        if (bil_rec_dtl_id != $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_rec_dtl_id")) {
                            selectedBilRecDtlID = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_rec_dtl_id");
                        }
                    }
                    else if (mode == "INSERT") {
                        selectedBilRecDtlID = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_rec_dtl_id");
                        InsModeFlag = "Y";          
                        updateChangeModeFlag = "Y";
                    }
                    else {
                        selectedBilRecDtlID = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_rec_dtl_id");
                        updateChangeModeFlag = "N";
                        InsModeFlag = "Y";                        
                    }
                }

                function ibCancelChanges_OnClientClick() {
                    SelRecord = "";
                    var rgBilRecDetails = $find("<%= rgBilRecDetails.ClientID %>");
                    if (rgBilRecDetails.get_batchEditingManager().hasChanges(rgBilRecDetails.get_masterTableView()) == true) {
                        if (!confirm("There are Unsaved Changes. Are you sure you want to continue?")) {
                            IsInsert = false;
                            return false;
                        }
                    }
                    $find("<%=ralpReconBill.ClientID %>").show("<%=tblReconcileBill.ClientID %>");
                    ClearBatchEditingChanges(rgBilRecDetails);
                    DeleteNegativeIndexItem($find("<%= rgBilRecDetails.ClientID %>"));
                    BindBillDetails();
                    return false;
                }

                function rgBilRecDetails_OnRowDataBound(sender, args) {
                    sender.get_masterTableView().getCellByColumnUniqueName(args.get_item().get_element().control, "ecs_bill_amt").style.backgroundColor = "";
                    var lblLName = args.get_item().findElement("lblLName");
                    var lblFName = args.get_item().findElement("lblFName");
                    var lblPayAmt = args.get_item().findElement("lblPayAmt");
                    var lblECSCov = args.get_item().findElement("lblECSCov");
                    var lblECSPlanType = args.get_item().findElement("lblECSPlanType");
                    var lblSSN = args.get_item().findElement("lblSSN");
                    var lnkChangeComment = args.get_item().findElement("lnkChangeComment");
                    var lblBilRecId = args.get_item().findElement("lblBilRecId");
                    var lblBilRecChgCode = args.get_item().findElement("lblBilRecChgCode");
                    var lblAction = args.get_item().findElement("lblAction");
                    var lblFooterEcsBillAmt = $telerik.findElement(document, "lblFooterEcsBillAmt");
                    var lblFooterCarPayAmt = $telerik.findElement(document, "lblFooterCarPayAmt");
                    var lblFooterEcsRecAmt = $telerik.findElement(document, "lblFooterEcsRecAmt");
                    var lblActionhide = args.get_item().findElement("lblActionhide");
                    var lblRecTypehide = args.get_item().findElement("lblRecTypehide");

//                    if (args.get_dataItem()["bil_rec_dtl_id"] == document.getElementById("<%= hfBilDtlId.ClientID %>").value && selFirstDtlFlag == "Y") {
//                        selFirstDtlFlag = "N";
//                        var masterTableView = sender.get_masterTableView();
//                        masterTableView.clearSelectedItems();
//                        masterTableView.selectItem(args.get_item().get_element());
//                    }

                    if (args.get_dataItem()["bil_rec_dtl_id"] == selectedBilRecDtlID && selFirstDtlFlag == "Y") {
                        selFirstDtlFlag = "N";
                        var masterTableView = sender.get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.selectItem(args.get_item().get_element());
                    }

                    if (args.get_dataItem()["last_name"] != null)
                        lblLName.innerHTML = args.get_dataItem()["last_name"];
                    else
                        lblLName.innerHTML = "";

                    if (args.get_dataItem()["first_name"] != null)
                        lblFName.innerHTML = args.get_dataItem()["first_name"];
                    else
                        lblFName.innerHTML = "";

                    if (args.get_dataItem()["carrier_payable_amt"] != null)
                        lblPayAmt.innerHTML = args.get_dataItem()["carrier_payable_amt"];
                    else
                        lblPayAmt.innerHTML = "";

                    if (args.get_dataItem()["ecs_coverage"] != null)
                        lblECSCov.innerHTML = args.get_dataItem()["ecs_coverage"];
                    else
                        lblECSCov.innerHTML = "";

                    if (args.get_dataItem()["ecs_plan_type"] != null)
                        lblECSPlanType.innerHTML = args.get_dataItem()["ecs_plan_type"];
                    else
                        lblECSPlanType.innerHTML = "";

                    if (args.get_dataItem()["ssn"] != null)
                        lblSSN.innerHTML = args.get_dataItem()["ssn"];
                    else
                        lblSSN.innerHTML = "";

                    if (args.get_dataItem()["bil_rec_chg_id"] != null)
                        lblBilRecId.innerHTML = args.get_dataItem()["bil_rec_chg_id"];
                    else
                        lblBilRecId.innerHTML = "";

                    if (args.get_dataItem()["bil_rec_chg_code"] != null)
                        lblBilRecChgCode.innerHTML = args.get_dataItem()["bil_rec_chg_code"];
                    else
                        lblBilRecChgCode.innerHTML = "";

                    if (args.get_dataItem()["user_action_status"] != null)
                        lblAction.innerHTML = args.get_dataItem()["user_action_status"];
                    else
                        lblAction.innerHTML = "";

                    if (args.get_dataItem()["system_gen_flag"] == "Y")
                        args.get_item().findElement("cbSysGenFlag").checked = true;
                    else
                        args.get_item().findElement("cbSysGenFlag").checked = false;

                    if (args.get_dataItem()["user_action_status"] != null)
                        lblActionhide.innerHTML = args.get_dataItem()["user_action_status"];
                    else
                        lblActionhide.innerHTML = "";

                    if (args.get_dataItem()["user_record_action"] != null)
                        lblRecTypehide.innerHTML = args.get_dataItem()["user_record_action"];
                    else
                        lblRecTypehide.innerHTML = "";

                    lblFooterEcsBillAmt.innerHTML = args.get_dataItem()["tot_ecs_bill_amt"];
                    lblFooterCarPayAmt.innerHTML = args.get_dataItem()["tot_carrier_payable_amt"];
                    lblFooterEcsRecAmt.innerHTML = args.get_dataItem()["tot_ecs_received_amt"];

                    // ----- Color code Start  ----- 
                    if (args.get_dataItem()["user_record_action"] == "MODIFIED") {
                        sender.get_masterTableView().getCellByColumnUniqueName(args.get_item().get_element().control, "last_name").style.backgroundColor = "#FFC0FF";   // LightMagenta
                        sender.get_masterTableView().getCellByColumnUniqueName(args.get_item().get_element().control, "first_name").style.backgroundColor = "#FFC0FF";  // LightMagenta
                    }
                    if (args.get_dataItem()["user_record_action"] == "ADDED") {
                        sender.get_masterTableView().getCellByColumnUniqueName(args.get_item().get_element().control, "last_name").style.backgroundColor = "#FFFF80";   // LightYellow
                        sender.get_masterTableView().getCellByColumnUniqueName(args.get_item().get_element().control, "first_name").style.backgroundColor = "#FFFF80";  // LightYellow
                    }
                    if (args.get_dataItem()["ecs_cobra_flag"] == "Y") {
                        sender.get_masterTableView().getCellByColumnUniqueName(args.get_item().get_element().control, "ecs_bill_amt").style.backgroundColor = "#90EE90"; // Light Green
                    }
                    // ----- Color code End  ----- 

                    // ------- Set color code is null Start ----------

                    if (args.get_dataItem()["user_record_action"] == "SYSTEM") {
                        sender.get_masterTableView().getCellByColumnUniqueName(args.get_item().get_element().control, "last_name").style.backgroundColor = "";
                        sender.get_masterTableView().getCellByColumnUniqueName(args.get_item().get_element().control, "first_name").style.backgroundColor = "";
                    }

                    // ------- Set color code is null End ----------

                    // ------ Delete the Detail Record Start ------------
                    if (args.get_item().findElement("Delete") != null) {
                        args.get_item().findElement("Delete").setAttribute("bil_rec_dtl_id", args.get_dataItem()["bil_rec_dtl_id"]);
                        args.get_item().findElement("Delete").setAttribute("last_name", args.get_dataItem()["last_name"]);
                        args.get_item().findElement("Delete").setAttribute("onclick", "javascript:return DeleteDetailsRecord(this);");
                    }
                    // ------ Delete the Detail Record End ------------

                    // ------ Manage Edit Start ----------
                    var DeleteColumn = $find("rgBilRecDetails").get_masterTableView().getColumnByUniqueName("Delete");
                    if ($find("<%= rcbStatusED.ClientID %>").get_value() != "NEW") {
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "AddNewRecordButton").style.visibility = "hidden";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "ibSaveChanges").style.visibility = "hidden";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "lbSaveChanges").innerText = "";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "ibCancelChanges").style.visibility = "hidden";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "lbCancelChanges").innerText = "";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "lblF4").innerText = "";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "InitInsertButton").style.visibility = "hidden";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "lblRecDetail").style.visibility = "";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "lblRecDetail").innerText = "Details";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "Delete").style.visibility = "";
                        $find("rgBilRecDetails").get_masterTableView().hideColumn(DeleteColumn.get_element().cellIndex);
                    }
                    else {
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "AddNewRecordButton").style.visibility = "";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "ibSaveChanges").style.visibility = "";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "lbSaveChanges").innerText = "Save Changes";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "ibCancelChanges").style.visibility = "";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "lbCancelChanges").innerText = "Cancel Changes";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "InitInsertButton").innerText = "Add Detail";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "InitInsertButton").style.visibility = "";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "lblF4").innerText = "Press F4 = Copy the highlighted Employee Details";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "lblRecDetail").style.visibility = "hidden";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "lblRecDetail").innerText = "";
                        $telerik.findElement($find("rgBilRecDetails").get_element(), "Delete").style.visibility = "inline";
                        $find("rgBilRecDetails").get_masterTableView().showColumn(DeleteColumn.get_element().cellIndex);
                    }

                    // ------ Manage Edit End ------------ 

                    if (args.get_dataItem()["recon_comment"] != null)
                        lnkChangeComment.innerHTML = args.get_dataItem()["recon_comment"];
                    else
                        lnkChangeComment.innerHTML = "";


                }

                function rgBilRecDetails_OnBatchEditClosing(sender, args) {
                    // Insert
                    if (args.get_row().id.split("__")[1] < 0) {
                        if (args.get_columnUniqueName() == "last_name") {
                            var lblRecType = $telerik.findElement(args.get_row(), "lblRecType").innerText.trim();
                            if (lblRecType == "ADDED") {
                                sender.get_masterTableView().getCellByColumnUniqueName(args.get_row().control, "last_name").style.backgroundColor = "#FFFF80";
                                sender.get_masterTableView().getCellByColumnUniqueName(args.get_row().control, "first_name").style.backgroundColor = "#FFFF80";
                            }
                        }
                    }
                    // Update
                    if (args.get_row().id.split("__")[1] >= 0) {
                        if (args.get_columnUniqueName() == "ecs_bill_amt") {
                            // -------- Validate Record Start ----------
                            var SysGenFlag = $telerik.findElement(args.get_row(), "cbSysGenFlag").checked;
                            var rntPayAmt = $telerik.findControl(args.get_row(), "rntPayAmt").get_value();
                            var lblETECSBillAmt = $telerik.findElement(args.get_row(), "lblETECSBillAmt").innerHTML;
                            var rcbChgReason = $telerik.findControl(args.get_row(), "rtbBilRecId").get_value();
                            var rtbReconComment = $telerik.findControl(args.get_row(), "rtbReconComment").get_value(); //
                            if ((SysGenFlag == true) && ((rntPayAmt != lblETECSBillAmt) || (rcbChgReason != "") || (rtbReconComment != ""))) {
                                sender.get_masterTableView().getCellByColumnUniqueName(args.get_row().control, "last_name").style.backgroundColor = "#FFC0FF";
                                sender.get_masterTableView().getCellByColumnUniqueName(args.get_row().control, "first_name").style.backgroundColor = "#FFC0FF";
                            }
                        }
                    }
                }

                function rgBilRecDetails_OnBatchEditOpened(sender, args) {                
                    if (args.get_columnUniqueName() == "bil_rec_chg_code") {
                        var ChgReasonCell = args.get_cell();
                        var rcbChgReason = $telerik.findControl(ChgReasonCell, "rcbChgReason");
                        if (rcbChgReason != null) {
                            if (rcbChgReason.get_value() == "")
                                rcbChgReason.clearItems();
                        }                        
                    }
                    if (args.get_row().id.split("__")[1] <= -1) {
                        IsInsert = true;
                        if (args.get_columnUniqueName() == "last_name") {
                            rgBilRecDetails_OnGridCreated($find("<%= rgBilRecDetails.ClientID %>"), '')
                        }
                        if (args.get_columnUniqueName() == "ecs_bill_amt") {
                            $telerik.findElement(args.get_cell(), "lblETECSBillAmt").innerHTML = "0.00";
                        }
                        if (args.get_columnUniqueName() == "ecs_cobra_flag") {
                            //for batchedit-while saving record check box value assigned to TRUE or FALSE so use this code
                            if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                                var element = document.createElement("input");
                                element.setAttribute("type", "checkbox");
                                element.setAttribute("disabled", "true");
                                element.style.textAlign = "center";
                                args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                                args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                            }
                        }
                        if (args.get_columnUniqueName() == "ecs_salary") {
                            $telerik.findElement(args.get_cell(), "lblECSSalary").innerHTML = "0.00";
                        }
                        if (args.get_columnUniqueName() == "ecs_benefit_volume") {
                            $telerik.findElement(args.get_cell(), "lblECSBenefitVol").innerHTML = "0.00";
                        }
                        if (args.get_columnUniqueName() == "ecs_received_amt") {
                            $telerik.findElement(args.get_cell(), "lblECSRecAmt").innerHTML = "0.00";
                        }
                        if (args.get_columnUniqueName() == "user_action_status") {
                            $telerik.findControl(args.get_row(), "rcbActionStatus").findItemByValue("NEW").select();
                            $telerik.findControl(args.get_row(), "rcbActionStatus").findItemByValue("NONE").disable();
                            $telerik.findControl(args.get_row(), "rcbActionStatus").findItemByValue("RESOLVED").disable();
                            $telerik.findControl(args.get_row(), "rcbActionStatus").findItemByValue("INCOMPLETE").disable();
                            $telerik.findControl(args.get_row(), "rcbActionStatus").findItemByValue("CANCEL").disable();
                        }
                        if (args.get_columnUniqueName() == "user_record_action") {
                            $telerik.findElement(args.get_cell(), "lblRecType").innerHTML = "ADDED";
                        }

                        // If using tab key after entered Recon Comment Focus will set next row Payable Amt
                        if (args.get_columnUniqueName() == "carrier_payable_amt") {
                            if (ErrorFlag == "N" && nextRowFlag == "Y") {
                                $get("<%= rgBilRecDetails.ClientID %>" + "_Frozen").scrollLeft = 0;
                                setTimeout(function () {
                                    $telerik.findControl(args.get_row(), "rntPayAmt").focus();
                                    nextRowFlag = "N";
                                    return false;
                                }, 120);
                            }
                        }
                        if (args.get_columnUniqueName() == "bil_rec_chg_id") {
                            if (ErrorFlag == "Y") {
                                if ($telerik.findControl(args.get_row(), "rtbBilRecId").get_value() == "") {
                                    if ($find("rgBilRecDetails").GridDataDiv.clientWidth > 1000) {
                                        $get("<%= rgBilRecDetails.ClientID %>" + "_Frozen").scrollLeft = 200;
                                    }
                                    else {
                                        $get("<%= rgBilRecDetails.ClientID %>" + "_Frozen").scrollLeft = 330;
                                    }

                                    setTimeout(function () { $telerik.findControl(args.get_row(), "rcbChgReason").get_inputDomElement().focus(); }, 300);
                                    return false;
                                }
                                else if ($telerik.findControl(args.get_row(), "rtbReconComment").get_value() == "") {
                                    if ($find("rgBilRecDetails").GridDataDiv.clientWidth > 1000) {
                                        $get("<%= rgBilRecDetails.ClientID %>" + "_Frozen").scrollLeft = 200;
                                    }
                                    else {
                                        $get("<%= rgBilRecDetails.ClientID %>" + "_Frozen").scrollLeft = 330;
                                    }
                                    setTimeout(function () {
                                        $telerik.findControl(args.get_row(), "rtbReconComment").focus();
                                    }, 300);
                                    return false;
                                }
                            }
                        }
                    }
                    else if (args.get_row().id.split("__")[1] >= 0) {
                        IsInsert = false;

                        // If using tab key after entered Recon Comment Focus will set next row Payable Amt
                        if (args.get_columnUniqueName() == "carrier_payable_amt") {
                            if (updateErrorFlag == "N" && nextRowFlag == "Y") {
                                $get("<%= rgBilRecDetails.ClientID %>" + "_Frozen").scrollLeft = 0;
                                setTimeout(function () {
                                    $telerik.findControl(args.get_row(), "rntPayAmt").focus();
                                    nextRowFlag = "N";
                                    return false;
                                }, 120);
                            }
                        }

                        if (args.get_columnUniqueName() == "bil_rec_chg_id") {
                            if (focusFlag == "Y") {
                                if ($telerik.findControl(args.get_row(), "rtbBilRecId").get_value() == "") {
                                    if ($find("rgBilRecDetails").GridDataDiv.clientWidth > 1000) {
                                        $get("<%= rgBilRecDetails.ClientID %>" + "_Frozen").scrollLeft = 200;
                                    }
                                    else {
                                        $get("<%= rgBilRecDetails.ClientID %>" + "_Frozen").scrollLeft = 330;
                                    }
                                    setTimeout(function () { $telerik.findControl(args.get_row(), "rcbChgReason").get_inputDomElement().focus(); }, 300);
                                    focusFlag = "N";                                    
                                    return false;
                                }
                                else if ($telerik.findControl(args.get_row(), "rtbReconComment").get_value() == "") {
                                    if ($find("rgBilRecDetails").GridDataDiv.clientWidth > 1000) {
                                        $get("<%= rgBilRecDetails.ClientID %>" + "_Frozen").scrollLeft = 200;
                                    }
                                    else {
                                        $get("<%= rgBilRecDetails.ClientID %>" + "_Frozen").scrollLeft = 330;
                                    }
                                    setTimeout(function () { $telerik.findControl(args.get_row(), "rtbReconComment").focus(); }, 300);
                                    focusFlag = "N";
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rgBilRecDetails_OnBatchEditClosed(sender, args) {
                    getBillDetailsCount();

                    // Insert                  
                    if (args.get_row().id.split("__")[1] < 0) {
                        if (args.get_columnUniqueName() == "last_name") {//
                            if ($find("<%= rgBilRecDetails.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                                SelRecord = parseInt($find("<%= rgBilRecDetails.ClientID%>").get_masterTableView().get_selectedItems()[0].get_itemIndex()) + (parseInt(TotRec) + parseInt(1));
                                document.getElementById("<%= lblTotRec.ClientID %>").innerHTML = "Record: " + SelRecord + "/" + NewRecLength;
                            }
                            currentEditRow = $find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().get_currentlyEditedRow();
                            if ($telerik.findControl(args.get_row(), "rtbBilRecId").get_value() == "") {
                                alert("Please select a reason code");
                                ErrorFlag = "Y";
                                return false;
                            }
                            else if ($telerik.findControl(args.get_row(), "rtbReconComment").get_value() == "") {
                                alert("Please enter change comment.");
                                ErrorFlag = "Y";
                                return false;
                            }
                            if ($telerik.findControl(args.get_row(), "rtbReconComment").get_value() != "" && $telerik.findControl(args.get_row(), "rtbBilRecId").get_value() != "") {
                                ErrorFlag = "N";
                            }
                        }
                        if (args.get_columnUniqueName() == "recon_comment") {
                            if (ErrorFlag == "Y") {
                                nextRowFlag = "N";
                                setTimeout(function () {
                                    $find("<%= rgBilRecDetails.ClientID%>").get_batchEditingManager().openRowForEdit(currentEditRow);
                                }, 110);
                            }
                        }
                        if (args.get_columnUniqueName() == "user_action_status") {
                            $telerik.findControl(args.get_row(), "rcbActionStatus").findItemByValue("NONE").enable();
                            $telerik.findControl(args.get_row(), "rcbActionStatus").findItemByValue("RESOLVED").enable();
                            $telerik.findControl(args.get_row(), "rcbActionStatus").findItemByValue("INCOMPLETE").enable();
                            $telerik.findControl(args.get_row(), "rcbActionStatus").findItemByValue("CANCEL").enable();
                        }
                        if (args.get_columnUniqueName() == "bil_rec_chg_id") {
                            if (nextRowFlag == "Y") {
                                setTimeout(function () {
                                    var masterTableView = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView();
                                    var recCount = masterTableView.get_dataItems().length;
                                    for (itemIndex = 0; itemIndex < recCount; itemIndex++) {
                                        if (args.get_row().id.split("__")[1] == masterTableView.get_dataItems()[itemIndex].get_itemIndexHierarchical()) {
                                            SelRecord = itemIndex + 1;
                                            break;
                                        }
                                    }
                                    if ($find("<%= rgBilRecDetails.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                                        $find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().openRowForEdit($find("<%= rgBilRecDetails.ClientID%>").get_masterTableView().get_dataItems()[SelRecord].get_element());
                                    }
                                }, 110);
                            }
                        }
                    }
                    // update

                    if (args.get_row().id.split("__")[1] >= 0) {
                        var SysGenFlag = $telerik.findElement(args.get_row(), "cbSysGenFlag").checked;
                        var lblETECSBillAmt;
                        var rntPayAmt;
                        var rcbActionStatus;
                        var lblRecType;
                        var rtbBilRecId;
                        var rtbReconComment;

                        if (args.get_columnUniqueName() == "ecs_bill_amt") {
                            currentEditRow = $find("<%= rgBilRecDetails.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                            rgBilRecDetails_OnGridCreated($find("<%= rgBilRecDetails.ClientID %>"), '')
                            if ($telerik.findElement(args.get_row(), "lblETECSBillAmt") != null) {
                                lblETECSBillAmt = $telerik.findElement(args.get_row(), "lblETECSBillAmt").innerHTML;
                            }
                            if ($telerik.findControl(args.get_row(), "rntPayAmt") != null) {
                                rntPayAmt = $telerik.findControl(args.get_row(), "rntPayAmt").get_value();
                            }
                            if ($telerik.findControl(args.get_row(), "rcbActionStatus") != null) {
                                rcbActionStatus = $telerik.findControl(args.get_row(), "rcbActionStatus").get_value();
                            }
                            if ($telerik.findElement(args.get_row(), "lblRecType") != null) {
                                lblRecType = $telerik.findElement(args.get_row(), "lblRecType").innerHTML;
                            }
                            if ($telerik.findControl(args.get_row(), "rtbBilRecId") != null) {
                                rtbBilRecId = $telerik.findControl(args.get_row(), "rtbBilRecId").get_value();
                            }
                            if ($telerik.findControl(args.get_row(), "rtbReconComment") != null) {
                                rtbReconComment = $telerik.findControl(args.get_row(), "rtbReconComment").get_value();
                            }

                            // Validate Recon details start
                            if ((SysGenFlag == true) && ((rntPayAmt != lblETECSBillAmt) || (rtbReconComment != "")) && (rtbBilRecId == "")) {
                                alert("Please select a reason code");
                                updateErrorFlag = "Y";
                                return false;
                            }
                            else {
                                updateErrorFlag = "N";
                            }

                            if (SysGenFlag == false) {
                                if (rtbBilRecId == "") {
                                    alert("Please select a reason code");
                                    updateErrorFlag = "Y";
                                    return false;
                                }
                                else {
                                    updateErrorFlag = "N";
                                }
                            }

                            if (rtbBilRecId != "") {
                                if (rtbReconComment == "") {
                                    alert("Please enter change comment.");
                                    updateErrorFlag = "Y";
                                    return false;
                                }
                                else {
                                    updateErrorFlag = "N";
                                }
                            }

                            if (lblRecType == "MODIFIED") {
                                if (rtbBilRecId == "") {
                                    alert("Please select a reason code");
                                    updateErrorFlag = "Y";
                                    return false;
                                }
                                else if (rtbReconComment == "") {
                                    alert("Please enter change comment.");
                                    updateErrorFlag = "Y";
                                    return false;
                                }
                                else {
                                    updateErrorFlag = "N";
                                }
                            }

                            // Validate Recon details End                      

//                            //   Manage user record action start
//                            if ((SysGenFlag == true) && ((rntPayAmt != lblETECSBillAmt) || (rtbBilRecId != "") || (rtbReconComment != "")) && (lblRecType != "MODIFIED")) {
//                                $telerik.findControl(args.get_row(), "rtbActionhide").set_value("NEW");
//                                $telerik.findControl(args.get_row(), "rtbRecTypehide").set_value("MODIFIED");
//                            }
//                            else {
//                                $telerik.findControl(args.get_row(), "rtbActionhide").set_value(rcbActionStatus);
//                                $telerik.findControl(args.get_row(), "rtbRecTypehide").set_value(lblRecType);
//                            }
//                            //   Manage user record action end                           

                        }
                        if (args.get_columnUniqueName() == "recon_comment") {
                            if (updateErrorFlag == "Y") {
                                nextRowFlag = "N";
                                setTimeout(function () {
                                    focusFlag = "Y";
                                    $find("<%= rgBilRecDetails.ClientID%>").get_batchEditingManager().openRowForEdit($find("<%= rgBilRecDetails.ClientID%>").get_masterTableView().get_dataItems()[parseInt(args.get_row().id.split("__")[1]) + parseInt(TotRec)].get_element());
                                }, 110);
                            }
                        }
                        if (args.get_columnUniqueName() == "bil_rec_chg_id") {
                            if (nextRowFlag == "Y") {
                                setTimeout(function () {
                                    $find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().openRowForEdit($find("<%= rgBilRecDetails.ClientID%>").get_masterTableView().get_dataItems()[parseInt(args.get_row().id.split("__")[1]) + (parseInt(TotRec) + parseInt(1))].get_element());
                                }, 110);
                            }
                        }
                    }
                }

                function getBillDetailsCount() {
                    TotRec = 0;
                    var recCount = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_dataItems().length;
                    //                    NewRecLength = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_dataItems().length;
                    for (itemIndex = 0; itemIndex < recCount; itemIndex++) {
                        if ($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0) {
                            TotRec = TotRec + 1;
                        }
                        else {
                            break;
                        }
                    }
                    NewRecLength = document.getElementById("<%= hfBilDetailCount.ClientID %>").value;
//                    TotRec = NewRecLength - document.getElementById("<%= hfBilDetailCount.ClientID %>").value;
                }

                function rgBilRecDetails_OnCommand(sender, args) {
                    getBillDetailsCount();
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        var rgBilRecDetails = $find("<%= rgBilRecDetails.ClientID %>");
                        if ($find("rgBilRecDetails").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("rgBilRecDetails").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView()) == true) || (document.getElementById("<%= hfOldStatus.ClientID %>").value != $find("<%= rcbStatusED.ClientID %>").get_value())) {
                                alert("Please save or cancel the changes.");
                                args.set_cancel(true);
                            }
                            else {
                                if (pageIndexChangeFlag == "N") {
                                    $find("<%= ralpReconBill.ClientID %>").show("<%= tblReconcileBill.ClientID %>");
                                    BindBillDetails();
                                }
                                else {
                                    if (CurrentPageIndex > 0) {
                                        rgBilRecDetails.get_masterTableView().set_currentPageIndex(CurrentPageIndex);
                                        CurrentPageIndex = "";
                                    }
                                    pageIndexChangeFlag = "N";
                                }
                            }
                        }
                        else {
                            $find("<%= ralpReconBill.ClientID %>").show("<%= tblReconcileBill.ClientID %>");
                            BindBillDetails();
                        }
                    }
                    else if (args.get_commandName() == "Delete") {
                        $find("<%= rgBilRecDetails.ClientID %>").clearSelectedItems();
                        $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_dataItems()[0].set_selected(true);
                        document.getElementById("<%= lblTotRec.ClientID %>").innerHTML = "Record: " + 1 + "/" + (parseInt(NewRecLength) - (parseInt(1)));
                    }
                    args.set_cancel(true);
                }

                var SelRecord = "";
                function rgBilRecDetails_OnRowSelected(sender, args) {
                    getBillDetailsCount();
                    // Assign item index value 1 if equal the itemIndexHierarchical()
                    if (args.get_itemIndexHierarchical() < 0) {
                        var masterTableView = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView();
                        var recCount = masterTableView.get_dataItems().length;
                        for (itemIndex = 0; itemIndex < recCount; itemIndex++) {
                            if (args.get_itemIndexHierarchical() == masterTableView.get_dataItems()[itemIndex].get_itemIndexHierarchical()) {
                                SelRecord = itemIndex + 1;
                                break;
                            }
                        }
                    }
                    else
                        SelRecord = parseInt(CurrentPageSize) + (parseInt(args.get_itemIndexHierarchical()) + 1);
                    //                        SelRecord = parseInt(args.get_itemIndexHierarchical()) + (parseInt(TotRec) + parseInt(1));
                    document.getElementById("<%= lblTotRec.ClientID %>").innerHTML = "Record: " + SelRecord + "/" + NewRecLength;
                }

                // Left click restrict the open edit row
                function rgBilRecDetails_OnBatchEditOpening(sender, args) {
                    getBillDetailsCount();
                    if (document.getElementById("<%= hfOldStatus.ClientID %>").value != $find("<%= rcbStatusED.ClientID %>").get_value()) {
                        if (args.get_row().id.split("__")[1] >= 0) {
                            if (args.get_columnUniqueName() == "last_name") {
                                alert("Please save or cancel changes.");
                                args.set_cancel(true);
                            }
                            if (args.get_columnUniqueName() == "first_name")
                                args.set_cancel(true);
                            if (args.get_columnUniqueName() == "ecs_coverage")
                                args.set_cancel(true);
                            if (args.get_columnUniqueName() == "ecs_plan_type")
                                args.set_cancel(true);
                            if (args.get_columnUniqueName() == "SSN")
                                args.set_cancel(true);
                            if (args.get_columnUniqueName() == "ecs_bill_amt")
                                args.set_cancel(true);
                            if (args.get_columnUniqueName() == "carrier_payable_amt")
                                args.set_cancel(true);
                            if (args.get_columnUniqueName() == "bil_rec_chg_code")
                                args.set_cancel(true);
                            if (args.get_columnUniqueName() == "recon_comment")
                                args.set_cancel(true);
                            if (args.get_columnUniqueName() == "ecs_cobra_flag")
                                args.set_cancel(true);
                            if (args.get_columnUniqueName() == "ecs_salary")
                                args.set_cancel(true);
                            if (args.get_columnUniqueName() == "ecs_benefit_volume")
                                args.set_cancel(true);
                            if (args.get_columnUniqueName() == "ecs_received_amt")
                                args.set_cancel(true);
                            if (args.get_columnUniqueName() == "user_action_status")
                                args.set_cancel(true);
                            if (args.get_columnUniqueName() == "user_record_action")
                                args.set_cancel(true);
                            if (args.get_columnUniqueName() == "bil_rec_chg_id")
                                args.set_cancel(true);
                            if (args.get_columnUniqueName() == "USERACTIONSTATUS")
                                args.set_cancel(true);
                            if (args.get_columnUniqueName() == "USERRECORDACTION")
                                args.set_cancel(true);
                        }
                    }
                    if ($find("<%= rcbStatusED.ClientID %>").get_value() != "NEW") {
                        args.set_cancel(true);
                    }
                    if (args.get_row().id.split("__")[1] <= -1) {
                        if (args.get_columnUniqueName() == "last_name") {
                            if ($find("rgBilRecDetails").get_masterTableView().get_selectedItems().length > 0) {
                                document.getElementById("<%= lblTotRec.ClientID %>").innerHTML = "Record: " + ((parseInt($find("rgBilRecDetails").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical()) + parseInt(TotRec)) + (parseInt(TotRec) + parseInt($find("rgBilRecDetails").get_masterTableView().get_selectedItems()[0].get_itemIndex()) + parseInt(1))) + "/" + NewRecLength;
                            }
                            else {
                                document.getElementById("<%= lblTotRec.ClientID %>").innerHTML = "Record: " + (parseInt($find("rgBilRecDetails").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical()) + parseInt(TotRec) + parseInt(1)) + "/" + NewRecLength;
                            }                            
                        }
                    }

                    if (args.get_row().id.split("__")[1] >= 0) {
                        IsInsert = false;
                        if (args.get_columnUniqueName() == "last_name") {
                            $find("rgBilRecDetails").clearSelectedItems();
                            $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_dataItems()[parseInt(args.get_row().control.get_itemIndexHierarchical()) + parseInt(TotRec)].set_selected(true);
                            document.getElementById("<%= lblTotRec.ClientID %>").innerHTML = "Record: " + SelRecord + "/" + NewRecLength;
                        }
                    }
                    if (LeftClick == "N") {
                        if (window.event != null) {
                            if (window.event.which != undefined) {
                                if (window.event.which == 1 && args.get_row().id.split("__")[1] >= 0)
                                    args.set_cancel(true);
                            } else {
                                if (window.event.button == 1 && args.get_row().id.split("__")[1] >= 0)
                                    args.set_cancel(true);
                            }
                        }
                    }
                    if (args.get_row().id.split("__")[1] >= 0) {
                        IsInsert = false;
                        var SysGenFlag = $telerik.findElement(args.get_row(), "cbSysGenFlag").checked;
                        if (SysGenFlag == true) {
                            ' ------ Manage edit Start ------ '
                            if (args.get_columnUniqueName() == "last_name") {
                                args.set_cancel(true);
                            }
                            if (args.get_columnUniqueName() == "first_name") {
                                args.set_cancel(true);
                            }
                            if (args.get_columnUniqueName() == "ecs_coverage") {
                                args.set_cancel(true);
                            }
                            if (args.get_columnUniqueName() == "ecs_plan_type") {
                                args.set_cancel(true);
                            }
                            if (args.get_columnUniqueName() == "SSN") {
                                args.set_cancel(true);
                            }
                            ' ------ Manage edit End ------ '
                        }
                    }
                }

                // Right click open row in rgBilRecDetails-hide browser window
                document.oncontextmenu = function () {
                    return false;
                }
                // F4 option - Copy All Column values in selected row.
                function gridKeyDown(sender, eve) {                 
                    // while update not show the F4 option.
                    if (IsInsert) {
                    }
                    else if (IsInsert == false) {
                        var rgBilRecDetails = $find("<%= rgBilRecDetails.ClientID %>");
                        rgBilRecDetails.get_batchEditingManager()._tryClosedEdits;
                        if (!rgBilRecDetails.get_batchEditingManager().get_currentlyEditedRow() && !rgBilRecDetails.get_batchEditingManager().hasChanges($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView()) == true) {
                            if ($telerik.findControl(document, "rcbStatusED").get_value() == "NEW") {
                                if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                                    $find("<%= rwSelectRecord.ClientID %>").show();
                                    $find("<%= rwSelectRecord.ClientID %>").set_height(document.getElementById("<%= tblSelectCurrentRec.ClientID %>").clientHeight + 70);
                                    $telerik.findControl(document, "rtbLName").set_value($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0], "last_name").innerText.trim());
                                    $telerik.findControl(document, "rtbFirstName").set_value($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0], "first_name").innerText.trim());
                                    $telerik.findControl(document, "rntPayAmount").set_value($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0], "carrier_payable_amt").innerText.trim());
                                    $telerik.findControl(document, "rtbECSCvg").set_value($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0], "ecs_coverage").innerText.trim());
                                    $telerik.findControl(document, "rtbPlanTyp").set_value($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0], "ecs_plan_type").innerText.trim());
                                    $telerik.findControl(document, "rtbSSNN").set_value($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0], "SSN").innerText.trim());
                                    $telerik.findControl(document, "rtbActStatus").set_value("NEW");
                                    $telerik.findControl(document, "rtbRecTyp").set_value("ADDED");
                                    if ($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0], "bil_rec_chg_code").innerText.trim() != "") {
                                        $telerik.findControl(document, "rcbChgReas").findItemByText($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0], "bil_rec_chg_code").innerText.trim()).select();
                                    }
                                    else {
                                        $telerik.findControl(document, "rcbChgReas").clearSelection();
                                    }
                                    $telerik.findControl(document, "rtbReconComments").set_value($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0], "recon_comment").innerText.trim());
                                    eve.preventDefault();
                                }
                            }
                        }
                        else if ((eve.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') && (rgBilRecDetails.get_batchEditingManager().hasChanges($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView()) == true)) {
                            var rgBilRecDetails = $find("<%= rgBilRecDetails.ClientID %>");
                            if (rgBilRecDetails.get_batchEditingManager().hasChanges(rgBilRecDetails.get_masterTableView())) {
                                alert("There are Unsaved Changes. Please save and continue.");
                                eve.preventDefault();
                                return false;
                            }
                        }
                    }
                    return false;
                }

                // F3 option Start
                function rtbLastName_onkeyDown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgBilRecDetails")._selectedIndexes;
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if (selIndex >= 0) {
                                $find(sender.id.replace("rgBilRecDetails_last_name_rtbLastName", "rtbLastName")).set_value($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0], "last_name").innerText.trim());
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var prevLastName = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblLName");
                                $find(sender.id.replace("rgBilRecDetails_last_name_rtbLastName", "rtbLastName")).set_value(prevLastName.innerText);
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function rtbFName_onkeyDown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgBilRecDetails")._selectedIndexes;
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if (selIndex >= 0) {
                                $find(sender.id.replace("rgBilRecDetails_first_name_rtbFName", "rtbFName")).set_value($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0], "first_name").innerText.trim());
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var prevFirstName = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblFName");
                                $find(sender.id.replace("rgBilRecDetails_first_name_rtbFName", "rtbFName")).set_value(prevFirstName.innerText);
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function rntPayAmt_onkeyDown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgBilRecDetails")._selectedIndexes;
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if (selIndex >= 0) {
                                $find(sender.id.replace("rgBilRecDetails_carrier_payable_amt_rntPayAmt", "rntPayAmt")).set_value($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0], "carrier_payable_amt").innerText.trim());
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var prevPayAmt = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblPayAmt");
                                $find(sender.id.replace("rgBilRecDetails_carrier_payable_amt_rntPayAmt", "rntPayAmt")).set_value(prevPayAmt.innerText);
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }



                function rtbECSCoverage_onkeyDown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgBilRecDetails")._selectedIndexes;
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if (selIndex >= 0) {
                                $find(sender.id.replace("rgBilRecDetails_ecs_coverage_rtbECSCoverage", "rtbECSCoverage")).set_value($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0], "ecs_coverage").innerText.trim());
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var prevECSCov = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblECSCov");
                                $find(sender.id.replace("rgBilRecDetails_ecs_coverage_rtbECSCoverage", "rtbECSCoverage")).set_value(prevECSCov.innerText);
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function rtbPlanType_onkeyDown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgBilRecDetails")._selectedIndexes;
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if (selIndex >= 0) {
                                $find(sender.id.replace("rgBilRecDetails_ecs_plan_type_rtbPlanType", "rtbPlanType")).set_value($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0], "ecs_plan_type").innerText.trim());
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var prevPlanType = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblECSPlanType");
                                $find(sender.id.replace("rgBilRecDetails_ecs_plan_type_rtbPlanType", "rtbPlanType")).set_value(prevPlanType.innerText);
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function rtbSSN_onkeyDown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgBilRecDetails")._selectedIndexes;
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if (selIndex >= 0) {
                                $find(sender.id.replace("rgBilRecDetails_SSN_rtbSSN", "rtbSSN")).set_value($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0], "SSN").innerText.trim());
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var prevSSN = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblSSN");
                                $find(sender.id.replace("rgBilRecDetails_SSN_rtbSSN", "rtbSSN")).set_value(prevSSN.innerText);
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function rcbActionStatus_onkeydown(sender, eve) {
                    if (IsInsert == false) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgBilRecDetails").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var prevActionStatus = $find("rgBilRecDetails").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblAction");
                                $find(sender.id.replace("rgBilRecDetails_user_action_status_rcbActionStatus", "rcbActionStatus")).set_text(prevActionStatus.innerText.trim());
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function rcbChgReason_onkeydown(sender, eve) {
                    if (IsInsert) {
                        var selIndex = $find("rgBilRecDetails")._selectedIndexes;
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if (selIndex >= 0) {
                                sender.control.get_items().clear();
                                sender.control.hideDropDown();
                                $find(sender.id.replace("bil_rec_chg_code_rcbChgReason", "bil_rec_chg_id_rtbBilRecId")).set_value($find("rgBilRecDetails").get_masterTableView().getCellByColumnUniqueName($find("rgBilRecDetails").get_masterTableView().get_selectedItems()[0], "bil_rec_chg_id").getElementsByTagName("span")[0].innerHTML.trim());
                                $find(sender.id.replace("bil_rec_chg_code_rcbChgReason", "bil_rec_chg_code_rcbChgReason")).set_text($find("rgBilRecDetails").get_masterTableView().getCellByColumnUniqueName($find("rgBilRecDetails").get_masterTableView().get_selectedItems()[0], "bil_rec_chg_code").getElementsByTagName("span")[0].innerHTML.trim());
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    else if (IsInsert == false) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgBilRecDetails").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var prevChgReason = $find("rgBilRecDetails").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblBilRecChgCode");
                                var prevChgReasonId = $find("rgBilRecDetails").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblBilRecId");
                                sender.control.get_items().clear();
                                sender.control.hideDropDown();
                                $find(sender.id.replace("bil_rec_chg_code_rcbChgReason", "bil_rec_chg_id_rtbBilRecId")).set_value(prevChgReasonId.innerHTML.trim());
                                $find(sender.id.replace("rcbChgReason", "rcbChgReason")).set_text(prevChgReason.innerText.trim());
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                            eve.preventDefault();
                        }
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                function rcbChgReason_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() != "") {
                        $find(sender.get_id().replace("bil_rec_chg_code_rcbChgReason", "bil_rec_chg_id_rtbBilRecId")).set_value(sender.get_value());
                    }
                    else {
                        $find(sender.get_id().replace("bil_rec_chg_code_rcbChgReason", "bil_rec_chg_id_rtbBilRecId")).set_value("");
                    }
                }

                function rtbReconComment_onkeyDown(sender, eve) {
                    var selIndex = $find("rgBilRecDetails")._selectedIndexes;
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        if (IsInsert) {
                            if (selIndex >= 0) {
                                $find(sender.id.replace("rgBilRecDetails_recon_comment_rtbReconComment", "rtbReconComment")).set_value($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().getCellByColumnUniqueName($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_selectedItems()[0], "recon_comment").innerText.trim());
                            }
                            else {
                                alert("No selected record to copy value from.");
                            }
                        }
                        else if (IsInsert == false) {
                            if ($find("rgBilRecDetails").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var prevLnkValue = $find("rgBilRecDetails").get_masterTableView().get_dataItems()[rowIndex - 2]._element.getElementsByTagName("a")[0];
                                $find(sender.id.replace("rgBilRecDetails_recon_comment_rtbReconComment", "rtbReconComment")).set_value(prevLnkValue.innerHTML);
                                //                                if (prevLnkValue == undefined) {
                                ////                                    var prevLabelValue = $find("rgBilRecDetails").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblChangeCom");
                                //                                    $find(sender.id.replace("rgBilRecDetails_recon_comment_rtbReconComment", "rtbReconComment")).set_value(prevLabelValue.innerText);
                                //                                }
                                //                                else {
                                //                                    $find(sender.id.replace("rgBilRecDetails_recon_comment_rtbReconComment", "rtbReconComment")).set_value(prevLnkValue.innerText);
                                //                                }
                            }
                            else {
                                alert("No previous record to copy value from.");
                            }
                        }
                        eve.preventDefault();
                    }
                    // Next Row will open after entered Recon Comment using Tab key
                    else if (eve.keyCode == "9") {
                        var LName = $find(sender.id.replace("recon_comment_rtbReconComment", "last_name_rtbLastName")).get_value();
                        var Fname = $find(sender.id.replace("recon_comment_rtbReconComment", "first_name_rtbFName")).get_value();
                        var PayAmt = $find(sender.id.replace("recon_comment_rtbReconComment", "carrier_payable_amt_rntPayAmt")).get_value().toString();
                        var Cov = $find(sender.id.replace("recon_comment_rtbReconComment", "ecs_coverage_rtbECSCoverage")).get_value();
                        var PlanType = $find(sender.id.replace("recon_comment_rtbReconComment", "ecs_plan_type_rtbPlanType")).get_value();
                        var SSN = $find(sender.id.replace("recon_comment_rtbReconComment", "SSN_rtbSSN")).get_value();
                        setTimeout(function () {
                            var ChgComm = $find(sender.id.replace("rtbReconComment", "rtbReconComment")).get_value();
                            if (IsInsert) {
                                if (LName != "" && Fname != "" && PayAmt != "" && Cov != "" && PlanType != "" && SSN != "") {
                                    var rgBilRecDetails = $find("<%= rgBilRecDetails.ClientID%>");
                                    eve.stopPropagation();
                                    eve.preventDefault();
                                    nextRowFlag = "Y";
                                    rgBilRecDetails.get_batchEditingManager()._tryCloseEdits(document.body);
                                }
                            }
                            else if (IsInsert == false) {
                                var SysGenFlag = $find("rgBilRecDetails").get_masterTableView().get_selectedItems()[0].getDataKeyValue("system_gen_flag");
                                if (SysGenFlag == "Y" && PayAmt != "") {
                                    var rgBilRecDetails = $find("<%= rgBilRecDetails.ClientID%>");
                                    eve.stopPropagation();
                                    eve.preventDefault();
                                    nextRowFlag = "Y";
                                    rgBilRecDetails.get_batchEditingManager()._tryCloseEdits(document.body);
                                }
                                else if (SysGenFlag == "N" && LName != "" && Fname != "" && PayAmt != "" && Cov != "" && PlanType != "" && SSN != "") {
                                    var rgBilRecDetails = $find("<%= rgBilRecDetails.ClientID%>");
                                    nextRowFlag = "Y";
                                    rgBilRecDetails.get_batchEditingManager()._tryCloseEdits(document.body);
                                }
                            }
                        }, 30);
                    }
                    PreventBackSpaceTemp(sender, eve);
                }

                // F3 option End

                function PreventBackSpaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charcode || evt.keyCode;
                            if (keyCode === 8) {
                                if (evt.preventDefault) {
                                    evt.preventDefault();
                                } else {
                                    evt.returnValue = false;
                                }
                            }
                        }
                    }
                }

                function lnkChangeComment_OnClientClick(sender) {
                    $find("<%= rwChangeComment.ClientID %>").show();
                    document.getElementById("rwChangeComment_C_lblChgComment").innerHTML = sender.innerHTML.toUpperCase();
                    $find("<%= rwChangeComment.ClientID %>").set_height(document.getElementById("<%= tblChangeComment.ClientID %>").clientHeight + 50);
                    $find("<%= rwChangeComment.ClientID %>").set_width(document.getElementById("<%= tblChangeComment.ClientID %>").clientWidth + 20);
                    return false;
                }

                function rbCancelRecord_OnClientClicked(sender, args) {
                    $find("<%= rwSelectRecord.ClientID %>").close();
                }

                function rbSaveRecord_OnClientClicked(sender, args) {
                    if (Page_ClientValidate("vgBillDetails")) {
                        $find("<%= rwSelectRecord.ClientID %>").close();
                        $find("<%= ralpReconBill.ClientID %>").show("<%= tblReconcileBill.ClientID %>");
                        var rtbPlanTyp = $find("<%= rtbPlanTyp.ClientID %>").get_value();
                        var rtbSSNN = $find("<%= rtbSSNN.ClientID %>").get_value();
                        var rtbLName = $find("<%= rtbLName.ClientID %>").get_value();
                        var rtbFirstName = $find("<%= rtbFirstName.ClientID %>").get_value();
                        var rtbECSCvg = $find("<%= rtbECSCvg.ClientID %>").get_value();
                        var rntECSBillAmount = $find("<%= rntECSBillAmount.ClientID %>").get_value();
                        var rntRecAmount = $find("<%= rntRecAmount.ClientID %>").get_value();
                        var rntPayAmount = $find("<%= rntPayAmount.ClientID %>").get_value();
                        var rtbRecTyp = $find("<%= rtbRecTyp.ClientID %>").get_value();
                        var rtbActStatus = $find("<%= rtbActStatus.ClientID %>").get_value();
                        var rtbReconComments = $find("<%= rtbReconComments.ClientID %>").get_value();
                        var BilRecHdrId = document.getElementById("<%= hfBilRecHdrID.ClientID %>").value;
                        var rcbChgReas = $find("<%= rcbChgReas.ClientID %>").get_value();
                        var rntVolume = $find("<%= rntVolume.ClientID %>").get_value();
                        var rntECSSalary = $find("<%= rntECSSalary.ClientID %>").get_value();
                        var EcsBillType = "";
                        var SysGenFlag = "N";
                        var BillPerFrom = "";
                        var BillPerUpto = "";
                        var EcsCobraFlag = "N";
                        var ResolvComm = "";
                        var ResolvName = "";
                        var ResolvDate = "";

                        PageMethods.SaveF4Record(rtbPlanTyp, rtbSSNN, rtbLName, rtbFirstName, rtbECSCvg, rntECSBillAmount, rntRecAmount, rntPayAmount, SysGenFlag, rtbRecTyp, rtbActStatus, rtbReconComments, BilRecHdrId, rcbChgReas, EcsBillType, BillPerFrom, BillPerUpto, EcsCobraFlag, ResolvComm, rntVolume, rntECSSalary, ResolvName, ResolvDate, SaveF4RecordSuccess, SaveF4RecordFailure)

                        function SaveF4RecordSuccess(result) {
                            if (result.split("|")[0] != "SUCCESS") {
                                $find("<%= ralpReconBill.ClientID %>").hide("<%= tblReconcileBill.ClientID %>");
                                alert(result.split("|")[1]);
                            }
                            else {
                                BindBillDetails();
                                var BilRecDtlID = result.split("|")[1];
                                var BilRecDtlIndex = $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView();
                                $find("<%= rgBilRecDetails.ClientID %>").clearSelectedItems();
                                $find("<%= rgBilRecDetails.ClientID %>").get_masterTableView().get_dataItems()[0].set_selected(true);
                                //                                document.getElementById("<%= lblTotRec.ClientID %>").innerHTML = "Record: " + 1 + "/" + (parseInt(NewRecLength) - (parseInt(1)));
                            }
                        }

                        function SaveF4RecordFailure(result) {
                            $find("<%= ralpReconBill.ClientID %>").hide("<%= tblReconcileBill.ClientID %>");
                            alert(result.get_message());
                        }
                    }
                }

                function alertMessage(sender, args) {
                    if ($find("rgBilRecDetails").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("rgBilRecDetails").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView()) == true) || (document.getElementById("<%= hfOldStatus.ClientID %>").value != $find("<%= rcbStatusED.ClientID %>").get_value())) {
                            alert("Please save or cancel the changes.");
                            return false;
                        }
                        else {
                            $find("<%= ralpReconBill.ClientID %>").show("<%= tblReconcileBill.ClientID %>");
                            BindBillDetails();
                            return false;
                        }
                    }
                    else {
                        $find("<%= ralpReconBill.ClientID %>").show("<%= tblReconcileBill.ClientID %>");
                        BindBillDetails();
                        return false;
                    }
                }

                function lnkDetClearFilter_OnClientClick(sender, args) {
                    if ($find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView()) == true || (document.getElementById("<%= hfOldStatus.ClientID %>").value != $find("<%= rcbStatusED.ClientID %>").get_value())) {
                        alert("Please save or cancel the changes.");
                        return false;
                    }
                    else {
                        ClearDetailsFilter();
                        return false;
                    }
                }

                function ClearDetailsFilter() {
                    $find("<%= ralpReconBill.ClientID %>").show("<%= tblReconcileBill.ClientID %>");
                    var grid = $find("<%= rgBilRecDetails.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    var last_name = $telerik.findElement(filterRow[0], "last_name");
                    var first_name = $telerik.findElement(filterRow[0], "first_name");
                    var ecs_bill_amt = $telerik.findElement(filterRow[0], "ecs_bill_amt");
                    var carrier_payable_amt = $telerik.findElement(filterRow[0], "carrier_payable_amt");
                    var ecs_coverage = $telerik.findElement(filterRow[0], "ecs_coverage");
                    var ecs_plan_type = $telerik.findElement(filterRow[0], "ecs_plan_type");
                    var SSN = $telerik.findElement(filterRow[0], "SSN");
                    var bil_rec_chg_code = $telerik.findElement(filterRow[0], "bil_rec_chg_code");
                    var recon_comment = $telerik.findElement(filterRow[0], "recon_comment");
                    var rcbECSCobraFlag = $telerik.findElement(filterRow[0], "rcbECSCobraFlag");
                    var ecs_salary = $telerik.findElement(filterRow[0], "ecs_salary");
                    var ecs_benefit_volume = $telerik.findElement(filterRow[0], "ecs_benefit_volume");
                    var ecs_bill_type = $telerik.findElement(filterRow[0], "ecs_bill_type");
                    var ecs_bill_period_from = $telerik.findElement(filterRow[0], "ecs_bill_period_from");
                    var ecs_bill_period_upto = $telerik.findElement(filterRow[0], "ecs_bill_period_upto");
                    var ecs_received_amt = $telerik.findElement(filterRow[0], "ecs_received_amt");
                    var user_action_status = $telerik.findElement(filterRow[0], "user_action_status");
                    var user_record_action = $telerik.findElement(filterRow[0], "user_record_action");

                    grid.get_masterTableView().get_filterExpressions().clear();

                    last_name.value = "";
                    first_name.value = "";
                    ecs_bill_amt.value = "";
                    carrier_payable_amt.value = "";
                    ecs_coverage.value = "";
                    ecs_plan_type.value = "";
                    SSN.value = "";
                    bil_rec_chg_code.value = "";
                    recon_comment.value = "";
                    if (rcbECSCobraFlag.value != "All")
                        rcbECSCobraFlag.findItemByText("All").select();
                    ecs_salary.value = "";
                    ecs_benefit_volume.value = "";
                    ecs_bill_type.value = "";
                    ecs_bill_period_from.value = "";
                    ecs_bill_period_upto.value = "";
                    ecs_received_amt.value = "";
                    user_action_status.value = "";
                    user_record_action.value = "";
                    BindBillDetails();
                    //$find("<%= ralpReconBill.ClientID %>").hide("<%= tblReconcileBill.ClientID %>");
                }

                function lnkDetShowFilter_OnClientClick(sender, args) {
                    if ($find("rgBilRecDetails").get_masterTableView().get_dataItems().length != 0) {
                        if (($find("rgBilRecDetails").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView()) == true) || (document.getElementById("<%= hfOldStatus.ClientID %>").value != $find("<%= rcbStatusED.ClientID %>").get_value())) {
                            alert("Please save or cancel the changes.");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= ralpReconBill.ClientID %>").show("<%= tblReconcileBill.ClientID %>");
                        $find('<%=rgBilRecDetails.ClientID %>').get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgBilRecDetails.ClientID %>").get_element(), "lnkDetClearFilter").style.display = "";
                        $find("<%= ralpReconBill.ClientID %>").hide("<%= tblReconcileBill.ClientID %>");
                    }
                    else {
                        $find('<%=rgBilRecDetails.ClientID %>').get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgBilRecDetails.ClientID %>").get_element(), "lnkDetClearFilter").style.display = "none";
                        ClearDetailsFilter();
                    }
                    return false;
                }

                function rcbChgReason_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {
                                item.select();
                            }
                            sender.commitChanges();
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert("Session Expired");
                                return false;
                            }
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rgBilRecDetails_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "last_name" || args.get_columnUniqueName() == "first_name" || args.get_columnUniqueName() == "carrier_payable_amt" || args.get_columnUniqueName() == "ecs_coverage" || args.get_columnUniqueName() == "ecs_plan_type" || args.get_columnUniqueName() == "SSN" || args.get_columnUniqueName() == "bil_rec_chg_id" || args.get_columnUniqueName() == "recon_comment" || args.get_columnUniqueName() == "user_action_status") {
                            var dataItem = sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1];
                            var bil_rec_dtl_id = dataItem.getDataKeyValue("bil_rec_dtl_id");
                            var OldLastName = dataItem.getDataKeyValue("last_name");
                            var OldFirstName = dataItem.getDataKeyValue("first_name");
                            var OldCarPayAmt = dataItem.getDataKeyValue("carrier_payable_amt");
                            var OldEcsCov = dataItem.getDataKeyValue("ecs_coverage");
                            var OldEcsPlanType = dataItem.getDataKeyValue("ecs_plan_type");
                            var OldSSN = dataItem.getDataKeyValue("SSN");
                            var OldBilRecChagId;
                            if (dataItem.getDataKeyValue("bil_rec_chg_id") != null) {
                                OldBilRecChagId = dataItem.getDataKeyValue("bil_rec_chg_id");
                            }
                            else {
                                OldBilRecChagId = "";
                            }
                            var OldRecComment;
                            if (dataItem.getDataKeyValue("recon_comment") != null) {
                                OldRecComment = dataItem.getDataKeyValue("recon_comment");
                            }
                            else {
                                OldRecComment = "";
                            }
                            
                            var OldUserActStatus = dataItem.getDataKeyValue("user_action_status");
                            var OldUserRecAction = dataItem.getDataKeyValue("user_record_action");

                            // Last Name
                            if (args.get_columnUniqueName() == "last_name") {
                                var NewLastName = args.get_editorValue().toUpperCase();
                                var NewFirstName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "first_name"));
                                var NewCarPayAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_payable_amt"));
                                var NewEcsCov = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_coverage"));
                                var NewPlanType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_plan_type"));
                                var NewSSN = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "SSN"));
                                var NewBilRecChagId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "bil_rec_chg_id"));
                                var NewRecComment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "recon_comment"));
                                var NewUserActStatus = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERACTIONSTATUS"));
                                var NewUserRecAction = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERRECORDACTION"));
                            }
                            // First Name
                            if (args.get_columnUniqueName() == "first_name") {
                                var NewFirstName = args.get_editorValue().toUpperCase();
                                var NewLastName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "last_name"));
                                var NewCarPayAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_payable_amt"));
                                var NewEcsCov = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_coverage"));
                                var NewPlanType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_plan_type"));
                                var NewSSN = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "SSN"));
                                var NewBilRecChagId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "bil_rec_chg_id"));
                                var NewRecComment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "recon_comment"));
                                var NewUserActStatus = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERACTIONSTATUS"));
                                var NewUserRecAction = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERRECORDACTION"));
                            }
                            // Carrier Payable Amount
                            if (args.get_columnUniqueName() == "carrier_payable_amt") {
                                var NewCarPayAmt = args.get_editorValue().toUpperCase();
                                var NewLastName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "last_name"));
                                var NewFirstName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "first_name"));
                                var NewEcsCov = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_coverage"));
                                var NewPlanType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_plan_type"));
                                var NewSSN = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "SSN"));
                                var NewBilRecChagId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "bil_rec_chg_id"));
                                var NewRecComment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "recon_comment"));

                                var SysGenFlag = dataItem.getDataKeyValue("system_gen_flag");
                                var rntPayAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_payable_amt"));
                                var lblETECSBillAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_bill_amt"));
                                var lblRecType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "user_record_action"));
                                var rcbActionStatus = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "user_action_status"));
                                var NewUserActStatus, NewUserRecAction;

                                //   Manage user record action start
                                if ((SysGenFlag == "Y") && ((rntPayAmt != lblETECSBillAmt) || (NewBilRecChagId != "") || (NewRecComment != "")) && (lblRecType != "MODIFIED")) {
                                    $telerik.findControl(args.get_row(), "rtbActionhide").set_value("NEW");
                                    $telerik.findControl(args.get_row(), "rtbRecTypehide").set_value("MODIFIED");
                                    NewUserActStatus = "NEW";
                                    NewUserRecAction = "MODIFIED";                                  
                                }
                                else {
                                    NewUserActStatus = rcbActionStatus;
                                    NewUserRecAction = lblRecType;
//                                    $telerik.findControl(args.get_row(), "rtbActionhide").set_value(rcbActionStatus);
//                                    $telerik.findControl(args.get_row(), "rtbRecTypehide").set_value(lblRecType);
                                }
                                //   Manage user record action end  
//                                var NewUserActStatus = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERACTIONSTATUS"));
//                                var NewUserRecAction = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERRECORDACTION"));
                            }
                            // ECS Coverage
                            if (args.get_columnUniqueName() == "ecs_coverage") {
                                var NewEcsCov = args.get_editorValue().toUpperCase();
                                var NewLastName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "last_name"));
                                var NewFirstName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "first_name"));
                                var NewCarPayAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_payable_amt"));
                                var NewPlanType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_plan_type"));
                                var NewSSN = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "SSN"));
                                var NewBilRecChagId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "bil_rec_chg_id"));
                                var NewRecComment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "recon_comment"));
                                var NewUserActStatus = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERACTIONSTATUS"));
                                var NewUserRecAction = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERRECORDACTION"));
                            }
                            // ECS Plan Type
                            if (args.get_columnUniqueName() == "ecs_plan_type") {
                                var NewPlanType = args.get_editorValue().toUpperCase();
                                var NewLastName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "last_name"));
                                var NewFirstName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "first_name"));
                                var NewCarPayAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_payable_amt"));
                                var NewEcsCov = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_coverage"));
                                var NewSSN = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "SSN"));
                                var NewBilRecChagId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "bil_rec_chg_id"));
                                var NewRecComment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "recon_comment"));
                                var NewUserActStatus = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERACTIONSTATUS"));
                                var NewUserRecAction = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERRECORDACTION"));
                            }
                            // SSN
                            if (args.get_columnUniqueName() == "SSN") {
                                var NewSSN = args.get_editorValue().toUpperCase();
                                var NewLastName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "last_name"));
                                var NewFirstName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "first_name"));
                                var NewCarPayAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_payable_amt"));
                                var NewEcsCov = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_coverage"));
                                var NewPlanType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_plan_type"));
                                var NewBilRecChagId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "bil_rec_chg_id"));
                                var NewRecComment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "recon_comment"));
                                var NewUserActStatus = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERACTIONSTATUS"));
                                var NewUserRecAction = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERRECORDACTION"));
                            }
                            // Change Reason
                            if (args.get_columnUniqueName() == "bil_rec_chg_id") {
                                var NewBilRecChagId = args.get_editorValue().toUpperCase();
                                var NewLastName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "last_name"));
                                var NewFirstName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "first_name"));
                                var NewCarPayAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_payable_amt"));
                                var NewEcsCov = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_coverage"));
                                var NewPlanType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_plan_type"));
                                var NewSSN = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "SSN"));
                                var NewRecComment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "recon_comment"));

                                var SysGenFlag = dataItem.getDataKeyValue("system_gen_flag");
                                var rntPayAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_payable_amt"));
                                var lblETECSBillAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_bill_amt"));
                                var lblRecType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "user_record_action"));
                                var rcbActionStatus = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "user_action_status"));
                                var NewUserActStatus, NewUserRecAction;

                                //   Manage user record action start
                                if ((SysGenFlag == "Y") && ((rntPayAmt != lblETECSBillAmt) || (NewBilRecChagId != "") || (NewRecComment != "")) && (lblRecType != "MODIFIED")) {
                                    $telerik.findControl(args.get_row(), "rtbActionhide").set_value("NEW");
                                    $telerik.findControl(args.get_row(), "rtbRecTypehide").set_value("MODIFIED");
                                    NewUserActStatus = "NEW";
                                    NewUserRecAction = "MODIFIED";
                                }
                                else {
//                                    $telerik.findControl(args.get_row(), "rtbActionhide").set_value(rcbActionStatus);
//                                    $telerik.findControl(args.get_row(), "rtbRecTypehide").set_value(lblRecType);
                                    NewUserActStatus = rcbActionStatus;
                                    NewUserRecAction = lblRecType;
                                }
                                //   Manage user record action end  
//                                var NewUserActStatus = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERACTIONSTATUS"));
//                                var NewUserRecAction = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERRECORDACTION"));
                                
                            }
                            // Change Comment
                            if (args.get_columnUniqueName() == "recon_comment") {
                                var NewRecComment = args.get_editorValue().toUpperCase();
                                var NewLastName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "last_name"));
                                var NewFirstName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "first_name"));
                                var NewCarPayAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_payable_amt"));
                                var NewEcsCov = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_coverage"));
                                var NewPlanType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_plan_type"));
                                var NewSSN = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "SSN"));
                                var NewBilRecChagId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "bil_rec_chg_id"));

                                var SysGenFlag = dataItem.getDataKeyValue("system_gen_flag");
                                var rntPayAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_payable_amt"));
                                var lblETECSBillAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_bill_amt"));
                                var lblRecType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "user_record_action"));
                                var rcbActionStatus = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "user_action_status"));
                                var NewUserActStatus, NewUserRecAction;

                                //   Manage user record action start
                                if ((SysGenFlag == "Y") && ((rntPayAmt != lblETECSBillAmt) || (NewBilRecChagId != "") || (NewRecComment != "")) && (lblRecType != "MODIFIED")) {
                                    $telerik.findControl(args.get_row(), "rtbActionhide").set_value("NEW");
                                    $telerik.findControl(args.get_row(), "rtbRecTypehide").set_value("MODIFIED");
                                    NewUserActStatus = "NEW";
                                    NewUserRecAction = "MODIFIED";
                                }
                                else {
                                    NewUserActStatus = rcbActionStatus;
                                    NewUserRecAction = lblRecType;
//                                    $telerik.findControl(args.get_row(), "rtbActionhide").set_value(rcbActionStatus);
//                                    $telerik.findControl(args.get_row(), "rtbRecTypehide").set_value(lblRecType);
                                }
                                //   Manage user record action end  
//                                var NewUserActStatus = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERACTIONSTATUS"));
//                                var NewUserRecAction = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERRECORDACTION"));
                                
                            }
                            // Action
                            if (args.get_columnUniqueName() == "user_action_status") {
                                var NewUserActStatus = args.get_editorValue().toUpperCase();
                                var NewLastName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "last_name"));
                                var NewFirstName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "first_name"));
                                var NewCarPayAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_payable_amt"));
                                var NewEcsCov = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_coverage"));
                                var NewPlanType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_plan_type"));
                                var NewSSN = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "SSN"));
                                var NewBilRecChagId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "bil_rec_chg_id"));
                                var NewRecComment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "recon_comment"));
                                var NewUserRecAction = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERRECORDACTION"));
                            }
                            // Hidden UserActionStatus
                            if (args.get_columnUniqueName() == "USERACTIONSTATUS") {
                                var NewUserActStatus = args.get_editorValue().toUpperCase();
                                var NewLastName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "last_name"));
                                var NewFirstName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "first_name"));
                                var NewCarPayAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_payable_amt"));
                                var NewEcsCov = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_coverage"));
                                var NewPlanType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_plan_type"));
                                var NewSSN = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "SSN"));
                                var NewBilRecChagId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "bil_rec_chg_id"));
                                var NewRecComment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "recon_comment"));
                                var NewUserRecAction = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERRECORDACTION"));
                            }
                            // Hidden UserRecAction
                            if (args.get_columnUniqueName() == "USERRECORDACTION") {
                                var NewUserRecAction = args.get_editorValue().toUpperCase();
                                var NewLastName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "last_name"));
                                var NewFirstName = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "first_name"));
                                var NewCarPayAmt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "carrier_payable_amt"));
                                var NewEcsCov = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_coverage"));
                                var NewPlanType = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "ecs_plan_type"));
                                var NewSSN = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "SSN"));
                                var NewBilRecChagId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "bil_rec_chg_id"));
                                var NewRecComment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "recon_comment"));
                                var NewUserActStatus = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "USERACTIONSTATUS"));
                            }
                            var rlbReconcileBill = $find("<%= rlbReconcileBill.ClientID %>");
                            var matchItem = rlbReconcileBill.findItemByValue(bil_rec_dtl_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(NewLastName + "|" + NewFirstName + "|" + NewCarPayAmt + "|" + NewEcsCov + "|" + NewPlanType + "|" + NewSSN + "|" + NewBilRecChagId + "|" + NewRecComment + "|" + NewUserActStatus + "|" + NewUserRecAction);
                                item.set_value(bil_rec_dtl_id);
                                rlbReconcileBill.trackChanges();
                                rlbReconcileBill.get_items().add(item);
                                rlbReconcileBill.commitChanges();
                            }
                            else {
                                if (NewLastName != OldLastName || NewFirstName != OldFirstName || NewCarPayAmt != OldCarPayAmt || NewEcsCov != OldEcsCov || NewPlanType != OldEcsPlanType || NewSSN != OldSSN || NewBilRecChagId != OldBilRecChagId || NewRecComment != OldRecComment || NewUserActStatus != OldUserActStatus || NewUserRecAction != OldUserRecAction) {
                                    matchItem.set_text(NewLastName + "|" + NewFirstName + "|" + NewCarPayAmt + "|" + NewEcsCov + "|" + NewPlanType + "|" + NewSSN + "|" + NewBilRecChagId + "|" + NewRecComment + "|" + NewUserActStatus + "|" + NewUserRecAction);
                                }
                                else {
                                    rlbReconcileBill.trackChanges();
                                    rlbReconcileBill.get_items().remove(matchItem);
                                    rlbReconcileBill.commitChanges();
                                }
                            }
                        }
                    }
                }

                function ClearBatchEditingChanges(sender) {
                    $find("<%= rlbReconcileBill.ClientID %>").get_items().clear();
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
                    sender.repaint();
                    return false;
                }

                function DeleteNegativeIndexItem(sender) {
                    var masterTableView = sender.get_masterTableView();
                    var itemCount = masterTableView.get_dataItems().length;
                    if (itemCount > 0) {
                        for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                            if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                userDeletedFlag = "N";
                                sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                                userDeletedFlag = "Y";
                            }
                            else
                                break;
                        }
                    }
                }

                function DeleteDetailsRecord(sender) {
                    var bil_rec_dtl_id = sender.getAttribute("bil_rec_dtl_id");
                    var last_name = sender.getAttribute("last_name");
                    var rgBilRecDetails = $find("<%= rgBilRecDetails.ClientID %>");
                    if (confirm("Are you sure you want to delete this Last Name - " + last_name + "?")) {
                        if (rgBilRecDetails.get_batchEditingManager().hasChanges(rgBilRecDetails.get_masterTableView()) == false) {
                            DetailXml = "";
                            AppendDetailXml(bil_rec_dtl_id, '', '', '', '', '', '', '', '', '', '', 'DELETE');
                            $find("<%= ralpReconBill.ClientID %>").show("<%= tblReconcileBill.ClientID %>");
                            var BilRecHdrId = document.getElementById("<%= hfBilRecHdrID.ClientID %>").value;
                            var BilRecDtlId = bil_rec_dtl_id;
                            var DelFlag = "Y";
                            PageMethods.InsUpdDelDetails(BilRecHdrId, BilRecDtlId, DelFlag, "<bil_recon>" + DetailXml + "</bil_recon>", InsUpdDelDetailsSuccess, InsUpdDelDetailsFailure)
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function rbsummary_OnClientClicked(sender, args) {
                    if (($find("<%= rgBilRecDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBilRecDetails.ClientID %>").get_masterTableView()) == true) || (document.getElementById("<%= hfOldStatus.ClientID %>").value != $find("<%= rcbStatusED.ClientID %>").get_value())) {
                        alert("Please save or cancel the changes.");
                        return false;
                    }
                    var BilRecHdrId = document.getElementById("<%= hfBilRecHdrID.ClientID %>").value;
                    $find("<%=ralpReconBill.ClientID %>").show("<%=tblReconcileBill.ClientID %>");

                    PageMethods.SummaryDetails(BilRecHdrId, SummaryDetailsSuccess, SummaryDetailsFailure);
                    function SummaryDetailsSuccess(result) {
                        var rgBillSummary = $find("<%= rgBillSummary.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                $find("<%= rwDetailSummary.ClientID %>").show();
                                rgBillSummary.set_virtualItemCount(result[0].RowCount);
                                rgBillSummary.set_dataSource(result);
                                rgBillSummary.dataBind();
                                rgBillSummary_OnGridCreated($find("<%= rgBillSummary.ClientID %>"), '');
                                $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                            }
                            else {
                                $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                            SummaryDetailsEmptyGrid();
                        }
                    }

                    function SummaryDetailsFailure(result) {
                        $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                        alert(result.get_message());
                    }
                }

                function SummaryDetailsEmptyGrid() {
                    $find("<%= rgBillSummary.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgBillSummary.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rwDetailSummary.ClientID %>").set_height(document.getElementById("<%= tblSummaryWindow.ClientID %>").clientHeight + 50);
                    $find("<%= rwDetailSummary.ClientID %>").show();
                }

                function rbAgeGroup_OnClientClicking(sender, args) {
                    var BilRecHdrId = document.getElementById("<%= hfBilRecHdrID.ClientID %>").value;
                    $find("<%=ralpReconBill.ClientID %>").show("<%=tblReconcileBill.ClientID %>");

                    PageMethods.VolAgeGroup(BilRecHdrId, VolAgeGroupSuccess, VolAgeGroupFailure);
                    function VolAgeGroupSuccess(result) {
                        var rgVoluntaryProduct = $find("<%= rgVoluntaryProduct.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                $find("<%= rwVoluntaryProduct.ClientID %>").show();
                                rgVoluntaryProduct.set_virtualItemCount(result[0].RowCount);
                                rgVoluntaryProduct.set_dataSource(result);
                                rgVoluntaryProduct.dataBind();
                                rgVoluntaryProduct_OnGridCreated($find("<%= rgVoluntaryProduct.ClientID %>"), '');
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            VolAgeGroupEmptyGrid();
                        }
                        $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                    }

                    function VolAgeGroupFailure(result) {
                        $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                        alert(result.get_message());
                    }
                }

                function VolAgeGroupEmptyGrid() {
                    $find("<%= rgVoluntaryProduct.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgVoluntaryProduct.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rwVoluntaryProduct.ClientID %>").set_height(document.getElementById("<%= tblVoluntaryProduct.ClientID %>").clientHeight + 50);
                    $find("<%= rwVoluntaryProduct.ClientID %>").show();
                }

                function rbDivision_OnClientClicking(sender, args) {
                    var BilRecHdrId = document.getElementById("<%= hfBilRecHdrID.ClientID %>").value;
                    $find("<%=ralpReconBill.ClientID %>").show("<%=tblReconcileBill.ClientID %>");

                    PageMethods.DivisionBreakup(BilRecHdrId, DivisionBreakupSuccess, DivisionBreakupFailure);
                    function DivisionBreakupSuccess(result) {
                        var rgDivisionBreakUp = $find("<%= rgDivisionBreakUp.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                $find("<%= rwDivisionBreakup.ClientID %>").show();
                                rgDivisionBreakUp.set_virtualItemCount(result[0].RowCount);
                                rgDivisionBreakUp.set_dataSource(result);
                                rgDivisionBreakUp.dataBind();
                                rgDivisionBreakUp_OnGridCreated($find("<%= rgDivisionBreakUp.ClientID %>"), '');
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            DivisionBreakupEmptyGrid();
                        }
                        $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                    }

                    function DivisionBreakupFailure(result) {
                        $find("<%=ralpReconBill.ClientID %>").hide("<%=tblReconcileBill.ClientID %>");
                        alert(result.get_message());
                    }
                }

                function DivisionBreakupEmptyGrid() {
                    $find("<%= rgDivisionBreakUp.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgDivisionBreakUp.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rwDivisionBreakup.ClientID %>").set_height(document.getElementById("<%= tblDivisionBreakup.ClientID %>").clientHeight + 50);
                    $find("<%= rwDivisionBreakup.ClientID %>").show();
                }                

            </script>
        </telerik:RadScriptBlock>
        <table id="tblReconcileBill" width="100%" runat="server" style="table-layout: fixed">
            <tr>
                <td style="width: 100%">
                    <table>
                        <tr>
                            <td style="width: 25px" valign="top">
                                <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Enter value for Find" OnClientClick="return imgFind_OnClientClick(this);" />
                            </td>
                            <td style="width: 90px" valign="top">
                                <asp:Label ID="lblGrpNumED" runat="server" Text="Group Num"></asp:Label>
                            </td>
                            <td style="width: 120px" valign="top">
                                <UC:ucReconciliationGroup ID="ucReconciliationGroup" runat="server" />
                            </td>
                            <td style="width: 80px" valign="top">
                                <asp:Label ID="lblGroupED" runat="server" Text="Group"></asp:Label>
                            </td>
                            <td style="width: 150px" valign="top">
                                <telerik:RadTextBox ID="rtbGroupED" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="rfvlblGrpNum" runat="server" Text="*" ForeColor="Red" Visible="false"></asp:Label>
                            </td>
                            <td style="width: 75px" valign="top">
                                <asp:Label ID="lblCarrierED" runat="server" Text="Carrier"></asp:Label>
                            </td>
                            <td style="width: 200px" valign="top">
                                <telerik:RadComboBox ID="rcbCarrierIT" runat="server" Width="110px" DropDownWidth="500px"
                                    EnableLoadOnDemand="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                    HighlightTemplatedItems="true" MarkFirstMatch="true" TabIndex="2" OnClientKeyPressing="OnClientKeyPressing"
                                    AutoPostBack="false" OnClientItemsRequested="rcbCarrierIT_OnClientItemsRequested"
                                    OnClientItemsRequesting="rcbCarrierIT_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbCarrierIT_OnClientSelectedIndexChanged"
                                    OnClientDropDownClosed="rcbCarrierIT_OnClientDropDownClosed" Enabled="false">
                                    <HeaderTemplate>
                                        <table width="450px">
                                            <tr>
                                                <td align="left" style="width: 140px">
                                                    <asp:Label ID="lblPartyNum" runat="server" Text="Party Num"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 150px">
                                                    <asp:Label ID="lblFName" runat="server" Text="First Name"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 150px">
                                                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                                    <table width="450px">
                                                        <tr>
                                                            <td align="left" style="width: 140px; vertical-align:top">
                                                                #= Text #
                                                            </td>
                                                            <td align="left" style="width: 150px; vertical-align:top">
                                                                #= Attributes.first_name #
                                                            </td>
                                                            <td align="left" style="width: 150px; vertical-align:top">
                                                                #= Attributes.name #
                                                            </td>                                                           
                                                        </tr>
                                                    </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="ReconcileBill.aspx" Method="GetInsCarrier">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvCarrierIT" runat="server" Text="*" ForeColor="Red" Visible="false"></asp:Label>
                            </td>
                            <td style="width: 120px" valign="top">
                                <asp:Label ID="lblECSBillDateED" runat="server" Text="ECS Bill Date"></asp:Label>
                            </td>
                            <td style="width: 115px" valign="top">
                                <telerik:RadDatePicker ID="rdpECSBilDateIT" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                    Width="100px" Enabled="false">
                                    <DateInput ID="diECSBilDateIT" runat="server" TabIndex="3" DateFormat="MM-dd-yyyy"
                                        DisplayDateFormat="MM-dd-yyyy">
                                        <ClientEvents OnKeyPress="RestrictEnterKey" OnValueChanged="rdpECSBilDateIT_OnValueChanged"
                                            OnValueChanging="rdpECSBilDateIT_OnValueChanging" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblrfvECSBilDateIT" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvECSBilDateIT" runat="server" Display="Dynamic"
                                    ControlToValidate="rdpECSBilDateIT" Style="text-align: center" ErrorMessage="Please select ECS Bill Date"
                                    ForeColor="Red" ValidationGroup="vgrdfReconcileBill"></asp:RequiredFieldValidator>
                                <br />
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:ImageButton ID="imgbtnAdd" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                    CommandName="Add" Width="18px" Height="18px" OnClientClick="return imgbtnAdd_OnClientClick(this);"
                                    ToolTip="Add Bill Reconciliation" />
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblMatchBillED" runat="server" Text="Match Bill of"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbMatchBillED" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="120px" ValidationGroup="vgrdfReconcileBill">
                                </telerik:RadTextBox>
                                <%--<asp:Label ID="lblrfvMatchBillED" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvMatchBillED" runat="server" Display="Dynamic"
                                    ControlToValidate="rtbMatchBillED" ErrorMessage="Please enter Match Bill of"
                                    ForeColor="Red" ValidationGroup="vgrdfReconcileBill"></asp:RequiredFieldValidator>
                                <br />--%>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblStatusED" runat="server" Text="Status"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbStatusED" runat="server" Width="110px" MarkFirstMatch="true"
                                    SelectedValue='<%# Bind("STATUS") %>' TabIndex="4" Filter="StartsWith" OnClientKeyPressing="rcbStatus_OnClientKeyPressing"
                                    ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" Enabled="false">
                                    <Items>
                                        <telerik:RadComboBoxItem Value="NEW" Text="NEW" />
                                        <telerik:RadComboBoxItem Value="RECONCILED" Text="RECONCILED" />
                                        <telerik:RadComboBoxItem Value="APPROVED" Text="APPROVED" />
                                        <telerik:RadComboBoxItem Value="PAID" Text="PAID" Enabled="false" />
                                        <telerik:RadComboBoxItem Value="CANCEL" Text="CANCEL" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top">
                                <asp:CheckBox ID="cbAuditIT" runat="server" Checked='<%# IIF(Eval("AUDIT_FLAG") = "Y", "True", "False") %>'
                                    Style="vertical-align: middle" TabIndex="5" Text="Audit?" Enabled="false" />
                            </td>
                            <td valign="top">
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblCarBillDateED" runat="server" Text="Carrier Bill Date"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpCarBilDateED" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                    Width="100px" Style="text-align: center" Enabled="false">
                                    <DateInput ID="diCarBillDateED" runat="server" TabIndex="6" DateFormat="MM-dd-yyyy"
                                        DisplayDateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblrfvCarBillDateED" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvCarBillDateED" runat="server" Display="Dynamic"
                                    ControlToValidate="rdpCarBilDateED" ErrorMessage="Please enter Carrier Bill Date"
                                    ForeColor="Red" ValidationGroup="vgrdfReconcileBill"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblCarBilAmtED" runat="server" Text="Carrier Billed Amt">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadNumericTextBox ID="rntCarBilAmtED" runat="server" NumberFormat-DecimalDigits="2"
                                    TabIndex="7" MaxLength="9" Width="100px" Style="text-align: right;" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfvCarBilAmtED" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvCarBilAmtED" runat="server" Display="Dynamic"
                                    ControlToValidate="rntCarBilAmtED" ErrorMessage="<br/>Please enter Carrier Billed Amt"
                                    ForeColor="Red" ValidationGroup="vgrdfReconcileBill"></asp:RequiredFieldValidator>
                                <asp:RangeValidator ID="rvcarBilAmtED" runat="server" MinimumValue="-999999.99" MaximumValue="999999.99"
                                    ControlToValidate="rntCarBilAmtED" Display="Dynamic" ValidationGroup="vgrdfReconcileBill"
                                    ForeColor="Red" Type="Currency" Text="<br/>Field must be of form 999999.99" Font-Size="Small"></asp:RangeValidator>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblCarRefNoED" runat="server" Text="Carrier Ref Number"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbCarRefNoED" runat="server" ReadOnly="true" TabIndex="8"
                                    MaxLength="40" Style="text-align: left; text-transform: uppercase" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblPayToED" runat="server" Text="Payable To"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbAddressED" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                    AppendDataBoundItems="true" TabIndex="9" Width="180px" DropDownWidth="650px"
                                    DataValueField="add_id" DataTextField="pty_address" OnClientKeyPressing="OnClientKeyPressing"
                                    OnClientDropDownClosed="rcbAddressED_OnClientDropDownClosed" ChangeTextOnKeyBoardNavigation="true"
                                    OnClientSelectedIndexChanged="rcbAddressED_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbAddressED_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbAddressED_OnClientItemsRequested" EnableLoadOnDemand="true"
                                    Enabled="false">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td>
                                                    <td align="left" width="590px" valign="top">
                                                        <asp:Label ID="lblAddrED" runat="server" Text="Address"></asp:Label>
                                                    </td>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 590px;" align="left" valign="top">
                                                            #= Attributes.pty_address #
                                                        </td>                                                        
                                                    </tr>
                                                </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="ReconcileBill.aspx" Method="GetAddress">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvAddressED" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvEDPayableTo" runat="server" Display="Dynamic"
                                    ForeColor="Red" ErrorMessage="<br/>Please select Payable To" ControlToValidate="rcbAddressED"
                                    ValidationGroup="vgrdfReconcileBill"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbUpdate" runat="server" Text="Update" CommandName="Update"
                                    Width="45px" ValidationGroup="vgrdfReconcileBill" TabIndex="11" OnClientClicking="rbUpdate_OnClientClicking"
                                    Enabled="false" AutoPostBack="false">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbSave" runat="server" Text="Save" TabIndex="10" OnClientClicking="rbSave_OnClientClicking"
                                    CommandName="PerformInsert" ValidationGroup="vgrdfReconcileBill" Width="45px"
                                    AutoPostBack="false" CausesValidation="true" Style="display: none;">
                                </telerik:RadButton>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" TabIndex="12" Enabled="false"
                                    CommandName="Cancel" Width="45px" OnClientClicking="rbCancel_OnClientClicking"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" TabIndex="13" CommandName="Delete"
                                    OnClientClicking="rbDelete_OnClientClicking" Width="50px" Enabled="false" AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgBilRecDetails" runat="server" ResolvedRenderMode="Classic"
                        AllowFilteringByColumn="true" AllowSorting="true" PageSize="100" ShowFooter="true"
                        onkeydown="gridKeyDown(this, event);" AllowPaging="true" PagerStyle-AlwaysVisible="true">
                        <ValidationSettings ValidationGroup="vgBillDetails" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgBilRecDetails_OnGridCreated" OnBatchEditClosing="rgBilRecDetails_OnBatchEditClosing"
                                OnBatchEditOpening="rgBilRecDetails_OnBatchEditOpening" OnBatchEditOpened="rgBilRecDetails_OnBatchEditOpened"
                                OnBatchEditClosed="rgBilRecDetails_OnBatchEditClosed" OnCommand="rgBilRecDetails_OnCommand"
                                OnRowSelected="rgBilRecDetails_OnRowSelected" OnRowDataBound="rgBilRecDetails_OnRowDataBound"
                                OnBatchEditCellValueChanged="rgBilRecDetails_OnBatchEditCellValueChanged" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" EditMode="Batch"
                            AllowMultiColumnSorting="true" PageSize="100" ClientDataKeyNames="bil_rec_dtl_id, last_name, first_name, carrier_payable_amt, ecs_coverage, ecs_plan_type, SSN, bil_rec_chg_id, bil_rec_chg_code, recon_comment, user_action_status, user_record_action, system_gen_flag">
                            <NoRecordsTemplate>
                                <div style="text-align: left">
                                    No Records to display.
                                </div>
                            </NoRecordsTemplate>
                            <BatchEditingSettings EditType="Row" OpenEditingEvent="MouseUp" />
                            <CommandItemTemplate>
                                <table id="tblDetailCmItmTmp" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Detail" OnClientClick="return BillDetAddNewRecordButton_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap; width: 60px;">
                                            <asp:Label ID="lblRecDetail" runat="server"></asp:Label>
                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Detail" SkinID="NoBold"
                                                OnClientClick="return BillDetAddNewRecordButton_OnClientClick(this);" ToolTip="Add Detail"></asp:LinkButton>
                                        </td>
                                        <td style="width: 20px; white-space: nowrap;">
                                            <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                OnClientClick="return ibSaveChanges_OnClientClick(this)" ToolTip="Save Changes" />
                                        </td>
                                        <td style="width: 75px; white-space: nowrap;">
                                            <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"
                                                ToolTip="Save Changes"></asp:LinkButton>
                                        </td>
                                        <td style="width: 20px; white-space: nowrap;">
                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                OnClientClick="return ibCancelChanges_OnClientClick(this)" ToolTip="Cancel Changes" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"
                                                ToolTip="Cancel Changes"></asp:LinkButton>
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:Label ID="lblF4" runat="server"></asp:Label>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkDetClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return lnkDetClearFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkDetShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                OnClientClick="return lnkDetShowFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return alertMessage(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn DataField="last_name" FilterControlAltText="Filter last_name column"
                                    HeaderText="Last Name" SortExpression="last_name" UniqueName="last_name" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbLastName" runat="server" Text='<%# Bind("last_name") %>'
                                            Font-Bold="false" Width="90%" TabIndex="50" MaxLength="40" onkeydown="return rtbLastName_onkeyDown(this, event);"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase;">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManLName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvManLName" runat="server" ErrorMessage="Please enter Last Name"
                                            ControlToValidate="rtbLastName" Display="Dynamic" Style="vertical-align: top;"
                                            ForeColor="Red" ValidationGroup="vgBillDetails"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblLName" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="300px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="first_name" FilterControlAltText="Filter FIRST_NAME column"
                                    HeaderText="First Name" SortExpression="FIRST_NAME" UniqueName="first_name" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbFName" runat="server" Text='<%# Bind("first_name") %>'
                                            Font-Bold="false" Width="90%" TabIndex="51" MaxLength="40" onkeydown="return rtbFName_onkeyDown(this, event);"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase;">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManFName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvManFName" runat="server" ErrorMessage="Please enter First Name"
                                            ControlToValidate="rtbFName" Display="Dynamic" Style="vertical-align: top;" ForeColor="Red"
                                            ValidationGroup="vgBillDetails"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblFName" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="250px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ecs_bill_amt" DataType="System.Decimal" FilterControlAltText="Filter ecs_bill_amt column"
                                    HeaderText="ECS Bill Amt" SortExpression="ecs_bill_amt" UniqueName="ecs_bill_amt"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblETECSBillAmt" runat="server" Text='<%# Bind("ecs_bill_amt", "{0:n2}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #=ecs_bill_amt#
                                    </ClientItemTemplate>
                                    <FooterTemplate>
                                        <asp:Label ID="lblFooterEcsBillAmt" runat="server"></asp:Label>
                                    </FooterTemplate>
                                    <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="Right" VerticalAlign="Top" />
                                    <FooterStyle HorizontalAlign="Right" Font-Bold="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Payable Amt" DataField="carrier_payable_amt"
                                    DataType="System.Decimal" FilterControlAltText="Filter carrier_payable_amt column"
                                    SortExpression="carrier_payable_amt" UniqueName="carrier_payable_amt" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" Aggregate="Sum" FooterAggregateFormatString="{0:n2}"
                                    CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntPayAmt" runat="server" Text='<%# Bind("carrier_payable_amt") %>'
                                            NumberFormat-DecimalDigits="2" Width="85%" Style="text-align: right; vertical-align: top"
                                            Font-Bold="false" MaxLength="9" TabIndex="52" onkeydown="rntPayAmt_onkeyDown(this, event);"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblManPayAmt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvManPayAmt" runat="server" ErrorMessage="Please enter Payable Amt"
                                            ControlToValidate="rntPayAmt" Display="Dynamic" ForeColor="Red" ValidationGroup="vgBillDetails"></asp:RequiredFieldValidator>
                                        <asp:RangeValidator ID="rvPayAmount" runat="server" MinimumValue="-999999.99" MaximumValue="999999.99"
                                            ControlToValidate="rntPayAmt" ValidationGroup="vgBillDetails" ForeColor="Red"
                                            Type="Currency" Display="Dynamic" Text="Field must be of form 999999.99"></asp:RangeValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPayAmt" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <FooterTemplate>
                                        <asp:Label ID="lblFooterCarPayAmt" runat="server"></asp:Label>
                                    </FooterTemplate>
                                    <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="Right" VerticalAlign="Top" />
                                    <FooterStyle HorizontalAlign="Right" Font-Bold="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ecs_coverage" FilterControlAltText="Filter ecs_coverage column"
                                    HeaderText="Coverage" SortExpression="ecs_coverage" UniqueName="ecs_coverage"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbECSCoverage" runat="server" Text='<%# Bind("ecs_coverage") %>'
                                            Width="80%" Font-Bold="false" MaxLength="10" TabIndex="53" onkeydown="rtbECSCoverage_onkeyDown(this, event);"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase;">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManECSCov" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvManECSCov" runat="server" ErrorMessage="Please enter Coverage"
                                            ControlToValidate="rtbECSCoverage" Style="vertical-align: top;" Display="Dynamic"
                                            ForeColor="Red" ValidationGroup="vgBillDetails"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblECSCov" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="110px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="110px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ecs_plan_type" FilterControlAltText="Filter ecs_plan_type column"
                                    HeaderText="Plan Type" SortExpression="ecs_plan_type" UniqueName="ecs_plan_type"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPlanType" runat="server" Text='<%# Bind("ecs_plan_type") %>'
                                            Width="85%" Font-Bold="false" MaxLength="10" TabIndex="54" onkeydown="rtbPlanType_onkeyDown(this, event);"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase;">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManPlanType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvManPlanType" runat="server" ErrorMessage="Please enter Plan Type"
                                            ControlToValidate="rtbPlanType" Display="Dynamic" Style="vertical-align: top;"
                                            ForeColor="Red" ValidationGroup="vgBillDetails"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblECSPlanType" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ssn" FilterControlAltText="Filter ssn column"
                                    HeaderText="SSN" SortExpression="ssn" UniqueName="SSN" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbSSN" runat="server" Width="85%" Text='<%# Bind("ssn") %>'
                                            Font-Bold="false" MaxLength="12" TabIndex="55" Style="text-transform: uppercase;"
                                            onkeydown="rtbSSN_onkeyDown(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManSSN" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvManSSN" runat="server" ErrorMessage="Please enter SSN"
                                            ControlToValidate="rtbSSN" Style="vertical-align: top;" Display="Dynamic" ForeColor="Red"
                                            ValidationGroup="vgBillDetails"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSSN" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="130px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="130px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="bil_rec_chg_code" HeaderText="Chg reason"
                                    FilterControlAltText="Filter bil_rec_chg_code column" SortExpression="bil_rec_chg_code"
                                    UniqueName="bil_rec_chg_code" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                    CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbChgReason" runat="server" ChangeTextOnKeyBoardNavigation="true"
                                            Filter="StartsWith" Height="300px" Width="90%" DropDownWidth="460px" HighlightTemplatedItems="true"
                                            DataTextField="bil_rec_chg_code" MarkFirstMatch="true" DataValueField="bil_rec_chg_id"
                                            OnClientKeyPressing="rcbChgReason_OnClientKeyPressing" TabIndex="56" onkeydown="return rcbChgReason_onkeydown(this, event);"
                                            OnClientItemsRequested="rcbChgReason_OnClientItemsRequested" OnClientDropDownClosed="rcbChgReason_OnClientDropDownClosed"
                                            EnableLoadOnDemand="true" AppendDataBoundItems="true">
                                            <HeaderTemplate>
                                                <table id="tblhdrChgCodes" runat="server" width="450px">
                                                    <tr>
                                                        <td style="width: 150px">
                                                            <asp:Label ID="lblChgCode" runat="server" Text="Bil Rec Chg Code"></asp:Label>
                                                        </td>
                                                        <td style="width: 300px">
                                                            <asp:Label ID="lblChgDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                <table id="tbliteChgCode" width="470px">
                                                    <tr>
                                                        <td style="width: 150px;" align="left" valign="top">
                                                            #= Attributes.bil_rec_chg_code #
                                                        </td>
                                                        <td style="width: 300px;" align="left" valign="top">
                                                            #= Attributes.description #
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="ReconcileBill.aspx" Method="BindChgReason">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblBilRecChgCode" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="140px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="140px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="recon_comment" FilterControlAltText="Filter recon_comment column"
                                    HeaderText="Change Comment" SortExpression="recon_comment" UniqueName="recon_comment"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbReconComment" runat="server" Style="text-transform: uppercase;"
                                            Width="90%" MaxLength="4000" TabIndex="57" Text='<%# Bind("recon_comment") %>'
                                            onkeydown="rtbReconComment_onkeyDown(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkChangeComment" runat="server" ForeColor="Blue" OnClientClick="return lnkChangeComment_OnClientClick(this);"
                                            Text='<%# Bind("RECON_COMMENT") %>' Style="text-transform: uppercase;"></asp:LinkButton>
                                    </ItemTemplate>
                                    <HeaderStyle Width="300px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ecs_cobra_flag" FilterControlAltText="Filter ecs_cobra_flag column"
                                    HeaderText="Cobra?" SortExpression="ecs_cobra_flag" UniqueName="ecs_cobra_flag">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbECSCobraFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ecs_cobra_flag").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbECSCobraFlag_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                                            Width="70px">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbECSCobraFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbECSCobraFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("ecs_cobra_flag", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("ecs_cobra_flag", args.get_item().get_value(), "EqualTo");

                                                }
                                                function tdChangeComm_onkeydown() {

                                                }

                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbCobraFlag" runat="server" Checked='<%# IIF(Eval("ecs_cobra_flag") = "Y", "True", "False") %>'
                                            Enabled="false" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbCobraFlag" runat="server" Enabled="false" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbCobraFlag" runat="server" Checked='<%# IF(Eval("ecs_cobra_flag") Is DBNull.Value, "False", IIF(Eval("ecs_cobra_flag")="Y","True","False")) %>'
                                            Enabled="false" Style="text-align: center" />
                                    </ItemTemplate>
                                    <HeaderStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ecs_salary" DataType="System.Decimal" FilterControlAltText="Filter ecs_salary column"
                                    HeaderText="ECS Salary" SortExpression="ecs_salary" UniqueName="ecs_salary" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblECSSalary" runat="server" Text='<%# Eval("ecs_salary", "{0:n2}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #=ecs_salary#
                                    </ClientItemTemplate>
                                    <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="Right" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Volume" DataField="ecs_benefit_volume" FilterControlAltText="Filter ecs_benefit_volume column"
                                    SortExpression="ecs_benefit_volume" UniqueName="ecs_benefit_volume" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblECSBenefitVol" runat="server" Text='<%# Eval("ecs_benefit_volume", "{0:n2}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #=ecs_benefit_volume#
                                    </ClientItemTemplate>
                                    <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="Right" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ecs_bill_type" FilterControlAltText="Filter ecs_bill_type column"
                                    HeaderText="Bill Type" SortExpression="ecs_bill_type" UniqueName="ecs_bill_type"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                    <ClientItemTemplate>
                                        #=ecs_bill_type#
                                    </ClientItemTemplate>
                                    <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridDateTimeColumn DataField="ecs_bill_period_from" HeaderText="Billed From"
                                    DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="70%" HeaderStyle-Width="150px"
                                    DataType="System.DateTime" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                    PickerType="None" SortExpression="ecs_bill_period_from" FilterDateFormat="MM-dd-yyyy"
                                    UniqueName="ecs_bill_period_from" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Width="100px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                    HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false" ReadOnly="true">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="ecs_bill_period_upto" HeaderText="Billed Upto"
                                    DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="70%" HeaderStyle-Width="150px"
                                    DataType="System.DateTime" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                    PickerType="None" SortExpression="ecs_bill_period_upto" FilterDateFormat="MM-dd-yyyy"
                                    UniqueName="ecs_bill_period_upto" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Width="100px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                    HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false" ReadOnly="true">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridTemplateColumn DataField="ecs_received_amt" DataType="System.Decimal"
                                    FilterControlAltText="Filter ecs_received_amt column" HeaderText="Received Amt"
                                    SortExpression="ecs_received_amt" UniqueName="ecs_received_amt" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" Aggregate="Sum" FooterAggregateFormatString="{0:n2}"
                                    CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblECSRecAmt" runat="server" Text='<%# Eval("ecs_received_amt", "{0:n2}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #=ecs_received_amt#
                                    </ClientItemTemplate>
                                    <FooterTemplate>
                                        <asp:Label ID="lblFooterEcsRecAmt" runat="server"></asp:Label>
                                    </FooterTemplate>
                                    <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="Right" VerticalAlign="Top" />
                                    <FooterStyle HorizontalAlign="Right" Font-Bold="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="user_action_status" FilterControlAltText="Filter user_action_status column"
                                    HeaderText="Action" SortExpression="user_action_status" UniqueName="user_action_status"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbActionStatus" runat="server" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                            Width="90%" TabIndex="58" DropDownWidth="110px" SelectedValue='<%# Bind("user_action_status") %>'
                                            onkeydown="rcbActionStatus_onkeydown(this, event);">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="NONE" Value="NONE" />
                                                <telerik:RadComboBoxItem Text="NEW" Value="NEW" Selected="true" />
                                                <telerik:RadComboBoxItem Text="RESOLVED" Value="RESOLVED" />
                                                <telerik:RadComboBoxItem Text="INCOMPLETE" Value="INCOMPLETE" />
                                                <telerik:RadComboBoxItem Text="CANCEL" Value="CANCEL" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAction" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="user_record_action" FilterControlAltText="Filter user_record_action column"
                                    HeaderText="Record Type" SortExpression="user_record_action" UniqueName="user_record_action"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblRecType" runat="server" Text='<%# Eval("user_record_action") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #=user_record_action#
                                    </ClientItemTemplate>
                                    <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="" DataField="system_gen_flag"
                                    UniqueName="system_gen_flag" SortExpression="system_gen_flag" Display="true">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbSysGenFlag" runat="server" Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Width="0px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="bil_rec_chg_id" HeaderText=""
                                    SortExpression="bil_rec_chg_id" UniqueName="bil_rec_chg_id">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbBilRecId" runat="server" Width="50px">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblBilRecId" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false">
                                    </HeaderStyle>
                                    <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="USER_ACTION_STATUS_HIDDEN" HeaderText=""
                                    SortExpression="user_action_status" UniqueName="USERACTIONSTATUS">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbActionhide" runat="server">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblActionhide" runat="server">
                                        </asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="0px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="USER_RECORD_ACTION_HIDDEN" HeaderText=""
                                    SortExpression="user_record_action" UniqueName="USERRECORDACTION">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbRecTypehide" runat="server">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblRecTypehide" runat="server">
                                        </asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="0px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>                                
                                <telerik:GridButtonColumn ButtonType="ImageButton" UniqueName="Delete" CommandName="Delete"
                                    FilterControlAltText="Filter Delete column" ConfirmTextFields="LAST_NAME" ConfirmTextFormatString="Are you sure you want to delete this Last Name - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <telerik:RadListBox ID="rlbReconcileBill" runat="server" Style="display: none;">
                    </telerik:RadListBox>
                </td>
            </tr>
            <tr>
                <td align="left">
                    <asp:Label ID="lblTotRec" runat="server" Visible="true"></asp:Label>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <telerik:RadButton ID="rbTotals" runat="server" Text="Totals" OnClientClicking="rbTotals_OnClientClicking"
                        OnClientClicked="rbTotals_OnClientClicked" AutoPostBack="false">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbsummary" runat="server" Text="Summary" OnClientClicking="SummaryHistory_OnClientClicking"
                        OnClientClicked="rbsummary_OnClientClicked" AutoPostBack="false">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbHistory" runat="server" Text="History" OnClientClicked="rbHistory_OnClientClicked"
                        OnClientClicking="SummaryHistory_OnClientClicking" AutoPostBack="false">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="3">
                    <UC:ucReconcileBill ID="ucReconcileBill" runat="server" />
                    <asp:HiddenField ID="hfBilRecHdrID" runat="server" />
                    <asp:HiddenField ID="hfBilDetailCount" runat="server" />
                    <asp:HiddenField ID="hfBilRecGrpID" runat="server" />
                    <asp:HiddenField ID="hfAddID" runat="server" />
                    <asp:HiddenField ID="hfCarPayID" runat="server" />
                    <asp:Button ID="btnGrpSelect" runat="server" Style="display: none;" />
                    <asp:HiddenField ID="hfBilDtlId" runat="server" />
                    <asp:HiddenField ID="hfInsBilRecGrpID" runat="server" />
                    <asp:HiddenField ID="hfInsCarPtyID" runat="server" />
                    <asp:HiddenField ID="hfCovMemTitle" runat="server" />                    
                    <asp:Button ID="btnSave" runat="server" Style="display: none;" />
                    <asp:HiddenField ID="hfOldStatus" runat ="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwChangeComment" runat="server" Modal="false" VisibleStatusbar="false"
                        Behaviors="Move, Close" Title="Change Comment">
                        <ContentTemplate>
                            <table id="tblChangeComment" runat="server" width="650px">
                                <tr>
                                    <td id="tdChangeComm" runat="server" style="padding-left: 10px" onkeydown="return tdChangeComm_onkeydown()">
                                        <asp:Label ID="lblChgComment" runat="server" SkinID="NoBold"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <table id="tblBillReconHistory" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwBillReconHistory" runat="server" Title="Reconciliation History"
                        OnClientShow="rwBillReconHistory_OnClientShow" AutoSize="true" Behaviors="Close, Move"
                        Modal="true" VisibleStatusbar="false" DestroyOnClose="true" KeepInScreenBounds="true">
                        <ContentTemplate>
                            <table id="tblHistory" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgBillReconHistory" runat="server" Width="600px">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                                                <ClientEvents OnGridCreated="rgBillReconHistory_OnGridCreated" OnCommand="rgBillReconHistory_OnCommand" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="false">
                                                <NoRecordsTemplate>
                                                    <div style="text-align: left">
                                                        No Records to display.
                                                    </div>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="time_stamp" HeaderText="Date" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="center" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="status" HeaderText="Status" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="left" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="created_by" HeaderText="User" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="left" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <table id="tblTotalByPlan" runat="server">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwTotalbyPlan" runat="server" Modal="true" KeepInScreenBounds="true"
                        OnClientShow="rwTotalbyPlan_OnClientShow" Behaviors="Close, Move" Width="850px"
                        VisibleStatusbar="false" Title="Total by Plan">
                        <ContentTemplate>
                            <table id="tbTotbyPlan" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgTotalbyPlan" runat="server" HeaderStyle-Font-Bold="true" AllowFilteringByColumn="false"
                                            AutoGenerateColumns="false" AllowSorting="false" Width="820px" GridLines="None"
                                            GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgTotalbyPlan_OnGridCreated" OnCommand="rgTotalbyPlan_OnCommand" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" DataKeyNames="bil_rec_hdr_id"
                                                CommandItemDisplay="None">
                                                <NoRecordsTemplate>
                                                    <div style="text-align: left">
                                                        No Records to display.
                                                    </div>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="bil_rec_hdr_id" SortExpression="bil_rec_hdr_id"
                                                        UniqueName="bil_rec_hdr_id" Visible="false">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="pln_num" UniqueName="pln_num" SortExpression="pln_num"
                                                        HeaderText="Plan" FilterControlAltText="Filter last_name column" AutoPostBackOnFilter="true"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="140px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn DataField="ecs_cobra_flag" UniqueName="ecs_cobra_flag"
                                                        SortExpression="ecs_cobra_flag" FilterControlAltText="Filter smoker_flag column"
                                                        HeaderText="Cobra?" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                        FilterControlWidth="50%">
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="cbecs_cobra_flag" runat="server" Checked='<%# IF(Eval("ecs_cobra_flag") Is DBNull.Value, "False", IIF(Eval("ecs_cobra_flag")="Y","True","False")) %>'
                                                                Enabled="False" />
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn HeaderText="ECS Bill Amt" DataField="ecs_bill_amt" UniqueName="ecs_bill_amt"
                                                        SortExpression="ecs_bill_amt" FilterControlAltText="Filter last_name column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%"
                                                        DataFormatString="{0:n2}">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Carrier Payable Amt" DataField="carrier_payable_amt"
                                                        UniqueName="carrier_payable_amt" SortExpression="carrier_payable_amt" FilterControlAltText="Filter last_name column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%"
                                                        DataFormatString="{0:n2}">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <table id="tblSummaryWindow" runat="server">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwDetailSummary" runat="server" Title="Life/ADD/STD/LTD Summary"
                        OnClientShow="rwDetailSummary_OnClientShow" AutoSize="true" Behaviors="Close, Move"
                        Modal="true" VisibleStatusbar="false" DestroyOnClose="true" KeepInScreenBounds="true">
                        <ContentTemplate>
                            <table id="tblSummary" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgBillSummary" runat="server" Width="900px">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                                                <ClientEvents OnGridCreated="rgBillSummary_OnGridCreated" OnCommand="function(){}" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="false">
                                                <NoRecordsTemplate>
                                                    <div style="text-align: left">
                                                        No Records to display.
                                                    </div>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="fee_code" HeaderText="Fee Code" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="left" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="no_of_lives" HeaderText="Lives" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="right" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="premium_volume" HeaderText="Coverage Amt" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="right" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="Charge" HeaderText="Back Charge" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="Right" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="Credit" HeaderText="Back Credit" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="Right" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="premium_amt" HeaderText="Premium Amt" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="right" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="center">
                                        <telerik:RadButton ID="rbAgeGroup" runat="server" Text="VOL - Age Group" AutoPostBack="false"
                                            OnClientClicking="rbAgeGroup_OnClientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbDivision" runat="server" Text="Division Breakup" AutoPostBack="false"
                                            OnClientClicking="rbDivision_OnClientClicking">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <table id="tblVoluntaryProduct" runat="server">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwVoluntaryProduct" runat="server" Title="Voluntary Products - By Age"
                        OnClientShow="rwVoluntaryProduct_OnClientShow" AutoSize="true" Behaviors="Close, Move"
                        Modal="true" VisibleStatusbar="false" DestroyOnClose="true" KeepInScreenBounds="true">
                        <ContentTemplate>
                            <table id="tblVoluntary" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgVoluntaryProduct" runat="server" Width="900px">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                                                <ClientEvents OnGridCreated="rgVoluntaryProduct_OnGridCreated" OnCommand="function(){}" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="false">
                                                <NoRecordsTemplate>
                                                    <div style="text-align: left">
                                                        No Records to display.
                                                    </div>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="age_group" HeaderText="Age Group" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="left" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="fee_code" HeaderText="Fee Code" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="left" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="no_of_lives" HeaderText="Lives" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="right" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="premium_volume" HeaderText="Volume" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="right" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="premium_amt" HeaderText="Premium" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="right" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <table id="tblDivisionBreakup" runat="server">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwDivisionBreakup" runat="server" Title="Summary by Division"
                        OnClientShow="rwDivisionBreakup_OnClientShow" AutoSize="true" Behaviors="Close, Move"
                        Modal="true" VisibleStatusbar="false" DestroyOnClose="true" KeepInScreenBounds="true">
                        <ContentTemplate>
                            <table id="tblDivBreak" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgDivisionBreakUp" runat="server" Width="900px">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                                                <ClientEvents OnGridCreated="rgDivisionBreakUp_OnGridCreated" OnCommand="function(){}" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="false">
                                                <NoRecordsTemplate>
                                                    <div style="text-align: left">
                                                        No Records to display.
                                                    </div>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="rep_loc_code" HeaderText="Rep Loc Code" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="left" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="fee_code" HeaderText="Fee Code" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="left" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="no_of_lives" HeaderText="Lives" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="right" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="premium_volume" HeaderText="Volume" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="right" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="premium_amt" HeaderText="Premium" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                        ItemStyle-HorizontalAlign="right" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <table id="tblSelectRecord" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwSelectRecord" runat="server" Modal="true" VisibleStatusbar="false"
                        Behaviors="Move, Close" AutoSizeBehaviors="Default" Title="Add Details" Width="1040px"
                        KeepInScreenBounds="true" Opacity="100">
                        <ContentTemplate>
                            <table id="tblSelectCurrentRec" runat="server" width="100%">
                                <tr>
                                    <td valign="top" style="width: 80px;">
                                        <asp:Label ID="lblLastNam" runat="server" Text="Last Name"></asp:Label>
                                    </td>
                                    <td valign="top" style="width: 210px;">
                                        <telerik:RadTextBox ID="rtbLName" runat="server" Font-Bold="false" Width="190px"
                                            MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase;"
                                            onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="101">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManLName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvManLName" runat="server" ErrorMessage="Please enter Last Name"
                                            ControlToValidate="rtbLName" Display="Dynamic" Style="vertical-align: top;" ForeColor="Red"
                                            ValidationGroup="vgBillDetails"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top" style="width: 70px;">
                                        <asp:Label ID="lblFirstName" runat="server" Text="First Name">
                                        </asp:Label>
                                    </td>
                                    <td valign="top" style="width: 210px;">
                                        <telerik:RadTextBox ID="rtbFirstName" runat="server" Font-Bold="false" Width="190px"
                                            MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase;"
                                            onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="102">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManFName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvManFName" runat="server" ErrorMessage="Please enter First Name"
                                            ControlToValidate="rtbFirstName" Display="Dynamic" Style="vertical-align: top;"
                                            ForeColor="Red" ValidationGroup="vgBillDetails"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top" style="width: 110px;">
                                        <asp:Label ID="lblECSBilAmoun" runat="server" Text="ECS Bill Amt" Width="100px">
                                        </asp:Label>
                                    </td>
                                    <td valign="top" style="width: 110px;">
                                        <telerik:RadNumericTextBox ID="rntECSBillAmount" runat="server" Font-Bold="false"
                                            Width="100px" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right;
                                            vertical-align: top" Value="0.00" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                            TabIndex="103">
                                        </telerik:RadNumericTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblPayAmoun" runat="server" Text="Payable Amt">
                                        </asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadNumericTextBox ID="rntPayAmount" runat="server" Font-Bold="false" Width="100px"
                                            MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right;
                                            vertical-align: top" NumberFormat-DecimalDigits="2" onkeydown="PreventBackSpaceTemp(this, event);"
                                            TabIndex="104">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblManPayAmt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvManPayAmt" runat="server" ErrorMessage="Please enter Payable Amt"
                                            ControlToValidate="rntPayAmount" Display="Dynamic" ForeColor="Red" ValidationGroup="vgBillDetails"></asp:RequiredFieldValidator>
                                        <asp:RangeValidator ID="rvPayAmount" runat="server" MinimumValue="-999999.99" MaximumValue="999999.99"
                                            ControlToValidate="rntPayAmount" ValidationGroup="vgBillDetails" ForeColor="Red"
                                            Type="Currency" Display="Dynamic" Text="Field must be of form 999999.99"></asp:RangeValidator>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblCoverag" runat="server" Text="Coverage">
                                        </asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbECSCvg" runat="server" Width="100px" Font-Bold="false"
                                            MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase;"
                                            onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="105">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManECSCov" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvManECSCov" runat="server" ErrorMessage="Please enter Coverage"
                                            ControlToValidate="rtbECSCvg" Style="vertical-align: top;" Display="Dynamic"
                                            ForeColor="Red" ValidationGroup="vgBillDetails"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblPlanTyp" runat="server" Text="Plan Type"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbPlanTyp" runat="server" Width="130px" Font-Bold="false"
                                            MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase;"
                                            onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="106">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManPlanType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvManPlanType" runat="server" ErrorMessage="Please enter Plan Type"
                                            ControlToValidate="rtbPlanTyp" Display="Dynamic" Style="vertical-align: top;"
                                            ForeColor="Red" ValidationGroup="vgBillDetails"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblSSNN" runat="server" Text="SSN"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbSSNN" runat="server" Width="100px" Font-Bold="false" MaxLength="12"
                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="107">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManSSN" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvManSSN" runat="server" ErrorMessage="Please enter SSN"
                                            ControlToValidate="rtbSSNN" Style="vertical-align: top;" Display="Dynamic" ForeColor="Red"
                                            ValidationGroup="vgBillDetails"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblChgReaso" runat="server" Text="Chg Reason"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadComboBox ID="rcbChgReas" runat="server" Filter="StartsWith" AllowCustomText="true"
                                            ChangeTextOnKeyBoardNavigation="true" Height="300px" Width="130px" DropDownWidth="500px"
                                            HighlightTemplatedItems="true" DataTextField="bil_rec_chg_code" MarkFirstMatch="true"
                                            DataValueField="bil_rec_chg_id" OnClientKeyPressing="OnClientKeyPressing" TabIndex="108"
                                            DataSourceID="sdsChgReason">
                                            <HeaderTemplate>
                                                <table id="tblhdrChgCodes" runat="server" width="470px">
                                                    <tr>
                                                        <td style="width: 170px">
                                                            <asp:Label ID="lblChgCode" runat="server" Text="Bil Rec Chg Code"></asp:Label>
                                                        </td>
                                                        <td style="width: 300px">
                                                            <asp:Label ID="lblChgDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table id="tbliteChgCode" width="470px">
                                                    <tr>
                                                        <td style="width: 170px">
                                                            <asp:Label ID="lblITChgCode" runat="server" Text='<%# Eval("bil_rec_chg_code") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </td>
                                                        <td style="width: 300px">
                                                            <asp:Label ID="lblITChgDesc" runat="server" Text='<%# Eval("description") %>' SkinID="NoBold"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblManChgReason" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvManChgReason" runat="server" ErrorMessage="Please enter Chg Reason"
                                            ControlToValidate="rcbChgReas" Display="Dynamic" Style="vertical-align: top;"
                                            ForeColor="Red" ValidationGroup="vgBillDetails"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblChgCommen" runat="server" Text="Change Comment"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbReconComments" runat="server" Style="text-transform: uppercase;"
                                            Width="260px" MaxLength="4000" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            TabIndex="109">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManChgComment" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvManChgComment" runat="server" ErrorMessage="Please enter Reconciliation comment"
                                            ControlToValidate="rtbReconComments" Display="Dynamic" Style="vertical-align: top;"
                                            ForeColor="Red" ValidationGroup="vgBillDetails"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblCobra" runat="server" Text="Cobra?"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <asp:CheckBox ID="cbCobraFlagg" runat="server" Enabled="false" />
                                    </td>
                                    <td>
                                        <asp:Label ID="lblECSSalar" runat="server" Text="ECS Salary"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadNumericTextBox ID="rntECSSalary" runat="server" Font-Bold="false" Width="100px"
                                            MaxLength="40" Value="0.00" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right;
                                            vertical-align: top" NumberFormat-DecimalDigits="2" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                            TabIndex="110">
                                        </telerik:RadNumericTextBox>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblVolum" runat="server" Text="Volume"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadNumericTextBox ID="rntVolume" runat="server" Font-Bold="false" Width="100px"
                                            MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right;
                                            vertical-align: top" NumberFormat-DecimalDigits="2" Value="0.00" ReadOnly="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="111">
                                        </telerik:RadNumericTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblRecAmoun" runat="server" Text="Received Amt"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadNumericTextBox ID="rntRecAmount" runat="server" Font-Bold="false" Width="100px"
                                            MaxLength="40" Value="0.00" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right;
                                            vertical-align: top" NumberFormat-DecimalDigits="2" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                            TabIndex="112">
                                        </telerik:RadNumericTextBox>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblActionStatu" runat="server" Text="Action"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbActStatus" runat="server" Width="100px" Font-Bold="false"
                                            MaxLength="12" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="113">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblRecordTyp" runat="server" Text="Record Type">                                            
                                        </asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbRecTyp" runat="server" Width="150px" Font-Bold="false"
                                            MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase;"
                                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="114">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="6" align="center" valign="top">
                                        <telerik:RadButton ID="rbSaveRecord" runat="server" AutoPostBack="false" Text="Save"
                                            CausesValidation="true" ValidationGroup="vgBillDetails" OnClientClicked="rbSaveRecord_OnClientClicked"
                                            TabIndex="115">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbCancelRecord" runat="server" Text="Cancel" CausesValidation="false"
                                            AutoPostBack="false" OnClientClicked="rbCancelRecord_OnClientClicked" TabIndex="116">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:SqlDataSource ID="sdsChgReason" runat="server" ProviderName="System.Data.OracleClient"
                                            SelectCommand="SELECT
                                            brcc.bil_rec_chg_id
                                            , brcc.bil_rec_chg_code
                                            , brcc.description
                                        FROM
                                            bill_recon_change_codes brcc
                                        ORDER BY
                                            brcc.bil_rec_chg_code"></asp:SqlDataSource>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
