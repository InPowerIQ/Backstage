<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimInbox.aspx.vb" Inherits="PM_ClaimInbox" %>

<%@ Register Src="~/Tools/ucGroupForGridWithOfficeKey.ascx" TagName="ucGroupForGrid"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucInsuranceInfo.ascx" TagName="ucInsuranceInfo" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucPMStudent.ascx" TagName="ucPMStudent" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucVWAttachments.ascx" TagName="ucVWAttachments" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSelectStudentName.ascx" TagName="ucSelectStudentName" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html>
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .rbDecorated {
            padding-left: 0px !important;
        }
    </style>
</head>
<body style="margin: 0px;">
    <form id="form1" runat="server">
        <telerik:RadScriptManager ID="rsmClaimInbox" runat="server" EnablePageMethods="true"
            AsyncPostBackTimeout="300">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpClaimInbox" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramClaimInbox" runat="server">
            <ClientEvents OnRequestStart="onRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="btnForPostBack">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="divInsurance" LoadingPanelID="ralpClaimInbox" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
                <telerik:AjaxSetting AjaxControlID="divInsurance">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="divInsurance" LoadingPanelID="ralpClaimInbox" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbClaimInbox" runat="server">
            <script type="text/javascript">
                // For all textbox controls
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                var selButton = "";
                var currPageIndex = 0;
                var currPageSize = 10;
                var currSortExpr = "";
                var currSelIndex = 0;
                var windowTitle = "";
                var currFilterExpr = new Array();
                var sortExpressionsAsSQL, filterExpressionsAsSQL;
                var calledFromOnCommandFlag = "N";
                var browserWinHeight, browserWinWidth;
                var selectedRowIndex = "";
                var dntDoCommand = false;
                var IsGetClaimsCalled = true;
                var alertFlag = "YES";
                var ProcXML = "";

                function pageLoad() {
                    $("#rgClaims").contextmenu(function () {
                        return false;
                    });

                    $("#rwInjuries_C_rgInjuries").contextmenu(function () {
                        return false;
                    });
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    rgClaims_OnGridCreated($find("<%= rgClaims.ClientID %>"), '');
                    rgInsuranceInfo_OnGridCreated($find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance"), '');
                }

                // Redirect to WelcomeScreen.aspx
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function onRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("lnkFrontImg") >= 0)
                        || (args.get_eventTarget().indexOf("lnkBackImg") >= 0)
                        || (args.get_eventTarget().indexOf("lnkViewImage") >= 0)
                        || (args.get_eventTarget().indexOf("btnViewAtt") >= 0)  // Added by Prasanna on 06-Apr-2016
                        || (args.get_eventTarget().indexOf("btnVwAttach") >= 0)) {  // Added by Prasanna on 06-Apr-2016
                        args.set_enableAjax(false);
                    }
                }

                function PreventBackSpaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charCode || evt.keyCode;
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                //------------------------------------------- rgClaim Update- Begin --------------------------------------------------------------

                function rcbErrorStatus_OnClientSelectedIndexChanged(sender, args) {
                    if ($telerik.findControl($find("<%= rgClaims.ClientID %>").get_element(), "rcbFStatus").findItemByValue(args.get_item().get_value()) != null)
                        $telerik.findControl($find("<%= rgClaims.ClientID %>").get_element(), "rcbFStatus").set_text(args.get_item().get_value());
                    if (args.get_item().get_value() == "ERROR") {
                        document.getElementById("<%= lblErrors.ClientID %>").style.display = "";
                        $find("<%= rcbErrors.ClientID %>").set_visible(true);
                    }
                    else {
                        document.getElementById("<%= lblErrors.ClientID %>").style.display = "none";
                        $find("<%= rcbErrors.ClientID %>").set_visible(false);
                    }
                }

                function ibCancelErrorText_OnClientClick(sender) {
                    $find("<%= rwErrorText.ClientID %>").close();
                    return false;
                }

                function rgClaims_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (!dntDoCommand) {
                        if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            if ((args.get_commandName() == "Page" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "RebindGrid")) {

                                if (args.get_commandName() == "Sort")
                                    currSortExpr = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_sortExpressions().toString();

                                if (selButton != "INSURANCE" && selButton != "INS") {
                                    currPageSize = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_pageSize();
                                    currPageIndex = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_currentPageIndex();
                                }

                                if (args.get_commandName() == "Filter")
                                    currFilterExpr = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_filterExpressions().toList();

                                $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                                calledFromOnCommandFlag = "Y";      // Flag to assign sort expression in GetClaims() because we should persist the expression while we postback for insurance.
                                IsGetClaimsCalled = false;
                                GetClaims();
                            }
                        }
                    }
                    if (args.get_commandName() == "Edit") {
                        var amd_hdr_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("AmdClmHdrID");
                        if (sender.get_masterTableView().get_selectedItems().length == 1) {
                            if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_itemIndex() == selectedRowIndex) {
                                PageMethods.EditClaims(amd_hdr_id, EditClaimsSuccess, EditClaimsFailure);
                                return false;
                            }
                        }
                        $find("<%= rgClaims.ClientID %>").clearSelectedItems();
                        sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].set_selected(true);
                        PageMethods.EditClaims(amd_hdr_id, EditClaimsSuccess, EditClaimsFailure);
                        $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    }
                }


                function EditClaimsSuccess(ClaimList) {
                    if (ClaimList.length > 0) {
                        if (ClaimList[0].ErrMsg == "SUCCESS") {
                            $find("<%= rtbEGrpNum.ClientID %>").set_value(ClaimList[0].GrpNum);
                            $find("<%= rtbEClaimSource.ClientID %>").set_value(ClaimList[0].ClaimSource);
                            $find("<%= rtbEClmHdrId.ClientID %>").set_value(ClaimList[0].AmdClmHdrID);
                            $find("<%= rtbEName.ClientID %>").set_value(ClaimList[0].PatientName);
                            $find("<%= rtbEDOS.ClientID %>").set_value(ClaimList[0].DOS);
                            $find("<%= rtbETotalCharge.ClientID %>").set_value(ClaimList[0].TotalCharge);
                            $find("<%= rcbEditClaimStatus.ClientID %>").set_text(ClaimList[0].Status);
                            $find("<%= rcbEditOrgUser.ClientID %>").set_text(ClaimList[0].OrgName);
                            $find("<%= rtbRenderingProvName.ClientID %>").set_value(ClaimList[0].ProvName);
                            $find("<%= rtbAthTrainer.ClientID %>").set_value(ClaimList[0].athTrainer);
                            $find("<%= rtbCreationDate.ClientID %>").set_value(ClaimList[0].creationDate);
                            $find("<%= rtbFirstSubmitDate.ClientID %>").set_value(ClaimList[0].EDIFirstSentDate);
                            $find("<%= rtbELastSubmitDate.ClientID %>").set_value(ClaimList[0].EDILastSentDate);
                            $find("<%= rtbELastBilledCarrier.ClientID %>").set_value(ClaimList[0].CarrierName);
                            $find("<%= rtbEPayerControl.ClientID %>").set_value(ClaimList[0].ClmPayerCtrlNum);
                            $find("<%= rtbECorrectedNotes.ClientID %>").set_value(ClaimList[0].CorrectedNote);
                            $find("<%= rtbRebillNotes.ClientID %>").set_value(ClaimList[0].rebill_notes);
                            $find("<%= rtbEditClaimStatus.ClientID %>").set_value(ClaimList[0].Status);
                            $find("<%= rtbArCategory.ClientID %>").set_value(ClaimList[0].cat_desc);
                            $find("<%= rtbArcategoryAge.ClientID %>").set_value(ClaimList[0].Category_Age);
                            $find("<%= rtbArOwner.ClientID %>").set_value(ClaimList[0].ar_owner);
                            $find("<%= rtbAuthorization.ClientID%>").set_value(ClaimList[0].preAuthNo);
                            $find("<%= rtbBillingProv.ClientID%>").set_value(ClaimList[0].Bill_Prov_Name);
                            $find("<%= rtbErrorText.ClientID %>").set_value("");
                            document.getElementById("<%= cbEditCorrected.ClientID %>").checked = ClaimList[0].CorrectedFlag;
                            $find("<%= rtbRendProvTaxonomy.ClientID%>").set_value(ClaimList[0].rend_prov_taxonomy);
                            $find("<%= rwErrorText.ClientID %>").set_title("Edit Claims : " + ClaimList[0].AmdClmHdrID);
                            $find("<%= rwErrorText.ClientID %>").show();
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");

                            var rcbEditClaimStatus = ClaimList[0].Status;
                            if ((rcbEditClaimStatus == "NEW") || (rcbEditClaimStatus == "ERROR") || (rcbEditClaimStatus == "UTAB") || (rcbEditClaimStatus == "CANCEL") || (rcbEditClaimStatus == "RESET") || (rcbEditClaimStatus == "HOLD") || (rcbEditClaimStatus == "RESUBMIT")) {
                                document.getElementById("<%= tdEditClaimStatus.ClientID %>").style.display = "none";
                                document.getElementById("<%= tdTextEditClaimStatus.ClientID %>").style.display = "";
                            }
                            else {
                                document.getElementById("<%= tdEditClaimStatus.ClientID %>").style.display = "";
                                document.getElementById("<%= tdTextEditClaimStatus.ClientID %>").style.display = "none";
                            }

                            if ((rcbEditClaimStatus == "COMPLETED") || (rcbEditClaimStatus == "READY") || (rcbEditClaimStatus == "SUBMITTED") || (rcbEditClaimStatus == "RECONCILE")) {
                                var ComboEditClaimStatus = $find("<%= rcbEditClaimStatus.ClientID %>")
                                var ComboEditClaimStatusItems = ComboEditClaimStatus.get_items();
                                for (var item = ComboEditClaimStatusItems.get_count() - 1; item >= 0; item--) {
                                    ComboEditClaimStatus.trackChanges();
                                    var status = ComboEditClaimStatusItems.getItem(item);
                                    ComboEditClaimStatus.get_items().remove(status);
                                    ComboEditClaimStatus.commitChanges();
                                }
                            }

                            if ((rcbEditClaimStatus == "COMPLETED") || (rcbEditClaimStatus == "READY") || (rcbEditClaimStatus == "SUBMITTED") || (rcbEditClaimStatus == "RECONCILE")) {
                                var ComboEditClaimStatus = $find("<%= rcbEditClaimStatus.ClientID %>")
                                var SecondNewComboItem = new Telerik.Web.UI.RadComboBoxItem();
                                SecondNewComboItem.set_text("ERROR");
                                ComboEditClaimStatus.trackChanges();
                                ComboEditClaimStatus.get_items().add(SecondNewComboItem);
                                SecondNewComboItem.select();
                                ComboEditClaimStatus.commitChanges();

                                var newComboItem = new Telerik.Web.UI.RadComboBoxItem();
                                newComboItem.set_text(rcbEditClaimStatus);
                                ComboEditClaimStatus.trackChanges();
                                ComboEditClaimStatus.get_items().add(newComboItem);
                                newComboItem.select();
                                ComboEditClaimStatus.commitChanges();
                            }
                        }
                        else
                            alert(ClaimList[0].ErrMsg);
                    }
                }

                function EditClaimsFailure(result) {
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                    alert(result.get_message());
                }

                function rcbEditClaimStatus_OnClientSelectedIndexChanged(sender, args) {
                    var tdErrorText = document.getElementById("<%= tdErrorText.ClientID %>");
                    if ($find("<%= rcbEditClaimStatus.ClientID %>").get_text() == "ERROR") {
                        tdErrorText.style.display = "";
                    }
                    else {
                        tdErrorText.style.display = "none";
                    }
                }

                function rwErrorText_OnClientShow(sender, args) {
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                    document.getElementById("<%= tdErrorText.ClientID %>").style.display = "none";
                }

                function ibSaveErrorText_OnClientClick(sender) {
                    var ClaimStatus = "";
                    if (document.getElementById(sender.id.replace("ibSaveErrorText", "cbEditCorrected")).checked) {
                        if ($find(sender.id.replace("ibSaveErrorText", "rtbEPayerControl")).get_value() == "") {
                            alert("Please enter Payer Control #");
                            return false;
                        }
                    }

                    var rcbEditClaimStatus = $find("<%= rcbEditClaimStatus.ClientID %>").get_text();
                    if ((rcbEditClaimStatus == "NEW") || (rcbEditClaimStatus == "UTAB") || (rcbEditClaimStatus == "CANCEL") || (rcbEditClaimStatus == "RESET") || (rcbEditClaimStatus == "HOLD") || (rcbEditClaimStatus == "RESUBMIT")) {
                        ClaimStatus = $find("<%= rtbEditClaimStatus.ClientID %>").get_value();
                    }
                    else {
                        ClaimStatus = $find("<%= rcbEditClaimStatus.ClientID %>").get_text();
                    }
                    if (rcbEditClaimStatus == "ERROR") {
                        ClaimStatus = $find("<%= rcbEditClaimStatus.ClientID %>").get_text();
                    }
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");

                    PageMethods.UpdateEditClaims($find("<%= rcbEditOrgUser.ClientID %>").get_text(), ClaimStatus, $find("<%= rtbEClmHdrId.ClientID %>").get_value(), $find("<%= rtbErrorText.ClientID %>").get_value(), $find("<%= rtbEPayerControl.ClientID %>").get_value(), (document.getElementById(sender.id.replace("ibSaveErrorText", "cbEditCorrected")).checked) ? "Y" : "N", $find("<%= rtbECorrectedNotes.ClientID %>").get_value(), $find("<%= rtbRebillNotes.ClientID %>").get_value(), $find("<%= rcbEditOrgUser.ClientID %>").get_value(), $find("<%= rtbRendProvTaxonomy.ClientID%>").get_value().toUpperCase(), UpdateEditClaimsSuccess, UpdateEditClaimsFailure);
                    return false;
                }

                function UpdateEditClaimsSuccess(UpdateList) {
                    if (UpdateList.split("|")[0] == "SUCCESS") {
                        $find("<%= rwErrorText.ClientID %>").close();
                        IsGetClaimsCalled = true;
                        GetClaims();
                    }
                    else {
                        alert(UpdateList.split("|")[1]);
                        $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                    }
                }

                function UpdateEditClaimsFailure(UpdateList) {
                    alert(UpdateList.get_message());
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                }

                //------------------------------------------- rgClaim Update- End --------------------------------------------------------------
                //------------------------------------------- Claim, DX Code and Proc Code Grid Functions - Begin --------------------------------------------------------------

                //Resizing Claim Grid
                function rgClaims_OnGridCreated(sender, args) {
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                        browserWinWidth = window.innerWidth;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                        browserWinWidth = document.documentElement.clientWidth;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                        browserWinWidth = document.body.clientWidth;
                    }

                    var otherCtrlHt = 200;
                    var usableHt = browserWinHeight - otherCtrlHt;
                    var scrollArea = $find("<%= rgClaims.ClientID %>").GridDataDiv;
                    var dataHeight = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_element().clientHeight;
                    var decidedHt = usableHt * 0.4;

                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }

                        if (scrollArea.clientHeight < decidedHt) {
                            usableHt = usableHt - scrollArea.clientHeight;
                        }
                        else {
                            usableHt = usableHt - decidedHt;
                        }
                        if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    if ($find("<%= rgAmdDXCode.ClientID %>") != null) {
                        var rgAmdDXCode = $find("<%= rgAmdDXCode.ClientID %>").GridDataDiv;
                        var dhDXCode = $find("<%= rgAmdDXCode.ClientID %>").get_masterTableView().get_element().clientHeight;
                        var dxCodeDecidedHt = usableHt * 0.6;

                        if (dxCodeDecidedHt > dhDXCode) {
                            rgAmdDXCode.style.height = dhDXCode + "px";
                            $find("<%= rgAmdDXCode.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgAmdDXCode.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            rgAmdDXCode.style.height = dxCodeDecidedHt + "px";
                            $find("<%= rgAmdDXCode.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgAmdDXCode.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }

                    if ($find("<%= rgAMDProcCodes.ClientID %>") != null) {
                        var rgAmdProcCode = $find("<%= rgAMDProcCodes.ClientID %>").GridDataDiv;
                        var dhProcCode = $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().get_element().clientHeight;
                        var procCodeDecidedHt = usableHt * 0.6;

                        if (procCodeDecidedHt > dhProcCode) {
                            rgAmdProcCode.style.height = dhProcCode + "px";
                            $find("<%= rgAMDProcCodes.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgAMDProcCodes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            rgAmdProcCode.style.height = procCodeDecidedHt + "px";
                            $find("<%= rgAMDProcCodes.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgAMDProcCodes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }

                    if ($find("<%= rgErrorDesc.ClientID %>") != null) {
                        var rgErrors = $find("<%= rgErrorDesc.ClientID %>").GridDataDiv;
                        var dhErrors = $find("<%= rgErrorDesc.ClientID %>").get_masterTableView().get_element().clientHeight;
                        var ErrorsDecidedHt = usableHt * 0.2;

                        if (ErrorsDecidedHt > dhErrors) {
                            rgErrors.style.height = dhErrors + "px";
                            $find("<%= rgErrorDesc.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgErrorDesc.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            rgErrors.style.height = ErrorsDecidedHt + "px";
                            $find("<%= rgErrorDesc.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgErrorDesc.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }

                    if ($find("<%= rgCciEditMade.ClientID %>") != null) {
                        var rgCciEditMade = $find("<%= rgCciEditMade.ClientID %>").GridDataDiv;
                        var dhCciEditMade = $find("<%= rgCciEditMade.ClientID %>").get_masterTableView().get_element().clientHeight;
                        var CciEditMadeDecidedHt = usableHt * 0.2;

                        if (CciEditMadeDecidedHt > dhCciEditMade) {
                            rgCciEditMade.style.height = dhCciEditMade + "px";
                            $find("<%= rgCciEditMade.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgCciEditMade.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            rgCciEditMade.style.height = CciEditMadeDecidedHt + "px";
                            $find("<%= rgCciEditMade.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgCciEditMade.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgClaims_OnRowSelected(sender, args) {
                    selectedRowIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    BindDxCodeProcCode();
                }

                function BindDxCodeProcCode() {
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    PageMethods.GetDX($find("rgClaims").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID"),
                        function GetDXSuccess(result) {
                            if (result.length > 0) {
                                if (result[0].ErrMsg == "SUCCESS") {
                                    $find("<%= rgAmdDXCode.ClientID %>").get_masterTableView().set_dataSource(result);
                                    $find("<%= rgAmdDXCode.ClientID %>").get_masterTableView().dataBind();
                                }
                                else {
                                    alert(result[0].ErrMsg);
                                    $find("<%= rgAmdDXCode.ClientID %>").get_masterTableView().set_dataSource(new Array());
                                    $find("<%= rgAmdDXCode.ClientID %>").get_masterTableView().dataBind();
                                }
                            }
                            else {
                                $find("<%= rgAmdDXCode.ClientID %>").get_masterTableView().set_dataSource(new Array());
                                $find("<%= rgAmdDXCode.ClientID %>").get_masterTableView().dataBind();
                            }
                            rgClaims_OnGridCreated($find("<%= rgAmdDXCode.ClientID %>"), '');

                            //Bind Procedure Codes
                            var rgAMDProcCodesGrid = $find("<%= rgAMDProcCodes.ClientID %>");
                            var rgAMDProcCodesGridHasChanges = rgAMDProcCodesGrid.get_batchEditingManager().hasChanges(rgAMDProcCodesGrid.get_masterTableView());
                            if (rgAMDProcCodesGridHasChanges == true)
                                ClearBatchEditingChanges($find("<%= rgAMDProcCodes.ClientID %>"));
                            DeleteNegativeIndexItem($find("<%= rgAMDProcCodes.ClientID %>"));

                            PageMethods.GetProcCodes($find("rgClaims").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID"),
                                function GetProcCodesSuccess(result) {
                                    if (result.length > 0) {
                                        if (result[0].ErrMsg == "SUCCESS") {
                                            $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().set_dataSource(result);
                                            $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().dataBind();
                                        }
                                        else {
                                            alert(result[0].ErrMsg);
                                            $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().set_dataSource(new Array());
                                            $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().dataBind();
                                        }
                                    }
                                    else {
                                        $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().set_dataSource(new Array());
                                        $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().dataBind();
                                    }
                                    rgClaims_OnGridCreated($find("<%= rgAMDProcCodes.ClientID %>"), '');
                                    BindClaimErrorsDesc();

                                }, function GetProcCodesFailure(result) {
                                    alert(result.get_message());
                                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                                });

                        }, function GetDXFailure(result) {
                            alert(result.get_message());
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                        });
                }

                function rgAmdDXCode_OnRowDataBound(sender, args) {
                    args.get_item().get_cell("DX_CODE").innerHTML = args.get_dataItem()["DX_CODE"].split("|")[0];
                    args.get_item().get_cell("DX_CODE").title = args.get_dataItem()["DX_CODE"].split("|")[1];

                    args.get_item().get_cell("DX_CODE_2").innerHTML = args.get_dataItem()["DX_CODE_2"].split("|")[0];
                    args.get_item().get_cell("DX_CODE_2").title = args.get_dataItem()["DX_CODE_2"].split("|")[1];

                    args.get_item().get_cell("DX_CODE_3").innerHTML = args.get_dataItem()["DX_CODE_3"].split("|")[0];
                    args.get_item().get_cell("DX_CODE_3").title = args.get_dataItem()["DX_CODE_3"].split("|")[1];

                    args.get_item().get_cell("DX_CODE_4").innerHTML = args.get_dataItem()["DX_CODE_4"].split("|")[0];
                    args.get_item().get_cell("DX_CODE_4").title = args.get_dataItem()["DX_CODE_4"].split("|")[1];

                    args.get_item().get_cell("DX_CODE_5").innerHTML = args.get_dataItem()["DX_CODE_5"].split("|")[0];
                    args.get_item().get_cell("DX_CODE_5").title = args.get_dataItem()["DX_CODE_5"].split("|")[1];

                    args.get_item().get_cell("DX_CODE_6").innerHTML = args.get_dataItem()["DX_CODE_6"].split("|")[0];
                    args.get_item().get_cell("DX_CODE_6").title = args.get_dataItem()["DX_CODE_6"].split("|")[1];

                    args.get_item().get_cell("DX_CODE_7").innerHTML = args.get_dataItem()["DX_CODE_7"].split("|")[0];
                    args.get_item().get_cell("DX_CODE_7").title = args.get_dataItem()["DX_CODE_7"].split("|")[1];

                    args.get_item().get_cell("DX_CODE_8").innerHTML = args.get_dataItem()["DX_CODE_8"].split("|")[0];
                    args.get_item().get_cell("DX_CODE_8").title = args.get_dataItem()["DX_CODE_8"].split("|")[1];

                    args.get_item().get_cell("DX_CODE_9").innerHTML = args.get_dataItem()["DX_CODE_9"].split("|")[0];
                    args.get_item().get_cell("DX_CODE_9").title = args.get_dataItem()["DX_CODE_9"].split("|")[1];

                    args.get_item().get_cell("DX_CODE_10").innerHTML = args.get_dataItem()["DX_CODE_10"].split("|")[0];
                    args.get_item().get_cell("DX_CODE_10").title = args.get_dataItem()["DX_CODE_10"].split("|")[1];

                    args.get_item().get_cell("DX_CODE_11").innerHTML = args.get_dataItem()["DX_CODE_11"].split("|")[0];
                    args.get_item().get_cell("DX_CODE_11").title = args.get_dataItem()["DX_CODE_11"].split("|")[1];

                    args.get_item().get_cell("DX_CODE_12").innerHTML = args.get_dataItem()["DX_CODE_12"].split("|")[0];
                    args.get_item().get_cell("DX_CODE_12").title = args.get_dataItem()["DX_CODE_12"].split("|")[1];
                }

                function imgRefreshDiagnosis_OnClientClick(sender, args) {
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                        PageMethods.GetDX($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID"),
                            function GetDXSuccess(result) {
                                if (result.length > 0) {
                                    if (result[0].ErrMsg == "SUCCESS") {
                                        $find("<%= rgAmdDXCode.ClientID %>").get_masterTableView().set_dataSource(result);
                                        $find("<%= rgAmdDXCode.ClientID %>").get_masterTableView().dataBind();
                                    }
                                    else {
                                        alert(result[0].ErrMsg);
                                        $find("<%= rgAmdDXCode.ClientID %>").get_masterTableView().set_dataSource(new Array());
                                        $find("<%= rgAmdDXCode.ClientID %>").get_masterTableView().dataBind();
                                    }
                                }
                                else {
                                    $find("<%= rgAmdDXCode.ClientID %>").get_masterTableView().set_dataSource(new Array());
                                    $find("<%= rgAmdDXCode.ClientID %>").get_masterTableView().dataBind();
                                }
                                rgClaims_OnGridCreated($find("<%= rgAmdDXCode.ClientID %>"), '');
                                $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");

                            }, function GetDXFailure(result) {
                                $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                                alert(result.get_message());
                            });
                    }
                    return false;
                }

                function GetClaims() {
                    var rgClaims = $find("<%= rgClaims.ClientID %>").get_masterTableView();
                    $find("<%= rgClaims.ClientID %>").clearSelectedItems();
                    var sortExpressions = rgClaims.get_sortExpressions();
                    if (rgClaims.get_sortExpressions().toString() != "" || calledFromOnCommandFlag == "Y") {  // Flag to assign sort expression in GetClaims() because we should persist the expression while we postback for insurance.
                        sortExpressionsAsSQL = sortExpressions.toString();
                        calledFromOnCommandFlag = "N";
                    }
                    else {
                        if (sortExpressionsAsSQL == undefined) {
                            sortExpressionsAsSQL = "";
                        }
                    }

                    if (selButton != "INSURANCE" && selButton != "REBINDGRID" && selButton != "INS") {
                        filterExpressionsAsSQL = getFilterExpression();
                    }
                    PageMethods.GetClaims($find("<%= rcbUserName.ClientID %>").get_value(), $find("<%= rcbErrorStatus.ClientID %>").get_value(), $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value(), $find("<%= rcbSearchStudents.ClientID %>").get_value(), $find("<%= rcbErrors.ClientID %>").get_value(), currPageIndex, currPageSize, sortExpressionsAsSQL, filterExpressionsAsSQL,
                        function GetClaimsSuccess(result) {
                            if (result.length > 0) {
                                if (result[0].ErrMsg == "SUCCESS") {
                                    dntDoCommand = true;
                                    $find("<%= rgClaims.ClientID %>").get_masterTableView().set_virtualItemCount(result[0].Count);
                                    dntDoCommand = false;
                                    $find("<%= rgClaims.ClientID %>").get_masterTableView().set_dataSource(result);
                                    $find("<%= rgClaims.ClientID %>").get_masterTableView().dataBind();
                                    $find("<%= rgClaims.ClientID %>").clearSelectedItems();

                                    $find("<%= rgClaims.ClientID %>").get_masterTableView().set_currentPageIndex(currPageIndex, true);
                                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_dataItems()[currSelIndex] != undefined) {
                                        $find("<%= rgClaims.ClientID %>").get_masterTableView().get_dataItems()[currSelIndex].set_selected(true);
                                    }
                                    else {
                                        $find("<%= rgClaims.ClientID %>").get_masterTableView().get_dataItems()[0].set_selected(true);
                                    }
                                }
                                else {
                                    alert(result[0].ErrMsg);
                                    BindEmptyGrid();
                                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                                }
                            }
                            else {
                                currPageIndex = "0";
                                if (IsGetClaimsCalled) {
                                    IsGetClaimsCalled = false;
                                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                                    GetClaims();
                                    return false;
                                }
                                else {
                                    BindEmptyGrid();
                                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                                }
                            }
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                            rgClaims_OnGridCreated($find("<%= rgClaims.ClientID %>"), '');

                        }, function GetClaimsFailure(result) {
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                            alert(result.get_message());
                        });
                }

                function BindEmptyGrid() {
                    $find("<%= rgClaims.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                    $find("<%= rgClaims.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgClaims.ClientID %>").get_masterTableView().dataBind();

                    $find("<%= rgAmdDXCode.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgAmdDXCode.ClientID %>").get_masterTableView().dataBind();

                    $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().dataBind();


                    $find("<%= rgErrorDesc.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgErrorDesc.ClientID %>").get_masterTableView().dataBind();

                    $find("<%= rgCciEditMade.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgCciEditMade.ClientID %>").get_masterTableView().dataBind();
                }

                function rbGetRecord_OnClientClicking(sender, args) {
                    var selGroup = "";
                    var selStudent = "";
                    var selUser = $find("<%= rcbUserName.ClientID %>").get_selectedItem().get_value();
                    var selUserName = $find("<%= rcbUserName.ClientID %>").get_selectedItem().get_text();
                    var selStatus = $find("<%= rcbErrorStatus.ClientID %>").get_selectedItem().get_value();
                    var selGroupText = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    if (selGroupText == "") {
                        $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").clearItems();
                        document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                        $find("<%= rcbSearchStudents.ClientID %>").clearItems();
                        $find("<%= rcbSearchStudents.ClientID %>").set_text("");
                    }
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value != "" && selGroupText != "")
                        selGroup = document.getElementById("<%= hfGroupId.ClientID %>").value;

                    if ($find("<%= rcbSearchStudents.ClientID %>").get_selectedItem() != null)
                        selStudent = $find("<%= rcbSearchStudents.ClientID %>").get_selectedItem().get_value();

                    if ((selUser == "0" || selUserName == "ECS") && (selStatus == "All" || selStatus == "COMPLETED") && selGroup == "" && selStudent == "") {
                        alert("Please change Status/School/Student Selection");
                    }
                    else {
                        $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                        currSelIndex = 0;
                        currPageSize = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_pageSize();
                        currPageIndex = 0;
                        currSortExpr = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_sortExpressions().toString();
                        currFilterExpr = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_filterExpressions().toList();
                        lnkClearRecord_OnClientClick();
                    }
                }

                function rcbSearchStudents_OnClientItemsRequesting(sender, args) {
                    var groupId = document.getElementById("<%= hfGroupId.ClientID %>").value;
                    if (groupId != "") {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["GrpID"] = groupId;
                        args.get_context()["ActiveFlag"] = document.getElementById("<%= chActiveOnly.ClientID %>").checked;
                    }
                    else {
                        args.get_context()["matchStr"] = "";
                        args.get_context()["GrpID"] = "";
                        alert("Please select Group.");
                        args.set_cancel(true);
                        return false;
                    }
                }

                function rcbSearchStudents_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    return false;
                                }
                                sender.get_items().clear();
                                sender.hideDropDown();
                            }
                        }
                    }
                }

                function rcbSearchStudents_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {                       
                        $find("<%= rcbErrors.ClientID%>").clearItems();
                        $find("<%= rcbErrors.ClientID %>").set_text("");
                    }
                }

                function rcbUserName_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rcbErrors.ClientID%>").clearItems();
                        $find("<%= rcbErrors.ClientID %>").set_text("");
                    }
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rcbErrors.ClientID%>").clearItems();
                        $find("<%= rcbErrors.ClientID %>").set_text("");
                    }
                    document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_value();
                    var rcbSearchStudents = $find("<%= rcbSearchStudents.ClientID %>");
                    if (rcbSearchStudents.get_text() != "") {
                        rcbSearchStudents.clearItems();
                        rcbSearchStudents.set_text("");
                    }
                }

                function rcbGroup_OnClientTextChange(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%=rcbSearchStudents.ClientID%>").clearItems();
                        $find("<%= rcbSearchStudents.ClientID %>").set_text("");
                        document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                        $find("<%=rcbErrors.ClientID%>").clearItems();
                        $find("<%= rcbErrors.ClientID %>").set_text("");
                    }
                }

                function rcbSearchStudents_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%=rcbErrors.ClientID%>").clearItems();
                        $find("<%= rcbErrors.ClientID %>").set_text("");
                    }
                }

                function rcbUserName_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rcbErrors.ClientID%>").clearItems();
                        $find("<%= rcbErrors.ClientID %>").set_text("");
                    }
                }

                function rcbErrors_OnClientItemsRequesting(sender, args) {
                    args.get_context()["GrpID"] = document.getElementById("<%= hfGroupId.ClientID %>").value;
                    if ($find("<%= rcbSearchStudents.ClientID %>").get_selectedItem() != null) {
                        args.get_context()["StuID"] = $find("<%= rcbSearchStudents.ClientID %>").get_selectedItem().get_value();
                    }
                    if ($find("<%= rcbUserName.ClientID %>").get_selectedItem() != null) {
                        args.get_context()["OrgID"] = $find("<%= rcbUserName.ClientID %>").get_value();
                    }
                }

                //------------------------------------------- Claim, DX Code and Proc Code Grid Functions - End -----------------------------------------------------------

                //------------------------------------------- UTAB - Begin ------------------------------------------------------------------------------------------------
                function rbUTAB_OnClientClicked(sender, args) {
                    if ($find("rgClaims").get_masterTableView().get_selectedItems().length != 0) {
                        if ($find("rgClaims").get_masterTableView().get_selectedItems().length == 1)
                            $find("<%= rwUTAB.ClientID %>").set_title("Notes - " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PatientName") + "(" + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpName") + "); DOS: " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("DOS"));
                        else
                            $find("<%= rwUTAB.ClientID %>").set_title("Notes - Multiple Claims");
                        $find("<%= rwUTAB.ClientID %>").show();
                        $find("<%= rtbUTABNotes.ClientID %>").focus();
                    }
                    else {
                        alert("Please, select one claim.");
                    }
                }

                function rbSaveUTABNotes_OnClientClicking(sender, args) {
                    if ($find("<%= rtbUTABNotes.ClientID %>").get_value() == "") {
                        alert("Please enter Error notes");
                        args.set_cancel(true);
                    }
                }

                function rbSaveUTABNotes_OnClientClicked(sender, args) {
                    var selClmHdrs = "";
                    var rgClaims = $find("<%= rgClaims.ClientID%>").get_masterTableView();
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    if ($find("rgClaims").get_masterTableView().get_selectedItems().length == 1) {
                        selClmHdrs = rgClaims.get_selectedItems()[0].getDataKeyValue("AmdClmHdrID");
                    }
                    else {
                        for (var item = 0; item < rgClaims.get_selectedItems().length; item++) {
                            if (selClmHdrs == "")
                                selClmHdrs = rgClaims.get_selectedItems()[item].getDataKeyValue("AmdClmHdrID");
                            else
                                selClmHdrs = selClmHdrs + "," + rgClaims.get_selectedItems()[item].getDataKeyValue("AmdClmHdrID");
                        }
                    }
                    PageMethods.UtabClaims(selClmHdrs, $find("<%= rtbUTABNotes.ClientID %>").get_value(),
                        function UtabClaimsSuccess(result) {
                            $find("<%= rwUTAB.ClientID %>").close();
                            IsGetClaimsCalled = true;
                            GetClaims();
                            alert("Claim has been assigned to UTAB.");
                        },
                        function UtabClaimsFailure(result) {
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                            alert(result.get_message());
                        });
                }

                function rwUTAB_OnClientClose(sender, args) {
                    $find("<%= rtbUTABNotes.ClientID %>").set_value("");
                }

                function rbProcess_OnClientClicking(sender, args) {
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please, select one claim.");
                        args.set_cancel(true);
                        return false;
                    }
                    // Added by Prasanna on 06-Apr-2016 - Begin
                    var confirmText = "";
                    var selectedItems = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems();
                    for (var itemIndex = 0; itemIndex < selectedItems.length; itemIndex++) {
                        if (selectedItems[itemIndex].getDataKeyValue("Status") == "RESUBMIT") {
                            if (selectedItems[itemIndex].getDataKeyValue("CorrectedFlag") == true) {
                                confirmText = "This will resubmit claim # " + selectedItems[itemIndex].getDataKeyValue("AmdClmHdrID") + " as corrected claim with ICN: " + selectedItems[itemIndex].getDataKeyValue("ClmPayerCtrlNum") + " and Note: " + selectedItems[itemIndex].getDataKeyValue("CorrectedNote") + ". Are you sure you want to continue?";
                            }
                            else {
                                confirmText = "This will resubmit claim # " + selectedItems[itemIndex].getDataKeyValue("AmdClmHdrID") + " as original claim. Are you sure you want to continue?";
                            }
                            if (!confirm(confirmText)) {
                                args.set_cancel(true);
                                break;
                                return false;
                            }
                        }
                    }
                    // Added by Prasanna on 06-Apr-2016 - End
                }

                function rbProcess_OnClientClicked(sender, args) {
                    var selClmHdrs = "";
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                        selClmHdrs = $find("<%= rgClaims.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID");
                    }
                    else {
                        for (var item = 0; item < $find("<%= rgClaims.ClientID%>").get_masterTableView().get_selectedItems().length; item++) {
                            if (selClmHdrs == "")
                                selClmHdrs = $find("<%= rgClaims.ClientID%>").get_masterTableView().get_selectedItems()[item].getDataKeyValue("AmdClmHdrID");
                            else
                                selClmHdrs = selClmHdrs + "," + $find("<%= rgClaims.ClientID%>").get_masterTableView().get_selectedItems()[item].getDataKeyValue("AmdClmHdrID");
                        }
                    }
                    PageMethods.ProcessClaims(selClmHdrs,
                        function ProcessClaimsSuccess(result) {
                            if (result != "SUCCESS") {
                                $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                                alert(result.split("|")[1]);
                            }
                            else {
                                alert("Processing completed");
                                IsGetClaimsCalled = true;
                                GetClaims();
                            }
                        },
                        function ProcessClaimsFailure(result) {
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                            alert(result.get_message());
                        });
                }

                //------------------------------------------- UTAB - End ------------------------------------------------------------------------------------------------

                //------------------------------------------- Cancel - Begin ------------------------------------------------------------------------------------------------            

                function imgbtnCancel_OnClientClick(AmdClmHdrID, selIndex) {
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                        if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() == selIndex) {
                            $find("<%= rwClaimCancel.ClientID %>").show();
                            $find("<%= rwClaimCancel.ClientID %>").set_title("Reason - Claim# : " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + ", Name - " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PatientName") + " ( " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpName") + " )" + " - DOS : " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("DOS"));
                            return false;
                        }
                    }

                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    $find("<%= rgClaims.ClientID %>").clearSelectedItems();
                    $find("<%= rgClaims.ClientID %>").get_masterTableView().get_dataItems()[selIndex].set_selected(true);
                    $find("<%= rwClaimCancel.ClientID %>").show();
                    $find("<%= rwClaimCancel.ClientID %>").set_title("Reason - Claim# : " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + ", Name - " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PatientName") + " ( " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpName") + " )" + " - DOS : " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("DOS"));
                    return false;
                }

                //New Cancel image button added,to call radwindow

                // Reset the controls of Cancel Window.
                function rwClaimCancel_OnClientClose(sender, args) {
                    $find("<%= rtbCancelReason.ClientID %>").set_value("");
                }

                function rbClaimCancel_OnClientClicked(sender, args) {
                    $find("<%= rwClaimCancel.ClientID %>").close();
                }

                function rbCancelSave_OnClientClicked(sender, args) {
                    if ($find("<%= rtbCancelReason.ClientID %>").get_value() != "") {
                        $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                        PageMethods.CancelClaim($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID"), $find("<%= rtbCancelReason.ClientID %>").get_value(),
                            function CancelClaimSuccess(result) {
                                if (result == "SUCCESS") {
                                    $find("<%= rwClaimCancel.ClientID %>").close();
                                    alert("Cancelling completed successfully.");
                                    IsGetClaimsCalled = true;
                                    GetClaims();
                                }
                                else {
                                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                                    alert(result.split("|")[1]);
                                }
                            },
                            function CancelClaimFailure(result) {
                                $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                                alert(result.get_message());
                            });
                    }
                }

                //------------------------------------------- Cancel - End ------------------------------------------------------------------------------------------------

                //------------------------------------------- Errors - Begin ------------------------------------------------------------------------------------------------

                function GetErrorWindow(l_AMD_Clm_hdr_ID, selIndex) {
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                        if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() == selIndex) {
                            BindClaimErrors(l_AMD_Clm_hdr_ID, selIndex);
                            return false;
                        }
                    }
                    $find("<%= rgClaims.ClientID %>").clearSelectedItems();
                    $find("<%= rgClaims.ClientID %>").get_masterTableView().get_dataItems()[selIndex].set_selected(true);
                    BindClaimErrors(l_AMD_Clm_hdr_ID, selIndex);
                    return false;
                }

                //------------------------------------------- EDI History - Begin  ------------------------------------------------------------------------------------------------

                function rgEdiClaimHistories_OnRowDataBound(sender, args) {                  
                    if (args.get_dataItem().EdiClmHdrID == null) {
                        $telerik.findElement(args.get_item().get_element(), "imgBtnPreview").style.display = "none";
                        $telerik.findElement(args.get_item().get_element(), "hfEdiClmBatHdrID").value = "";

                    }
                    else {
                        $telerik.findElement(args.get_item().get_element(), "hfEdiClmBatHdrID").value = args.get_dataItem().EdiClmHdrID + "-" + args.get_dataItem().EDIClmBatID;
                    }
                        var PWKOutTxnID = args.get_dataItem()["PWKOutTxnID"];                   
                        (args.get_item().findElement("imgBtnHistory")).setAttribute("PWKOutTxnID", args.get_dataItem()["PWKOutTxnID"]);
                        (args.get_item().findElement("imgBtnHistory")).setAttribute("onclick", "javascript:return imgBtnHistory(this)");
                    
                }
                // Added by Balabhuvana on 10-Jan-2020 - For PWK Attachment
                function imgBtnHistory(sender, args) {
                    var pwkoutnxid = sender.getAttribute("PWKOutTxnID");
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    PageMethods.ExportAttachment(pwkoutnxid, ExportAttachmentSuccess, ExportAttachmentFailure);

                }

                function ExportAttachmentSuccess(result) {
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                    document.getElementById("<%= hfParam.ClientID %>").value = result;
                    $find('<%=rbFile.ClientID %>').click();
                }
                      
                function ExportAttachmentFailure(result) {
                    $find("<%= ralpClaimInbox.ClientID%>").hide("<%= divClaimInbox.ClientID %>");
                    alert(result.get_message());
                }
                
                function imgBtnPreview_OnClientClick(sender) {
                    var hfEdiClmBatHdrID = document.getElementById(sender.id.replace("imgBtnPreview", "hfEdiClmBatHdrID")).value;
                    if (hfEdiClmBatHdrID != "") {
                        $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                        var paramList = "+P_PREVIEW_ONLY=Y+P_EDI_CLM_BAT_ID=" + hfEdiClmBatHdrID.split("-")[1] + "+P_EDI_CLM_HDR_ID=" + hfEdiClmBatHdrID.split("-")[0];
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        // To call new trdx report via webservice call
                                        PageMethods.RunClaimInboxReport(paramList, RunReportSuccess, RunReportFailure);                                        
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        // To Call  rdf report
                                        wsBackStage.GetReportFileName("hcfa_claim_paper", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                // To Call  rdf report
                                wsBackStage.GetReportFileName("hcfa_claim_paper", "PDF", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                // To call new trdx report via webservice call
                                PageMethods.RunClaimInboxReport(paramList, RunReportSuccess, RunReportFailure);                                
                            }
                        }
                    }
                    else {
                        return false;
                    }
                }
                function RunReportSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = result.split("|")[1];
                        $find('<%=rbfile.ClientID %>').click();
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                }

                function RunReportFailure(result) {
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                    alert(result.get_message());
                }

                function rgEdiClaimHistories_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        $find("<%= ralpClaimInbox.ClientID %>").show("<%= rgEdiClaimHistories.ClientID %>");
                        BindEDIClaimHistories($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID"), '');
                    }
                }

                function imgbtnHistories_OnClientClick(l_AMD_Clm_hdr_ID, selIndex) {
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                        if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() == selIndex) {
                            if ($find("<%= rgEdiClaimHistories.ClientID %>").get_masterTableView().get_pageSize() != "100") {
                                $find("<%= rgEdiClaimHistories.ClientID %>").get_masterTableView().set_pageSize(100);
                            }
                            BindEDIClaimHistories(l_AMD_Clm_hdr_ID, selIndex);
                            return false;
                        }
                    }

                    $find("<%= rgClaims.ClientID %>").clearSelectedItems();
                    $find("<%= rgClaims.ClientID %>").get_masterTableView().get_dataItems()[selIndex].set_selected(true);
                    if ($find("<%= rgEdiClaimHistories.ClientID %>").get_masterTableView().get_pageSize() != "100") {
                        $find("<%= rgEdiClaimHistories.ClientID %>").get_masterTableView().set_pageSize(100);
                    }
                    BindEDIClaimHistories(l_AMD_Clm_hdr_ID, selIndex);
                    return false;
                }

                function BindEDIClaimHistories(l_AMD_Clm_Hdr_ID,args, selIndex) {
                    PageMethods.GetEDIClaimHistories(l_AMD_Clm_Hdr_ID, $find("<%= rgEdiClaimHistories.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgEdiClaimHistories.ClientID %>").get_masterTableView().get_pageSize(),
                        function GetEDIClaimHistoriesSuccess(result) {                    
                            var rgEdiClaimHistories = $find("<%= rgEdiClaimHistories.ClientID %>").get_masterTableView();
                            var rgClaims = $find("<%= rgClaims.ClientID %>").get_masterTableView();
                            if (result.length > 0) {                        
                                if (result[0].ErrorMsg == "SUCCESS") {
                                    rgEdiClaimHistories.set_virtualItemCount(result[0].RowCount);
                                    rgEdiClaimHistories.set_dataSource(result)
                                    rgEdiClaimHistories.dataBind();

                                    if (result[0].PWKOutTxnIDCnt == 0) {                                
                                        rgEdiClaimHistories.hideColumn(rgEdiClaimHistories.getColumnByUniqueName("PWKOutTxnID").get_element().cellIndex);
                                    }
                                        else {
                                            rgEdiClaimHistories.showColumn(rgEdiClaimHistories.getColumnByUniqueName("PWKOutTxnID").get_element().cellIndex);                                                                            
                                        }                                 
                                }
                                else {
                                    alert(result[0].ErrorMsg);
                                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                                    return false;
                                }
                            }
                            else {
                                rgEdiClaimHistories.set_dataSource(new Array());
                                rgEdiClaimHistories.dataBind();
                            }

                            $find("<%= rwEdiClaimHistories.ClientID %>").set_title("EDI History - " + rgClaims.get_selectedItems()[0].getDataKeyValue("PatientName") + " ( " + rgClaims.get_selectedItems()[0].getDataKeyValue("GrpName") + " ); DOS: " + rgClaims.get_selectedItems()[0].getDataKeyValue("DOS"));
                            $find("<%= rwEdiClaimHistories.ClientID %>").show();
                            rgEdiClaimHistories_OnGridCreated($find("<%= rgEdiClaimHistories.ClientID %>"), "");
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= rgEdiClaimHistories.ClientID %>");

                        }, function GetEDIClaimHistoriesFailure(result) {
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= rgEdiClaimHistories.ClientID %>");
                            alert(result.get_message());
                        });
                }

                function rgEdiClaimHistories_OnGridCreated(sender, args) {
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
                    var decidedHt = browserWinHeight - 300;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }
                    $find("<%= rwEdiClaimHistories.ClientID %>").set_height(document.getElementById("<%= tblEdiClaimHistories.ClientID %>").clientHeight + 50);
                }
                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }
                //------------------------------------------- EDI History - End  ------------------------------------------------------------------------------------------------

                //------------------------------------------- Carrier Info - Begin  ------------------------------------------------------------------------------------------------
                function lnkICarrierName_OnClientClick(amdClmHdrID, selIndex) {
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    $find("<%= rtbInsInsurance.ClientID %>").set_value("");
                    $find("<%= rtbInsAddress1.ClientID %>").set_value("");
                    $find("<%= rtbInsAddress2.ClientID %>").set_value("");
                    $find("<%= rtbInsCity.ClientID %>").set_value("");
                    $find("<%= rtbInsState.ClientID %>").set_value("");
                    $find("<%= rtbInsZip.ClientID %>").set_value("");
                    $find("<%= rtbInsIDPayer.ClientID %>").set_value("");
                    $find("<%= rtbInsPayerID.ClientID %>").set_value("");
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                        if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() == selIndex) {
                            BindCarrier(amdClmHdrID);
                            return false;
                        }
                    }
                    $find("<%= rgClaims.ClientID %>").clearSelectedItems();
                    $find("<%= rgClaims.ClientID %>").get_masterTableView().get_dataItems()[selIndex].set_selected(true);
                    BindCarrier(amdClmHdrID);
                    return false;
                }

                function BindCarrier(amdClmHdrID) {
                    PageMethods.GetCarrierInfo(amdClmHdrID,
                        function GetCarrierInfoSuccess(result) {
                            if (result.split("|")[0] == "SUCCESS") {
                                $find("<%= rtbInsInsurance.ClientID %>").set_value($find("rgClaims").get_masterTableView().get_selectedItems()[0].getDataKeyValue("CarrierName"));
                                $find("<%= rtbInsAddress1.ClientID %>").set_value(result.split("|")[1]);
                                $find("<%= rtbInsAddress2.ClientID %>").set_value(result.split("|")[2]);
                                $find("<%= rtbInsCity.ClientID %>").set_value(result.split("|")[3]);
                                $find("<%= rtbInsState.ClientID %>").set_value(result.split("|")[4]);
                                $find("<%= rtbInsZip.ClientID %>").set_value(result.split("|")[5]);
                                $find("<%= rtbInsIDPayer.ClientID %>").set_value(result.split("|")[6]);
                                $find("<%= rtbInsPayerID.ClientID %>").set_value(result.split("|")[7]);
                                $find("<%= rwCarrierName.ClientID %>").set_title("Carrier Info - Claim# : " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + " ( " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PatientName") + " )");
                                $find("<%= rwCarrierName.ClientID %>").show();
                                $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                            }
                            else {
                                $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                                alert(result.split("|")[1]);
                            }
                        }, function GetCarrierInfoFailure(result) {
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                            alert(result.get_message());
                        });
                }

                //------------------------------------------- Carrier Info - End  ------------------------------------------------------------------------------------------------
                //------------------------------------------- Error - Begin  ------------------------------------------------------------------------------------------------

                function BindClaimErrors(l_AMD_Clm_Hdr_ID, selIndex) {
                    PageMethods.GetError(l_AMD_Clm_Hdr_ID,
                        function GetErrorSuccess(result) {
                            if (result.length > 0) {
                                if (result[0].ErrMsg != "ERROR") {
                                    $find("<%= rgErrors.ClientID %>").get_masterTableView().set_dataSource(result)
                                    $find("<%= rgErrors.ClientID %>").get_masterTableView().dataBind();
                                }
                                else {
                                    alert("Problem in getting in Errors. Please contact administrator.");
                                    $find("<%= rgErrors.ClientID %>").get_masterTableView().set_dataSource(new Array());
                                    $find("<%= rgErrors.ClientID %>").get_masterTableView().dataBind();
                                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                                    return false;
                                }
                            }
                            else {
                                $find("<%= rgErrors.ClientID %>").get_masterTableView().set_dataSource(new Array());
                                $find("<%= rgErrors.ClientID %>").get_masterTableView().dataBind();
                            }

                            $find("<%= rwErrors.ClientID %>").set_title("Errors - " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PatientName") + " ( " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpName") + " ) ; DOS: " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("DOS"));
                            $find("<%= rwErrors.ClientID %>").show();
                            rgErrors_OnGridCreated($find("<%= rgErrors.ClientID %>"), "");
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");

                        }, function GetErrorFailure(result) {
                            alert(result.get_message());
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                        });
                }

                // Resizing Errors Grid
                function rgErrors_OnGridCreated(sender, args) {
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
                    var decidedHt = browserWinHeight - 300;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }
                    $find("<%= rwErrors.ClientID %>").set_height(document.getElementById("<%= tblErrors.ClientID %>").clientHeight + 50);
                }

                //------------------------------------------- Errors - End ------------------------------------------------------------------------------------------------                

                //------------------------------------------- Insurance - Begin --------------------------------------------------------------------

                function rwInsurance_OnClientShow(sender, args) {
                    rgInsuranceInfo_OnGridCreated($find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance"), '');
                }

                function rwInsurance_OnClientBeforeClose(sender, args) {
                    document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfStudentid").value = "";
                    selButton = "";
                }
                //------------------------------------------- Insurance - End --------------------------------------------------------------------

                function Flag_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                // Added by Prasanna on 06-Apr-2016 - Begin

                //------------------------------------------- Receipt Detail - Begin  ------------------------------------------------------------------------------------------------                

                function imgDocRec_onclick(sender) {
                    var item_index = sender.parentElement.parentElement.control.get_itemIndexHierarchical();
                    var rgReceiptDetail = $find("<%= rgReceiptDetail.ClientID %>").get_masterTableView();
                    rgReceiptDetail.clearSelectedItems();
                    rgReceiptDetail.get_dataItems()[item_index].set_selected(true);
                    document.getElementById("<%= hfERAFlagRecIdEraId.ClientID %>").value = rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("era_flag") + "|" + rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("pm_rec_id") + "|" + rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("edi_era_id") + "|" + rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("att_cnt");

                    if (rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("era_flag") == "Y" && rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("edi_era_id") == null) {
                        alert("No ERA Found");
                        return false;
                    }

                    // For Single ERA or EOB
                    if (rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("att_cnt") < 2) {
                        document.getElementById("<%= btnViewAtt.ClientID %>").click();
                    }

                    // For More than one attachments
                    else {
                        document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_REC_ID";
                        document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfPMRecId").value = rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("pm_rec_id");
                        document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                        document.getElementById("<%= ucVWAttachments.ClientID %>_hfWindowTitle").value = "Attachment for Claim #: " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + " / Doc Num: " + rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("document_num");
                        ucVWAttachments();
                    }
                    return false;
                }

                function rgReceiptDetail_OnRowDataBound(sender, args) {
                    args.get_item().get_element().getElementsByTagName("td")[3].style.textAlign = "right";
                }

                // Added by Prasanna on 06-Apr-2016 - End

                function rgReceiptDetail_GridCreated(sender, args) {
                    var decidedHt = 300;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    $find("<%= rwReceiptHistory.ClientID %>").set_height(document.getElementById("<%= tblReceiptHistory.ClientID %>").clientHeight + 50);
                }

                function imgReceiptHist_OnClientClick(sender, selectIndex) {
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                        if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() == selectIndex) {
                            BindReceiptDetails();
                            return false;
                        }
                    }
                    $find("<%= rgClaims.ClientID %>").clearSelectedItems();
                    $find("<%= rgClaims.ClientID %>").get_masterTableView().get_dataItems()[selectIndex].set_selected(true);
                    BindReceiptDetails();
                    return false;
                }
                function BindReceiptDetails() {
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        PageMethods.getReceiptDetails($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID"), getReceiptDetailsSuccess, getReceiptDetailsFailure);
                    }
                }

                function getReceiptDetailsSuccess(ReceiptList) {
                    var rgReceiptDetail = $find("<%= rgReceiptDetail.ClientID %>").get_masterTableView();
                    if (ReceiptList.length > 0) {
                        if (ReceiptList[0].ErrMsg == "SUCCESS") {
                            rgReceiptDetail.set_virtualItemCount(ReceiptList[0].RowCount);
                            rgReceiptDetail.set_dataSource(ReceiptList);
                            rgReceiptDetail.dataBind();
                        }
                        else {
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                            alert(ReceiptList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        rgReceiptDetail.set_dataSource(new Array());
                        rgReceiptDetail.dataBind();
                    }
                    rgReceiptDetail.clearSelectedItems();
                    $find("<%= rwReceiptHistory.ClientID %>").set_title("Receipt History - Claim# " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + " / DOS: " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("DOS"));
                    $find("<%= rwReceiptHistory.ClientID %>").show();
                    rgReceiptDetail_GridCreated($find("<%= rgReceiptDetail.ClientID %>"), "");
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                }

                function getReceiptDetailsFailure(result) {
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                //------------------------------------------- Receipt Detail - End  ------------------------------------------------------------------------------------------------

                //------------------------------------------- Utab Notes - Begin  ------------------------------------------------------------------------------------------------

                function imgUtabHist_OnClientClick(sender, selectIndex) {
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                        if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() == selectIndex) {
                            BindUtabHistory();
                            return false;
                        }
                    }
                    $find("<%= rgClaims.ClientID %>").clearSelectedItems();
                    $find("<%= rgClaims.ClientID %>").get_masterTableView().get_dataItems()[selectIndex].set_selected(true);
                    BindUtabHistory();
                    return false;
                }

                function BindUtabHistory() {
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        var clm_hdr_id = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID");
                        PageMethods.getUtabNotesHistroy(clm_hdr_id, getUtabHistorySuccess, getUtabHistoryFailure);
                    }
                }

                function getUtabHistorySuccess(UtabHistoryList) {
                    var rgUtabHistory = $find("<%= rgUtabHistory.ClientID %>").get_masterTableView();
                    if (UtabHistoryList.length > 0) {
                        if (UtabHistoryList[0].ErrMsg == "SUCCESS") {
                            rgUtabHistory.set_virtualItemCount(UtabHistoryList[0].RowCount);
                            rgUtabHistory.set_dataSource(UtabHistoryList);
                            rgUtabHistory.dataBind();
                        }
                        else {
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                            alert(UtabHistoryList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        rgUtabHistory.set_dataSource(new Array());
                        rgUtabHistory.dataBind();
                    }
                    $find("<%= rwUtabHistory.ClientID %>").set_title("UTAB Notes History - " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PatientName") + " ( " + $find("rgClaims").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpName") + " ); DOS: " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("DOS"));
                    $find("<%= rwUtabHistory.ClientID %>").show();
                    rgUtabHistory_GridCreated($find("<%= rgUtabHistory.ClientID %>"), "");
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                }

                function getUtabHistoryFailure(result) {
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function rgUtabHistory_OnRowDataBound(sender, args) {
                    args.get_item().get_element().getElementsByTagName("td")[0].style.textAlign = "center";
                }

                function rgUtabHistory_GridCreated(sender, args) {
                    var decidedHt = 300;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    $find("<%= rwUtabHistory.ClientID %>").set_height(document.getElementById("<%= tblUtabHistory.ClientID %>").clientHeight + 50);
                }

                //------------------------------------------- Utab Notes - End  ------------------------------------------------------------------------------------------------

                //------------------------------------------- Corrected - Begin  ------------------------------------------------------------------------------------------------


                // Added By Prasanna on 01-Feb-2016
                function imgBtnCancelCorrected_OnClientClick(sender) {
                    $find("<%= rwCorrectedClaim.ClientID %>").close();
                    return false;
                }

                // Added by Prasanna on 07-Apr-2016 - Begin
                function imgBtnSaveCorrected_OnClientClick(sender) {
                    var cbCorrectedFlag = document.getElementById("<%= rwCorrectedClaim.ClientID%>" + "_C_cbCorrectedFlag");
                    var cbVoidInsClmFlag = document.getElementById("<%= rwCorrectedClaim.ClientID%>" + "_C_cbVoidInsClmFlag");
                    var rtbPayerCtrlNo = $find("<%= rwCorrectedClaim.ClientID%>" + "_C_rtbPayerCtrlNo");
                    var rtbCrtdNotes = $find("<%= rwCorrectedClaim.ClientID%>" + "_C_rtbCrtdNotes");
                    if (cbCorrectedFlag.checked) {
                        if (rtbPayerCtrlNo.get_value() == "") {
                            alert("Please enter Payer Control #");
                            return false;
                        }
                    }
                    if (cbVoidInsClmFlag.checked) {
                        if (rtbPayerCtrlNo.get_value() == "") {
                            alert("Please enter Payer Control #");
                            return false;
                        }
                    }
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    PageMethods.UpdateCorrectedInfo($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID"),
                        rtbPayerCtrlNo.get_value(),
                        rtbCrtdNotes.get_value(), (cbCorrectedFlag.checked) ? "Y" : "N", (cbVoidInsClmFlag.checked) ? "Y" : "N",
                        function UpdateCorrectedInfo(result) {
                            if (result == "SUCCESS") {
                                $find("<%= rwCorrectedClaim.ClientID %>").close();
                                IsGetClaimsCalled = true;
                                GetClaims();
                            }
                            else {
                                $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                                alert(result);
                            }
                        },
                        function UpdateCorrectedInfoFailure(result) {
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                            alert(result.get_message());
                        });
                    return false;
                }

                function imgbtnCorrected_OnClientClick(amdClmHdrID, selIndex) {
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    currPageIndex = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_currentPageIndex();
                    currPageSize = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_pageSize();
                    currSortExpr = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_sortExpressions().toString();
                    currFilterExpr = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_filterExpressions().toList();
                    currSelIndex = selIndex;
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                        if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() == selIndex) {
                            GetCorrectedInfo(selIndex);
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                            return false;
                        }
                    }
                    $find("<%= rgClaims.ClientID %>").clearSelectedItems();
                    $find("<%= rgClaims.ClientID %>").get_masterTableView().get_dataItems()[selIndex].set_selected(true);
                    GetCorrectedInfo(selIndex);
                    return false;
                }

                function GetCorrectedInfo(selIndex) {
                    var Row = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_dataItems()[selIndex];
                    $find("<%= rtbPayerCtrlNo.ClientID %>").set_value(Row.getDataKeyValue("ClmPayerCtrlNum"));
                    $find("<%= rtbCrtdNotes.ClientID %>").set_value(Row.getDataKeyValue("CorrectedNote"));
                    document.getElementById("<%= cbCorrectedFlag.ClientID %>").checked = Row.getDataKeyValue("CorrectedFlag");
                    $find("<%= rwCorrectedClaim.ClientID %>").show();
                    $find("<%= rwCorrectedClaim.ClientID %>").set_title("Corrected - " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PatientName") + " ( " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpName") + " ) " + " - DOS : " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("DOS"));
                }

                //------------------------------------------- Corrected - End  ------------------------------------------------------------------------------------------------

                //------------------------------------------- AR History - Begin ------------------------------------------------------------------------------------------------

                function rgClmDetailHist_OnGridCreated(sender, args) {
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
                    var decidedHt = browserWinHeight - 200;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgClmDetailHist.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgClmDetailHist.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        $find("<%= rgClmDetailHist.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        if ((navigator.appName.indexOf("Internet Explorer") != -1) && (navigator.userAgent.indexOf("MSIE 9") != -1)) {
                            $find("<%= rgClmDetailHist.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "98.5%";
                        }
                        else {
                            $find("<%= rgClmDetailHist.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                    $find("<%= rwARHistory.ClientID %>").set_height(document.getElementById("<%= tblARHistory.ClientID %>").clientHeight + 50);
                    sender.MasterTableView.get_element().style.fontSize = "8pt";
                }

                function rgClmDetailHist_OnRowDataBound(sender, args) {
                    var Row, AttaColumnCell;
                    Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                    AttaColumnCell = sender.get_masterTableView().getCellByColumnUniqueName(Row, "AttaColumn");

                    if (args.get_dataItem().att_count != 0) {
                        AttaColumnCell.style.backgroundColor = "#FFB6C1";
                    }
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "AttaColumn").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "last_updated_date").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "resolver").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "PortalUser").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "response").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "ThisClaimNotes").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "notes").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "category").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "user_name").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "sys_closed").style.verticalAlign = "top";
                }

                function imgARHistory_OnClientClick(sender, selectIndex) {
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                        if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() == selectIndex) {
                            BindClaimHistory();
                            return false;
                        }
                    }
                    $find("<%= rgClaims.ClientID %>").clearSelectedItems();
                    $find("<%= rgClaims.ClientID %>").get_masterTableView().get_dataItems()[selectIndex].set_selected(true);
                    BindClaimHistory();
                    return false;
                }

                function BindClaimHistory() {
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        var clm_hdr_id = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID");
                        PageMethods.getClmDetailsHistory(clm_hdr_id, getClmDetailsHistorySuccess, getClmDetailsHistoryFailure);
                    }
                }

                function getClmDetailsHistorySuccess(HistoryList) {
                    var rgClmDetailHist = $find("<%= rgClmDetailHist.ClientID %>").get_masterTableView();
                    if (HistoryList.length > 0) {
                        if (HistoryList[0].ErrMsg == "SUCCESS") {
                            rgClmDetailHist.set_virtualItemCount(HistoryList[0].RowCount);
                            rgClmDetailHist.set_dataSource(HistoryList);
                            rgClmDetailHist.dataBind();
                        }
                        else {
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                            alert(HistoryList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        rgClmDetailHist.set_dataSource(new Array());
                        rgClmDetailHist.dataBind();
                    }
                    $find("<%= rwARHistory.ClientID %>").set_title("AR History - " + "Claim# : " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + " / DOS : " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("DOS"));
                    $find("<%= rwARHistory.ClientID %>").show();
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                    rgClmDetailHist_OnGridCreated($find("<%=rgClmDetailHist.ClientID %>"), "");
                }

                function getClmDetailsHistoryFailure() {
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                    alert("Problem in getting claim details history. Please contact Administrator.");
                    return false;
                }

                function AttacColumn_onclick(sender, args) {
                    var item_index = sender.parentElement.parentElement.rowIndex - 1;
                    var rgClmDetailHist = $find("<%= rgClmDetailHist.ClientID %>").get_masterTableView();
                    rgClmDetailHist.clearSelectedItems();
                    rgClmDetailHist.get_dataItems()[item_index].set_selected(true);
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_AR_QUEUE_TXN_ID";
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfPmARQueueTxnId").value = rgClmDetailHist.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id");
                    document.getElementById("<%= ucVWAttachments.ClientID %>_hfShowHierarchy").value = "N";
                    document.getElementById("<%= ucVWAttachments.ClientID %>_hfWindowTitle").value = "Claim# " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + " / Date: " + rgClmDetailHist.get_selectedItems()[0].getDataKeyValue("last_updated_date") + " / User: " + rgClmDetailHist.get_selectedItems()[0].getDataKeyValue("user_name") + " / AR Ref# ";
                    ucVWAttachments();
                    return false;
                }

                //------------------------------------------- AR History - End ------------------------------------------------------------------------------------------------

                //------------------------------------------- Allocation - Begin ------------------------------------------------------------------------------------------------

                function imgAllocation_OnClientClick(sender, selectIndex) {
                    $find("<%= rgAMDProcCodes.ClientID %>").clearSelectedItems();
                    $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().get_dataItems()[selectIndex].set_selected(true);
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    BindAllocation();
                    return false;
                }

                function BindAllocation() {
                    var DetID = $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ClmDetID");
                    PageMethods.getPostedClmDetails(DetID, getClmPostedSuccess, getClmPostedFailure);
                }

                function getClmPostedSuccess(PostedClaimList) {
                    if (PostedClaimList.length > 0) {
                        if (PostedClaimList[0].ErrMsg == "SUCCESS") {
                            $find("<%= rgPostedClaimDetails.ClientID %>").get_masterTableView().set_dataSource(PostedClaimList);
                            $find("<%= rgPostedClaimDetails.ClientID %>").get_masterTableView().dataBind();
                        }
                        else {
                            alert(PostedClaimList[0].ErrMsg);
                            $find("<%= rgPostedClaimDetails.ClientID %>").get_masterTableView().set_dataSource(new Array());
                            $find("<%= rgPostedClaimDetails.ClientID %>").get_masterTableView().dataBind();
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                        }
                    }
                    else {
                        $find("<%= rgPostedClaimDetails.ClientID %>").get_masterTableView().set_dataSource(new Array());
                        $find("<%= rgPostedClaimDetails.ClientID %>").get_masterTableView().dataBind();
                    }
                    $find("<%= rwPostedClaimDetails.ClientID %>").show();
                    $find("<%= rwPostedClaimDetails.ClientID %>").set_title("Allocation Detail for Claim # " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + " / CPT: " + $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PrcCode").split("|")[0]);
                    rgPostedClaimDetails_GridCreated($find("<%=rgPostedClaimDetails.ClientID %>"), "");
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                    return false;
                }

                function getClmPostedFailure(result) {
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                    alert(result.get_message());
                }

                function rgPostedClaimDetails_GridCreated(sender, args) {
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
                    var decidedHt = browserWinHeight - 200;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    $find("<%= rwPostedClaimDetails.ClientID %>").set_height(document.getElementById("<%= tblPostedClaims.ClientID %>").clientHeight + 50);
                    sender.MasterTableView.get_element().style.fontSize = "8pt";
                }

                function rgPostedClaimDetails_OnRowDataBound(sender, args) {
                    var Row;
                    Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "allocation_date").style.textAlign = "center";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "amount").style.textAlign = "Right";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "ReceiptDate").style.textAlign = "center";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "allocation_code").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "allocation_date").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "amount").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "alloc_description").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "txn_type").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "memo").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "document_num").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "ReceiptDate").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "allocation_type").style.verticalAlign = "top";
                }
                //------------------------------------------- Allocation - End ------------------------------------------------------------------------------------------------

                //------------------------------------------- Student Details - Begin ------------------------------------------------------------------------------------------------
                function lnkPatientName_OnClientClick(sender, selectIndex) {
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                        if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() == selectIndex) {
                            windowTitle = "Student Information - " + "Claim# : " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + " ( " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpName") + " ) " + " - DOS : " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("DOS");
                            var stuID = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("StuID");
                            document.getElementById("<%= rwPMStudent.ClientID %>" + "_C_ucPMStudent_hfStuID").value = stuID;
                            document.getElementById("<%= rwPMStudent.ClientID %>" + "_C_ucPMStudent_hfGrpID").value = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpID");
                            $find("<%= rwPMStudent.ClientID %>").set_title("Student Information - " + "Claim# : " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + " ( " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpName") + " ) " + " - DOS : " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("DOS"));
                            $find("<%= rwPMStudent.ClientID %>").show();
                            if (document.getElementById("<%= hfReqContext.ClientID %>").value == "View") {
                                ucPMStudent("View");
                            }
                            else {
                                ucPMStudent("");
                            }
                            return false;
                        }
                    }

                    $find("<%= rgClaims.ClientID %>").clearSelectedItems();
                    $find("<%= rgClaims.ClientID %>").get_masterTableView().get_dataItems()[selectIndex].set_selected(true);
                    windowTitle = "Student Information - " + "Claim# : " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + " ( " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpName") + " ) " + " - DOS : " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("DOS")
                    var stuID = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("StuID");
                    document.getElementById("<%= rwPMStudent.ClientID %>" + "_C_ucPMStudent_hfStuID").value = stuID;
                    document.getElementById("<%= rwPMStudent.ClientID %>" + "_C_ucPMStudent_hfGrpID").value = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpID");
                    $find("<%= rwPMStudent.ClientID %>").set_title("Student Information - " + "Claim# : " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + " ( " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpName") + " ) " + " - DOS : " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("DOS"));
                    $find("<%= rwPMStudent.ClientID %>").show();
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value == "View") {
                        ucPMStudent("View");
                    }
                    else {
                        ucPMStudent("");
                    }
                    return false;
                }

                function rwPMStudent_OnClientClose(sender, args) {
                    document.getElementById("<%= rwPMStudent.ClientID %>" + "_C_ucPMStudent_hfStuID").value = "";
                    selButton = "";
                }

                function ucPMStudentClose() {
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                    document.getElementById("<%= rwPMStudent.ClientID %>" + "_C_ucPMStudent_hfStuID").value = "";
                    $find("<%= rwPMStudent.ClientID %>").close();
                    return false;
                }

                //------------------------------------------- Student Details - End ------------------------------------------------------------------------------------------------
                //------------------------------------------- Deny - Begin ------------------------------------------------------------------------------------------------

                function imgbtnDeny_OnClientClick(AmdClmHdrID, selIndex) {
                    var rgClaims = $find("<%= rgClaims.ClientID %>").get_masterTableView();
                    if (rgClaims.get_selectedItems().length == 1) {
                        if (rgClaims.get_selectedItems()[0].get_itemIndex() == selIndex) {
                            BindDeny(selIndex);
                            return false;
                        }
                    }
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    $find("<%= rgClaims.ClientID %>").clearSelectedItems();
                    rgClaims.get_dataItems()[selIndex].set_selected(true);
                    BindDeny(selIndex);
                    return false;
                }

                // Added by Prasanna on 07-Apr-2016 - End

                function rbWriteOff_OnCheckedChanged(sender, args) {
                    if (sender.firstChild.checked) {
                        document.getElementById(sender.firstChild.id.replace("rbWriteOff", "lblDeny")).innerHTML = "This will send claim # " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + " to the AR queue with write-off request.";
                    }
                    return false;
                }

                function rbNotWriteOff_OnCheckedChanged(sender) {
                    if (sender.firstChild.checked) {
                        document.getElementById(sender.firstChild.id.replace("rbNotWriteOff", "lblDeny")).innerHTML = "This will send claim # " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + " to the AR queue.";
                    }
                    return false;
                }

                function BindDeny(selIndex) {
                    var rgClaims = $find("<%= rgClaims.ClientID %>").get_masterTableView();
                    document.getElementById("<%= rbNotWriteOff.ClientID %>").checked = false;
                    document.getElementById("<%= rbWriteOff.ClientID %>").checked = false;
                    $find("<%= rtbReason.ClientID %>").set_value("");
                    document.getElementById("<%= lblDeny.ClientID %>").innerHTML = "";
                    $find("<%= rwDeny.ClientID %>").set_title("Deny - Claim# : " + rgClaims.get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + ", Name - " + rgClaims.get_selectedItems()[0].getDataKeyValue("PatientName") + " ( " + rgClaims.get_selectedItems()[0].getDataKeyValue("GrpName") + " )");
                    $find("<%= rwDeny.ClientID %>").show();
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                }

                function imgBtnCancelDeny_OnClientClicked(sender, args) {
                    $find("<%= rwDeny.ClientID %>").close();
                }

                function btnOK_OnClientClicking(sender, args) {
                    if ($find("<%= rtbReason.ClientID %>").get_value() == "") {
                        alert("Please enter Reason.");
                        args.set_cancel(true);
                        return false;
                    }
                    if ((!document.getElementById(sender.get_id().replace("btnOK", "rbNotWriteOff")).checked) && (!document.getElementById(sender.get_id().replace("btnOK", "rbWriteOff")).checked)) {
                        alert("Please select Writeoff / Do Not Writeoff")
                        args.set_cancel(true);
                        return false;
                    }
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    var writeOff;
                    if (document.getElementById(sender.get_id().replace("btnOK", "rbNotWriteOff")).checked)
                        writeOff = "N";
                    else
                        writeOff = "Y";

                    PageMethods.DenyClaim($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID"), $find("<%= rtbReason.ClientID %>").get_value(),
                        writeOff, function DenyClaimSucces(result) {
                            if (result == "SUCCESS") {
                                $find("<%= rwDeny.ClientID %>").close();
                                IsGetClaimsCalled = true;
                                GetClaims();
                            }
                            else {
                                $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                                alert(result.split("|")[1]);
                            }
                        },
                        function DenyClaimFailure(result) {
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                            alert(result.get_message());
                        });
                }

                //------------------------------------------- Deny - End  ------------------------------------------------------------------------------------------------

                function imgBtnInsurance_OnClientClick(AmdClmHdrID, selectIndex) {
                    var rgClaims = $find("<%= rgClaims.ClientID %>").get_masterTableView();
                    var rwInsurance = $find("<%= rwInsurance.ClientID%>");
                    if (selectIndex != rgClaims.get_selectedItems()[0].get_itemIndexHierarchical()) {
                        $find("<%= rgClaims.ClientID %>").clearSelectedItems();
                        rgClaims.get_dataItems()[selectIndex].set_selected(true);
                    }
                    selButton = "INSURANCE";
                    if (sortExpressionsAsSQL == "" || sortExpressionsAsSQL == undefined) {
                        sortExpressionsAsSQL = rgClaims.get_sortExpressions().toString();
                    }

                    currSortExpr = rgClaims.get_sortExpressions().toString();
                    currFilterExpr = rgClaims.get_filterExpressions().toList();
                    currSelIndex = selectIndex;
                    windowTitle = "Student Insurance - " + "Claim# : " + rgClaims.get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + " / DOS : " + rgClaims.get_selectedItems()[0].getDataKeyValue("DOS") + " / Name : " + rgClaims.get_selectedItems()[0].getDataKeyValue("PatientName") + "( " + rgClaims.get_selectedItems()[0].getDataKeyValue("GrpName") + " )";
                    document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfStudentid").value = rgClaims.get_selectedItems()[0].getDataKeyValue("StuID");
                    document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfSelectedGrpID").value = rgClaims.get_selectedItems()[0].getDataKeyValue("GrpID");
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value == "View") {
                        document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfAddInsurance").value = "No";
                    }
                    else {
                        document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfAddInsurance").value = "Yes";
                    }
                    rwInsurance.set_width(browserWinWidth - 95);
                    rwInsurance.set_height(browserWinHeight - 60);
                    rwInsurance.set_title("Student Insurance - " + "Claim# : " + rgClaims.get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + " / DOS : " + rgClaims.get_selectedItems()[0].getDataKeyValue("DOS") + " / Name : " + rgClaims.get_selectedItems()[0].getDataKeyValue("PatientName") + "( " + rgClaims.get_selectedItems()[0].getDataKeyValue("GrpName") + " )");
                    rwInsurance.show();
                    document.getElementById("<%= btnForPostBack.ClientID %>").click();
                    return false;
                }

                function rgClaims_OnRowDataBound(sender, args) {
                    var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                    var cells = Row.get_element().cells;

                    for (var item = 0; item < cells.length; item++) {
                        cells[item].style.verticalAlign = "top";
                    }

                    if (sender.get_masterTableView().getCellByColumnUniqueName(Row, "EditCommandColumn") != null) {
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "EditCommandColumn").style.textAlign = "center";
                    }
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "AmdClmHdrID").style.textAlign = "right";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "TotalCharge").style.textAlign = "right";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "DOS").style.textAlign = "center";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "EDILastSentDate").style.textAlign = "center";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "EDIFirstSentDate").style.textAlign = "center";

                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "CorrectedFlag").style.textAlign = "center";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "manual_entry").style.textAlign = "center";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "nutrition_claim_flag").style.textAlign = "center";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "creationDate").style.textAlign = "center";

                    var EdiHistoryCell = sender.get_masterTableView().getCellByColumnUniqueName(Row, "EDIHistory");
                    if (args.get_dataItem()["EDIErrorCount"] == "0") {
                        EdiHistoryCell.innerHTML = "";
                        EdiHistoryCell.onclick = "";
                    }
                    else {
                        EdiHistoryCell.onclick = function () { imgbtnHistories_OnClientClick(args.get_dataItem()['AmdClmHdrID'], args.get_item().get_itemIndexHierarchical()) };
                    }

                    var StatusCell = sender.get_masterTableView().getCellByColumnUniqueName(Row, "Status");
                    if (args.get_dataItem()["Status"] != "ERROR") {
                        StatusCell.innerHTML = args.get_dataItem()["Status"];
                        StatusCell.onclick = "";
                    }
                    else {
                        StatusCell.onclick = function () { GetErrorWindow(args.get_dataItem()['AmdClmHdrID'], args.get_item().get_itemIndexHierarchical()) };
                    }

                    if (args.get_dataItem()["Status"] == "RESUBMIT") {
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "Deny").onclick = function () { imgbtnDeny_OnClientClick(args.get_dataItem()['AmdClmHdrID'], args.get_item().get_itemIndexHierarchical()) };
                    }
                    else {
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "Deny").innerHTML = "";
                    }

                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "ReceiptHistory").onclick = function () { imgReceiptHist_OnClientClick(args.get_dataItem()['AmdClmHdrID'], args.get_item().get_itemIndexHierarchical()) };
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "NotesHistory").onclick = function () { imgUtabHist_OnClientClick(args.get_dataItem()['AmdClmHdrID'], args.get_item().get_itemIndexHierarchical()) };
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "ARHistory").onclick = function () { imgARHistory_OnClientClick(args.get_dataItem()['AmdClmHdrID'], args.get_item().get_itemIndexHierarchical()) };
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "PatientName").getElementsByTagName("a")[0].onclick = function () { lnkPatientName_OnClientClick(args.get_dataItem()['AmdClmHdrID'], args.get_item().get_itemIndexHierarchical()) };

                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "InsuranceIcon").onclick = function () { imgBtnInsurance_OnClientClick(args.get_dataItem()['AmdClmHdrID'], args.get_item().get_itemIndexHierarchical()) };

                    var CarrierNameCell = sender.get_masterTableView().getCellByColumnUniqueName(Row, "CarrierName");
                    if (args.get_dataItem()["CarrierName"] == null) {
                        CarrierNameCell.innerHTML = "";
                        CarrierNameCell.onclick = "";
                    }
                    else {
                        CarrierNameCell.getElementsByTagName("a")[0].onclick = function () { lnkICarrierName_OnClientClick(args.get_dataItem()['AmdClmHdrID'], args.get_item().get_itemIndexHierarchical()) };
                    }

                    if (sender.get_masterTableView().getCellByColumnUniqueName(Row, "CorrectedIcon") != null) {
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "CorrectedIcon").onclick = function () { imgbtnCorrected_OnClientClick(args.get_dataItem()['AmdClmHdrID'], args.get_item().get_itemIndexHierarchical()) };
                    }

                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "CorrectedFlag").getElementsByTagName("input")[0].checked = args.get_dataItem()['CorrectedFlag'];

                    if (sender.get_masterTableView().getCellByColumnUniqueName(Row, "Cancel") != null) {
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "Cancel").onclick = function () { imgbtnCancel_OnClientClick(args.get_dataItem()['AmdClmHdrID'], args.get_item().get_itemIndexHierarchical()) };
                    }
                    var ipmanualEntry = args.get_item().findElement("ipmanualEntry");
                    if (ipmanualEntry != null) {
                        if (args.get_dataItem()["manual_entry"] == "Y")
                            sender.get_masterTableView().getCellByColumnUniqueName(Row, "manual_entry").getElementsByTagName("input")[0].checked = true;
                        else
                            sender.get_masterTableView().getCellByColumnUniqueName(Row, "manual_entry").getElementsByTagName("input")[0].checked = false;
                    }

                    var ipnutritionclaim = args.get_item().findElement("ipnutritionclaim");
                    if (ipnutritionclaim != null) {
                        if (args.get_dataItem()["nutrition_claim_flag"] == "Y")
                            sender.get_masterTableView().getCellByColumnUniqueName(Row, "nutrition_claim_flag").getElementsByTagName("input")[0].checked = true;
                        else
                            sender.get_masterTableView().getCellByColumnUniqueName(Row, "nutrition_claim_flag").getElementsByTagName("input")[0].checked = false;
                    }

                    var InjuryDetailsCell = sender.get_masterTableView().getCellByColumnUniqueName(Row, "InjuryDetails");
                    if (args.get_item().getDataKeyValue("AMDTrmtHdrID") == null) {
                        InjuryDetailsCell.innerHTML = "";
                        InjuryDetailsCell.onclick = "";
                    }
                    else {
                        InjuryDetailsCell.onclick = function () { imgInjuryDetails_OnClientClick(args.get_dataItem()['AmdClmHdrID'], args.get_dataItem()['DOS'], args.get_item().get_itemIndexHierarchical()) };
                    }
                    var PreAuthHistoryCell = sender.get_masterTableView().getCellByColumnUniqueName(Row, "PreAuthHistory");
                    if (args.get_item().getDataKeyValue("AMDTrmtHdrID") == null) {
                        PreAuthHistoryCell.innerHTML = "";
                        PreAuthHistoryCell.onclick = "";
                    }
                    else {
                        PreAuthHistoryCell.onclick = function () { imgPreAuthHistory_OnClientClick(args.get_dataItem()['AmdClmHdrID'], args.get_item().get_itemIndexHierarchical()) };
                    }
                }

                function rgAMDProcCodes_OnRowDataBound(sender, args) {
                    args.get_item().get_cell("PrcCode").innerHTML = args.get_dataItem()["PrcCode"].split("|")[0];
                    args.get_item().get_cell("PrcCode").title = args.get_dataItem()["PrcCode"].split("|")[1];
                    var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "Units").style.textAlign = "right";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "AmountCharged").style.textAlign = "right";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "DXSequence").style.textAlign = "right";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "ExcludeFlag").style.textAlign = "center";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "Allocation").onclick = function () { imgAllocation_OnClientClick('', args.get_item().get_itemIndex()); };
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "creationDate").style.textAlign = "center";
                }

                function ClearBatchEditingChanges(sender) {
                    $find("<%= rlbAmdProcCodes.ClientID %>").get_items().clear();
                    ProcXML = "";
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                    sender.repaint();
                    return false;
                }

                function imgRefresh_OnClientClick(sender) {
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                        var rgAMDProcCodesGrid = $find("<%= rgAMDProcCodes.ClientID %>");
                        var rgAMDProcCodesGridHasChanges = rgAMDProcCodesGrid.get_batchEditingManager().hasChanges(rgAMDProcCodesGrid.get_masterTableView());
                        if (rgAMDProcCodesGridHasChanges == true)
                            ClearBatchEditingChanges($find("<%= rgAMDProcCodes.ClientID %>"));
                        DeleteNegativeIndexItem($find("<%= rgAMDProcCodes.ClientID %>"));
                        PageMethods.GetProcCodes($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID"),
                            function GetProcCodesSuccess(result) {
                                if (result.length > 0) {
                                    if (result[0].ErrMsg == "SUCCESS") {
                                        $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().set_dataSource(result);
                                        $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().dataBind();
                                    }
                                    else {
                                        alert(result[0].ErrMsg);
                                        $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().set_dataSource(new Array());
                                        $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().dataBind();
                                    }
                                }
                                else {
                                    $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().set_dataSource(new Array());
                                    $find("<%= rgAMDProcCodes.ClientID %>").get_masterTableView().dataBind();
                                }
                                rgClaims_OnGridCreated($find("<%= rgAMDProcCodes.ClientID %>"), '');
                                $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                            }, function GetProcCodesFailure(result) {
                                $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                                alert(result.get_message());
                            });
                    }
                    return false;
                }

                function ibProcCancelChanges_OnClientClick(sender) {
                    var rgAMDProcCodesGrid = $find("<%= rgAMDProcCodes.ClientID %>");
                    var rgAMDProcCodesGridHasChanges = rgAMDProcCodesGrid.get_batchEditingManager().hasChanges(rgAMDProcCodesGrid.get_masterTableView());
                    if (rgAMDProcCodesGridHasChanges == true) {
                        if (confirm("There are unsaved changes. Are you sure you want to continue?") == false)
                            return false;
                    }
                    else {
                        $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                        alert("No changes has been made");
                        return false;
                    }
                    if (rgAMDProcCodesGridHasChanges == true)
                        ProcXML = "";
                    ClearBatchEditingChanges($find("<%= rgAMDProcCodes.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgAMDProcCodes.ClientID %>"));
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    IsGetClaimsCalled = false;
                    GetClaims();
                    return false;
                }

                function ibProcSaveChanges_Click(sender) {
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        if ($find("<%= rgAMDProcCodes.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                            return false;
                        }
                        $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                        ProcXML = "";
                        var result;
                        var rgAMDProcCodesGrid = $find("<%= rgAMDProcCodes.ClientID %>");
                        var rgAMDProcCodesGridHasChanges = rgAMDProcCodesGrid.get_batchEditingManager().hasChanges(rgAMDProcCodesGrid.get_masterTableView());
                        if (rgAMDProcCodesGridHasChanges == true) {
                            result = FormAmdProcCodesXML();
                            if (result == false) {
                                return false;
                            }
                            PageMethods.saveProcCodes("<PmVisitProcCodes>" + ProcXML + "</PmVisitProcCodes>", saveProcCodesSuccess, saveProcCodesFailure);
                        }
                        else {
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                            alert("No changes to save");
                            return false;
                        }
                    }
                    else {
                        alert("Please, select one claim.");
                    }
                    return false;
                }

                function saveProcCodesSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        BindDxCodeProcCode();
                    }
                    else {
                        alert(result.split("|")[1]);
                        $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                        return false;
                    }
                    rgClaims_OnGridCreated($find("<%= rgAMDProcCodes.ClientID %>"), '');
                }

                function saveProcCodesFailure(result) {
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                    alert(result.get_message());
                }

                function FormAmdProcCodesXML() {
                    var rlbAmdProcCodes = $find("<%= rlbAmdProcCodes.ClientID %>");
                    var listBoxItemCount = rlbAmdProcCodes.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        var item = rlbAmdProcCodes.getItem(listItemIndex);
                        AppendPlanPartXml(item.get_value(), item.get_text().split("|")[1], item.get_text().split("|")[2], item.get_text().split("|")[3], item.get_text().split("|")[4], item.get_text().split("|")[5], item.get_text().split("|")[6], item.get_text().split("|")[7].replace(/,/g, '').replace(/\$/g, ''));
                    }
                }

                function AppendPlanPartXml(PMVisitPID, ModC, ModC2, ModC3, ModC4, ExFlag, Units, AmountCharged) {
                    ProcXML = ProcXML + "<PmVisitProcCode><PmVisitProcId>" + PMVisitPID + "</PmVisitProcId>";
                    ProcXML = ProcXML + "<ModCode>" + ModC + "</ModCode>";
                    ProcXML = ProcXML + "<ModCode2>" + ModC2 + "</ModCode2>";
                    ProcXML = ProcXML + "<ModCode3>" + ModC3 + "</ModCode3>";
                    ProcXML = ProcXML + "<ModCode4>" + ModC4 + "</ModCode4>";
                    ProcXML = ProcXML + "<ExcludeFlag>" + ExFlag + "</ExcludeFlag>";
                    ProcXML = ProcXML + "<Units>" + Units + "</Units>";
                    ProcXML = ProcXML + "<AmountCharged>" + AmountCharged + "</AmountCharged></PmVisitProcCode>";
                }

                function DeleteNegativeIndexItem(sender) {
                    var masterTableView = sender.get_masterTableView();
                    var itemCount = masterTableView.get_dataItems().length;
                    if (itemCount > 0) {
                        for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                            if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                            }
                            else
                                break;
                        }
                    }
                }

                function rgAMDProcCodes_OnRowSelected(sender, args) {
                    currAmdPrcIndex = args.get_item().get_itemIndex();
                }

                var currAmdPrcIndex = 0;
                function rgAMDProcCodes_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "ModCode" || args.get_columnUniqueName() == "ModCode2" || args.get_columnUniqueName() == "ModCode3" || args.get_columnUniqueName() == "ModCode4" || args.get_columnUniqueName() == "ExcludeFlag" || args.get_columnUniqueName() == "Units" || args.get_columnUniqueName() == "AmountCharged") {
                            var dataItem = sender.get_masterTableView().get_dataItems()[currAmdPrcIndex];
                            var PMVisitProcID = dataItem.getDataKeyValue("PMVisitProcID");
                            var old_ModCode = dataItem.getDataKeyValue("ModCode");
                            var old_ModCode2 = dataItem.getDataKeyValue("ModCode2");
                            var old_ModCode3 = dataItem.getDataKeyValue("ModCode3");
                            var old_ModCode4 = dataItem.getDataKeyValue("ModCode4");
                            var old_ExcludeFlag = dataItem.getDataKeyValue("ExcludeFlag");
                            var old_Units = dataItem.getDataKeyValue("Units");
                            var old_AmountCharged = dataItem.getDataKeyValue("AmountCharged");

                            if (args.get_columnUniqueName() == "ModCode") {
                                var ModCode = args.get_editorValue();
                                var ModCode2 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode2"));
                                var ModCode3 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode3"));
                                var ModCode4 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode4"));
                                var ExcludeFlag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ExcludeFlag"));
                                var Units = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "Units"));
                                var AmountCharged = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "AmountCharged"));
                            }
                            if (args.get_columnUniqueName() == "ModCode2") {
                                var ModCode = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode"));
                                var ModCode2 = args.get_editorValue();
                                var ModCode3 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode3"));
                                var ModCode4 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode4"));
                                var ExcludeFlag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ExcludeFlag"));
                                var Units = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "Units"));
                                var AmountCharged = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "AmountCharged"));
                            }

                            if (args.get_columnUniqueName() == "ModCode3") {
                                var ModCode = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode"));
                                var ModCode2 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode2"));
                                var ModCode3 = args.get_editorValue();
                                var ModCode4 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode4"));
                                var ExcludeFlag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ExcludeFlag"));
                                var Units = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "Units"));
                                var AmountCharged = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "AmountCharged"));
                            }
                            if (args.get_columnUniqueName() == "ModCode4") {
                                var ModCode = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode"));
                                var ModCode2 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode2"));
                                var ModCode3 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode3"));
                                var ModCode4 = args.get_editorValue();
                                var ExcludeFlag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ExcludeFlag"));
                                var Units = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "Units"));
                                var AmountCharged = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "AmountCharged"));
                            }
                            if (args.get_columnUniqueName() == "ExcludeFlag") {
                                var ModCode = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode"));
                                var ModCode2 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode2"));
                                var ModCode3 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode3"));
                                var ModCode4 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode4"));
                                var ExcludeFlag = args.get_editorValue();
                                var Units = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "Units"));
                                var AmountCharged = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "AmountCharged"));
                            }

                            if (args.get_columnUniqueName() == "Units") {
                                var ModCode = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode"));
                                var ModCode2 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode2"));
                                var ModCode3 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode3"));
                                var ModCode4 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode4"));
                                var ExcludeFlag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ExcludeFlag"));
                                var Units = args.get_editorValue();
                                var AmountCharged = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "AmountCharged"));
                            }

                            if (args.get_columnUniqueName() == "AmountCharged") {
                                var ModCode = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode"));
                                var ModCode2 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode2"));
                                var ModCode3 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode3"));
                                var ModCode4 = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ModCode4"));
                                var ExcludeFlag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "ExcludeFlag"));
                                var Units = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[currAmdPrcIndex], "Units"));
                                var AmountCharged = args.get_editorValue();
                            }

                            if (ExcludeFlag == true) {
                                ExcludeFlag = "Y";
                            }
                            else {
                                ExcludeFlag = "N";
                            }

                            var rlbAmdProcCodes = $find("<%= rlbAmdProcCodes.ClientID %>");
                            var matchItem = rlbAmdProcCodes.findItemByValue(PMVisitProcID);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(PMVisitProcID + "|" + ModCode + "|" + ModCode2 + "|" + ModCode3 + "|" + ModCode4 + "|" + ExcludeFlag + "|" + Units + "|" + AmountCharged);
                                item.set_value(PMVisitProcID);
                                rlbAmdProcCodes.trackChanges();
                                rlbAmdProcCodes.get_items().add(item);
                                rlbAmdProcCodes.commitChanges();
                            }
                            else {
                                if (ModCode != old_ModCode || ModCode2 != old_ModCode2 || ModCode3 != old_ModCode3 || ModCode4 != old_ModCode4 || ExcludeFlag != old_ExcludeFlag || Units != old_Units || AmountCharged != old_AmountCharged) {
                                    matchItem.set_text(PMVisitProcID + "|" + ModCode + "|" + ModCode2 + "|" + ModCode3 + "|" + ModCode4 + "|" + ExcludeFlag + "|" + Units + "|" + AmountCharged);
                                }
                                else {
                                    rlbAmdProcCodes.trackChanges();
                                    rlbAmdProcCodes.get_items().remove(matchItem);
                                    rlbAmdProcCodes.commitChanges();
                                }
                            }

                        }
                    }
                }

                function rgAMDProcCodes_OnBatchEditOpening(sender, args) {
                    if (args.get_row().id.split("__")[1] >= 0) {
                        if ($find("<%= rgAMDProcCodes.ClientID%>").get_masterTableView().get_dataItems()[0].getDataKeyValue("ClaimSource") != "ADS") {
                            if (args.get_columnUniqueName() == "Units") {
                                args.set_cancel(true);
                            }
                            if (args.get_columnUniqueName() == "AmountCharged") {
                                args.set_cancel(true);
                            }
                        }
                    }
                }

                function lnkGetRecord_OnClientClick(sender) {
                    var rgClaims = $find("<%= rgClaims.ClientID %>");
                    var FilterRow = $telerik.$(rgClaims.get_element()).find(".rgFilterRow");
                    var GrpNum = $telerik.findElement(FilterRow[0], "GrpNum");
                    var ClaimSource = $telerik.findElement(FilterRow[0], "ClaimSource");
                    var AmdClmHdrID = $telerik.findElement(FilterRow[0], "AmdClmHdrID");
                    var PatientName = $telerik.findElement(FilterRow[0], "PatientName");
                    var DOS = $telerik.findElement(FilterRow[0], "DOS");
                    var TotalCharge = $telerik.findElement(FilterRow[0], "TotalCharge");
                    var Status = $telerik.findElement(FilterRow[0], "Status");
                    var BillingStatus = $telerik.findElement(FilterRow[0], "BillingStatus");
                    var OrgName = $telerik.findElement(FilterRow[0], "OrgName");
                    var ProvName = $telerik.findElement(FilterRow[0], "ProvName");
                    var creationDate = $telerik.findElement(FilterRow[0], "creationDate");
                    var EDIFirstSentDate = $telerik.findElement(FilterRow[0], "EDIFirstSentDate");
                    var EDILastSentDate = $telerik.findElement(FilterRow[0], "EDILastSentDate");
                    var CarrierName = $telerik.findElement(FilterRow[0], "CarrierName");
                    var ClmPayerCtrlNum = $telerik.findElement(FilterRow[0], "ClmPayerCtrlNum");
                    var CorrectedFlag = $telerik.findElement(FilterRow[0], "CorrectedFlag");
                    var CorrectedNote = $telerik.findElement(FilterRow[0], "CorrectedNote");
                    var athTrainer = $telerik.findElement(FilterRow[0], "athTrainer");
                    var cat_desc = $telerik.findElement(FilterRow[0], "cat_desc");
                    var Category_Age = $telerik.findElement(FilterRow[0], "Category_Age");
                    var ar_owner = $telerik.findElement(FilterRow[0], "ar_owner");
                    var manual_entry = $telerik.findControl(FilterRow[0], "rcbmanualEntry");
                    var rend_prov_taxonomy = $telerik.findElement(FilterRow[0], "rend_prov_taxonomy");
                    var nutrition_claim_flag = $telerik.findControl(FilterRow[0], "rcbnutritionclaim");                     
                    //-- Ensure that some criteria was entered
                    if (GrpNum.value == "" && ClaimSource.value == "" && AmdClmHdrID.value == "" && PatientName.value == "" && DOS.value == "" && TotalCharge.value == "" && Status.value == "" && BillingStatus.value == "" && OrgName.value == "" && ProvName.value == "" && creationDate.value == "" && EDIFirstSentDate.value == "" && EDILastSentDate.value == "" && CarrierName.value == "" && ClmPayerCtrlNum.value == "" && CorrectedFlag.value == "" && CorrectedNote.value == "" && athTrainer.Value == "" && cat_desc.value == "" && Category_Age.value == "" && manual_entry.get_value() == "" && ar_owner.value == "" && rend_prov_taxonomy.value == "" && nutrition_claim_flag.get_value() == "") {
                        alert("Please enter some criteria");
                    }
                    else {
                        IsGetClaimsCalled = false;
                        GetClaims();
                    }
                    return false;
                }

                function getFilterExpression() {
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    var FilterExpressionQuery = "";
                    var l_filterExpression = "";
                    var rgClaims = $find("<%= rgClaims.ClientID %>");
                    var FilterRow = $telerik.$(rgClaims.get_element()).find(".rgFilterRow");

                    var GrpNum = $telerik.findElement(FilterRow[0], "GrpNum");
                    var ClaimSource = $telerik.findControl(FilterRow[0], "rcbFClaimSource");
                    var AmdClmHdrID = $telerik.findElement(FilterRow[0], "AmdClmHdrID");
                    var PatientName = $telerik.findElement(FilterRow[0], "PatientName");
                    var DOS = $telerik.findElement(FilterRow[0], "DOS");
                    var TotalCharge = $telerik.findElement(FilterRow[0], "TotalCharge");
                    var Status = $telerik.findControl(FilterRow[0], "rcbFStatus");
                    var BillingStatus = $telerik.findControl(FilterRow[0], "rcbBillStatus");
                    var OrgName = $telerik.findElement(FilterRow[0], "OrgName");
                    var ProvName = $telerik.findElement(FilterRow[0], "ProvName");
                    var athTrainer = $telerik.findElement(FilterRow[0], "athTrainer");
                    var creationDate = $telerik.findElement(FilterRow[0], "creationDate");
                    var EDIFirstSentDate = $telerik.findElement(FilterRow[0], "EDIFirstSentDate");
                    var EDILastSentDate = $telerik.findElement(FilterRow[0], "EDILastSentDate");
                    var CarrierName = $telerik.findElement(FilterRow[0], "CarrierName");
                    var ClmPayerCtrlNum = $telerik.findElement(FilterRow[0], "ClmPayerCtrlNum");
                    var CorrectedFlag = $telerik.findControl(FilterRow[0], "rcbCorrected");
                    var CorrectedNote = $telerik.findElement(FilterRow[0], "CorrectedNote");
                    var cat_desc = $telerik.findElement(FilterRow[0], "cat_desc");
                    var Category_Age = $telerik.findElement(FilterRow[0], "Category_Age");
                    var ar_owner = $telerik.findElement(FilterRow[0], "ar_owner");
                    var manual_entry = $telerik.findControl(FilterRow[0], "rcbmanualEntry");
                    var rend_prov_taxonomy = $telerik.findElement(FilterRow[0], "rend_prov_taxonomy");
                    var nutrition_claim_flag = $telerik.findControl(FilterRow[0], "rcbnutritionclaim");
                    var Cov_Clm_Bch_Id = $telerik.findElement(FilterRow[0], "Cov_Clm_Bch_Id");

                    if (CarrierName.value != "") {
                        FilterExpressionQuery = getFilterQuery("CarrierName", CarrierName.value, rgClaims.get_masterTableView().getColumnByUniqueName("CarrierName").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("CarrierName").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("CarrierName").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("CarrierName", '', rgClaims.get_masterTableView().getColumnByUniqueName("CarrierName").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (ClmPayerCtrlNum.value != "") {
                        FilterExpressionQuery = getFilterQuery("ClmPayerCtrlNum", ClmPayerCtrlNum.value, rgClaims.get_masterTableView().getColumnByUniqueName("ClmPayerCtrlNum").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("ClmPayerCtrlNum").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("ClmPayerCtrlNum").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("ClmPayerCtrlNum", '', rgClaims.get_masterTableView().getColumnByUniqueName("ClmPayerCtrlNum").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (CorrectedFlag != null) {
                        if (CorrectedFlag.get_value() != "All") {
                            FilterExpressionQuery = getFilterQuery("CorrectedFlag", CorrectedFlag.get_value(), rgClaims.get_masterTableView().getColumnByUniqueName("CorrectedFlag").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                    }

                    if (manual_entry != null) {
                        if (manual_entry.get_value() != "All") {
                            FilterExpressionQuery = getFilterQuery("manual_entry", manual_entry.get_value(), rgClaims.get_masterTableView().getColumnByUniqueName("manual_entry").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                    }

                    if (nutrition_claim_flag != null) {
                        if (nutrition_claim_flag.get_value() != "All") {
                            FilterExpressionQuery = getFilterQuery("nutrition_claim_flag", nutrition_claim_flag.get_value(), rgClaims.get_masterTableView().getColumnByUniqueName("nutrition_claim_flag").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                    }

                    if (CorrectedNote.value != "") {
                        FilterExpressionQuery = getFilterQuery("CorrectedNote", CorrectedNote.value, rgClaims.get_masterTableView().getColumnByUniqueName("CorrectedNote").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("CorrectedNote").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("CorrectedNote").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("CorrectedNote", '', rgClaims.get_masterTableView().getColumnByUniqueName("CorrectedNote").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (EDILastSentDate.value != "") {
                        if (EDILastSentDate.value.trim().indexOf(" ") != -1 && (rgClaims.get_masterTableView().getColumnByUniqueName("EDILastSentDate").get_filterFunction() == "Between" || rgClaims.get_masterTableView().getColumnByUniqueName("EDILastSentDate").get_filterFunction() == "NotBetween")) {
                            var ediLastSentDate = EDILastSentDate.value.trim().split(" ");
                            FilterExpressionQuery = getFilterQuery("EDILastSentDate", new Date(ediLastSentDate[0]).format("dd-MMM-yy") + " " + new Date(ediLastSentDate[1]).format("dd-MMM-yy"), rgClaims.get_masterTableView().getColumnByUniqueName("EDILastSentDate").get_filterFunction());
                        }
                        else {
                            FilterExpressionQuery = getFilterQuery("EDILastSentDate", new Date(EDILastSentDate.value).format("dd-MMM-yy"), rgClaims.get_masterTableView().getColumnByUniqueName("EDILastSentDate").get_filterFunction());
                        }
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("EDILastSentDate").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("EDILastSentDate").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("EDILastSentDate", '', rgClaims.get_masterTableView().getColumnByUniqueName("EDILastSentDate").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (creationDate.value != "") {
                        if (creationDate.value.trim().indexOf(" ") != -1 && (rgClaims.get_masterTableView().getColumnByUniqueName("creationDate").get_filterFunction() == "Between" || rgClaims.get_masterTableView().getColumnByUniqueName("creationDate").get_filterFunction() == "NotBetween")) {
                            var CreationDate = creationDate.value.trim().split(" ");
                            FilterExpressionQuery = getFilterQuery("creationDate", new Date(CreationDate[0]).format("dd-MMM-yy") + " " + new Date(CreationDate[1]).format("dd-MMM-yy"), rgClaims.get_masterTableView().getColumnByUniqueName("creationDate").get_filterFunction());
                        }
                        else {
                            FilterExpressionQuery = getFilterQuery("creationDate", new Date(creationDate.value).format("dd-MMM-yy"), rgClaims.get_masterTableView().getColumnByUniqueName("creationDate").get_filterFunction());
                        }
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("creationDate").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("creationDate").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("creationDate", '', rgClaims.get_masterTableView().getColumnByUniqueName("creationDate").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (EDIFirstSentDate.value != "") {
                        if (EDIFirstSentDate.value.trim().indexOf(" ") != -1 && (rgClaims.get_masterTableView().getColumnByUniqueName("EDIFirstSentDate").get_filterFunction() == "Between" || rgClaims.get_masterTableView().getColumnByUniqueName("EDIFirstSentDate").get_filterFunction() == "NotBetween")) {
                            var ediFirstSentDate = EDIFirstSentDate.value.trim().split(" ");
                            FilterExpressionQuery = getFilterQuery("EDIFirstSentDate", new Date(ediFirstSentDate[0]).format("dd-MMM-yy") + " " + new Date(ediFirstSentDate[1]).format("dd-MMM-yy"), rgClaims.get_masterTableView().getColumnByUniqueName("EDIFirstSentDate").get_filterFunction());
                        }
                        else {
                            FilterExpressionQuery = getFilterQuery("EDIFirstSentDate", new Date(EDIFirstSentDate.value).format("dd-MMM-yy"), rgClaims.get_masterTableView().getColumnByUniqueName("EDIFirstSentDate").get_filterFunction());
                        }
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("EDIFirstSentDate").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("EDIFirstSentDate").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("EDIFirstSentDate", '', rgClaims.get_masterTableView().getColumnByUniqueName("EDIFirstSentDate").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (DOS.value != "") {
                        if (DOS.value.trim().indexOf(" ") != -1 && (rgClaims.get_masterTableView().getColumnByUniqueName("DOS").get_filterFunction() == "Between" || rgClaims.get_masterTableView().getColumnByUniqueName("DOS").get_filterFunction() == "NotBetween")) {
                            var dos = DOS.value.trim().split(" ");
                            FilterExpressionQuery = getFilterQuery("DOS", new Date(dos[0]).format("dd-MMM-yy") + " " + new Date(dos[1]).format("dd-MMM-yy"), rgClaims.get_masterTableView().getColumnByUniqueName("DOS").get_filterFunction());
                        }
                        else {
                            if (DOS.value.indexOf("-") < 0) {
                                if (DOS.value.length >= 6) {
                                    DOS.value = DOS.value.substring(0, 2) + "-" + DOS.value.substring(2, 4) + "-" + DOS.value.substring(4);
                                }
                            }
                            FilterExpressionQuery = getFilterQuery("DOS", new Date(DOS.value).format("dd-MMM-yy"), rgClaims.get_masterTableView().getColumnByUniqueName("DOS").get_filterFunction());
                        }
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("DOS").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("DOS").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("DOS", '', rgClaims.get_masterTableView().getColumnByUniqueName("DOS").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (athTrainer.value != "") {
                        FilterExpressionQuery = getFilterQuery("athTrainer", athTrainer.value, rgClaims.get_masterTableView().getColumnByUniqueName("athTrainer").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("athTrainer").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("athTrainer").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("athTrainer", '', rgClaims.get_masterTableView().getColumnByUniqueName("athTrainer").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (ProvName.value != "") {
                        FilterExpressionQuery = getFilterQuery("ProvName", ProvName.value, rgClaims.get_masterTableView().getColumnByUniqueName("ProvName").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("ProvName").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("ProvName").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("ProvName", '', rgClaims.get_masterTableView().getColumnByUniqueName("ProvName").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (OrgName.value != "") {
                        FilterExpressionQuery = getFilterQuery("OrgName", OrgName.value, rgClaims.get_masterTableView().getColumnByUniqueName("OrgName").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("OrgName").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("OrgName").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("OrgName", '', rgClaims.get_masterTableView().getColumnByUniqueName("OrgName").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (BillingStatus != null) {
                        if (BillingStatus.get_value() != "All") {
                            FilterExpressionQuery = getFilterQuery("BillingStatus", BillingStatus.get_value(), rgClaims.get_masterTableView().getColumnByUniqueName("BillingStatus").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                    }

                    if (Status.get_value() != "All") {
                        FilterExpressionQuery = getFilterQuery("Status", Status.get_value(), rgClaims.get_masterTableView().getColumnByUniqueName("Status").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (TotalCharge.value != "") {
                        FilterExpressionQuery = getFilterQuery("TotalCharge", TotalCharge.value, rgClaims.get_masterTableView().getColumnByUniqueName("TotalCharge").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("TotalCharge").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("TotalCharge").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("TotalCharge", '', rgClaims.get_masterTableView().getColumnByUniqueName("TotalCharge").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (PatientName.value != "") {
                        FilterExpressionQuery = getFilterQuery("PatientName", PatientName.value, rgClaims.get_masterTableView().getColumnByUniqueName("PatientName").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("PatientName").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("PatientName").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("PatientName", '', rgClaims.get_masterTableView().getColumnByUniqueName("PatientName").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (AmdClmHdrID.value != "") {
                        FilterExpressionQuery = getFilterQuery("AmdClmHdrID", AmdClmHdrID.value, rgClaims.get_masterTableView().getColumnByUniqueName("AmdClmHdrID").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("AmdClmHdrID").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("AmdClmHdrID").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("AmdClmHdrID", '', rgClaims.get_masterTableView().getColumnByUniqueName("AmdClmHdrID").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (GrpNum.value != "") {
                        FilterExpressionQuery = getFilterQuery("GrpNum", GrpNum.value, rgClaims.get_masterTableView().getColumnByUniqueName("GrpNum").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("GrpNum").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("GrpNum").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("GrpNum", '', rgClaims.get_masterTableView().getColumnByUniqueName("GrpNum").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (ClaimSource.get_value() != "All") {
                        FilterExpressionQuery = getFilterQuery("ClaimSource", ClaimSource.get_value(), rgClaims.get_masterTableView().getColumnByUniqueName("ClaimSource").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (cat_desc.value != "") {
                        FilterExpressionQuery = getFilterQuery("cat_desc", cat_desc.value, rgClaims.get_masterTableView().getColumnByUniqueName("cat_desc").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("cat_desc").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("cat_desc").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("cat_desc", '', rgClaims.get_masterTableView().getColumnByUniqueName("cat_desc").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (Category_Age.value != "") {
                        FilterExpressionQuery = getFilterQuery("Category_Age", Category_Age.value, rgClaims.get_masterTableView().getColumnByUniqueName("Category_Age").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("Category_Age").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("Category_Age").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("Category_Age", '', rgClaims.get_masterTableView().getColumnByUniqueName("Category_Age").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (ar_owner.value != "") {
                        FilterExpressionQuery = getFilterQuery("ar_owner", ar_owner.value, rgClaims.get_masterTableView().getColumnByUniqueName("ar_owner").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("ar_owner").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("ar_owner").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("ar_owner", '', rgClaims.get_masterTableView().getColumnByUniqueName("ar_owner").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (rend_prov_taxonomy.value != "") {
                        FilterExpressionQuery = getFilterQuery("rend_prov_taxonomy", rend_prov_taxonomy.value, rgClaims.get_masterTableView().getColumnByUniqueName("rend_prov_taxonomy").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("rend_prov_taxonomy").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("rend_prov_taxonomy").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("rend_prov_taxonomy", '', rgClaims.get_masterTableView().getColumnByUniqueName("rend_prov_taxonomy").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }

                    }

                    if (Cov_Clm_Bch_Id.value != "") {
                        FilterExpressionQuery = getFilterQuery("Cov_Clm_Bch_Id", Cov_Clm_Bch_Id.value, rgClaims.get_masterTableView().getColumnByUniqueName("Cov_Clm_Bch_Id").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    else if (rgClaims.get_masterTableView().getColumnByUniqueName("Cov_Clm_Bch_Id").get_filterFunction() == "IsNull" || rgClaims.get_masterTableView().getColumnByUniqueName("Cov_Clm_Bch_Id").get_filterFunction() == "NotIsNull") {
                        FilterExpressionQuery = getFilterQuery("Cov_Clm_Bch_Id", '', rgClaims.get_masterTableView().getColumnByUniqueName("Cov_Clm_Bch_Id").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    return l_filterExpression;
                }

                function getFilterQuery(fieldName, FieldValue, filterFunction) {
                    var FilterExpressionVal = "";
                    var strExpression;
                    switch (filterFunction) {
                        case "NoFilter":
                            FilterExpressionVal = "1 = 1";
                            break;
                        case "Contains":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '%{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "DoesNotContain":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} NOT LIKE '%{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "StartsWith":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '{1}%' ", fieldName, FieldValue);
                                break;
                            }
                        case "EndsWith":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} LIKE '%{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "EqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "NotEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "GreaterThan":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} > '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "LessThan":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} < '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "GreaterThanOrEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} >= '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "LessThanOrEqualTo":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <= '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "Between":
                            if (FieldValue != "") {
                                strExpression = FieldValue.split(" ")
                                FilterExpressionVal = String.format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression[0], strExpression[1]);
                                break;
                            }
                        case "NotBetween":
                            if (FieldValue != "") {
                                strExpression = FieldValue.split(" ")
                                FilterExpressionVal = String.format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression[0], strExpression[1]);
                                break;
                            }
                        case "IsEmpty":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "NotIsEmpty":
                            if (FieldValue != "") {
                                FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                                break;
                            }
                        case "IsNull":
                            FilterExpressionVal = String.format(" {0} IS NULL ", fieldName);
                            break;
                        case "NotIsNull":
                            FilterExpressionVal = String.format(" NOT {0} IS NULL ", fieldName);
                            break;
                    }
                    return FilterExpressionVal;
                }

                function lnkClearRecord_OnClientClick() {
                    var rgClaims = $find("<%= rgClaims.ClientID %>");
                    var FilterRow = $telerik.$(rgClaims.get_element()).find(".rgFilterRow");

                    $telerik.findElement(FilterRow[0], "GrpNum").value = "";
                    $telerik.findElement(FilterRow[0], "AmdClmHdrID").value = "";
                    $telerik.findElement(FilterRow[0], "PatientName").value = "";
                    $telerik.findElement(FilterRow[0], "DOS").value = "";
                    $telerik.findElement(FilterRow[0], "TotalCharge").value = "";
                    $telerik.findElement(FilterRow[0], "OrgName").value = "";
                    $telerik.findElement(FilterRow[0], "ProvName").value = "";
                    $telerik.findElement(FilterRow[0], "athTrainer").value = "";
                    $telerik.findElement(FilterRow[0], "creationDate").value = "";
                    $telerik.findElement(FilterRow[0], "EDIFirstSentDate").value = "";
                    $telerik.findElement(FilterRow[0], "EDILastSentDate").value = "";
                    $telerik.findElement(FilterRow[0], "CarrierName").value = "";
                    $telerik.findElement(FilterRow[0], "ClmPayerCtrlNum").value = "";
                    $telerik.findElement(FilterRow[0], "CorrectedNote").value = "";
                    $telerik.findElement(FilterRow[0], "cat_desc").value = "";
                    $telerik.findElement(FilterRow[0], "Category_Age").value = "";
                    $telerik.findElement(FilterRow[0], "ar_owner").value = "";
                    $telerik.findElement(FilterRow[0], "rend_prov_taxonomy").value = "";

                    if ($telerik.findControl(FilterRow[0], "rcbFClaimSource") != "ALL") {
                        $telerik.findControl(FilterRow[0], "rcbFClaimSource").findItemByText("All").select();
                    }
                    if ($telerik.findControl(FilterRow[0], "rcbFStatus") != "ALL") {
                        $telerik.findControl(FilterRow[0], "rcbFStatus").findItemByText($find("<%= rcbErrorStatus.ClientID %>").get_value()).select();
                    }
                    if ($telerik.findControl(FilterRow[0], "rcbBillStatus") != "ALL") {
                        $telerik.findControl(FilterRow[0], "rcbBillStatus").findItemByText("All").select();
                    }
                    if ($telerik.findControl(FilterRow[0], "rcbCorrected") != "ALL") {
                        $telerik.findControl(FilterRow[0], "rcbCorrected").findItemByText("All").select();
                    }
                    if ($telerik.findControl(FilterRow[0], "rcbmanualEntry") != "ALL") {
                        $telerik.findControl(FilterRow[0], "rcbmanualEntry").findItemByText("All").select();
                    }
                    IsGetClaimsCalled = false;
                    GetClaims();
                    return false;
                }

                function tblCQuery_onkeydown(sender, e) {
                    if (e.keyCode == 119) {
                        IsGetClaimsCalled = false;
                        GetClaims();
                        return false;
                    }
                }

                //----------------------------------- rgErrorDesc - begin -----------------------------------
                function rgErrorsDesc_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        if (args.get_commandName() == "Sort") {
                            $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                            BindClaimErrorsDesc();
                        }
                    }
                }

                function rgErrorDesc_OnRowDataBound(sender, args) {
                    var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "ErrorDesc").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "ErrorText").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "Resolution").style.verticalAlign = "top";
                }

                function BindClaimErrorsDesc() {
                    var AmdClmHdrID = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID");
                    PageMethods.GetErrorDescription(AmdClmHdrID, $find("<%= rgErrorDesc.ClientID %>").get_masterTableView().get_sortExpressions().toString(), GetErrorDescSuccess, GetErrorDescFailure);
                    return false;
                }

                function GetErrorDescSuccess(result) {
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            $find("<%= rgErrorDesc.ClientID %>").get_masterTableView().set_dataSource(result)
                            $find("<%= rgErrorDesc.ClientID %>").get_masterTableView().dataBind();
                        }
                        else {
                            alert(result[0].ErrMsg);
                            $find("<%= rgErrorDesc.ClientID %>").get_masterTableView().set_dataSource(new Array());
                            $find("<%= rgErrorDesc.ClientID %>").get_masterTableView().dataBind();
                        }
                    }
                    else {
                        $find("<%= rgErrorDesc.ClientID %>").get_masterTableView().set_dataSource(new Array());
                        $find("<%= rgErrorDesc.ClientID %>").get_masterTableView().dataBind();
                    }
                    BindCcieditMade();
                    rgClaims_OnGridCreated($find("<%= rgErrorDesc.ClientID %>"), '');
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                    return false;
                }

                function GetErrorDescFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                }


                //------------------------------------ CCI Edit Made Begin   ---------------------------------------

                function rgCciEditMade_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        if (args.get_commandName() == "Sort") {
                            $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                            BindCcieditMade();
                        }
                    }
                }

                function rgCciEditMade_OnRowDataBound(sender, args) {
                    var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "edit_made").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "edit_reason").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(Row, "edit_date").style.verticalAlign = "top";
                }

                function BindCcieditMade() {
                    var AmdClmHdrID = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID");
                    PageMethods.GetCciEditMade(AmdClmHdrID, $find("<%= rgCciEditMade.ClientID %>").get_masterTableView().get_sortExpressions().toString(), BindCcieditMadeSuccess, BindCcieditMadeFailure);
                    return false;
                }

                function BindCcieditMadeSuccess(result) {
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            $find("<%= rgCciEditMade.ClientID%>").get_masterTableView().set_dataSource(result);
                            $find("<%= rgCciEditMade.ClientID%>").get_masterTableView().dataBind();
                        }
                        else {
                            alert(result[0].ErrMsg);
                            $find("<%= rgCciEditMade.ClientID%>").get_masterTableView().set_dataSource(new Array());
                            $find("<%= rgCciEditMade.ClientID%>").get_masterTableView().dataBind();
                        }
                    }
                    else {
                        $find("<%= rgCciEditMade.ClientID%>").get_masterTableView().set_dataSource(new Array());
                        $find("<%= rgCciEditMade.ClientID%>").get_masterTableView().dataBind();
                    }
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                    rgClaims_OnGridCreated($find("<%= rgCciEditMade.ClientID %>"), '');
                    return false;
                }

                function BindCcieditMadeFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                }

                function imgRefreshError_OnClientClick(sender) {
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                        BindClaimErrorsDesc();
                    }
                    return false;
                }

                function imgRefreshcci_OnClientClick(sender) {
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                        BindCcieditMade();
                    }
                    return false;
                }

                function imgExporttoExcel_OnClientClick(sender) {
                    document.getElementById("<%= hfWherecond.ClientID%>").value = $find("<%= rcbUserName.ClientID %>").get_value() + "|" + $find("<%= rcbErrorStatus.ClientID %>").get_value() + "|" + $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() + "|" + $find("<%= rcbSearchStudents.ClientID %>").get_value() + "|" + getFilterExpression();
                    $find("<%= rbHiddenExportExcel.ClientID %>").click();
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                    return false;
                }

                //Injury Information - Begin
                function imgInjuryDetails_OnClientClick(amdClmHdrID, DOS, selIndex) {
                    document.getElementById("<%= hfAMDClmHdrID.ClientID %>").value = "";
                    document.getElementById("<%= hfDOS.ClientID %>").value = "";

                    document.getElementById("<%= hfAMDClmHdrID.ClientID %>").value = amdClmHdrID;
                    document.getElementById("<%= hfDOS.ClientID %>").value = DOS;

                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                        if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() == selIndex) {                         
                            showInjuryDetailsWindow(document.getElementById("<%= hfAMDClmHdrID.ClientID %>").value, selIndex)
                            return false;
                        }
                    }

                    $find("<%= rgClaims.ClientID %>").clearSelectedItems();
                    $find("<%= rgClaims.ClientID %>").get_masterTableView().get_dataItems()[selIndex].set_selected(true);                 
                    showInjuryDetailsWindow(document.getElementById("<%= hfAMDClmHdrID.ClientID %>").value, selIndex)
                    return false;
                }

                function showInjuryDetailsWindow(amdClmHdrID, selIndex) {
                    $find("<%= rcbInjuryID.ClientID%>").clearSelection();
                    $find("<%= rcbInjuryID.ClientID%>").get_items().clear();
                    $find("<%= rcbInjuryID.ClientID%>").requestItems();
                    $find("<%= rwInjury.ClientID %>").show();
                    $find("<%= rtsInjuryInfo.ClientID %>").findTabByValue("InjuryDetails").select();
                    rtsInjuryInfo_OnClientTabSelected($find("<%= rtsInjuryInfo.ClientID %>"), '');
                }

                function rwInjury_OnClientShow(sender, args) {
                    rgInj_OnGridCreated($find("<%= rgInjDet.ClientID %>"), '');
                    rgInj_OnGridCreated($find("<%= rgReferral.ClientID %>"), '');
                    rgInj_OnGridCreated($find("<%= rgAttachments.ClientID %>"), '');
                    rgInj_OnGridCreated($find("<%= rgInjNotes.ClientID %>"), '');
                }

                function rwInjury_OnClientClose(sender, args) {
                    document.getElementById("<%= hfAMDClmHdrID.ClientID %>").value = "";
                    document.getElementById("<%= hfDOS.ClientID %>").value = "";
                }

                function rcbInjuryID_OnClientItemsRequesting(sender, args) {
                    args.get_context()["amdClmHdrID"] = document.getElementById("<%= hfAMDClmHdrID.ClientID %>").value;
                }


                function rcbInjuryID_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            if (sender.get_items().get_count() == 1) {
                                var item = sender.get_items().getItem(0);
                                if (item != null) {
                                    item.set_selected(true);
                                    item.select();
                                }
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
                                    alert("Problem in getting Plans. Please contact administrator");
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbInjuryID_OnClientSelectedIndexChanged(sender, args) {                    
                    document.getElementById("<%=hfInjID.ClientID %>").value = sender.get_value();

                    if (sender.get_value() != "") {
                        rtsInjuryInfo_OnClientTabSelected($find("<%= rtsInjuryInfo.ClientID %>"), '');
                    }                    
                }

                function rcbInjuryID_OnClientItemDataBound(sender, args) {
                    var ItemCount = sender.get_items().get_count();
                    var AthRelInjFlag = "";
                    if (ItemCount > 0) {
                        AthRelInjFlag = args.get_dataItem().Attributes.athletic_related_inj_flag;
                        if (AthRelInjFlag == "Y")
                            AthRelInjFlag = true;
                        else
                            AthRelInjFlag = false;
                        var checkbox = document.createElement('input');
                        checkbox.type = 'checkbox';
                        checkbox.disabled = true;
                        checkbox.checked = AthRelInjFlag;
                        args.get_item().get_element().children[0].getElementsByTagName('td')[6].appendChild(checkbox);
                    }
                }

                function rtsInjuryInfo_OnClientTabSelected(sender, args) {                    
                    if (sender.get_selectedTab().get_value() == "InjuryDetails") {
                        if ($find("<%= rcbInjuryID.ClientID %>").get_text() == "") {
                            ClearInjuryDetails();
                            BindInjDetEmptyGrid();
                            rgInj_OnGridCreated($find("<%= rgInjDet.ClientID %>"), '');
                        }
                        else {
                            BindInjDetEmptyGrid();
                            BindInjDetGrid();
                        }
                    }
                    else if (sender.get_selectedTab().get_value() == "Referrals") {
                        if ($find("<%= rcbInjuryID.ClientID %>").get_text() == "")
                            BindReferralEmptyGrid();
                        else
                            BindReferral();
                    }
                    else if (sender.get_selectedTab().get_value() == "Notes") {
                        if ($find("<%= rcbInjuryID.ClientID %>").get_text() == "")
                            BindNotesEmptyGrid();
                        else
                            BindInjNotes();
                    }
                    else if (sender.get_selectedTab().get_value() == "Attachments") {
                        if ($find("<%= rcbInjuryID.ClientID %>").get_text() == "")
                            BindAttachmentsEmptyGrid();
                        else
                            BindAttachments();
                    }
                }

                // Injury Details tab - Begin //
                function ClearInjuryDetails() {
                    $find("<%= rwInjury.ClientID %>").set_title("Student: " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PatientName"));
                    $find("<%= rtbInjuryDate.ClientID %>").set_value("");
                    $find("<%= rtbSport.ClientID %>").set_value("");
                    $find("<%= rtbAthleticTrainer.ClientID %>").set_value("");
                    $find("<%= rtbSuperPhys.ClientID %>").set_value("");
                    $find("<%= rtbBodyArea.ClientID %>").set_value("");
                    $find("<%= rtbBodyPart.ClientID %>").set_value("");
                    $find("<%= rtbSide.ClientID %>").set_value("");
                    $find("<%= rtbStatus.ClientID %>").set_value("");
                    $find("<%= rtbPlayStatus.ClientID %>").set_value("");
                    $find("<%= rtbClosedDate.ClientID %>").set_value("");
                    $find("<%= rtbEnteredBy.ClientID %>").set_value("");
                    document.getElementById("<%= cbMaintenance.ClientID %>").checked = false;
                    $find("<%= rtbIntATEval.ClientID %>").set_value("");
                    document.getElementById("<%= cbAthletRelatInjFlag.ClientID %>").checked = false;
                    $find("<%= rtbNotes.ClientID %>").set_value("");
                    $find("<%= rtbATNPINumber.ClientID %>").set_value("");
                }

                function BindInjDetEmptyGrid() {
                    var rgInjDet = $find("<%= rgInjDet.ClientID %>").get_masterTableView();
                    rgInjDet.set_virtualItemCount(0);
                    rgInjDet.set_dataSource(new Array());
                    rgInjDet.dataBind();
                    rgInjDet.get_element().style.height = "17" + "px";
                }

                function BindInjDetGrid() {
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
                    var inj_inc_id = document.getElementById("<%=hfInjID.ClientID %>").value;
                    PageMethods.GetInjDet(inj_inc_id, document.getElementById("<%= hfDOS.ClientID %>").value, GetInjDetSuccess, GetInjDetFailure);
                    PageMethods.GetIncidentInfo(inj_inc_id, GetIncidentInfoSuccess, GetIncidentInfoFailure);
                }

                function GetInjDetSuccess(Result) {
                    var rgInjDet = $find("<%= rgInjDet.ClientID %>").get_masterTableView();

                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgInjDet.set_dataSource(Result)
                            rgInjDet.dataBind();
                            rgInj_OnGridCreated($find("<%= rgInjDet.ClientID %>"), '');
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindInjDetEmptyGrid();
                    }
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                }

                function GetInjDetFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                }

                // Common Grid Created for Injury Details, Referrals, Attachments girds
                function rgInj_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var rwInjury = $find("<%= rwInjury.ClientID%>");
                    var gridMaxHt = 150;
                    var SelectedTable;
                    if (sender == $find("<%= rgInjDet.ClientID %>")) {
                        gridMaxHt = 100;
                    }
                    else {
                        gridMaxHt = 250;
                    }

                    if (sender.get_masterTableView() != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    }

                    if (scrollArea != null && dataHeight != null) {
                        if (gridMaxHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = gridMaxHt + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                    if (sender == $find("<%= rgInjDet.ClientID %>")) {
                        SelectedTable = document.getElementById("<%= tblInjuryDetail.ClientID %>");
                    } else if (sender == $find("<%= rgReferral.ClientID %>")) {
                        SelectedTable = document.getElementById("<%= tblReferral.ClientID %>");
                    }
                    else if (sender == $find("<%= rgInjNotes.ClientID %>")) {
                        SelectedTable = document.getElementById("<%= tblInjNotes.ClientID %>");
                    }
                    else if (sender == $find("<%= rgAttachments.ClientID %>")) {
                        SelectedTable = document.getElementById("<%= tblAttachments.ClientID %>");
                    }
                    if (rwInjury != null) {
                        rwInjury.set_height(SelectedTable.clientHeight + 140 + "px");
                    }
                }

                function GetIncidentInfoSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwInjury.ClientID %>").set_title("Injury ID: " + document.getElementById("<%=hfInjID.ClientID %>").value + "/" + " " + "Student: " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PatientName") + "/" + " " + "Injury Date: " + result.split("|")[1]);
                        $find("<%= rtbInjuryDate.ClientID %>").set_value(result.split("|")[1]);
                        $find("<%= rtbSport.ClientID %>").set_value(result.split("|")[2]);
                        $find("<%= rtbAthleticTrainer.ClientID %>").set_value(result.split("|")[3]);
                        $find("<%= rtbSuperPhys.ClientID %>").set_value(result.split("|")[4]);
                        $find("<%= rtbBodyArea.ClientID %>").set_value(result.split("|")[5]);
                        $find("<%= rtbBodyPart.ClientID %>").set_value(result.split("|")[6]);
                        $find("<%= rtbSide.ClientID %>").set_value(result.split("|")[7]);
                        $find("<%= rtbStatus.ClientID %>").set_value(result.split("|")[8]);
                        $find("<%= rtbPlayStatus.ClientID %>").set_value(result.split("|")[9]);

                        if (result.split("|")[8] == "CLOSED") {
                            $find("<%= rtbClosedDate.ClientID %>").set_value(result.split("|")[10]);
                        }
                        else {
                            $find("<%= rtbClosedDate.ClientID %>").set_value("");
                        }

                        $find("<%= rtbEnteredBy.ClientID %>").set_value(result.split("|")[11]);
                        if (result.split("|")[12] == "Y")
                            document.getElementById("<%= cbMaintenance.ClientID %>").checked = true;
                        else
                            document.getElementById("<%= cbMaintenance.ClientID %>").checked = false;

                        $find("<%= rtbIntATEval.ClientID %>").set_value(result.split("|")[13]);

                        if (result.split("|")[14] == "Y")
                            document.getElementById("<%= cbAthletRelatInjFlag.ClientID %>").checked = true;
                        else
                            document.getElementById("<%= cbAthletRelatInjFlag.ClientID %>").checked = false;

                        $find("<%= rtbNotes.ClientID %>").set_value(result.split("|")[15]);
                        $find("<%= rtbATNPINumber.ClientID %>").set_value(result.split("|")[16]);
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                }

                function GetIncidentInfoFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                }

                function rgInjDet_OnRowDataBound(sender, args) {
                    args.get_item().get_cell("injury").title = args.get_dataItem()["injury"];
                    args.get_item().get_cell("severity").title = args.get_dataItem()["sev_long_desc"];
                }
                // Injury Details tab - End 

                // Referral tab - Begin //
                function BindReferral() {
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
                    wsClaims.GetReferral(document.getElementById("<%=hfInjID.ClientID %>").value, GetReferralSuccess, GetReferralFailure);
                }

                function BindReferralEmptyGrid() {
                    var rgReferral = $find("<%= rgReferral.ClientID%>").get_masterTableView();
                    rgReferral.set_virtualItemCount(0);
                    rgReferral.set_dataSource(new Array());
                    rgReferral.dataBind();
                    rgInj_OnGridCreated($find("<%= rgReferral.ClientID %>"), '');
                }

                function GetReferralSuccess(Result) {
                    var rgReferral = $find("<%= rgReferral.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgReferral.set_dataSource(Result)
                            rgReferral.dataBind();
                            rgInj_OnGridCreated($find("<%= rgReferral.ClientID %>"), '');
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindReferralEmptyGrid();
                    }
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                }

                function GetReferralFailure(result) {
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                    alert(result.get_message());
                }

                function rgReferral_OnRowDataBound(sender, args) {
                    var imgRefView = document.createElement("input");
                    imgRefView.src = "../Picture/ViewIcon.png";
                    imgRefView.type = "image";
                    imgRefView.style.height = '18px';
                    imgRefView.style.width = '18px';
                    imgRefView.title = "View";
                    imgRefView.setAttribute("onclick", "return imgRefView_OnClientClick(this); return false;");
                    if (args.get_item().get_cell("ReferralView").children.length >= 1) {
                        args.get_item().get_cell("ReferralView").removeChild(args.get_item().get_cell("ReferralView").childNodes[1]);
                    }
                    args.get_item().get_cell("ReferralView").appendChild(imgRefView);
                }

                function imgRefView_OnClientClick(sender) {
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
                    var ItemIndex = sender.parentElement.parentElement.rowIndex - 1;
                    var rgReferral = $find("<%= rgReferral.ClientID%>");
                    var trdxReportName = "ADSInjuryReferral";
                    rgReferral.get_masterTableView().clearSelectedItems();
                    rgReferral.get_masterTableView().get_dataItems()[ItemIndex].set_selected(true);
                    var paramlist = "+P_IRI_ID=" + rgReferral.get_masterTableView().get_dataItems()[ItemIndex].getDataKeyValue("iri_id") + "+P_ADD_PATH=Y";
                    wsClaims.RunInjuryReferralReport(paramlist,trdxReportName, RunInjuryReferralReportSuccess, RunInjuryReferralReportFailure);
                    return false;
                }

                function RunInjuryReferralReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= ralpClaimInbox.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                        $find('<%=rbFile.ClientID %>').click();
                    }
                    else {
                        $find("<%= ralpClaimInbox.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                        alert(retval.split("|")[1]);
                    }
                }

                function RunInjuryReferralReportFailure(retval) {
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                    alert(retval.get_message());
                }

                // Referral tab - End //
                // Notes tab - Begin //
                function BindInjNotes() {
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
                    wsClaims.GetInjuryNote(document.getElementById("<%=hfInjID.ClientID %>").value, GetInjuryNoteSuccess, GetInjuryNoteFailure);
                }

                function BindNotesEmptyGrid() {
                    var rgInjNotes = $find("<%= rgInjNotes.ClientID%>").get_masterTableView();
                    rgInjNotes.set_virtualItemCount(0);
                    rgInjNotes.set_dataSource(new Array());
                    rgInjNotes.dataBind();
                    rgInj_OnGridCreated($find("<%= rgInjNotes.ClientID %>"), '');
                }

                function GetInjuryNoteSuccess(Result) {
                    var rgInjNotes = $find("<%= rgInjNotes.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgInjNotes.set_dataSource(Result)
                            rgInjNotes.dataBind();
                            rgInj_OnGridCreated($find("<%= rgInjNotes.ClientID %>"), '');
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindNotesEmptyGrid();
                    }
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                }

                function GetInjuryNoteFailure(result) {
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                    alert(result.get_message());
                }
                //Notes tab - End
                // Attachment tab- Begin //

                function rgAttachments_OnRowDataBound(sender, args) {
                    var imgAttchView = document.createElement("input");
                    imgAttchView.src = "../Picture/ViewIcon.png";
                    imgAttchView.type = "image";
                    imgAttchView.style.height = '18px';
                    imgAttchView.style.width = '18px';
                    imgAttchView.title = "View";
                    imgAttchView.setAttribute("onclick", "return imgAttchView_OnClientClick(this); return false;");
                    if (args.get_item().get_cell("ViewAttach").children.length >= 1) {
                        args.get_item().get_cell("ViewAttach").removeChild(args.get_item().get_cell("ViewAttach").childNodes[1]);
                    }
                    args.get_item().get_cell("ViewAttach").appendChild(imgAttchView);
                }

                function BindAttachments() {
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
                    wsClaims.GetAttachments(document.getElementById("<%=hfInjID.ClientID %>").value, GetAttachmentsSuccess, GetAttachmentsFailure);
                }

                function BindAttachmentsEmptyGrid() {
                    var rgAttachments = $find("<%= rgAttachments.ClientID%>").get_masterTableView();
                    rgAttachments.set_virtualItemCount(0);
                    rgAttachments.set_dataSource(new Array());
                    rgAttachments.dataBind();
                    rgInj_OnGridCreated($find("<%= rgAttachments.ClientID %>"), '');
                }

                function GetAttachmentsSuccess(Result) {
                    var rgAttachments = $find("<%= rgAttachments.ClientID %>").get_masterTableView();
                    if (Result.length > 0) {
                        if (Result[0].ErrMsg == "SUCCESS") {
                            rgAttachments.set_dataSource(Result)
                            rgAttachments.dataBind();
                            rgInj_OnGridCreated($find("<%= rgAttachments.ClientID %>"), '');
                        }
                        else {
                            alert(Result[0].ErrMsg);
                        }
                    }
                    else {
                        BindAttachmentsEmptyGrid();
                    }
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                }

                function GetAttachmentsFailure(result) {
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                    alert(result.get_message());
                }
                // Showing Attachment file //
                function imgAttchView_OnClientClick(sender) {
                    $find("<%= ralpClaimInbox.ClientID %>").show("<%= tblInjuryRefAttach.ClientID %>");
                    var rgAttachments = $find("<%= rgAttachments.ClientID %>");
                    var ItemIndex = sender.parentElement.parentElement.rowIndex - 1;
                    rgAttachments.get_masterTableView().clearSelectedItems();
                    rgAttachments.get_masterTableView().get_dataItems()[ItemIndex].set_selected(true);
                    wsClaims.GetAttachmentImage(rgAttachments.get_masterTableView().get_dataItems()[ItemIndex].getDataKeyValue("att_id"), RunInjAttachmentSuccess, RunInjAttachmentFailure);
                    return false;
                }

                function RunInjAttachmentSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find('<%=rbFile.ClientID %>').click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                    }
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                    return false;
                }

                function RunInjAttachmentFailure(retval) {
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= tblInjuryRefAttach.ClientID %>");
                    alert(retval.get_message());
                }
                //Attachment tab - End
                    //Injury Information - End

               // Added by Madhumitha M on 10-Dec-2019 for PreAuthResponse history --  Start

                function imgPreAuthHistory_OnClientClick(sender, selIndex) {
                     $find("<%= ralpClaimInbox.ClientID %>").show("<%= divClaimInbox.ClientID %>");
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                        if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() == selIndex) {
                            BindPreAuthRespHistory();
                            return false;
                        }
                    }
                    $find("<%= rgClaims.ClientID %>").clearSelectedItems();
                    $find("<%= rgClaims.ClientID %>").get_masterTableView().get_dataItems()[selIndex].set_selected(true);
                    BindPreAuthRespHistory();
                    return false;
                }
                function BindPreAuthRespHistory() {
                    if ($find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        $find("<%= ralpClaimInbox.ClientID %>").show("<%= rgCallResponse.ClientID %>");
                        var rgCallResponse = $find("<%= rgCallResponse.ClientID%>").get_masterTableView();
                        var clm_hdr_id = $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID");
                        PageMethods.GetPreAuthRespHistory(clm_hdr_id, rgCallResponse.get_sortExpressions().toString(), GetPreAuthRespHistorySuccess, GetPreAuthRespHistoryFailure);
                    }
                }
                
                function GetPreAuthRespHistorySuccess(ResponseList) {
                    var rgCallResponse = $find("<%= rgCallResponse.ClientID %>").get_masterTableView();
                    if (ResponseList.length > 0) {
                        if (ResponseList[0].ErrMsg == "SUCCESS") {
                            rgCallResponse.set_virtualItemCount(ResponseList[0].RowCount);
                            rgCallResponse.set_pageSize(ResponseList[0].RowCount);
                            rgCallResponse.set_dataSource(ResponseList);
                            rgCallResponse.dataBind();
                        }
                        else {
                            $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                            $find("<%= ralpClaimInbox.ClientID%>").hide("<%= rgCallResponse.ClientID %>");
                            alert(ResponseList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        rgCallResponse.set_dataSource(new Array());
                        rgCallResponse.dataBind();
                    }
                    $find("<%= rwPreAuthHistory.ClientID %>").set_title( " Pre Auth History -" + "/ Claim# " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + "/ Student: " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PatientName") + "/ School: " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpName"));
                    $find("<%= rwPreAuthHistory.ClientID%>").show();
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");  
                    $find("<%= ralpClaimInbox.ClientID%>").hide("<%= rgCallResponse.ClientID %>");
                    rgCallResponse_GridCreated($find("<%=rgCallResponse.ClientID %>"), "");
                }
                function GetPreAuthRespHistoryFailure() {
                    $find("<%= ralpClaimInbox.ClientID %>").hide("<%= divClaimInbox.ClientID %>");
                     $find("<%= ralpClaimInbox.ClientID%>").hide("<%= rgCallResponse.ClientID %>");
                    alert("Problem in getting PreAuthHistory. Please Contact Administrator.")
                }
                function EmptyPreAuthRespGrid() {
                    $find("<%=rgCallResponse.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%=rgCallResponse.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rwPreAuthHistory.ClientID  %>").show();
                    return false;
                }
                function rgCallResponse_GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (scrollArea != null) {
                        if (300 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgCallResponse.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgCallResponse.ClientID%>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = dataHeight + "280px";
                            $find("<%= rgCallResponse.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgCallResponse.ClientID%>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }
                 function rwPreAuthHistory_OnClientShow(sender, args) {
                     rgCallResponse_GridCreated($find("<%= rgCallResponse.ClientID%>"), '');
                }
                function rgCallResponse_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort") {
                        BindPreAuthRespHistory();
                    }
                }
                function rgCallResponse_OnRowDataBound(sender, args) {
                    var description = args.get_dataItem()["description"];
                    var lnkViewAttachments = args.get_item().findElement("lnkViewAttachments");
                    if (description == "Sent Medical Records") {
                        lnkViewAttachments.style.display = "";
                    }
                    else {
                        lnkViewAttachments.style.display = "none";
                    }
                }
                function lnkViewAttachments_OnClientClick(sender, args) {
                    var item_index = sender.parentElement.parentElement.rowIndex - 1;
                    var rgCallResponse = $find("<%= rgCallResponse.ClientID%>").get_masterTableView();
                    rgCallResponse.clearSelectedItems();
                    rgCallResponse.get_dataItems()[item_index].set_selected(true);
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "ADS_PRE_AUTH_CALL_RESP_ID";
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfAdsPreAuthCallRespId").value = rgCallResponse.get_selectedItems()[0].getDataKeyValue("ads_pre_auth_call_resp_id");
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                    document.getElementById("<%= ucVWAttachments.ClientID %>_hfWindowTitle").value = "Attachments for Pre Auth -" + "/ Claim# " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AmdClmHdrID") + "/ Student: " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PatientName") + "/ School: " + $find("<%= rgClaims.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpName");
                    ucVWAttachments();
                    return false;
                }
                // Added by Madhumitha M on 10-Dec-2019 for PreAuthResponse history --  End

                function imgFindStudent_OnClientClick(sender, e) {
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group.")
                        return false;
                    }
                    ucSelectStudentName(document.getElementById("<%= hfGroupId.ClientID %>").value);
                    return false;
                }

                function ucSelectedStudentDetails(SelStuID) {
                    wsPMSystem.GetStudentName(SelStuID,
                        function GetStudentNameSuccess(result) {
                            if (result.split("|")[0] == "SUCCESS") {
                                $find("<%= rcbSearchStudents.ClientID %>").set_text(result.split("|")[1]);
                                $find("<%= rcbSearchStudents.ClientID %>").set_value(SelStuID);
                            }
                            else
                                alert("Problem in getting Student Name. Please contact administrator");
                        },
                        function GetStudentNameFailure() {
                            alert("Problem in getting Student Name. Please contact administrator");
                        });
                    return false;
                }
            </script>
        </telerik:RadScriptBlock>
        <div id="divClaimInbox" runat="server">
            <table id="tblClaimInbox" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td colspan="2">
                        <asp:Button ID="btnForPostBack" runat="server" Style="display: none;" />
                        <table id="tblFilter" runat="server">
                            <tr>
                                <td>
                                    <asp:Label ID="lblUserName" runat="server" Text="User : "></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbUserName" runat="server" Width="120px" DropDownWidth="200px"
                                        DataTextField="username" DataValueField="org_usr_id" DataSourceID="sdsOrgUsersClaim"
                                        Filter="StartsWith" HighlightTemplatedItems="true" EnableLoadOnDemand="true"
                                        AppendDataBoundItems="true" MarkFirstMatch="false" AutoPostBack="false" OnClientSelectedIndexChanged="rcbUserName_OnClientSelectedIndexChanged"
                                        OnClientDropDownClosed="rcbUserName_OnClientDropDownClosed">
                                        <Items>
                                            <telerik:RadComboBoxItem Text="All Users" Value="0" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </td>
                                <td>
                                    <asp:Label ID="lblErrorStatus" runat="server" Text="Status: "></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbErrorStatus" runat="server" Width="95px" AutoPostBack="false"
                                        OnClientKeyPressing="Flag_OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                        ChangeTextOnKeyBoardNavigation="true" OnClientSelectedIndexChanged="rcbErrorStatus_OnClientSelectedIndexChanged">
                                        <Items>
                                            <telerik:RadComboBoxItem Text="All" Value="All" />
                                            <telerik:RadComboBoxItem Text="NEW" Value="NEW" />
                                            <telerik:RadComboBoxItem Text="READY" Value="READY" />
                                            <telerik:RadComboBoxItem Text="ERROR" Value="ERROR" Selected="true" />
                                            <telerik:RadComboBoxItem Text="SUBMITTED" Value="SUBMITTED" />
                                            <telerik:RadComboBoxItem Text="RECONCILE" Value="RECONCILE" />
                                            <telerik:RadComboBoxItem Text="COMPLETED" Value="COMPLETED" />
                                            <telerik:RadComboBoxItem Text="UTAB" Value="UTAB" />
                                            <telerik:RadComboBoxItem Text="CANCEL" Value="CANCEL" />
                                            <telerik:RadComboBoxItem Text="RESET" Value="RESET" />
                                            <telerik:RadComboBoxItem Text="HOLD" Value="HOLD" />
                                            <telerik:RadComboBoxItem Text="RESUBMIT" Value="RESUBMIT" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </td>
                                <td>
                                    <asp:Label ID="lblGrp" runat="server" Text="School#: "></asp:Label>
                                </td>
                                <td>
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                </td>
                                <td>
                                    <asp:Label ID="lblStudent" runat="server" Text="Student: "></asp:Label>
                                </td>
                                <td>
                                    <asp:ImageButton ID="imgFindStudent" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                        Width="18px" Height="18px" OnClientClick="return imgFindStudent_OnClientClick(this,event);" />
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbSearchStudents" runat="server" AppendDataBoundItems="true" Filter="StartsWith"
                                        TabIndex="0" DataTextField="name" DataValueField="ptyStuID" EnableLoadOnDemand="true"
                                        Width="270px" OnClientItemsRequesting="rcbSearchStudents_OnClientItemsRequesting"
                                        OnClientItemsRequested="rcbSearchStudents_OnClientItemsRequested" MarkFirstMatch="true"
                                        OnClientKeyPressing="Flag_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbSearchStudents_OnClientSelectedIndexChanged"
                                        OnClientDropDownClosed="rcbSearchStudents_OnClientDropDownClosed">
                                        <WebServiceSettings Path="ClaimInbox.aspx" Method="GetStudents">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td>
                                    <asp:CheckBox ID="chActiveOnly" runat="server" Text="Active?" AutoPostBack="false"
                                        Checked="true" />
                                </td>
                                <td></td>
                                <td>
                                    <asp:Label ID="lblErrors" runat="server" Text="Errors: "></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbErrors" runat="server" AppendDataBoundItems="true" DataTextField="description"
                                        DataValueField="amd_err_code_id" EnableLoadOnDemand="true" Width="270px" MarkFirstMatch="true"
                                        Filter="StartsWith" OnClientKeyPressing="Flag_OnClientKeyPressing" DropDownWidth="300px"
                                        OnClientItemsRequesting="rcbErrors_OnClientItemsRequesting">
                                        <HeaderTemplate>
                                            <table width="100%" cellpadding="0" cellspacing="0" style="table-layout: fixed;">
                                                <tr>
                                                    <td align="left" style="width: 80px" valign="top">
                                                        <asp:Label ID="lblErrorsDesc" runat="server" Text="Description">
                                                        </asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 35px" valign="top">
                                                        <asp:Label ID="lblErrorCount" runat="server" Text="Claim Count">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                     <table valign="top"  cellpadding="0" cellspacing="0" style="table-layout: fixed;">
                                     <tr>
                                        <td align="left" style="width: 220px" valign="top">
                                        #= Text #
                                        </td>
                                        <td align="left" style="width: 25px" valign="top">
                                            #= Attributes.ErrCount #
                                        </td>
                                     </tr>
                                     </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="ClaimInbox.aspx" Method="GetErrors">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td style="padding-left: 3px;">
                                    <telerik:RadButton ID="rbGetRecord" runat="server" Text="Get Record" OnClientClicking="rbGetRecord_OnClientClicking"
                                        AutoPostBack="false" Width="90px">
                                    </telerik:RadButton>
                                </td>
                                <td></td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td colspan="2">
                        <table width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgClaims" runat="server" Width="100%" HeaderStyle-Font-Bold="true"
                                        HeaderStyle-HorizontalAlign="Center" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                                        ItemStyle-VerticalAlign="Top" AllowSorting="true" AlternatingItemStyle-VerticalAlign="Top"
                                        AllowFilteringByColumn="true" AllowMultiRowSelection="true" PageSize="10" onkeydown="return tblCQuery_onkeydown(this, event);">
                                        <GroupingSettings CaseSensitive="false" />
                                        <PagerStyle Mode="NextPrevAndNumeric" />
                                        <ClientSettings EnablePostBackOnRowClick="false">
                                            <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="false" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <ClientEvents OnGridCreated="rgClaims_OnGridCreated" OnCommand="rgClaims_OnCommand"
                                                OnRowSelected="rgClaims_OnRowSelected" OnRowDataBound="rgClaims_OnRowDataBound" />
                                        </ClientSettings>
                                        <AlternatingItemStyle VerticalAlign="Top"></AlternatingItemStyle>
                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="AmdClmHdrID, StudentID, StuID, Status, ClaimSource, GrpName"
                                            ClientDataKeyNames="AmdClmHdrID, ClmPayerCtrlNum, CorrectedNote, CorrectedFlag, PatientName, Status, DOS, GrpName, StudentID, StuID, CarrierName, CarrierAddress, GrpID, ClaimSource,AMDTrmtHdrID"
                                            EditMode="InPlace" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                            <PagerStyle Mode="NextPrevAndNumeric" PageSizeLabelText="Page Size: " PageSizes="5,10,25,50,100" />
                                            <CommandItemSettings ShowAddNewRecordButton="false" RefreshText="" />
                                            <CommandItemTemplate>
                                                <table style="width: 100%">
                                                    <tr>
                                                        <td style="width: 100px;">
                                                            <asp:LinkButton ID="lnkGetRecord" runat="server" Text="Get Record - F8" OnClientClick="return lnkGetRecord_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="lnkClearRecord" runat="server" Text="Clear Record" OnClientClick="return lnkClearRecord_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 20px">
                                                            <asp:ImageButton ID="imgExporttoExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                                                Width="18px" Height="18px" ToolTip="ExportToExcel" OnClientClick="return imgExporttoExcel_OnClientClick(this)" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridClientSelectColumn>
                                                    <ItemStyle Width="35px" />
                                                    <HeaderStyle Width="35px" />
                                                </telerik:GridClientSelectColumn>
                                                <telerik:GridBoundColumn DataField="GrpNum" FilterControlAltText="Filter GrpNum column"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%" HeaderText="School #"
                                                    SortExpression="GrpNum" UniqueName="GrpNum">
                                                    <ItemStyle Width="90px" />
                                                    <HeaderStyle Width="90px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn DataField="ClaimSource" FilterControlAltText="Filter ClaimSource column"
                                                    FilterControlWidth="70%" HeaderText="Claim Source" SortExpression="ClaimSource"
                                                    UniqueName="ClaimSource">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbFClaimSource" runat="server" OnClientSelectedIndexChanged="FilterClaimSourceIndexChanged"
                                                            Width="90%" OnClientKeyPressing="Flag_OnClientKeyPressing"
                                                            AutoPostBack="false" Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" />
                                                                <telerik:RadComboBoxItem Text="ADS" Value="ADS" />
                                                                <telerik:RadComboBoxItem Text="COUNSEL" Value="COUNSEL" />
                                                                <telerik:RadComboBoxItem Text="EMR" Value="EMR" />
                                                                <telerik:RadComboBoxItem Text="EXTERNAL" Value="EXTERNAL" />
                                                                <telerik:RadComboBoxItem Text="PM" Value="PM" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbClaimSource" runat="server">
                                                            <script type="text/javascript">
                                                                function FilterClaimSourceIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("ClaimSource", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("ClaimSource", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <ClientItemTemplate>
                                                    #= ClaimSource #
                                                    </ClientItemTemplate>
                                                    <ItemStyle Width="100px" />
                                                    <HeaderStyle Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="AmdClmHdrID" FilterControlAltText="Filter AmdClmHdrID column"
                                                    FilterControlWidth="70%" HeaderText="Clm Hdr ID" SortExpression="AmdClmHdrID"
                                                    CurrentFilterFunction="EqualTo" UniqueName="AmdClmHdrID">
                                                    <ClientItemTemplate>
                                                    #= AmdClmHdrID #
                                                    </ClientItemTemplate>
                                                    <ItemStyle Width="90px" HorizontalAlign="Right" />
                                                    <HeaderStyle Width="90px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                    AllowFiltering="false" AllowSorting="false" UniqueName="InsuranceIcon">
                                                    <ClientItemTemplate>
                                                    <img id="imgbtnInsurance" src="../Picture/InsuranceIcon.png" width="20px" style="cursor: pointer" height="20px" title="Student Insurance Info"/>
                                                    </ClientItemTemplate>
                                                    <HeaderStyle Width="30px"></HeaderStyle>
                                                    <ItemStyle Width="30px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PatientName" FilterControlAltText="Filter PatientName column"
                                                    FilterControlWidth="70%" HeaderText="Name" SortExpression="PatientName" UniqueName="PatientName"
                                                    CurrentFilterFunction="StartsWith">
                                                    <ClientItemTemplate>
                                                <a href="javascript:void(0);"  title="Patient Name" style="color: Blue;">#= PatientName #</a>
                                                    </ClientItemTemplate>
                                                    <ItemStyle Width="200px" />
                                                    <HeaderStyle Width="200px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="DOS" DataType="System.DateTime" FilterControlAltText="Filter DOS column"
                                                    HeaderText="DOS" SortExpression="DOS" UniqueName="DOS" FilterControlWidth="70%"
                                                    CurrentFilterFunction="EqualTo">
                                                    <ClientItemTemplate>
                                                 #= DOS #
                                                    </ClientItemTemplate>
                                                    <ItemStyle Width="100px" HorizontalAlign="Center" />
                                                    <HeaderStyle Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="TotalCharge" DataType="System.Decimal" FilterControlAltText="Filter TotalCharge column"
                                                    HeaderText="Total Charge" SortExpression="TotalCharge" UniqueName="TotalCharge"
                                                    CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                                    <ClientItemTemplate>
                                                    #= TotalCharge #
                                                    </ClientItemTemplate>
                                                    <ItemStyle Width="100px" HorizontalAlign="Right" />
                                                    <HeaderStyle Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn AllowFiltering="false" AllowSorting="false" UniqueName="EDIHistory">
                                                    <ClientItemTemplate>
                                                        <img id="imgbtnHistories" src="../Picture/History_Icon.png" width="20px" style="cursor: pointer" height="20px" title="EDI History"
                                                        />
                                                    </ClientItemTemplate>
                                                    <ItemStyle Width="30px" HorizontalAlign="Left" />
                                                    <HeaderStyle Width="30px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" AllowSorting="true"
                                                    UniqueName="ReceiptHistory">
                                                    <ClientItemTemplate>
                                                    <img id="imgReceiptHist" src="../Picture/receipt.png" width="20px" style="cursor: pointer"
                                                                        height="20px" title="Receipt History"></img>
                                                    </ClientItemTemplate>
                                                    <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                    <HeaderStyle Width="30px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" AllowSorting="true"
                                                    UniqueName="NotesHistory">
                                                    <ClientItemTemplate>
                                                        <img id="imgUtabHist" src="../Picture/utab_History.png" width="20px" style="cursor: pointer"
                                                                        height="20px" title="Notes"></img>
                                                    </ClientItemTemplate>
                                                    <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                    <HeaderStyle Width="30px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" AllowSorting="true"
                                                    UniqueName="ARHistory">
                                                    <ClientItemTemplate>
                                                    <img id="imgARHist" src="../Picture/History.jpg" width="20px" style="cursor: pointer"
                                                                        height="20px" title="AR History"></img>
                                                    </ClientItemTemplate>
                                                    <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                    <HeaderStyle Width="30px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" AllowSorting="true"
                                                    UniqueName="InjuryDetails">
                                                    <ClientItemTemplate>
                                                    <img id="imgInjuryDetails" src="../Picture/imgInjDtls.png" width="20px" style="cursor: pointer"
                                                                        height="20px" title="Injury Details"></img>
                                                    </ClientItemTemplate>
                                                    <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                    <HeaderStyle Width="30px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" AllowSorting="true" UniqueName="PreAuthHistory">
                                                    <ClientItemTemplate>
                                                    <img id="imgPreAuthHistory" src="../Picture/PreauthHist.png" width="20px" style="cursor: pointer"
                                                                        height="20px" title="Pre Auth History"></img>
                                                    </ClientItemTemplate>
                                                    <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                    <HeaderStyle Width="30px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                                    UniqueName="EditCommandColumn">
                                                    <ItemStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                    <HeaderStyle Width="60px" Wrap="false" HorizontalAlign="Center" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridTemplateColumn DataField="cat_desc" FilterControlAltText="Filter cat_desc column "
                                                    HeaderText="Current AR Category" SortExpression="cat_desc" UniqueName="cat_desc"
                                                    FilterControlWidth="60%" CurrentFilterFunction="StartsWith" DataType="System.String">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditcategorycode" runat="server" SkinID="NoBold"></asp:Label>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                    #=cat_desc#
                                                    </ClientItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="Category_Age" FilterControlAltText="Filter Category_Age column"
                                                    FilterControlWidth="70%" HeaderText="Current AR Category Age" SortExpression="Category_Age"
                                                    CurrentFilterFunction="EqualTo" UniqueName="Category_Age">
                                                    <ClientItemTemplate>
                                                <div align="right" style="border:0px;">
                                                      #= Category_Age #
                                                </div>                                       
                                                    </ClientItemTemplate>
                                                    <ItemStyle HorizontalAlign="Right" />
                                                    <HeaderStyle HorizontalAlign="Center" Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="ar_owner" FilterControlAltText="Filter ar_owner column "
                                                    HeaderText="Current AR Owner" SortExpression="ar_owner" UniqueName="ar_owner"
                                                    FilterControlWidth="60%" CurrentFilterFunction="StartsWith" DataType="System.String">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEditOwner" runat="server" SkinID="NoBold"></asp:Label>
                                                    </EditItemTemplate>
                                                    <ClientItemTemplate>
                                                    #=ar_owner#
                                                    </ClientItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="Status" FilterControlAltText="Filter Status column"
                                                    HeaderText="Status" SortExpression="Status" UniqueName="Status" FilterControlWidth="70%">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbFStatus" runat="server" OnClientSelectedIndexChanged="FilterStatusIndexChanged"
                                                            Width="95px" OnClientKeyPressing="Flag_OnClientKeyPressing" Filter="StartsWith"
                                                            AutoPostBack="false" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" />
                                                                <telerik:RadComboBoxItem Text="NEW" Value="NEW" />
                                                                <telerik:RadComboBoxItem Text="READY" Value="READY" />
                                                                <telerik:RadComboBoxItem Text="ERROR" Value="ERROR" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="SUBMITTED" Value="SUBMITTED" />
                                                                <telerik:RadComboBoxItem Text="RECONCILE" Value="RECONCILE" />
                                                                <telerik:RadComboBoxItem Text="COMPLETED" Value="COMPLETED" />
                                                                <telerik:RadComboBoxItem Text="UTAB" Value="UTAB" />
                                                                <telerik:RadComboBoxItem Text="CANCEL" Value="CANCEL" />
                                                                <telerik:RadComboBoxItem Text="RESET" Value="RESET" />
                                                                <telerik:RadComboBoxItem Text="HOLD" Value="HOLD" />
                                                                <telerik:RadComboBoxItem Text="RESUBMIT" Value="RESUBMIT" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbResult" runat="server">
                                                            <script type="text/javascript">
                                                                function FilterStatusIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("Status", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("Status", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <ClientItemTemplate>
                                                 <a href="javascript:void(0);" style="color: Blue;">
                                                   #= Status # </a>
                                                    </ClientItemTemplate>
                                                    <ItemStyle Width="105px" />
                                                    <HeaderStyle Width="105px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="BillingStatus" FilterControlAltText="Filter BillingStatus column"
                                                    HeaderText="Client Side Status" SortExpression="BillingStatus" UniqueName="BillingStatus"
                                                    FilterControlWidth="70%">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbBillStatus" runat="server" OnClientSelectedIndexChanged="rcbBillStatus_OnClientSelectedIndexChanged"
                                                            Width="95px" OnClientKeyPressing="Flag_OnClientKeyPressing" Filter="StartsWith"
                                                            AutoPostBack="false" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="NEW" Value="NEW" />
                                                                <telerik:RadComboBoxItem Text="READY" Value="READY" />
                                                                <telerik:RadComboBoxItem Text="ERROR" Value="ERROR" />
                                                                <telerik:RadComboBoxItem Text="RECONCILE" Value="RECONCILE" />
                                                                <telerik:RadComboBoxItem Text="COMPLETED" Value="COMPLETED" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbBillingStatus" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbBillStatus_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("BillingStatus", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("BillingStatus", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <ClientItemTemplate>
                                                    #= BillingStatus #
                                                    </ClientItemTemplate>
                                                    <ItemStyle Width="105px" HorizontalAlign="Center" />
                                                    <HeaderStyle Width="105px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="OrgName" FilterControlAltText="Filter OrgName column"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%" HeaderText="Username"
                                                    SortExpression="OrgName" DataType="System.String" UniqueName="OrgName">
                                                    <ClientItemTemplate>
                                                    #= OrgName #
                                                    </ClientItemTemplate>
                                                    <ItemStyle Width="150px" />
                                                    <HeaderStyle Width="150px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="ProvName" FilterControlAltText="Filter ProvName column"
                                                    FilterControlWidth="70%" HeaderText="Rendering Prov Name" SortExpression="ProvName"
                                                    UniqueName="ProvName" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Width="150px" />
                                                    <HeaderStyle Width="150px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="rend_prov_taxonomy" FilterControlAltText="Filter rend_prov_taxonomy column"
                                                    FilterControlWidth="70%" HeaderText="Rendering Prov Taxonomy" SortExpression="rend_prov_taxonomy"
                                                    CurrentFilterFunction="StartsWith" UniqueName="rend_prov_taxonomy">
                                                    <ItemStyle Width="170px" />
                                                    <HeaderStyle Width="170px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="preAuthNo" FilterControlAltText="Filter preAuthNo column" FilterControlWidth="70%"
                                                    HeaderText="Authorization #" SortExpression="preAuthNo" CurrentFilterFunction="StartsWith" ItemStyle-Wrap="true" UniqueName="preAuthNo">
                                                    <ItemStyle Width="130px" />
                                                    <HeaderStyle Width="130px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="athTrainer" FilterControlAltText="Filter athTrainer column"
                                                    FilterControlWidth="70%" HeaderText="Ath Trainer" SortExpression="athTrainer"
                                                    UniqueName="athTrainer" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Width="90px" Wrap="true" />
                                                    <HeaderStyle Width="90px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="creationDate" FilterControlAltText="Filter creationDate column"
                                                    FilterControlWidth="70%" HeaderText="Creation Date" SortExpression="creationDate" DataType="System.DateTime"
                                                    UniqueName="creationDate" CurrentFilterFunction="EqualTo">
                                                    <ItemStyle Width="90px" VerticalAlign="Top" />
                                                    <HeaderStyle Width="90px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="EDIFirstSentDate" FilterControlAltText="Filter EDIFirstSentDate column"
                                                    DataType="System.DateTime" FilterControlWidth="70%" HeaderText="First Submit Date"
                                                    SortExpression="EDIFirstSentDate" UniqueName="EDIFirstSentDate" CurrentFilterFunction="EqualTo">
                                                    <ItemStyle Width="90px" VerticalAlign="Top" />
                                                    <HeaderStyle Width="90px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="EDILastSentDate" FilterControlAltText="Filter EDILastSentDate column"
                                                    DataType="System.DateTime" FilterControlWidth="70%" HeaderText="Last Submit Date"
                                                    SortExpression="EDILastSentDate" UniqueName="EDILastSentDate" CurrentFilterFunction="EqualTo">
                                                    <ItemStyle Width="90px" VerticalAlign="Top" />
                                                    <HeaderStyle Width="90px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn DataField="CarrierName" FilterControlAltText="Filter CarrierName column"
                                                    FilterControlWidth="70%" HeaderText="Last Billed Carrier" SortExpression="CarrierName"
                                                    CurrentFilterFunction="StartsWith" UniqueName="CarrierName">
                                                    <ClientItemTemplate>
                                                   <a style="color: blue" Title="Last Billed Carrier" href="javascript:void(0);"> #= CarrierName # </a>
                                                    </ClientItemTemplate>
                                                    <ItemStyle Width="450px" VerticalAlign="Top" />
                                                    <HeaderStyle Width="450px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="ClmPayerCtrlNum" FilterControlAltText="Filter ClmPayerCtrlNum column"
                                                    FilterControlWidth="70%" HeaderText="Payer Control #" SortExpression="ClmPayerCtrlNum"
                                                    CurrentFilterFunction="StartsWith" UniqueName="ClmPayerCtrlNum">
                                                    <ItemStyle Width="170px" />
                                                    <HeaderStyle Width="170px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn DataField="manual_entry" FilterControlAltText="Filter manual_entry column"
                                                    HeaderText="Manual Claim?" SortExpression="manual_entry" UniqueName="manual_entry"
                                                    FilterControlWidth="70%" DataType="System.Boolean">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbmanualEntry" runat="server" OnClientSelectedIndexChanged="rcbmanualEntry_OnClientSelectedIndexChanged"
                                                            Width="50px" OnClientKeyPressing="Flag_OnClientKeyPressing" Filter="StartsWith"
                                                            SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("manual_entry").CurrentFilterValue %>'
                                                            AutoPostBack="false" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbmanualEntry" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbmanualEntry_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("manual_entry", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("manual_entry", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <ClientItemTemplate>
                                                        <input type="checkbox" id="ipmanualEntry" runat="server" onclick="return false;"></input>
                                                    </ClientItemTemplate>
                                                    <ItemStyle Width="75px" HorizontalAlign="Center" />
                                                    <HeaderStyle Width="75px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="nutrition_claim_flag" FilterControlAltText="Filter nutrition_claim_flag column"
                                                    HeaderText="Nutrition Claim?" SortExpression="nutrition_claim_flag" UniqueName="nutrition_claim_flag"
                                                    FilterControlWidth="70%" DataType="System.Boolean">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbnutritionclaim" runat="server" OnClientSelectedIndexChanged="rcbnutritionclaim_OnClientSelectedIndexChanged"
                                                            Width="50px" OnClientKeyPressing="Flag_OnClientKeyPressing" Filter="StartsWith"
                                                            SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("manual_entry").CurrentFilterValue %>'
                                                            AutoPostBack="false" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbnutritionclaim" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbnutritionclaim_OnClientSelectedIndexChanged(sender, args) {
                                                                     var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");    
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("nutrition_claim_flag", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("nutrition_claim_flag", args.get_item().get_value(), "EqualTo");

                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <ClientItemTemplate>
                                                        <input type="checkbox" id="ipnutritionclaim" runat="server" onclick="return false;"></input>
                                                    </ClientItemTemplate>
                                                    <ItemStyle Width="75px" HorizontalAlign="Center" />
                                                    <HeaderStyle Width="75px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                    UniqueName="CorrectedIcon" AllowFiltering="false" AllowSorting="false">
                                                    <ClientItemTemplate>
                                                    <img id="imgbtnCorrected" src="../Picture/Corrected_Icon.png" width="20px" style="cursor: pointer"
                                                                        height="20px" title="Corrected"/>
                                                    </ClientItemTemplate>
                                                    <HeaderStyle Width="30px"></HeaderStyle>
                                                    <ItemStyle Width="30px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="CorrectedFlag" FilterControlAltText="Filter CorrectedFlag column"
                                                    HeaderText="Corrected?" SortExpression="CorrectedFlag" UniqueName="CorrectedFlag"
                                                    FilterControlWidth="70%" DataType="System.Boolean">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbCorrected" runat="server" OnClientSelectedIndexChanged="rcbCorrected_OnClientSelectedIndexChanged"
                                                            Width="50px" OnClientKeyPressing="Flag_OnClientKeyPressing" Filter="StartsWith"
                                                            AutoPostBack="false" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbCorrectedFlag" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbCorrected_OnClientSelectedIndexChanged(sender, args) {
                                                                     var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("CorrectedFlag", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("CorrectedFlag", args.get_item().get_value(), "EqualTo");

                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <ClientItemTemplate>
                                                  <input type="checkbox" id="ipCorrectedFlag" runat="server" onclick="return false;"></input>
                                                    </ClientItemTemplate>
                                                    <ItemStyle Width="75px" HorizontalAlign="Center" />
                                                    <HeaderStyle Width="75px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="CorrectedNote" FilterControlAltText="Filter CorrectedNote column"
                                                    FilterControlWidth="70%" HeaderText="Corrected Notes" SortExpression="CorrectedNote"
                                                    CurrentFilterFunction="StartsWith" UniqueName="CorrectedNote">
                                                    <ItemStyle Width="300px" />
                                                    <HeaderStyle Width="300px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn AllowFiltering="false" AllowSorting="false" Display="true"
                                                    UniqueName="Deny">
                                                    <ClientItemTemplate>
                                                    <img id="imgbtnDeny" src="../Picture/Deny.png" width="20px" style="cursor: pointer"
                                                                        height="20px" title="Deny"/>
                                                    </ClientItemTemplate>
                                                    <ItemStyle Width="30px" HorizontalAlign="Left" />
                                                    <HeaderStyle Width="30px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                    UniqueName="Cancel" AllowFiltering="false" AllowSorting="false">
                                                    <ClientItemTemplate>
                                                     <img id="imgbtnCancel" src="../Picture/Cancel_Button.png" width="20px" style="cursor: pointer"
                                                                        height="20px" title="Cancel"></img>
                                                    </ClientItemTemplate>
                                                    <HeaderStyle Width="30px"></HeaderStyle>
                                                    <ItemStyle Width="30px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="Cov_Clm_Bch_Id" HeaderText="Covid Batch Id" FilterControlAltText="Filter Cov_Clm_Bch_Id column"
                                                    FilterControlWidth="70%" SortExpression="Cov_Clm_Bch_Id"
                                                    CurrentFilterFunction="StartsWith" UniqueName="Cov_Clm_Bch_Id">
                                                    <ItemStyle Width="90px" HorizontalAlign="Right" />
                                                    <HeaderStyle Width="90px" />
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                        </MasterTableView>
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="True"></HeaderStyle>
                                        <ItemStyle VerticalAlign="Top"></ItemStyle>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td colspan="2" align="center">
                        <table>
                            <tr>
                                <td>
                                    <telerik:RadButton ID="rbUTAB" runat="server" Text="UTAB" Width="90px" OnClientClicked="rbUTAB_OnClientClicked"
                                        Style="text-align: center;" AutoPostBack="false">
                                    </telerik:RadButton>
                                </td>
                                <td>
                                    <telerik:RadButton ID="rbProcess" runat="server" Text="Process" Width="90px" OnClientClicking="rbProcess_OnClientClicking"
                                        AutoPostBack="false" OnClientClicked="rbProcess_OnClientClicked" Style="text-align: center;">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td colspan="2" style="vertical-align: top">
                        <table id="tbErrorcci" runat="server" width="100%;" style="table-layout: fixed;">
                            <tr>
                                <td style="width: 50%; vertical-align: top;">
                                    <table id="tblamdcodes" runat="server" style="table-layout: fixed;" width="100%;">
                                        <tr>
                                            <td style="vertical-align: top">
                                                <telerik:RadGrid ID="rgAmdDXCode" runat="server" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                    Width="100%">
                                                    <ClientSettings>
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                        <ClientEvents OnRowDataBound="rgAmdDXCode_OnRowDataBound" OnCommand="function() {}" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" ClientDataKeyNames="DX_CODE, DX_CODE_2, DX_CODE_3, DX_CODE_4, DX_CODE_5, DX_CODE_6, DX_CODE_7, DX_CODE_8, DX_CODE_9, DX_CODE_10, DX_CODE_11, DX_CODE_12">
                                                        <CommandItemTemplate>
                                                            <table width="100%">
                                                                <tr>
                                                                    <td style="width: 6px;"></td>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:Label ID="lblDiagnosis" runat="server" Text="Diagnosis" SkinID="NoBold"></asp:Label>
                                                                    </td>
                                                                    <td align="right" width="5%" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefreshDiagnosis" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefreshDiagnosis_OnClientClick(this);" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridBoundColumn DataField="ICD_TYPE" HeaderText="Type" UniqueName="ICD_TYPE">
                                                                <ItemStyle Width="45px" />
                                                                <HeaderStyle Width="45px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="DX_CODE" HeaderText="DX 1" UniqueName="DX_CODE">
                                                                <ItemStyle Width="60px" />
                                                                <HeaderStyle Width="60px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="DX_CODE_2" HeaderText="DX 2" UniqueName="DX_CODE_2">
                                                                <ItemStyle Width="60px" />
                                                                <HeaderStyle Width="60px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="DX_CODE_3" HeaderText="DX 3" UniqueName="DX_CODE_3">
                                                                <ItemStyle Width="60px" />
                                                                <HeaderStyle Width="60px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="DX_CODE_4" HeaderText="DX 4" UniqueName="DX_CODE_4">
                                                                <ItemStyle Width="60px" />
                                                                <HeaderStyle Width="60px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="DX_CODE_5" HeaderText="DX 5" UniqueName="DX_CODE_5">
                                                                <ItemStyle Width="60px" />
                                                                <HeaderStyle Width="60px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="DX_CODE_6" HeaderText="DX 6" UniqueName="DX_CODE_6">
                                                                <ItemStyle Width="60px" />
                                                                <HeaderStyle Width="60px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="DX_CODE_7" HeaderText="DX 7" UniqueName="DX_CODE_7">
                                                                <ItemStyle Width="60px" />
                                                                <HeaderStyle Width="60px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="DX_CODE_8" HeaderText="DX 8" UniqueName="DX_CODE_8">
                                                                <ItemStyle Width="60px" />
                                                                <HeaderStyle Width="60px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="DX_CODE_9" HeaderText="DX 9" UniqueName="DX_CODE_9">
                                                                <ItemStyle Width="60px" />
                                                                <HeaderStyle Width="60px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="DX_CODE_10" HeaderText="DX 10" UniqueName="DX_CODE_10">
                                                                <ItemStyle Width="60px" />
                                                                <HeaderStyle Width="60px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="DX_CODE_11" HeaderText="DX 11" UniqueName="DX_CODE_11">
                                                                <ItemStyle Width="60px" />
                                                                <HeaderStyle Width="60px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="DX_CODE_12" HeaderText="DX 12" UniqueName="DX_CODE_12">
                                                                <ItemStyle Width="60px" />
                                                                <HeaderStyle Width="60px" />
                                                            </telerik:GridBoundColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="vertical-align: top">
                                                <telerik:RadGrid ID="rgAMDProcCodes" runat="server" HeaderStyle-Font-Bold="true"
                                                    HeaderStyle-HorizontalAlign="Center" Width="100%">
                                                    <ValidationSettings ValidationGroup="valProcCodes" />
                                                    <ClientSettings>
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                        <Selecting AllowRowSelect="true" />
                                                        <ClientEvents OnRowDataBound="rgAMDProcCodes_OnRowDataBound"
                                                            OnBatchEditCellValueChanged="rgAMDProcCodes_OnBatchEditCellValueChanged" OnRowSelected="rgAMDProcCodes_OnRowSelected"
                                                            OnBatchEditOpening="rgAMDProcCodes_OnBatchEditOpening" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" Width="100%"
                                                        ClientDataKeyNames="ModCode,ModCode2,ModCode3,ModCode4,PrcCode,Units,AmountCharged,DXSequence,ExcludeFlag,PMVisitProcID,ClmDetID, ClaimSource"
                                                        EditMode="Batch" BatchEditingSettings-OpenEditingEvent="MouseUp" BatchEditingSettings-EditType="Row">
                                                        <CommandItemTemplate>
                                                            <table width="100%">
                                                                <tr>
                                                                    <td style="width: 20px">
                                                                        <asp:ImageButton ID="ibProcSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                                            OnClientClick="return ibProcSaveChanges_Click(this)" ToolTip="Save changes" />
                                                                    </td>
                                                                    <td style="width: 75px; white-space: nowrap;">
                                                                        <asp:LinkButton ID="lnkibProcSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibProcSaveChanges_Click(this)"></asp:LinkButton>
                                                                    </td>
                                                                    <td style="width: 20px">
                                                                        <asp:ImageButton ID="ibProcCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                            OnClientClick="return ibProcCancelChanges_OnClientClick(this);" ToolTip="Cancel changes" />
                                                                    </td>
                                                                    <td align="left" style="white-space: nowrap;">
                                                                        <asp:LinkButton ID="lnkProcCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibProcCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            OnClientClick="return imgRefresh_OnClientClick(this);" Width="18px" Height="18px"
                                                                            ToolTip="Refresh" CommandName="RebindGrid" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" AllowSorting="true"
                                                                UniqueName="Allocation">
                                                                <ClientItemTemplate>
                                                    <img id="imgAllocation" runat="server" width="20px" height="20px" style="cursor: pointer" title="View Allocation" src="../Picture/Allocation.png" />
                                                                </ClientItemTemplate>
                                                                <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                                <HeaderStyle Width="30px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="PrcCode" FilterControlAltText="Filter PrcCode column"
                                                                HeaderText="CPT" SortExpression="PrcCode" UniqueName="PrcCode" FilterControlWidth="70%">
                                                                <ClientItemTemplate>
                                                       #=PrcCode#
                                                                </ClientItemTemplate>
                                                                <ItemStyle Width="70px" />
                                                                <HeaderStyle Width="70px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridBoundColumn DataField="ModCode" FilterControlAltText="Filter ModCode column"
                                                                HeaderText="Mod 1" SortExpression="ModCode" UniqueName="ModCode">
                                                                <ItemStyle Width="50px" />
                                                                <HeaderStyle Width="50px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="ModCode2" FilterControlAltText="Filter ModCode2 column"
                                                                HeaderText="Mod 2" SortExpression="ModCode2" UniqueName="ModCode2">
                                                                <ItemStyle Width="50px" />
                                                                <HeaderStyle Width="50px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="ModCode3" FilterControlAltText="Filter ModCode3 column"
                                                                HeaderText="Mod 3" SortExpression="ModCode3" UniqueName="ModCode3">
                                                                <ItemStyle Width="50px" />
                                                                <HeaderStyle Width="50px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="ModCode4" FilterControlAltText="Filter ModCode4 column"
                                                                HeaderText="Mod 4" SortExpression="ModCode4" UniqueName="ModCode4">
                                                                <ItemStyle Width="50px" />
                                                                <HeaderStyle Width="50px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridTemplateColumn DataField="Units" DataType="System.Int32" FilterControlAltText="Filter Units column"
                                                                HeaderText="Units" SortExpression="Units" UniqueName="Units">
                                                                <EditItemTemplate>
                                                                    <telerik:RadNumericTextBox ID="rntbProcUnits" runat="server" NumberFormat-DecimalDigits="0"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        MaxLength="4" Width="80%" NumberFormat-GroupSeparator="">
                                                                    </telerik:RadNumericTextBox>
                                                                    <asp:Label ID="lblProcUnits" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                    <asp:RequiredFieldValidator ID="rfvProcUnits" runat="server" ControlToValidate="rntbProcUnits"
                                                                        Display="Dynamic" ErrorMessage="<br>Please enter Units" ForeColor="Red" ValidationGroup="valProcCodes"></asp:RequiredFieldValidator>
                                                                    <asp:RangeValidator ID="rvProcCodes" runat="server" ControlToValidate="rntbProcUnits"
                                                                        ValidationGroup="valProcCodes" ErrorMessage="<br>Please enter valid units" MinimumValue="0"
                                                                        MaximumValue="9999" Display="Dynamic" ForeColor="Red"></asp:RangeValidator>
                                                                </EditItemTemplate>
                                                                <ClientItemTemplate>
                                                                #=Units#
                                                                </ClientItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                                <ItemStyle VerticalAlign="Top" Width="80px" Wrap="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="AmountCharged" DataType="System.Int32" FilterControlAltText="Filter AmountCharged column"
                                                                HeaderText="Charge" SortExpression="AmountCharged" UniqueName="AmountCharged">
                                                                <EditItemTemplate>
                                                                    <telerik:RadNumericTextBox ID="rntbAmtChrg" runat="server" NumberFormat-DecimalDigits="2"
                                                                        MinValue="0" Style="text-align: right" Type="Currency" Value="0" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        MaxLength="13" Culture="en-US" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </telerik:RadNumericTextBox>
                                                                    <asp:Label ID="lblAmtChrg" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                    <asp:RequiredFieldValidator ID="rfvrAmtChrg" runat="server" ControlToValidate="rntbAmtChrg"
                                                                        Display="Dynamic" ErrorMessage="<br>Please enter Charge" ForeColor="Red" ValidationGroup="valProcCodes"></asp:RequiredFieldValidator>
                                                                    <asp:RangeValidator ID="rvAmtChrg" runat="server" ControlToValidate="rntbAmtChrg"
                                                                        ValidationGroup="valProcCodes" ErrorMessage="<br>Please enter valid Charge" MinimumValue="0"
                                                                        MaximumValue="9999999999.99" Display="Dynamic" Type="Double" ForeColor="Red"></asp:RangeValidator>
                                                                </EditItemTemplate>
                                                                <ClientItemTemplate>
                                                                #=AmountCharged#
                                                                </ClientItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                                <ItemStyle VerticalAlign="Top" Width="120px" Wrap="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="DXSequence" DataType="System.Int32" FilterControlAltText="Filter DXSequence column"
                                                                HeaderText="DX Seq" SortExpression="DXSequence" UniqueName="DXSequence">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblEditDxSequence" runat="server" SkinID="NoBold"></asp:Label>
                                                                </EditItemTemplate>
                                                                <ClientItemTemplate>
                                                                #=DXSequence#
                                                                </ClientItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="60px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="athTrainer" DataType="System.Int32" FilterControlAltText="Filter athTrainer column "
                                                                HeaderText="Ath Trainer" SortExpression="athTrainer" UniqueName="athTrainer">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblEditathTrainer" runat="server" SkinID="NoBold"></asp:Label>
                                                                </EditItemTemplate>
                                                                <ClientItemTemplate>
                                                                #=athTrainer#
                                                                </ClientItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="creationDate" FilterControlAltText="Filter creationDate column"
                                                                HeaderText="Creation Date" SortExpression="creationDate" UniqueName="creationDate">
                                                                <ClientItemTemplate>
                                                                #=creationDate#
                                                                </ClientItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                                <ItemStyle VerticalAlign="Top" Width="90px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridCheckBoxColumn HeaderText="Excl?" UniqueName="ExcludeFlag" DataField="ExcludeFlag"
                                                                DataType="System.Boolean">
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                            </telerik:GridCheckBoxColumn>
                                                            <telerik:GridBoundColumn DataField="ClaimSource" FilterControlAltText="Filter ClaimSource column"
                                                                HeaderText="" SortExpression="ClaimSource" UniqueName="ClaimSource">
                                                                <ItemStyle Width="0px" />
                                                                <HeaderStyle Width="0px" />
                                                            </telerik:GridBoundColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                    <HeaderStyle Font-Bold="True"></HeaderStyle>
                                                </telerik:RadGrid>
                                                <telerik:RadListBox ID="rlbAmdProcCodes" runat="server" Style="display: none">
                                                </telerik:RadListBox>
                                                <asp:SqlDataSource ID="sdsOrgUsersClaim" runat="server" ProviderName="System.Data.OracleClient"
                                                    SelectCommand="SELECT
	ou.username
    , ou.org_usr_id
FROM
	organization_users ou 
WHERE
    ou.username IN ( 'ECS', :P_USER_NAME )
	OR EXISTS ( SELECT 1 FROM amd_routing_rules WHERE org_usr_id = ou.org_usr_id )
ORDER BY 
	ou.username">
                                                    <SelectParameters>
                                                        <asp:Parameter Name="P_USER_NAME" Type="String" DefaultValue="" />
                                                    </SelectParameters>
                                                </asp:SqlDataSource>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                                <td style="width: 50%; vertical-align: top;">
                                    <table id="tblcptcode" width="100%;" runat="server" style="table-layout: fixed;">
                                        <tr>
                                            <td style="vertical-align: top">
                                                <telerik:RadGrid ID="rgErrorDesc" runat="server" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                    AllowFilteringByColumn="false" AllowSorting="true" Width="100%">
                                                    <ClientSettings>
                                                        <ClientEvents OnCommand="rgErrorsDesc_OnCommand" OnRowDataBound="rgErrorDesc_OnRowDataBound" />
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        <Selecting AllowRowSelect="true" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                        ClientDataKeyNames="AmdClmHdrID">
                                                        <CommandItemSettings RefreshText="" />
                                                        <CommandItemTemplate>
                                                            <table width="100%">
                                                                <tr>
                                                                    <td style="width: 6px;"></td>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:Label ID="lblErrordesc" runat="server" Text="Errors" SkinID="NoBold"></asp:Label>
                                                                    </td>
                                                                    <td align="right" width="5%" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefreshError" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshError_OnClientClick(this);" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridBoundColumn DataField="ErrorDesc" HeaderText="Description" SortExpression="ErrorDesc"
                                                                UniqueName="ErrorDesc" AllowSorting="true" AllowFiltering="false">
                                                                <ItemStyle Width="100px" VerticalAlign="Top" />
                                                                <HeaderStyle Width="100px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="ErrorText" HeaderText="Error Text" SortExpression="ErrorText"
                                                                UniqueName="ErrorText" AllowFiltering="false" AllowSorting="true">
                                                                <ItemStyle Width="100px" VerticalAlign="Top" />
                                                                <HeaderStyle Width="100px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="Resolution" HeaderText="Resolution" SortExpression="Resolution"
                                                                UniqueName="Resolution" AllowFiltering="false" AllowSorting="true">
                                                                <ItemStyle Width="180px" VerticalAlign="Top" />
                                                                <HeaderStyle Width="180px" />
                                                            </telerik:GridBoundColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top">
                                                <telerik:RadGrid ID="rgCciEditMade" runat="server" HeaderStyle-Font-Bold="true" AllowSorting="true" AllowFilteringByColumn="false"
                                                    HeaderStyle-HorizontalAlign="center" Width="100%">
                                                    <ClientSettings>
                                                        <ClientEvents OnCommand="rgCciEditMade_OnCommand" OnRowDataBound="rgCciEditMade_OnRowDataBound" />
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        <Selecting AllowRowSelect="true" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                        Width="100%" ClientDataKeyNames="AmdClmHdrID">
                                                        <CommandItemSettings RefreshText="" />
                                                        <CommandItemTemplate>
                                                            <table width="100%">
                                                                <tr>
                                                                    <td style="width: 6px;"></td>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:Label ID="lblCCIEdit" runat="server" Text="CCI Edits Made" SkinID="NoBold"></asp:Label>
                                                                    </td>
                                                                    <td align="right" width="5%" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefreshcci" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshcci_OnClientClick(this);" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridBoundColumn DataField="edit_made" HeaderText="Edit made" SortExpression="edit_made" UniqueName="edit_made">
                                                                <ItemStyle Width="100px" VerticalAlign="Top" />
                                                                <HeaderStyle Width="100px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="edit_reason" HeaderText="Edit reason" SortExpression="edit_reason" UniqueName="edit_reason">
                                                                <ItemStyle Width="180px" VerticalAlign="Top" />
                                                                <HeaderStyle Width="180px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridDateTimeColumn DataField="edit_date" DataType="System.DateTime" HeaderText="Edit date"
                                                                SortExpression="edit_date" PickerType="None" UniqueName="edit_date">
                                                                <ItemStyle Width="100px" VerticalAlign="Top" />
                                                                <HeaderStyle Width="100px" />
                                                            </telerik:GridDateTimeColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td style="width: 100%;">
                        <telerik:RadWindow ID="rwInsurance" runat="server" Modal="true" Height="850px" KeepInScreenBounds="true"
                            Behaviors="Close, Move" Width="930px" VisibleStatusbar="false" OnClientShow="rwInsurance_OnClientShow"
                            OnClientBeforeClose="rwInsurance_OnClientBeforeClose">
                            <ContentTemplate>
                                <div id="divInsurance" runat="server">
                                    <UC:ucInsuranceInfo ID="ucInsuranceInfo" runat="server" />
                                </div>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <asp:Button ID="btnViewAtt" runat="server" Style="display: none" />
            <UC:ucVWAttachments ID="ucVWAttachments" runat="server" />
            <asp:HiddenField ID="hfGroupId" runat="server" />
            <asp:HiddenField ID="hfERAFlagRecIdEraId" runat="server" />
            <asp:HiddenField ID="hfReqContext" runat="server" />
            <asp:HiddenField ID="hfAMDClmHdrID" runat="server" />
            <asp:HiddenField ID="hfDOS" runat="server" />
            <telerik:RadWindow ID="rwUTAB" runat="server" AutoSize="true" Behaviors="Close, Move"
                VisibleStatusbar="false" Modal="true" OnClientClose="rwUTAB_OnClientClose" KeepInScreenBounds="true">
                <ContentTemplate>
                    <table id="tblUTABNotes" runat="server">
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblNotes" runat="server" Text="Notes "></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbUTABNotes" runat="server" Rows="7" Width="500px" TextMode="MultiLine"
                                    MaxLength="4000">
                                </telerik:RadTextBox>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvNotes" runat="server" ControlToValidate="rtbUTABNotes"
                                    ValidationGroup="vgUTAB" ErrorMessage="Please enter Error notes" ForeColor="Red"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblNotesStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="2" align="right">
                                <telerik:RadButton ID="rbSaveUTABNotes" runat="server" Text="Save" ValidationGroup="vgUTAB"
                                    AutoPostBack="false" OnClientClicked="rbSaveUTABNotes_OnClientClicked" OnClientClicking="rbSaveUTABNotes_OnClientClicking"
                                    Width="90px" Style="text-align: center;">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwCorrectedClaim" runat="server" Behaviors="Move" VisibleStatusbar="false"
                Width="510px" Height="150px" Modal="true" KeepInScreenBounds="true">
                <ContentTemplate>
                    <table id="tblCorrectedClaim" runat="server">
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblPayerClmNo" runat="server" Text="Payer Control#"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbPayerCtrlNo" runat="server" MaxLength="38" Width="300px">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top">&nbsp;
                            <asp:Label ID="lblCkCorrectedClaim" runat="server" Text="Corrected?"></asp:Label>
                            </td>
                            <td valign="top">
                                <asp:CheckBox ID="cbCorrectedFlag" runat="server" Checked='<%# If(Eval("corrected_flag") Is DBNull.Value, "True", IIF(Eval("corrected_flag") = "Y", "True", "False")) %>' />
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblCrtdNotes" runat="server" Text="Notes"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbCrtdNotes" runat="server" MaxLength="80" Width="300px"
                                    TextMode="MultiLine" Rows="2">
                                </telerik:RadTextBox>
                            </td>
                             <td valign="top">&nbsp;
                            <asp:Label ID="lblVoidInsClaim" runat="server" Text="Void Carrier Claim?"></asp:Label>
                            </td>
                            <td valign="top">
                                <asp:CheckBox ID="cbVoidInsClmFlag" runat="server" Checked='<%# If(Eval("void_ins_claim_flag") Is DBNull.Value, "True", IIf(Eval("void_ins_claim_flag") = "Y", "True", "False")) %>' />
                            </td>
                        </tr>
                        <tr>
                            <td align="center" colspan="2">
                                <asp:ImageButton ID="imgBtnSaveCorrected" runat="server" Text="Save" ToolTip="Save"
                                    OnClientClick="return imgBtnSaveCorrected_OnClientClick(this);" ImageUrl="~/Picture/Update.gif"
                                    ValidationGroup="vgCorrectedClaim"></asp:ImageButton>
                                <asp:ImageButton ID="imgBtnCancelCorrected" runat="server" Text="Cancel" OnClientClick="return imgBtnCancelCorrected_OnClientClick(this);"
                                    ToolTip="Cancel" ImageUrl="~/Picture/Cancel.gif"></asp:ImageButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwErrorText" runat="server" Behaviors="Move" VisibleStatusbar="false"
                OnClientShow="rwErrorText_OnClientShow" Width="1090px" Height="380px" Modal="true"
                KeepInScreenBounds="true">
                <ContentTemplate>
                    <table id="tblErrorText" runat="server" style="border-right: #cbdff2 1px solid; border-top: #cbdff2 1px solid; border-left: #cbdff2 1px solid; border-bottom: #cbdff2 1px solid;">
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td style="width: 50px">
                                            <asp:Label ID="lblEGrpNum" runat="server" Text="School#" wrap="false"></asp:Label>
                                        </td>
                                        <td style="width: 120px">
                                            <telerik:RadTextBox ID="rtbEGrpNum" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                MaxLength="60" Width="100px" runat="server" ReadOnly="true" Enabled="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 90px">
                                            <asp:Label ID="lblEClaimSource" runat="server" Text="Claim Source" wrap="false"></asp:Label>
                                        </td>
                                        <td style="width: 120px">
                                            <telerik:RadTextBox ID="rtbEClaimSource" Style="text-transform: uppercase;" MaxLength="60"
                                                Width="100px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" Enabled="true"
                                                runat="server">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 70px">
                                            <asp:Label ID="lblEClmHdrId" onKeyDown="preventBackspace();" runat="server" wrap="false"
                                                Text="Clm Hdr ID"></asp:Label>
                                        </td>
                                        <td style="width: 120px">
                                            <telerik:RadTextBox ID="rtbEClmHdrId" Style="text-transform: uppercase;" MaxLength="40"
                                                Width="100px" Enabled="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                runat="server" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 40px">
                                            <asp:Label ID="lblEName" onKeyDown="preventBackspace();" wrap="false" runat="server"
                                                Text="Name"> </asp:Label>
                                        </td>
                                        <td style="width: 410px">
                                            <telerik:RadTextBox ID="rtbEName" Style="text-transform: uppercase;" runat="server"
                                                onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" Width="410px">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td style="width: 50px">
                                            <asp:Label ID="lblEDos" runat="server" wrap="false" Text="DOS"> </asp:Label>
                                        </td>
                                        <td style="width: 120px">
                                            <telerik:RadTextBox ID="rtbEDOS" Style="text-transform: uppercase;" MaxLength="2"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                runat="server" ReadOnly="true" Width="100px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 90px">
                                            <asp:Label ID="lblETotalCharge" runat="server" wrap="false" Text="Total Charge"> </asp:Label>
                                        </td>
                                        <td style="width: 120px">
                                            <telerik:RadTextBox ID="rtbETotalCharge" Style="text-transform: uppercase;" MaxLength="10"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Width="100px"
                                                runat="server" EnabledStyle-HorizontalAlign="Right">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 120px">
                                            <asp:Label ID="lblLastBilledCarrier" runat="server" wrap="false" Text="Last Billed Carrier"> </asp:Label>
                                        </td>
                                        <td style="width: 527px">
                                            <telerik:RadTextBox ID="rtbELastBilledCarrier" Style="text-transform: uppercase;"
                                                onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="10" ReadOnly="true"
                                                Width="527px" runat="server">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table style="width: 77%">
                                    <tr>
                                        <td style="width: 90px">
                                            <asp:Label ID="lblRenderingProvName" runat="server" wrap="false" Text="Rendering Prov Name"
                                                Width="130px"> </asp:Label>
                                        </td>
                                        <td style="width: 90px">
                                            <telerik:RadTextBox ID="rtbRenderingProvName" Style="text-transform: uppercase;"
                                                onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="10" ReadOnly="true"
                                                Width="345px" runat="server">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 65px">
                                            <asp:Label ID="lblAthTrainer" onKeyDown="preventBackspace();" runat="server" wrap="false"
                                                Text="Ath Trainer" Width="65px"></asp:Label>
                                        </td>
                                        <td style="width: 210px">
                                            <telerik:RadTextBox ID="rtbAthTrainer" Style="text-transform: uppercase;" onkeydown="PreventBackSpaceTemp(this, event);"
                                                runat="server" MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true"
                                                Width="210px">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table style="width: 63%; height: 35px;">
                                    <tr>
                                        <td style="width: 80px">
                                            <asp:Label ID="lblCreationDate" onKeyDown="preventBackspace();" runat="server" wrap="false"
                                                Text="Creation Date" Width="80px"></asp:Label>
                                        </td>
                                        <td style="width: 112px">
                                            <telerik:RadTextBox ID="rtbCreationDate" Style="text-transform: uppercase;" onkeydown="PreventBackSpaceTemp(this, event);"
                                                runat="server" MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true"
                                                Width="100px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 100px">
                                            <asp:Label ID="lblFirstSubmitDate" runat="server" wrap="false" Text="First Submit Date"
                                                Width="100px"> </asp:Label>
                                        </td>
                                        <td style="width: 112px">
                                            <telerik:RadTextBox ID="rtbFirstSubmitDate" Style="text-transform: uppercase;" MaxLength="2"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                runat="server" ReadOnly="true" Width="100px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 100px">
                                            <asp:Label ID="lblELastSubmitDate" runat="server" wrap="false" Text="Last Submit Date"
                                                Width="100px"> </asp:Label>
                                        </td>
                                        <td style="width: 80px">
                                            <telerik:RadTextBox ID="rtbELastSubmitDate" Style="text-transform: uppercase;" MaxLength="2"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                runat="server" ReadOnly="true" Width="100px">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td id="tdArCategory" style="width: 125px">
                                            <asp:Label ID="lbArCategory" onKeyDown="preventBackspace();" runat="server" wrap="false"
                                                Text="Current AR Category"></asp:Label>
                                        </td>
                                        <td style="width: 120px">
                                            <telerik:RadTextBox ID="rtbArcategory" onkeydown="PreventBackSpaceTemp(this, event);"
                                                runat="server" MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true"
                                                Width="120px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td id="tdArCategoryAge" style="width: 145px">
                                            <asp:Label ID="lbArCategoryAge" onKeyDown="preventBackspace();" runat="server" wrap="false"
                                                Text="Current AR Category Age"></asp:Label>
                                        </td>
                                        <td align="right" style="width: 128px">
                                            <telerik:RadTextBox ID="rtbArcategoryAge" onkeydown="PreventBackSpaceTemp(this, event);"
                                                runat="server" MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true"
                                                Width="120px" EnabledStyle-HorizontalAlign="Right">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td id="tdArOwner" style="width: 110px">
                                            <asp:Label ID="lbArOwner" onKeyDown="preventBackspace();" runat="server" wrap="false"
                                                Text="Current AR Owner"></asp:Label>
                                        </td>
                                        <td valign="middle" style="width: 122px">
                                            <telerik:RadTextBox ID="rtbArOwner" onkeydown="PreventBackSpaceTemp(this, event);"
                                                runat="server" MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true"
                                                Width="120px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 93px" valign="middle">
                                            <asp:Label ID="lblAuthorization" onkeydown="preventBackspace();"
                                                runat="server" wrap="false" Text="Authorization #"> </asp:Label>
                                        </td>
                                        <td style="width: 155px" valign="top">
                                            <telerik:RadTextBox ID="rtbAuthorization" runat="server" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);" Width="177px" TextMode="Multiline"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td style="width: 93px" valign="top">
                                            <asp:Label ID="lblBillingProv" onkeydown="preventBackspace();" runat="server" wrap="false" Text="Billing Provider"></asp:Label>
                                        </td>
                                        <td style="width: 103px" valign="top">
                                            <telerik:RadTextBox ID="rtbBillingProv" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"></telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table id="tblStatusClaim" runat="server" style="border-right: #cbdff2 1px solid; border-top: #cbdff2 1px solid; border-left: #cbdff2 1px solid; background-color: Aqua; border-bottom: #cbdff2 1px solid">
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td style="width: 100px" valign="top">
                                            <asp:Label ID="lblEPayerControl" onkeydown="PreventBackSpaceTemp(this, event);" runat="server"
                                                wrap="false" Text="Payer Control #"> </asp:Label>
                                        </td>
                                        <td style="width: 160px" valign="top">
                                            <telerik:RadTextBox ID="rtbEPayerControl" Style="text-transform: uppercase;" runat="server"
                                                onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="38" TabIndex="52" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="150px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 160px" valign="top">
                                            <asp:Label ID="lblRendProvTaxonomy" onkeydown="PreventBackSpaceTemp(this, event);"
                                                runat="server" wrap="false" Text="Rendering Prov Taxonomy"> </asp:Label>
                                        </td>
                                        <td style="width: 360px" valign="top">
                                            <telerik:RadTextBox ID="rtbRendProvTaxonomy" Style="text-transform: uppercase;" runat="server"
                                                onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="50" TabIndex="53" Width="360px"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td style="width: 70px" valign="top">
                                            <asp:Label ID="lblCorrected" runat="server" wrap="false" Text="Corrected?"> </asp:Label>
                                        </td>
                                        <td style="width: 25px" valign="top">
                                            <asp:CheckBox ID="cbEditCorrected" runat="server" SkinID="NoBold" TabIndex="54" />
                                        </td>
                                        <td valign="top" style="width: 100px">
                                            <asp:Label ID="lblCorrectedNotes" runat="server" wrap="false" Text="Corrected Notes"
                                                Enabled="false"> </asp:Label>
                                        </td>
                                        <td valign="top" style="width: 585px">
                                            <telerik:RadTextBox ID="rtbECorrectedNotes" Style="text-transform: uppercase;" MaxLength="80"
                                                TabIndex="55" onkeydown="PreventBackSpaceTemp(this, event);" Width="585px" runat="server">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td id="tdEditClaimStatus" runat="server" valign="top" style="width: 150px;">
                                            <asp:Label ID="lblEditStatus" onKeyDown="preventBackspace();" wrap="false" runat="server"
                                                Text="Status"> </asp:Label>
                                            <telerik:RadComboBox ID="rcbEditClaimStatus" runat="server" Width="95px" OnClientKeyPressing="Flag_OnClientKeyPressing"
                                                OnClientSelectedIndexChanged="rcbEditClaimStatus_OnClientSelectedIndexChanged"
                                                TabIndex="56" EnableLoadOnDemand="true" Filter="StartsWith" MarkFirstMatch="true"
                                                ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="NEW" Value="NEW" />
                                                    <telerik:RadComboBoxItem Text="READY" Value="READY" />
                                                    <telerik:RadComboBoxItem Text="ERROR" Value="ERROR" />
                                                    <telerik:RadComboBoxItem Text="SUBMITTED" Value="SUBMITTED" />
                                                    <telerik:RadComboBoxItem Text="RECONCILE" Value="RECONCILE" />
                                                    <telerik:RadComboBoxItem Text="COMPLETED" Value="COMPLETED" />
                                                    <telerik:RadComboBoxItem Text="UTAB" Value="UTAB" />
                                                    <telerik:RadComboBoxItem Text="CANCEL" Value="CANCEL" />
                                                    <telerik:RadComboBoxItem Text="RESET" Value="RESET" />
                                                    <telerik:RadComboBoxItem Text="HOLD" Value="HOLD" />
                                                    <telerik:RadComboBoxItem Text="RESUBMIT" Value="RESUBMIT" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td id="tdTextEditClaimStatus" runat="server" valign="top" style="width: 150px;">
                                            <asp:Label ID="lblEStatus" onKeyDown="preventBackspace();" wrap="false" runat="server"
                                                Width="40px" Text="Status"> </asp:Label>
                                            <telerik:RadTextBox ID="rtbEditClaimStatus" Style="text-transform: uppercase;" MaxLength="2"
                                                onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="56" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                runat="server" ReadOnly="true" Width="100px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top" style="width: 223px">
                                            <asp:Label ID="lblEUserName" runat="server" wrap="false" Text="User Name"> </asp:Label>
                                            <telerik:RadComboBox ID="rcbEditOrgUser" runat="server" Width="120px" DropDownWidth="350px"
                                                DataTextField="username" DataValueField="org_usr_id" DataSourceID="sdsOrgEditUser"
                                                TabIndex="57" OnClientKeyPressing="Flag_OnClientKeyPressing" Filter="StartsWith"
                                                MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                                                EnableLoadOnDemand="true">
                                                <HeaderTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblHUsrName" runat="server" Text="Username"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblHLName" runat="server" Text="Last Name"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblHFName" runat="server" Text="First Name"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblVUsrName" runat="server" SkinID="NoBold" Text='<%# Eval("username") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblVLName" runat="server" SkinID="NoBold" Text='<%# Eval("last_name") %>'></asp:Label>
                                                            </td>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblVFName" runat="server" SkinID="NoBold" Text='<%# Eval("first_name") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td id="tdRebillNotes" valign="top" style="width: 75px" runat="server">
                                            <asp:Label ID="lblRebillNotes" runat="server" wrap="false" Text="Rebill Notes" Enabled="false"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 585px">
                                            <telerik:RadTextBox ID="rtbRebillNotes" runat="server" Width="585px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                TabIndex="58" Rows="2" Style="text-transform: uppercase;" TextMode="MultiLine"
                                                MaxLength="4000">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="6" id="tdErrorText" valign="top" runat="server">
                                            <asp:Label ID="lblErrorText" runat="server" wrap="false" Text="Error Text" Height="40px"></asp:Label>
                                            <telerik:RadTextBox ID="rtbErrorText" runat="server" TextMode="MultiLine" Width="500px"
                                                TabIndex="59" Rows="2">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td align="center" style="width: 900px">
                                <asp:ImageButton ID="ibSaveErrorText" runat="server" Text="Save" ToolTip="Update"
                                    TabIndex="60" ImageUrl="~/Picture/Update.gif" OnClientClick="return ibSaveErrorText_OnClientClick(this);"
                                    ValidationGroup="vgErrorText"></asp:ImageButton>
                                <asp:ImageButton ID="ibCancelErrorText" runat="server" Text="Cancel" OnClientClick="return ibCancelErrorText_OnClientClick(this);"
                                    TabIndex="61" ToolTip="Cancel" ImageUrl="~/Picture/Cancel.gif"></asp:ImageButton>
                            </td>
                        </tr>
                    </table>
                    <asp:SqlDataSource ID="sdsOrgEditUser" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
	username
	, last_name
	, first_name
    , org_usr_id
FROM
	organization_users ou 
WHERE
	EXISTS ( SELECT 1 FROM amd_routing_rules WHERE org_usr_id = ou.org_usr_id )
ORDER BY 
	username"></asp:SqlDataSource>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwPMStudent" runat="server" AutoSize="true" Behaviors="Close, Move"
                OnClientClose="rwPMStudent_OnClientClose" Width="850px" VisibleStatusbar="false"
                Modal="true" KeepInScreenBounds="true">
                <ContentTemplate>
                    <div id="divStudent" runat="server">
                        <asp:Button ID="btnStudentInfo" runat="server" Style="display: none" />
                        <UC:ucPMStudent ID="ucPMStudent" runat="server" />
                    </div>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwDeny" runat="server" Behaviors="Close, Move" Height="200px"
                Title="Deny" Width="600px" VisibleStatusbar="false" Modal="true" KeepInScreenBounds="true">
                <ContentTemplate>
                    <table id="tblDeny" runat="server" cellpadding="2" cellspacing="2">
                        <tr>
                            <td valign="top" style="width: 45px;">
                                <asp:Label ID="lblReason" runat="server" Text="Reason:">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbReason" runat="server" Width="490px" TextMode="MultiLine"
                                    MaxLength="255" Rows="3">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblManReason" runat="server" Text="*" ForeColor="Red" SkinID="Custom"
                                    Style="vertical-align: top;"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvReason" runat="server" ControlToValidate="rtbReason"
                                    ForeColor="Red" Display="Dynamic" ValidationGroup="ValDeny" ErrorMessage="Please enter Reason"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <asp:RadioButton ID="rbWriteOff" runat="server" Text="Writeoff" Font-Bold="true"
                                    onchange="return rbWriteOff_OnCheckedChanged(this);" GroupName="WriteOff" Checked="false" />
                                <asp:RadioButton ID="rbNotWriteOff" runat="server" Text="Do Not Writeoff" Font-Bold="true"
                                    GroupName="WriteOff" Checked="false" onchange="return rbNotWriteOff_OnCheckedChanged(this);" />
                            </td>
                        </tr>
                        <tr>
                            <td align="center" colspan="2">
                                <asp:Label ID="lblDeny" runat="server" ForeColor="DarkGreen"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="2" align="center">
                                <telerik:RadButton ID="btnOK" runat="server" Text="Ok" ValidationGroup="ValDeny"
                                    AutoPostBack="false" OnClientClicking="btnOK_OnClientClicking" Width="50px">
                                </telerik:RadButton>
                                <telerik:RadButton ID="btnCancel" runat="server" Text="Cancel" OnClientClicked="imgBtnCancelDeny_OnClientClicked"
                                    AutoPostBack="false" Width="60px">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwCarrierName" runat="server" KeepInScreenBounds="true" Width="950px"
                Title="Carrier Info" Modal="true" Height="130px" Behaviors="Close, Move" VisibleStatusbar="false"
                DestroyOnClose="true">
                <ContentTemplate>
                    <table width="100%">
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td style="width: 100px">
                                            <asp:Label ID="lblInsCarrier" runat="server" Text="Carrier"></asp:Label>
                                        </td>
                                        <td style="width: 250px">
                                            <telerik:RadTextBox ID="rtbInsInsurance" Style="text-transform: uppercase;" TabIndex="600"
                                                MaxLength="60" Width="230px" runat="server" ReadOnly="true" Enabled="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 100px">
                                            <asp:Label ID="lblIInstAddress1" runat="server" Text="Address1"></asp:Label>
                                        </td>
                                        <td style="width: 200px">
                                            <telerik:RadTextBox ID="rtbInsAddress1" Style="text-transform: uppercase;" MaxLength="60"
                                                Width="230px" ReadOnly="true" TabIndex="601" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" Enabled="true" runat="server">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 100px">
                                            <asp:Label ID="lblIInsAddress2" onKeyDown="preventBackspace();" runat="server" Text="Address2"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbInsAddress2" Style="text-transform: uppercase;" MaxLength="40"
                                                Width="230px" Enabled="true" TabIndex="602" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" runat="server" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblInsCity" onKeyDown="preventBackspace();" runat="server" Text="City"> </asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbInsCity" Style="text-transform: uppercase;" runat="server"
                                                TabIndex="603" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);" Width="150px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblInsState" runat="server" Text="State"> </asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbInsState" Style="text-transform: uppercase;" MaxLength="2"
                                                TabIndex="604" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);" Width="50px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblIInsZip" runat="server" Text="Zip"> </asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbInsZip" Style="text-transform: uppercase;" MaxLength="10"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Width="150px"
                                                TabIndex="605" runat="server">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblIDPayer" onKeyDown="preventBackspace();" runat="server" Text="ID Payer"> </asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbInsIDPayer" Style="text-transform: uppercase;" runat="server"
                                                onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="603" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" Width="150px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblPayerID" runat="server" Text="Payer ID"> </asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbInsPayerID" Style="text-transform: uppercase;" MaxLength="2"
                                                onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="604" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                runat="server" ReadOnly="true" Width="150px">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwClaimCancel" runat="server" AutoSize="true" Behaviors="Close, Move"
                VisibleStatusbar="false" Modal="true" OnClientClose="rwClaimCancel_OnClientClose"
                Width="700px" KeepInScreenBounds="true">
                <ContentTemplate>
                    <table id="tblClaimCancel" runat="server">
                        <tr>
                            <td valign="top" style="width: 45px;">
                                <asp:Label ID="lblCancelReason" runat="server" Text="Reason: "></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbCancelReason" runat="server" Rows="5" TextMode="MultiLine"
                                    Width="580px">
                                </telerik:RadTextBox>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvCancelReason" runat="server" ControlToValidate="rtbCancelReason"
                                    ValidationGroup="vgCancel" ErrorMessage="Please enter Cancel Reason" ForeColor="Red"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblCanStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td valign="middle" style="width: 45px;">
                                <asp:Label ID="lblCancelWarn" wrap="false" runat="server" Text="WARNING:"></asp:Label>
                            </td>
                            <td colspan="2">
                                <telerik:RadTextBox ID="rtbCancelWarn" runat="server" Width="560px" ReadOnly="true"
                                    Text="CLAIM SHOULDN'T BE CANCELLED UNLESS THE VISIT NEVER OCCURRED" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="2" align="center" valign="top">
                                <telerik:RadButton ID="rbCancelSave" runat="server" Text="Save" ValidationGroup="vgCancel"
                                    AutoPostBack="false" OnClientClicked="rbCancelSave_OnClientClicked" Width="60px">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbClaimCancel" runat="server" Text="Cancel" OnClientClicked="rbClaimCancel_OnClientClicked" AutoPostBack="false"
                                    Width="60px">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwErrors" runat="server" AutoSize="true" Behaviors="Close, Move"
                Width="850px" VisibleStatusbar="false" Modal="true" KeepInScreenBounds="true">
                <ContentTemplate>
                    <table id="tblErrors" runat="server">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgErrors" runat="server" AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center"
                                    Width="750px" HeaderStyle-Font-Bold="true" AllowFilteringByColumn="false" AllowSorting="false">
                                    <ClientSettings>
                                        <ClientEvents OnCommand="function(){}" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    </ClientSettings>
                                    <MasterTableView Width="100%">
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="ErrorDesc" FilterControlAltText="Filter ErrorDesc column"
                                                AutoPostBackOnFilter="true" HeaderText="Description" SortExpression="ErrorDesc"
                                                UniqueName="ErrorDesc" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                                <ItemStyle Width="200px" VerticalAlign="Top" />
                                                <HeaderStyle Width="200px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ErrorText" FilterControlAltText="Filter ErrorText column"
                                                HeaderText="Error Text" SortExpression="ErrorText" UniqueName="ErrorText" AllowFiltering="false">
                                                <ItemStyle Width="200px" VerticalAlign="Top" />
                                                <HeaderStyle Width="200px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Resolution" FilterControlAltText="Filter Resolution column"
                                                AutoPostBackOnFilter="true" HeaderText="Resolution" SortExpression="Resolution"
                                                UniqueName="Resolution" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                                <ItemStyle Width="300px" VerticalAlign="Top" />
                                                <HeaderStyle Width="300px" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwPostedClaimDetails" runat="server" EnableShadow="true" Behaviors="Close,Move"
                Modal="true" Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true" Width="1150px">
                <ContentTemplate>
                    <table id="tblPostedClaims" runat="server" style="table-layout: fixed">
                        <tr>
                            <td align="center">
                                <telerik:RadGrid ID="rgPostedClaimDetails" runat="server" AllowFilteringByColumn="false"
                                    AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center" Width="1100px">
                                    <ClientSettings>
                                        <ClientEvents OnCommand="function(){}" OnRowDataBound="rgPostedClaimDetails_OnRowDataBound" />
                                        <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False">
                                        <CommandItemSettings />
                                        <Columns>
                                            <telerik:GridBoundColumn HeaderText="Allocation Code" DataField="allocation_code"
                                                SortExpression="allocation_code" UniqueName="allocation_code" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="true"
                                                HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Allocation Date" DataField="allocation_date"
                                                SortExpression="allocation_date" UniqueName="allocation_date" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                                ItemStyle-Width="90px" ItemStyle-HorizontalAlign="center" HeaderStyle-Wrap="false"
                                                HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Amount" DataField="amount" SortExpression="amount"
                                                DataFormatString="{0:n}" UniqueName="amount" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Right"
                                                HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Allocation Description" DataField="alloc_description"
                                                SortExpression="alloc_description" UniqueName="alloc_description" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" HeaderStyle-Width="220px" ItemStyle-Width="220px"
                                                ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt"
                                                ItemStyle-Font-Size="8pt" ItemStyle-Wrap="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Transaction Type" DataField="txn_type" SortExpression="txn_type"
                                                UniqueName="txn_type" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Memo" DataField="memo" SortExpression="memo"
                                                UniqueName="memo" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                HeaderStyle-Width="120px" ItemStyle-Width="120px" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt"
                                                ItemStyle-Wrap="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Receipt Doc Num" UniqueName="document_num" DataField="document_num"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px"
                                                ItemStyle-VerticalAlign="Top" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Receipt Date" UniqueName="ReceiptDate" DataField="ReceiptDate"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="90px"
                                                ItemStyle-VerticalAlign="Top" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt"
                                                ItemStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Allocation Type" DataField="allocation_type"
                                                SortExpression="allocation_type" UniqueName="allocation_type" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                                ItemStyle-Width="90px" ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="false"
                                                HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwARHistory" runat="server" Behaviors="Close, Move" KeepInScreenBounds="true"
                Title="AR History" Opacity="100" VisibleStatusbar="false" Width="1170px" Modal="true">
                <ContentTemplate>
                    <table id="tblARHistory" runat="server" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgClmDetailHist" runat="server" AllowFilteringByColumn="false"
                                    AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center" Width="1130px">
                                    <ClientSettings ClientEvents-OnCommand="function(){}">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnRowDataBound="rgClmDetailHist_OnRowDataBound" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" ItemStyle-VerticalAlign="Top" DataKeyNames="att_count"
                                        ClientDataKeyNames="pm_ar_queue_txn_id, att_count, last_updated_date, user_name, Category, sys_closed">
                                        <CommandItemSettings />
                                        <Columns>
                                            <telerik:GridTemplateColumn HeaderText="" UniqueName="AttaColumn" DataField="AttaColumn">
                                                <ClientItemTemplate>
                                                <img id="AttacColumn" src="../Picture/paper_clip.png" title="View Attachments" width="20px" style="cursor: pointer" height="20px" onclick="javascript:return AttacColumn_onclick(this);" />
                                                </ClientItemTemplate>
                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="30px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="30px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn HeaderText="AR Ref #" DataField="pm_ar_queue_txn_id"
                                                UniqueName="pm_ar_queue_txn_id" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px" ItemStyle-HorizontalAlign="Right"
                                                HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Resolved On" DataField="last_updated_date"
                                                DataFormatString="{0:MM-dd-yyyy}" UniqueName="last_updated_date" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="125px"
                                                ItemStyle-Width="125px" ItemStyle-HorizontalAlign="center" HeaderStyle-Wrap="false"
                                                HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Resolver" DataField="resolver"
                                                UniqueName="resolver" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Portal User" DataField="PortalUser"
                                                UniqueName="PortalUser" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Response" DataField="response"
                                                UniqueName="response" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="true" HeaderStyle-Width="130px" ItemStyle-Width="130px" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Claim Notes" DataField="ThisClaimNotes"
                                                UniqueName="ThisClaimNotes" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="true" HeaderStyle-Width="150px" ItemStyle-Width="150px" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Notes" DataField="notes"
                                                UniqueName="notes" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="true" HeaderStyle-Width="180px" ItemStyle-Width="180px" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Category" DataField="category"
                                                UniqueName="category" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="true" HeaderStyle-Width="120px" ItemStyle-Width="120px" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Owner" DataField="user_name"
                                                UniqueName="user_name" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridCheckBoxColumn DataField="sys_closed" UniqueName="sys_closed" HeaderText="System Closed?"
                                                DataType="System.Boolean">
                                                <HeaderStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" Font-Size="8pt"
                                                    Font-Bold="true" />
                                                <ItemStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" Font-Size="8pt" />
                                            </telerik:GridCheckBoxColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwEdiClaimHistories" runat="server" AutoSize="true" Behaviors="Close, Move"
                Width="1080px" VisibleStatusbar="false" Modal="true" KeepInScreenBounds="true">
                <ContentTemplate>
                    <table id="tblEdiClaimHistories" runat="server" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgEdiClaimHistories" runat="server" AutoGenerateColumns="false"
                                    Font-Size="8pt" PageSize="100" HeaderStyle-HorizontalAlign="Center" Width="935px"
                                    HeaderStyle-Font-Bold="true" AllowFilteringByColumn="false" AllowSorting="false"
                                    AllowPaging="true" PagerStyle-AlwaysVisible="true">
                                    <ClientSettings>
                                        <ClientEvents OnCommand="rgEdiClaimHistories_OnCommand" OnRowDataBound="rgEdiClaimHistories_OnRowDataBound" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    </ClientSettings>
                                    <MasterTableView Width="100%" ClientDataKeyNames="EDIClmBatID,EdiClmHdrID,PWKOutTxnID,PWKOutTxnIDCnt" Font-Size="8pt">
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="StatusDate" HeaderText="Date" UniqueName="StatusDate">
                                                <ItemStyle Width="73px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                <HeaderStyle Width="73px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ClaimPatAcctNum" HeaderText="Pat Acct #" UniqueName="ClaimPatAcctNum">
                                                <ItemStyle Width="90px" VerticalAlign="Top" HorizontalAlign="Right" />
                                                <HeaderStyle Width="90px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="PayerClmID" HeaderText="Payer Clm ID" UniqueName="PayerClmID">
                                                <ItemStyle Width="178px" VerticalAlign="Top" HorizontalAlign="Right" />
                                                <HeaderStyle Width="178px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Source" HeaderText="Source" UniqueName="Source">
                                                <ItemStyle Width="93px" VerticalAlign="Top" Wrap="true" />
                                                <HeaderStyle Width="93px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="DocType" HeaderText="Doc Type" UniqueName="DocType">
                                                <ItemStyle Width="100px" VerticalAlign="Top" Wrap="true" />
                                                <HeaderStyle Width="100px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Status" HeaderText="Status" UniqueName="Status">
                                                <ItemStyle Width="80px" VerticalAlign="Top" Wrap="true" />
                                                <HeaderStyle Width="80px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ClaimStatus" HeaderText="Clm Status" UniqueName="ClaimStatus">
                                                <ItemStyle Width="85px" VerticalAlign="Top" Wrap="true" />
                                                <HeaderStyle Width="85px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Message" HeaderText="Message" UniqueName="Message">
                                                <ItemStyle Width="138px" VerticalAlign="Top" Wrap="true" />
                                                <HeaderStyle Width="138px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="EDIClmBatID" HeaderText="Bat #" UniqueName="EDIClmBatID">
                                                <ItemStyle Width="50px" VerticalAlign="Top" HorizontalAlign="Right" />
                                                <HeaderStyle Width="50px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn HeaderText="" UniqueName="PWKOutTxnID">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgBtnHistory" runat="server" ImageUrl="~/Picture/AR_Capture.png"
                                                        ToolTip="PWK Attachment" Width="22px" Height="22px" />
                                                </ItemTemplate>
                                                <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                <HeaderStyle Width="30px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgBtnPreview" runat="server" ImageUrl="~/Picture/ViewIcon.png"
                                                        ToolTip="Preview" OnClientClick="return imgBtnPreview_OnClientClick(this);" />
                                                    <asp:HiddenField ID="hfEdiClmBatHdrID" runat="server" />
                                                </ItemTemplate>
                                                <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                <HeaderStyle Width="30px" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwReceiptHistory" runat="server" Behaviors="Close, Move" KeepInScreenBounds="true"
                Title="Receipt History" Opacity="100" VisibleStatusbar="false" AutoSize="true"
                Width="410px" Modal="true">
                <ContentTemplate>
                    <table id="tblReceiptHistory" runat="server" style="table-layout: fixed;">
                        <tr>
                            <td valign="top">
                                <telerik:RadGrid ID="rgReceiptDetail" runat="server" AutoGenerateColumns="false"
                                    AllowSorting="false" Width="360px">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnCommand="function(){}" OnRowDataBound="rgReceiptDetail_OnRowDataBound" />
                                    </ClientSettings>
                                    <MasterTableView DataKeyNames="pm_rec_id, ReceiptDate, att_cnt, document_num, amount, era_flag, edi_era_id"
                                        ClientDataKeyNames="pm_rec_id, ReceiptDate, att_cnt, document_num, amount, era_flag, edi_era_id"
                                        NoMasterRecordsText="There are no records to display">
                                        <Columns>
                                            <telerik:GridTemplateColumn HeaderText="">
                                                <ClientItemTemplate>
                                                 <img id="imgDocRec" src="../Picture/ViewIcon.png" title="Preview" width="20px" style="cursor: pointer" height="20px" onclick="javascript:return imgDocRec_onclick(this);" />
                                                </ClientItemTemplate>
                                                <ItemStyle HorizontalAlign="Center" Width="35px" VerticalAlign="Top" />
                                                <HeaderStyle Width="35px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn HeaderText="Doc Num" UniqueName="document_num" DataField="document_num"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="160px"
                                                ItemStyle-VerticalAlign="Top">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Date" UniqueName="ReceiptDate" DataField="ReceiptDate"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Amount" UniqueName="amount" DataField="amount"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Right">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwUtabHistory" runat="server" Behaviors="Close, Move" KeepInScreenBounds="true"
                Title="Receipt History" Opacity="100" VisibleStatusbar="false" AutoSize="true"
                Width="640px" Modal="true">
                <ContentTemplate>
                    <table id="tblUtabHistory" runat="server">
                        <tr>
                            <td valign="top">
                                <telerik:RadGrid ID="rgUtabHistory" runat="server" AutoGenerateColumns="false" AllowSorting="false"
                                    Width="610px">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnCommand="function(){}" OnRowDataBound="rgUtabHistory_OnRowDataBound" />
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center">
                                        <NoRecordsTemplate>
                                            <div style="text-align: center">
                                                There are no records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn HeaderText="Date" UniqueName="NotesDate" DataField="NotesDate"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="85px"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Center">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Type" UniqueName="NotesType" DataField="NotesType" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="90px"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                                <ItemStyle HorizontalAlign="Left" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="User" UniqueName="UserName" DataField="UserName"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="110px"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Left">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Notes" UniqueName="Notes" DataField="Notes"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="300px"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Left">
                                                <ItemStyle Wrap="true" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwInjury" EnableShadow="true" Behaviors="Move,Close" OnClientShow="rwInjury_OnClientShow"
                Width="700px" Height="575px" Top="20" Title="Injury Details" Modal="true" Opacity="100"
                VisibleStatusbar="false" KeepInScreenBounds="true" runat="server" OnClientClose="rwInjury_OnClientClose">
                <ContentTemplate>
                    <table id="tblInjuryRefAttach" runat="server" width="100%">
                        <tr>
                            <td align="left" style="width: 10%;">&nbsp;
                    <asp:Label ID="lblInjuryID" runat="server" Text="Injury ID: "></asp:Label>
                                <telerik:RadComboBox ID="rcbInjuryID" runat="server" DataValueField="INJ_INC_ID" EnableLoadOnDemand="true" DataTextField="INJ_INC_ID" OnClientItemsRequesting="rcbInjuryID_OnClientItemsRequesting" OnClientItemsRequested="rcbInjuryID_OnClientItemsRequested"
                                    Width="100px" EmptyMessage="" DropDownWidth="850px" MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbInjuryID_OnClientSelectedIndexChanged"
                                    ChangeTextOnKeyBoardNavigation="true" OnClientItemDataBound="rcbInjuryID_OnClientItemDataBound">
                                    <HeaderTemplate>
                                        <table width="100%" style="table-layout: fixed;">
                                            <tr>
                                                <td align="left" style="width: 10%;">
                                                    <asp:Label ID="lblInjID" runat="server" Text="Inj ID">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 14%;">
                                                    <asp:Label ID="lblInjuryDate" runat="server" Text="Injury Date">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 20%;">
                                                    <asp:Label ID="lblBodyArea" runat="server" Text="Body Area">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 20%;">
                                                    <asp:Label ID="lblBodyPart" runat="server" Text="Body Part">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 15%;">
                                                    <asp:Label ID="lblSide" runat="server" Text="Side">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 19%;">
                                                    <asp:Label ID="lblInjury" runat="server" Text="Injuries">
                                                    </asp:Label>
                                                </td>
                                                <td align="center" style="width: 19%;">
                                                    <asp:Label ID="lblAthRelInjHdr" runat="server" Text="Athletic Related Injury">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 9%;">
                                                    <asp:Label ID="lblStatus" runat="server" Text="Status">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 14%;">
                                                    <asp:Label ID="lblClosedDate" runat="server" Text="Closed Date">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                        <table width="100%" style="table-layout:fixed;">
                                <tr>
                                    <td align="left" style="width: 10%; vertical-align:top">
                                        #= Text #
                                    </td>                                                                    
                                    <td align="left" style="width: 14%; vertical-align:top">
                                        #= Attributes.injury_date #
                                    </td>
                                    <td align="left" style="width: 20%; vertical-align:top">
                                        #= Attributes.body_area #
                                    </td>
                                    <td align="left" style="width: 20%; vertical-align:top">
                                        #= Attributes.body_part #
                                    </td>
                                    <td align="left" style="width: 15%; vertical-align:top">
                                        #= Attributes.side #
                                    </td>
                                    <td align="left" style="width: 19%; vertical-align:top">
                                        #= Attributes.injuries #
                                    </td>
                                    <td align="center" style="width: 19%; vertical-align:top">
                                    </td>
                                    <td align="left" style="width: 9%; vertical-align:top">
                                        #= Attributes.status #
                                    </td>
                                    <td align="left" style="width: 14%; vertical-align:top">
                                        #= Attributes.closed_date #
                                    </td>
                                 </tr>
                            </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="ClaimInbox.aspx" Method="GetInjuryIncident">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadTabStrip ID="rtsInjuryInfo" runat="server" MultiPageID="InjuryInfo" AutoPostBack="false"
                                    SelectedIndex="0" Width="100%" OnClientTabSelected="rtsInjuryInfo_OnClientTabSelected">
                                    <Tabs>
                                        <telerik:RadTab Text="Injury Details" Value="InjuryDetails" runat="server" PageViewID="rpvInjuryDetails"
                                            Selected="true">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Referrals" Value="Referrals" runat="server" PageViewID="rpvReferrals">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Notes" Value="Notes" runat="server" PageViewID="rpvNotes">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Attachments" Value="Attachments" runat="server" PageViewID="rpvAttachments">
                                        </telerik:RadTab>
                                    </Tabs>
                                </telerik:RadTabStrip>
                                <telerik:RadMultiPage ID="InjuryInfo" runat="server" SelectedIndex="0" Width="100%">
                                    <telerik:RadPageView ID="rpvInjuryDetails" runat="server">
                                        <table runat="server" width="100%" id="tblInjuryDetail" style="table-layout: fixed;">
                                            <tr>
                                                <td align="left" style="padding-left: 2px; width: 50%">
                                                    <asp:Label ID="lblInjuryDate" runat="server" Text="Injury Date:"></asp:Label>
                                                </td>
                                                <td align="left" style="padding-left: 2px; width: 50%">
                                                    <telerik:RadTextBox ID="rtbInjuryDate" runat="server" Width="150px" ReadOnly="true"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td align="left" style="padding-left: 2px; width: 50%">
                                                    <asp:Label ID="lblSport" runat="server" Text="Sport:"></asp:Label>
                                                </td>
                                                <td align="left" style="padding-left: 2px; width: 50%;">
                                                    <telerik:RadTextBox ID="rtbSport" runat="server" Width="150px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="Label1" runat="server" Text="Athletic Trainer:" EnableViewState="False"></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbAthleticTrainer" runat="server" Width="150px" ReadOnly="true"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblSupervising" runat="server" Text="Supervising Provider:"></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbSuperPhys" runat="server" Width="150px" ReadOnly="true"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblATNPINumber" runat="server" Text="AT NPI Number:"></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbATNPINumber" runat="server" Width="150px" ReadOnly="true"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>

                                                <td>
                                                    <asp:Label ID="lblEnteredBy" runat="server" Text=" Entered By:"></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbEnteredBy" runat="server" Width="150px" ReadOnly="true"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblBodyArea" runat="server" Text="Body Area:"></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbBodyArea" runat="server" Width="150px" ReadOnly="true"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblBodyPart" runat="server" Text="Body Part:"></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbBodyPart" runat="server" Width="150px" ReadOnly="true"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblSide" runat="server" Text="Side:" EnableViewState="False"></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbSide" runat="server" Width="150px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblStatus" runat="server" Text="Status:"></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbStatus" runat="server" Width="150px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblPlayStatus" runat="server" Text="Play Status:"></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbPlayStatus" runat="server" Width="150px" ReadOnly="true"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td id="tdClosedDate" align="left" style="padding-left: 2px; width: 50%">
                                                    <asp:Label ID="lblClosedDate" runat="server" Text="Closed Date:"></asp:Label>
                                                </td>
                                                <td id="tdClosedDateText" align="left" style="padding-left: 2px; width: 50%">
                                                    <telerik:RadTextBox ID="rtbClosedDate" runat="server" Width="150px" ReadOnly="true"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblInitATEval" runat="server" Text="Initial AT Evaluation:"></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbIntATEval" runat="server" Width="150px" ReadOnly="true"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblMaintenance" runat="server" Text="Maintenance Only?"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:CheckBox ID="cbMaintenance" runat="server" Style="text-align: left; height: 14px;"
                                                        Enabled="false" />
                                                </td>
                                            </tr>
                                            <tr>
                                                <td></td>
                                                <td></td>
                                                <td>
                                                    <asp:Label ID="lblAthleticRelatedInjuryFlag" runat="server" Text="Athletic Related Injury?"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:CheckBox ID="cbAthletRelatInjFlag" runat="server" Style="text-align: left; height: 14px;"
                                                        Enabled="false" />
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="Label2" runat="server" Text=" Initial Trainer Note:"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td align="center" colspan="5">
                                                    <telerik:RadTextBox ID="rtbNotes" runat="server" Width="99%" Height="60px" TextMode="MultiLine" ReadOnly="true"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        EnableViewState="true" MaxLength="4000">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td colspan="4">
                                                    <asp:Label ID="lblInjDet" runat="server" Text="Injury Details">
                                                        <asp:HiddenField ID="hfInjID" runat="server" />
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td colspan="4">
                                                    <telerik:RadGrid ID="rgInjDet" runat="server" AllowSorting="true" Width="650px" GridLines="None">
                                                        <ClientSettings Selecting-AllowRowSelect="true" ClientEvents-OnCommand="function(){}"
                                                            ClientEvents-OnGridCreated="rgInj_OnGridCreated" ClientEvents-OnRowDataBound="rgInjDet_OnRowDataBound">
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="100px" />
                                                        </ClientSettings>
                                                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                            AllowMultiColumnSorting="true">
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No records to display.</center>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridBoundColumn HeaderText="Injury" DataField="injury" SortExpression="injury"
                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Wrap="true" HeaderStyle-Width="150px" ItemStyle-Width="150px">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Site" DataField="site" SortExpression="site"
                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Wrap="true" HeaderStyle-Width="120px" ItemStyle-Width="120px">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Severity" DataField="severity" SortExpression="severity"
                                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                    ItemStyle-Wrap="true" HeaderStyle-Width="90px" ItemStyle-Width="90px">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="DX Code" DataField="dx_code"
                                                                    SortExpression="dx_code" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="70px"
                                                                    ItemStyle-Width="70px">
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvReferrals" runat="server" Width="100%" Style="table-layout: fixed;">
                                        <table id="tblReferral" runat="server" width="100%">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgReferral" runat="server" Width="100%" AutoGenerateColumns="false">
                                                        <ClientSettings Selecting-AllowRowSelect="true" ClientEvents-OnCommand="function(){}"
                                                            ClientEvents-OnGridCreated="rgInj_OnGridCreated" ClientEvents-OnRowDataBound="rgReferral_OnRowDataBound">
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        </ClientSettings>
                                                        <MasterTableView Width="100%" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                            ClientDataKeyNames="iri_id">
                                                            <NoRecordsTemplate>
                                                                <div style="text-align: center">
                                                                    There are no records to display
                                                                </div>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridBoundColumn DataField="ref_date" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                                    HeaderText="Referral Date" ItemStyle-HorizontalAlign="Center" ReadOnly="true"
                                                                    DataFormatString="{0:MM-dd-yyyy}" ItemStyle-Wrap="false" ItemStyle-VerticalAlign="Top"
                                                                    SortExpression="ref_date" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ref_time" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                                    HeaderText="Referral Time" ItemStyle-HorizontalAlign="Center" ReadOnly="true"
                                                                    ItemStyle-Width="100px" ItemStyle-Wrap="false" ItemStyle-VerticalAlign="Top"
                                                                    SortExpression="ref_time_24h" HeaderStyle-Width="100px">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ReferredTo" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                                    HeaderText="Referred To" ItemStyle-HorizontalAlign="Left" ReadOnly="true" ItemStyle-Wrap="false"
                                                                    ItemStyle-VerticalAlign="Top" SortExpression="ReferredTo">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridTemplateColumn HeaderStyle-HorizontalAlign="Center" UniqueName="ReferralView"
                                                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Wrap="false" HeaderStyle-Font-Bold="true"
                                                                    AllowFiltering="false" HeaderStyle-Width="40px" ItemStyle-HorizontalAlign="Center"
                                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Width="40px" ItemStyle-Wrap="false" />
                                                                <telerik:GridBoundColumn DataField="ref_reason" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                                    HeaderText="Reason for" ItemStyle-HorizontalAlign="Left" ReadOnly="true" ItemStyle-Wrap="true"
                                                                    ItemStyle-VerticalAlign="Top" SortExpression="ref_reason">
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvNotes" runat="server" Width="100%" Style="table-layout: fixed;">
                                        <table id="tblInjNotes" runat="server" width="100%">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgInjNotes" runat="server" Width="100%" AutoGenerateColumns="false">
                                                        <ClientSettings Selecting-AllowRowSelect="true" ClientEvents-OnCommand="function(){}"
                                                            ClientEvents-OnGridCreated="rgInj_OnGridCreated">
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        </ClientSettings>
                                                        <MasterTableView Width="100%" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                            ClientDataKeyNames="iri_id">
                                                            <NoRecordsTemplate>
                                                                <div style="text-align: center">
                                                                    There are no records to display
                                                                </div>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridBoundColumn DataField="description" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                                    HeaderText="Type" ItemStyle-HorizontalAlign="Left" ReadOnly="true" ItemStyle-Wrap="false"
                                                                    HeaderStyle-Width="150px" ItemStyle-VerticalAlign="Top" SortExpression="description">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="MedNotesDate" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                                    HeaderText="Date" ItemStyle-HorizontalAlign="Center" ReadOnly="true" DataFormatString="{0:MM-dd-yyyy}"
                                                                    ItemStyle-Wrap="false" ItemStyle-VerticalAlign="Top" SortExpression="MedNotesDate"
                                                                    HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="MedNotes" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                                    HeaderText="Notes" ItemStyle-HorizontalAlign="Left" ReadOnly="true" ItemStyle-Wrap="true"
                                                                    ItemStyle-VerticalAlign="Top" SortExpression="MedNotes">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="TrainerName" HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center"
                                                                    HeaderText="Trainer" ItemStyle-HorizontalAlign="Left" ReadOnly="true" ItemStyle-Wrap="true"
                                                                    HeaderStyle-Width="150px" ItemStyle-VerticalAlign="Top" SortExpression="TrainerName">
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvAttachments" runat="server" Width="100%" Style="table-layout: fixed;">
                                        <table id="tblAttachments" runat="server" width="100%">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgAttachments" runat="server" Width="100%" AutoGenerateColumns="False">
                                                        <ClientSettings Selecting-AllowRowSelect="true" ClientEvents-OnCommand="function(){}"
                                                            ClientEvents-OnGridCreated="rgInj_OnGridCreated" ClientEvents-OnRowDataBound="rgAttachments_OnRowDataBound">
                                                            <Selecting AllowRowSelect="true" />
                                                        </ClientSettings>
                                                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                            ClientDataKeyNames="att_id,file_name">
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No Attachments available
                                                                </center>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridBoundColumn DataField="type_code" UniqueName="type_code" SortExpression="type_code"
                                                                    HeaderText="Type" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" ItemStyle-HorizontalAlign="Left"
                                                                    ReadOnly="true" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="description" UniqueName="description" SortExpression="description"
                                                                    HeaderText="Attachments" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                                    ItemStyle-HorizontalAlign="Left" ReadOnly="true">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="creation_date" UniqueName="creation_date" SortExpression="creation_date"
                                                                    HeaderText="Attached Date" ReadOnly="true" ItemStyle-HorizontalAlign="Center">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridTemplateColumn UniqueName="ViewAttach" HeaderStyle-HorizontalAlign="Center"
                                                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Wrap="false" HeaderStyle-Font-Bold="true"
                                                                    AllowFiltering="false" HeaderStyle-Width="40px" ItemStyle-HorizontalAlign="Center"
                                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Width="40px" ItemStyle-Wrap="false" />
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                </telerik:RadMultiPage>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwPreAuthHistory" runat="server" Modal="true" VisibleStatusbar="false" AutoSize="true"
                KeepInScreenBounds="true" Behaviors="Move, Close" Title="PreAuth History" DestroyOnClose="true" Width="420px" Height="350px" OnClientShow="rwPreAuthHistory_OnClientShow">
                <ContentTemplate>
                    <table id="tblPreAuthHistory" runat="server" width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgCallResponse" runat="server" AutoGenerateColumns="false" AllowSorting="true" PageSize="100"
                                    Width="950px">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnCommand="rgCallResponse_OnCommand" OnGridCreated="rgCallResponse_GridCreated" OnRowDataBound="rgCallResponse_OnRowDataBound" />
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" DataKeyNames="Caller" ClientDataKeyNames="ads_pre_auth_call_resp_id">
                                        <NoRecordsTemplate>
                                            <div style="text-align: center">
                                                There are no records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn HeaderText="User" UniqueName="Caller" DataField="Caller" SortExpression="Caller"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Response Type" UniqueName="description" DataField="description" SortExpression="description"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Provider Name" UniqueName="prov_name" DataField="prov_name" SortExpression="prov_name"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px">
                                                <ItemStyle HorizontalAlign="Center" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Followup Date" UniqueName="FollowDate" DataField="followup_date" SortExpression="followup_date"
                                                DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                HeaderStyle-Width="100px">
                                                <ItemStyle HorizontalAlign="Center" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Comments" UniqueName="comments" DataField="comments" SortExpression="comments"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="200px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Called Date" UniqueName="Called_Date" DataField="Called_Date" SortExpression="Called_Date"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px">
                                                <ItemStyle HorizontalAlign="Center" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Call Reference #" UniqueName="reference_number" DataField="reference_number" SortExpression="reference_number"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px">
                                                <ItemStyle HorizontalAlign="Center" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn HeaderText="Attachments">
                                                <ItemTemplate>
                                                    <asp:LinkButton ID="lnkViewAttachments" CommandName="Attachment" OnClientClick="return lnkViewAttachments_OnClientClick(this);" runat="server"
                                                        Text='View' ForeColor="Blue"></asp:LinkButton>
                                                </ItemTemplate>
                                                <HeaderStyle Width="90px" Font-Bold="true" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="90px" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <uc:ucSelectStudentName ID="ucSelectStudentName" runat="server" />
        </div>
        <telerik:RadButton ID="rbHiddenExportExcel" runat="server" Style="display: none;">
        </telerik:RadButton>
        <asp:HiddenField ID="hfWherecond" runat="server" />
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />

        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </form>
</body>
</html>
