<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BillingHistory.aspx.vb"
    Inherits="PM_BillingHistory" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucInsuranceInfo.ascx" TagName="ucInsuranceInfo" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucVWAttachments.ascx" TagName="ucVWAttachments" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmBillingHistory" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmBillingHistory" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpBillingHistory" runat="server" EnablePageMethods="true">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramBillingHistory" runat="server">
            <ClientEvents OnRequestStart="OnRequestStarts" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="divBilling">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="divBilling" LoadingPanelID="ralpBillingHistory" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="divInsurance">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="divInsurance" LoadingPanelID="ralpBillingHistory" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
    </div>
    <telerik:RadScriptBlock ID="rsbBillingHistory" runat="server">
        <script type="text/javascript" language="javascript">
            var rgAllocationCodes, rgPostedAllocationCodes, PostedClaimDetID;
            var alertFlag = "YES";
            var browserWinHeight, browserWinWidth;


            function rwInsurance_OnClientShow(sender, args) {
                rgInsuranceInfo_OnGridCreated($find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance"), '');
            }

            function rwInsurance_OnClientClose(sender, args) {
                document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfStudentid").value = "";
            }

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                if ($find("<%= rwInsurance.ClientID%>") != null) {
                    $find("<%= rwInsurance.ClientID%>").set_width(browserWinWidth - 95);
                    $find("<%= rwInsurance.ClientID%>").set_height(browserWinHeight - 60);
                }
                browserWinHeight = (browserWinHeight - 400);                
                 
                GridCreated($find("<%= rgBillingHistory.ClientID %>"), '');
            }

            function OnRequestStarts(sender, args) {

                if ((args.get_eventTarget().indexOf("lnkFrontImg") >= 0)
                                        || (args.get_eventTarget().indexOf("lnkBackImg") >= 0)
                                        || (args.get_eventTarget().indexOf("lnkViewImage") >= 0)
                                        || (args.get_eventTarget().indexOf("btnViewAtt") >= 0)
                                        || (args.get_eventTarget().indexOf("btnVwAttach") >= 0)
                                        || (args.get_eventTarget().indexOf("ExportToPDFButton") >= 0)
                                        || (args.get_eventTarget().indexOf("imgbtnExportToEx") >= 0)) {
                    args.set_enableAjax(false);
                }

            }


            function BillHisSelectedIndexChanged(sender, args) {
                var rtbName = $find("<%= rtbName.ClientID %>");
                if (sender.get_selectedItem() != null) {
                    var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                    rtbName.set_value(grpname);
                    document.getElementById("<%= hfBillHisGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                }
                var rcbStudent = $find("<%= rcbSearchStudents.ClientID %>");
                var rcbProvider = $find("<%= rcbProvider.ClientID %>");
                document.getElementById("<%= hfStuID.ClientID %>").value = "0";
                var FromDate = $find("<%= rdpFrmDate.ClientID %>");
                var ToDate = $find("<%= rdpToDate.ClientID %>");
                var rcbDateType = $find("<%= rcbDateType.ClientID %>");
                var rcbViewBy = $find("<%= rcbViewBy.ClientID %>");
                var rcbClmSource = $find("<%= rcbClmSource.ClientID %>");
                rcbStudent.set_text("");
                rcbStudent.set_value("");
                rcbProvider.set_text("All Providers");
                //rcbProvider.set_value("0");
                FromDate.clear();
                ToDate.clear();
                rcbDateType.set_text("SERVICE");
                rcbViewBy.set_text("All Items");
                rcbClmSource.set_text("All");
                document.getElementById("<%= rblSumDet.ClientID %>_0").checked = true;
                document.getElementById("<%= rblSumDet.ClientID %>_1").checked = false;


            }


            function rcbSearchStudents_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                var rcbgroup = $find("ucGroupForGrid_rcbGroup");
                if (document.getElementById("<%= hfBillHisGrpID.ClientID %>").value != "") {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["ShowAll"] = true;
                    args.get_context()["GrpID"] = document.getElementById("<%= hfBillHisGrpID.ClientID %>").value;
                }
                else {
                    alert("Please select a Group");
                    return false;

                }
            }

            function GridCreated(sender, args) {
                var scrollArea = $find("<%= rgBillingHistory.ClientID %>").GridDataDiv;
                var provdecidedHt = browserWinHeight * 1.5;
                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }

                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                    }
                }

            }


            function rcbSearchStudents_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        var item = sender.get_items().getItem(0);
                        //                    if (item != null) {
                        //                        item.select();
                        //                    }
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
                                alert("Problem in getting students. Please contact administrator");
                                return false;
                            }
                        }
                    }
                }

            }

            function rcbSearchStudents_OnClientSelectedIndexChanged(sender, args) {

                document.getElementById("<%= hfStuID.ClientID %>").value = sender.get_value();

                sender._element.title = sender.get_text();
            }


            function rcbProvider_OnClientSelectedIndexChanged(sender, args) {
                sender._element.title = sender.get_text();

            }


            function rcbProvider_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());

                    }
                }

            }

            function imgbtnInsurance_OnClientClick(sender) {
                if ($find("<%= rtbName.ClientID %>").get_value() == "") {
                    alert("Please select the School");
                    return false;
                }

                if (document.getElementById("<%= hfStuID.ClientID %>").value == "0") {
                    alert("Please select a Student");
                    return false;
                }

            }


            function rbGetClaim_OnClientClicking(sender, args) {

                if ($find("<%= rtbName.ClientID %>").get_value() == "") {
                    alert("Please select the School");
                    args.set_cancel(true);

                }

                if (document.getElementById("<%= hfStuID.ClientID %>").value == "0") {
                    alert("Please select a Student");
                    args.set_cancel(true);
                }

                if ($find("<%= rdpFrmDate.ClientID %>").get_selectedDate() == null && $find("<%= rdpToDate.ClientID %>").get_selectedDate() != null) {
                    alert("Please enter From Date");
                    args.set_cancel(true);
                }

                if ($find("<%= rdpToDate.ClientID %>").get_selectedDate() == null && $find("<%= rdpFrmDate.ClientID %>").get_selectedDate() != null) {
                    alert("Please enter To Date");
                    args.set_cancel(true);
                }

            }

            function imgBillFind_OnClientClicked(sender, args) {
                ucSearchGroup("g.school_flag='Y' ", "N");
                return false;
            }

            function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                var rtbName = $find("<%= rtbName.ClientID %>");
                $find("ucGroupForGrid_rcbGroup").set_text(GrpNum);
                rtbName.set_value(grpname);
                document.getElementById("<%= hfBillHisGrpID.ClientID %>").value = GrpID;
                document.getElementById("<%= hfGrpName.ClientID %>").value = grpname;
                document.getElementById("<%= btnBillSelect.ClientID %>").click();

            }


            function OnClientDropDownClosing(sender, args) {

                var selIDs = "";
                var selDesc = "";
                for (var item = 0; item < sender.get_checkedItems().length; item++) {
                    if (selIDs == "") {
                        selIDs = "'" + sender.get_checkedItems()[item].get_value() + "'";

                    }
                    else {
                        selIDs = selIDs + ',' + "'" + sender.get_checkedItems()[item].get_value() + "'";

                    }
                }

                document.getElementById("<%= hfFilterExp.ClientID %>").value = selIDs;

                $find("<%= rgBillingHistory.ClientID %>").get_masterTableView().rebind();
            }


            function rcbSearchStudents_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());


                    }
                }


            }


            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                    args.set_cancel(true);
                }
            }


            function rcbDateType_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());


                    }
                }

            }


            function rcbViewBy_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }

            }

            function rcbClmSource_OnClientKeyPressing(sender, args) {

                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }

            }

            function rcbFStatus_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }

            }

            function rcbClmStatus_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }


            }


            function lnkAllocCode_OnClientClick(sender) {
                wsPMSystem.GetReaCodeDesc(sender.innerHTML,
            function GetAllocCodeDescSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= lblAllocCodeDesc.ClientID %>").innerHTML = result.split("|")[1];
                    $find("<%= rwAllocCodeDesc.ClientID %>").show();
                } else {
                    alert(result.split("|")[1]);
                }

            },
            function GetAllocCodeDescFailure(result) {
                alert(result.get_message());
            });
                return false;
            }


            function rbAllocCodeDescOk_OnClientClicked(sender, args) {
                $find("<%= rwAllocCodeDesc.ClientID %>").close();
            }

            //================================ Edi History begin=======================================//

            function imgbtnHistories_OnClientClick(l_AMD_Clm_hdr_ID, selIndex) {
                $find("<%= ralpBillingHistory.ClientID %>").show("<%= divBilling.ClientID %>");
                if ($find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                    if ($find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() == selIndex) {
                        BindEDIClaimHistories(l_AMD_Clm_hdr_ID, selIndex);
                        return false;
                    }
                }
                $find("<%= rgBillingHistory.ClientID %>").clearSelectedItems();
                $find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_dataItems()[selIndex].set_selected(true);
                BindEDIClaimHistories(l_AMD_Clm_hdr_ID, selIndex);
                return false;
            }

            function BindEDIClaimHistories(l_AMD_Clm_Hdr_ID, selIndex) {
                PageMethods.GetEDIClaimHistories(l_AMD_Clm_Hdr_ID,
                    function GetEDIClaimHistoriesSuccess(result) {
                        if (result.length > 0) {
                            if (result[0].ErrorMsg == "SUCCESS") {
                                $find("<%= rgEdiClaimHistories.ClientID %>").get_masterTableView().set_dataSource(result)
                                $find("<%= rgEdiClaimHistories.ClientID %>").get_masterTableView().dataBind();
                            }
                            else {
                                alert(result[0].ErrorMsg);
                                $find("<%= ralpBillingHistory.ClientID %>").hide("<%= divBilling.ClientID %>");
                                return false;
                            }
                        }
                        else {
                            $find("<%= rgEdiClaimHistories.ClientID %>").get_masterTableView().set_dataSource(new Array());
                            $find("<%= rgEdiClaimHistories.ClientID %>").get_masterTableView().dataBind();
                        }

                        $find("<%= rwEdiClaimHistories.ClientID %>").set_title("EDI History - " + $find("<%= rcbSearchStudents.ClientID %>").get_text() + " ( " + $find("<%= rtbName.ClientID %>").get_value() + " ); DOS: " + $find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("DOS"));
                        $find("<%= rwEdiClaimHistories.ClientID %>").show();
                        rgEdiClaimHistories_OnGridCreated($find("<%= rgEdiClaimHistories.ClientID %>"), "");
                        $find("<%= ralpBillingHistory.ClientID %>").hide("<%= divBilling.ClientID %>");

                    }, function GetEDIClaimHistoriesFailure(result) {
                        alert(result.get_message());
                        $find("<%= ralpBillingHistory.ClientID %>").hide("<%= divBilling.ClientID %>");
                    });

            }

            function rgEdiClaimHistories_OnCommand(sender, args) {
            }

            function rgEdiClaimHistories_OnRowDataBound(sender, args) {
                if (args.get_dataItem().EdiClmHdrID == null) {
                    $telerik.findElement(args.get_item().get_element(), "imgBtnPreview").style.display = "none";
                }
                $telerik.findElement(args.get_item().get_element(), "hfEdiClmBatHdrID").value = args.get_dataItem().EdiClmHdrID + "-" + args.get_dataItem().EDIClmBatID;
            }

            function imgBtnPreview_OnClientClick(sender) {
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value = "Y";
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value = "N";
                                break;
                            }
                        }
                    }
                }                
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

            function rgBillingHistory_OnCommand(sender, args) {
            }

            function getRadWindow() {
                var oWindow = null;
                if (window.radWindow)
                    oWindow = window.radWindow;
                else if (window.frameElement.radWindow)
                    oWindow = window.frameElement.radWindow;
                return oWindow;
            }

            //============================== Edi History End =============================================== //
            //=============================== Notes History Begin =============================================//

            function imgUtabHist_OnClientClick(sender, selectIndex) {
                $find("<%= ralpBillingHistory.ClientID %>").show("<%= divBilling.ClientID %>");
                if ($find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                    if ($find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() == selectIndex) {
                        BindUtabHistory();
                        return false;
                    }
                }
                $find("<%= rgBillingHistory.ClientID %>").clearSelectedItems();
                $find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_dataItems()[selectIndex].set_selected(true);
                BindUtabHistory();
                return false;
            }


            function BindUtabHistory() {

                if ($find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    var clm_hdr_id = $find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("claimNo");
                    PageMethods.getUtabNotesHistroy(clm_hdr_id, getUtabHistorySuccess, getUtabHistoryFailure);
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
                            $find("<%= ralpBillingHistory.ClientID %>").hide("<%= divBilling.ClientID %>");
                            alert(UtabHistoryList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        rgUtabHistory.set_dataSource(new Array());
                        rgUtabHistory.dataBind();
                    }
                    $find("<%= rwUtabHistory.ClientID %>").set_title("UTAB Notes History - " + $find("<%= rcbSearchStudents.ClientID %>").get_text() + " ( " + $find("<%= rtbName.ClientID %>").get_value() + " ); DOS: " + $find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("DOS"));
                    $find("<%= rwUtabHistory.ClientID %>").show();

                    rgUtabHistory_GridCreated($find("<%= rgUtabHistory.ClientID %>"), "");
                    $find("<%= ralpBillingHistory.ClientID %>").hide("<%= divBilling.ClientID %>");
                }

                function getUtabHistoryFailure(result) {
                    $find("<%= ralpBillingHistory.ClientID %>").hide("<%= divBilling.ClientID %>");
                    alert(result.get_message());
                    return false;
                }
            }

            function rwUtabHistory_OnClientShow(sender, args) {
                rgUtabHistory_GridCreated($find("<%= rgUtabHistory.ClientID %>"), "");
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

            // Notes History End //
            //------------------------------------------- AR History - Begin ------------------------------------------------------------------------------------------------
            function rwARHistory_OnClientClose(sender, args) {

            }
            function rwARHistory_OnClientShow(sender, args) {
                rgClmDetailHist_OnGridCreated($find("<%=rgARHistory.ClientID %>"), "");
            }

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
                    $find("<%= rgARHistory.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgARHistory.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = decidedHt + "px";
                    $find("<%= rgARHistory.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    if ((navigator.appName.indexOf("Internet Explorer") != -1) && (navigator.userAgent.indexOf("MSIE 9") != -1)) {
                        $find("<%= rgARHistory.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "98.5%";
                    }
                    else {
                        $find("<%= rgARHistory.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }

                $find("<%= rwARHistory.ClientID %>").set_height(document.getElementById("<%= tblARHistory.ClientID %>").clientHeight + 50);
                sender.MasterTableView.get_element().style.fontSize = "8pt";
                //            sender.MasterTableView.get_element().style.verticalAlign = "top";
            }

            function rgClmDetailHist_OnRowDataBound(sender, args) {

                var Row;
                var AttaColumnCell;
                Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()]
                AttaColumnCell = sender.get_masterTableView().getCellByColumnUniqueName(Row, "AttaColumn");

                if (args.get_dataItem().att_count != 0) {
                    AttaColumnCell.style.backgroundColor = "#FFB6C1";
                }
                //                args.get_item().get_element().getElementsByTagName("span")[0].parentElement.style.textAlign = "center";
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
                $find("<%= ralpBillingHistory.ClientID %>").show("<%= divBilling.ClientID %>");
                if ($find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                    if ($find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() == selectIndex) {
                        BindClaimHistory();
                        return false;
                    }
                }
                $find("<%= rgBillingHistory.ClientID %>").clearSelectedItems();
                $find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_dataItems()[selectIndex].set_selected(true);
                BindClaimHistory();
                return false;
            }

            function BindClaimHistory() {

                if ($find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    var clm_hdr_id = $find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("claimNo");
                    PageMethods.getClmDetailsHistory(clm_hdr_id, getClmDetailsHistorySuccess, getClmDetailsHistoryFailure);
                }

                function getClmDetailsHistorySuccess(HistoryList) {

                    var rgARHistory = $find("<%= rgARHistory.ClientID %>").get_masterTableView();
                    if (HistoryList.length > 0) {
                        if (HistoryList[0].ErrMsg == "SUCCESS") {
                            rgARHistory.set_virtualItemCount(HistoryList[0].RowCount);
                            rgARHistory.set_dataSource(HistoryList);
                            rgARHistory.dataBind();
                        }
                        else {
                            $find("<%= ralpBillingHistory.ClientID %>").hide("<%= divBilling.ClientID %>");
                            alert(HistoryList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        rgARHistory.set_dataSource(new Array());
                        rgARHistory.dataBind();
                    }

                    $find("<%= rwARHistory.ClientID %>").set_title("AR History - " + "Claim# : " + $find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("claimNo") + " / DOS : " + $find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("DOS"));
                    $find("<%= rwARHistory.ClientID %>").show();
                    $find("<%= ralpBillingHistory.ClientID %>").hide("<%= divBilling.ClientID %>");
                    rgClmDetailHist_OnGridCreated($find("<%=rgARHistory.ClientID %>"), "");
                }

                function getClmDetailsHistoryFailure() {
                    $find("<%= ralpBillingHistory.ClientID %>").hide("<%= divBilling.ClientID %>");
                    alert("Problem in getting claim details history. Please contact Administrator.");
                    return false;
                }
            }

            function AttacColumn_onclick(sender, args) {
                var item_index = sender.parentElement.parentElement.rowIndex - 1;
                var rgARHistory = $find("<%= rgARHistory.ClientID %>").get_masterTableView();
                rgARHistory.clearSelectedItems();
                rgARHistory.get_dataItems()[item_index].set_selected(true);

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

                document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_AR_QUEUE_TXN_ID";
                document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfPmARQueueTxnId").value = rgARHistory.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id");
                document.getElementById("<%= ucVWAttachments.ClientID %>_hfShowHierarchy").value = "N";
                document.getElementById("<%= ucVWAttachments.ClientID %>_hfWindowTitle").value = "Claim# " + $find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("claimNo") + " / Date: " + rgARHistory.get_selectedItems()[0].getDataKeyValue("last_updated_date") + " / User: " + rgARHistory.get_selectedItems()[0].getDataKeyValue("user_name") + " / AR Ref# " + rgARHistory.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id");
                ucVWAttachments()
                return false;
            }
            //------------------------------------------- AR History - End ------------------------------------------------------------------------------------------------
            //------------------------------------------- Receipt History - Begin ------------------------------------------------------------------------------------------------

            function imgReceiptHist_OnClientClick(sender, selectIndex) {
                $find("<%= ralpBillingHistory.ClientID %>").show("<%= divBilling.ClientID %>");
                if ($find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                    if ($find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex() == selectIndex) {
                        BindReceiptDetails();
                        return false;
                    }
                }
                $find("<%= rgBillingHistory.ClientID %>").clearSelectedItems();
                $find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_dataItems()[selectIndex].set_selected(true);
                BindReceiptDetails();
                return false;
            }

            function BindReceiptDetails() {

                if ($find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    var clm_hdr_id = $find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("claimNo");
                    PageMethods.getReceiptDetails(clm_hdr_id, getReceiptDetailsSuccess, getReceiptDetailsFailure);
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
                            $find("<%= ralpBillingHistory.ClientID %>").hide("<%= divBilling.ClientID %>");
                            alert(ReceiptList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        rgReceiptDetail.set_dataSource(new Array());
                        rgReceiptDetail.dataBind();
                    }
                    rgReceiptDetail.clearSelectedItems();

                    $find("<%= rwReceiptHistory.ClientID %>").set_title("Receipt History - Claim# " + $find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("claimNo") + " / DOS: " + $find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("DOS"));
                    $find("<%= rwReceiptHistory.ClientID %>").show();

                    rgReceiptDetail_GridCreated($find("<%= rgReceiptDetail.ClientID %>"), "");
                    $find("<%= ralpBillingHistory.ClientID %>").hide("<%= divBilling.ClientID %>");
                }


                function getReceiptDetailsFailure(result) {
                    $find("<%= ralpBillingHistory.ClientID %>").hide("<%= divBilling.ClientID %>");
                    alert(result.get_message());

                    return false;
                }
            }


            function rwReceiptHistory_OnClientShow(sender, args) {
                rgReceiptDetail_GridCreated($find("<%= rgReceiptDetail.ClientID %>"), "");
            }

            var browserWinHeight;
            function imgDocRec_onclick(sender) {
                var item_index = sender.parentElement.parentElement.rowIndex - 1;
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

                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_REC_ID"
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfPMRecId").value = rgReceiptDetail.get_selectedItems()[0].getDataKeyValue("pm_rec_id");
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                    document.getElementById("<%= ucVWAttachments.ClientID %>_hfWindowTitle").value = "Attachment for Claim #: " + $find("<%= rgBillingHistory.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("claimNo")
                    ucVWAttachments()
                }

                return false;
            }


            function rgReceiptDetail_OnRowDataBound(sender, args) {
                args.get_item().get_element().getElementsByTagName("td")[3].style.textAlign = "right";
            }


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





            //------------------------------------------- Receipt History - End ------------------------------------------------------------------------------------------------
        </script>
    </telerik:RadScriptBlock>
    <div id="divBilling" runat="server">
        <table id="tblBillingHistory" runat="server" width="100%">
            <tr>
                <td>
                    <table id="Fstrow" runat="server" width="100%">
                        <tr>
                            <td valign="top" style="width: 11%">
                                <asp:ImageButton ID="imgBillFind" runat="server" Height="15px" Width="15px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Groups" OnClientClick="return imgBillFind_OnClientClicked(this);" />
                                &nbsp;&nbsp;
                                <asp:Label ID="lblGrpNum" runat="server" Text="School #:"></asp:Label>
                            </td>
                            <td style="width: 10%">
                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td style="padding-left: 4px">
                                <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="90%" TabIndex="2">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 7%">
                                <asp:Label ID="lblStudent" runat="server" Text="Student: ">
                                </asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbSearchStudents" runat="server" AppendDataBoundItems="true"
                                    TabIndex="3" Filter="StartsWith" EmptyMessage="Select" DataTextField="name" DataValueField="ptyStuID"
                                    MarkFirstMatch="true" Width="100%" OnClientKeyPressing="rcbSearchStudents_OnClientKeyPressing"
                                    EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequesting="rcbSearchStudents_OnClientItemsRequesting"
                                    OnClientSelectedIndexChanged="rcbSearchStudents_OnClientSelectedIndexChanged"
                                    OnClientItemsRequested="rcbSearchStudents_OnClientItemsRequested">
                                    <WebServiceSettings Path="../wsBackStage.asmx" Method="GetStudents">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                                <asp:ImageButton ID="imgbtnInsurance" runat="server" ToolTip="Insurance" ImageUrl="~/Picture/InsuranceIcon.png"
                                    OnClientClick="return imgbtnInsurance_OnClientClick(this)" Width="20px" Height="20px"
                                    OnClick="imgbtnInsurance_OnClick" />
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 10%; padding-left: 32px">
                                <asp:Label ID="lblDateType" runat="server" Text="Date Type:"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbDateType" runat="server" Width="100px" TabIndex="4" MarkFirstMatch="true"
                                    Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbDateType_OnClientKeyPressing">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="SERVICE" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="PAYMENT" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td style="width: 40%">
                                <asp:Label ID="lblFrmDate" runat="server" Text="From: ">
                                </asp:Label>
                                &nbsp;
                                <telerik:RadDatePicker ID="rdpFrmDate" runat="server" MinDate="1800-01-01" MaxDate="3000-01-01"
                                    Width="100px" Calendar-ShowRowHeaders="false">
                                    <DateInput ID="diFrmDate" runat="server" TabIndex="5" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblToDate" runat="server" Text="To: ">
                                </asp:Label>
                                &nbsp;
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" MinDate="1800-01-01" MaxDate="3000-01-01"
                                    Width="100px" Calendar-ShowRowHeaders="false">
                                    <DateInput ID="diToDate" runat="server" TabIndex="6" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <br />
                                <asp:CompareValidator ID="cvDOSDate" runat="server" Type="Date" ControlToValidate="rdpToDate"
                                    ControlToCompare="rdpFrmDate" ValidationGroup="ValBillHistory" Operator="GreaterThan"
                                    ErrorMessage="To Date should be greater<br/> than From Date" Font-Names="Segoe UI"
                                    Display="Dynamic" Font-Bold="false" Font-Size="10pt" ForeColor="Red">
                                </asp:CompareValidator>
                            </td>
                            <td style="width: 3px">
                                <asp:Label ID="lblProvider" runat="server" Text="Provider: ">
                                </asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbProvider" runat="server" Width="100%" MarkFirstMatch="true"
                                    Filter="StartsWith" OnClientKeyPressing="rcbProvider_OnClientKeyPressing" TabIndex="7"
                                    EmptyMessage="All Providers" ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true"
                                    OnClientSelectedIndexChanged="rcbProvider_OnClientSelectedIndexChanged" DataValueField="pm_res_id"
                                    DataTextField="name" AppendDataBoundItems="true" DataSourceID="sdsProvider">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All Providers" Value="0" Selected="true" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                        <tr>
                            <td style="padding-left: 32px; width: 11%">
                                <asp:Label ID="lblViewBy" runat="server" Text="View By:"></asp:Label>
                            </td>
                            <td style="width: 5%">
                                <telerik:RadComboBox ID="rcbViewBy" runat="server" Width="100px" TabIndex="8" MarkFirstMatch="true"
                                    Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbViewBy_OnClientKeyPressing">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All Items" />
                                        <telerik:RadComboBoxItem runat="server" Text="Open Items" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td style="width: 11%">
                                <asp:Label ID="lblClaimSource" runat="server" Text="Claim Source:"></asp:Label>
                                &nbsp;
                                <telerik:RadComboBox ID="rcbClmSource" runat="server" Width="100px" TabIndex="9"
                                    MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                    OnClientKeyPressing="rcbClmSource_OnClientKeyPressing">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" />
                                        <telerik:RadComboBoxItem runat="server" Text="ADS" />
                                        <telerik:RadComboBoxItem runat="server" Text="PM" />
                                        <telerik:RadComboBoxItem runat="server" Text="EMR" />
                                        <telerik:RadComboBoxItem runat="server" Text="EXTERNAL" />
                                        <telerik:RadComboBoxItem runat="server" Text="COUNSEL" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                                <asp:Label ID="lblView" runat="server" Text="View:"></asp:Label>
                            </td>
                            <td style="width: 25%">
                                <asp:RadioButtonList ID="rblSumDet" runat="server" RepeatDirection="Horizontal" Font-Bold="false"
                                    TabIndex="10" Font-Size="12px" Font-Names="Segoe UI">
                                    <asp:ListItem Value="Summary" Text="Summary" Selected="True"></asp:ListItem>
                                    <asp:ListItem Value="Detail" Text="Detail"></asp:ListItem>
                                </asp:RadioButtonList>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="getclaims" runat="server" width="100%" cellpadding="0" cellspacing="0">
                        <tr>
                            <td align="center">
                                <telerik:RadButton ID="rbGetClaim" runat="server" TabIndex="11" Text="Get Claims"
                                    OnClientClicking="rbGetClaim_OnClientClicking" ValidationGroup="ValBillHistory">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblBillHis" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgBillingHistory" runat="server" CellSpacing="0" GridLines="None"
                                    AutoGenerateColumns="false" Width="100%" ShowFooter="false" AllowFilteringByColumn="true"
                                    AllowSorting="True">
                                    <ExportSettings OpenInNewWindow="true" ExportOnlyData="true" IgnorePaging="True"
                                        FileName="Billing_Report" Pdf-DefaultFontFamily="Arial" Pdf-PageBottomMargin="0.5in"
                                        Pdf-PageLeftMargin="0.5in" Pdf-PageRightMargin="0.5in" Pdf-PageTopMargin="0.4in">
                                        <Pdf PageWidth="1250" PaperSize="A4" PageHeight="900" />
                                    </ExportSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings AllowDragToGroup="false" Scrolling-AllowScroll="true">
                                        <Scrolling FrozenColumnsCount="8" SaveScrollPosition="true" UseStaticHeaders="true"
                                            AllowScroll="true" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="GridCreated" OnCommand="rgBillingHistory_OnCommand" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" ExpandCollapseColumn-Display="false"
                                        AllowMultiColumnSorting="true" Width="100%" HeaderStyle-HorizontalAlign="Center"
                                        DataKeyNames="claimNo, status, amtCharge" ClientDataKeyNames="claimNo,DOS">
                                        <CommandItemSettings ShowAddNewRecordButton="false" RefreshText="" />
                                        <ExpandCollapseColumn Visible="false" ItemStyle-Width="0px">
                                        </ExpandCollapseColumn>
                                        <CommandItemTemplate>
                                            <td align="right" style="width: 80%; white-space: nowrap;">
                                                <asp:ImageButton ID="imgbtnExportToEx" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                                    ToolTip="Export to Excel" OnClick="imgbtnExportToExcelButton_OnClick" />
                                            </td>
                                            <td align="right">
                                                <asp:ImageButton ID="ExportToPDFButton" runat="server" ImageUrl="~/Picture/ExportToPDF.png"
                                                    Height="17px" Width="17px" CommandName="ExportToPdfCommandName" ToolTip="Export to PDF" />
                                            </td>
                                            <td align="right" width="3%" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                            </td>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridExpandColumn UniqueName="ExpandColumn" HeaderStyle-Width="20px" ItemStyle-Width="20px">
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridExpandColumn>
                                            <telerik:GridTemplateColumn AllowFiltering="false" AllowSorting="false" UniqueName="EDIHistory">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgbtnHistories" runat="server" ImageUrl="~/Picture/History_Icon.png"
                                                        ToolTip="EDI History" Width="20px" Height="20px" />
                                                </ItemTemplate>
                                                <ItemStyle Width="30px" HorizontalAlign="Left" />
                                                <HeaderStyle Width="30px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" AllowSorting="true"
                                                UniqueName="NotesHistory">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgUtabHist" Width="20px" Height="20px" runat="server" ImageUrl="~/Picture/utab_History.png"
                                                        ToolTip="Notes" />
                                                </ItemTemplate>
                                                <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                <HeaderStyle Width="30px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" AllowSorting="true"
                                                UniqueName="ARHistory">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgARHistory" Width="20px" Height="20px" runat="server" ToolTip="AR History"
                                                        ImageUrl="~/Picture/History.jpg" />
                                                </ItemTemplate>
                                                <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                <HeaderStyle Width="30px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" AllowSorting="true"
                                                UniqueName="ReceiptHistory">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgReceiptHist" Width="20px" Height="20px" runat="server" ImageUrl="~/Picture/receipt.png"
                                                        ToolTip="Receipt History" />
                                                </ItemTemplate>
                                                <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                                <HeaderStyle Width="30px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn HeaderText="Claim #" DataField="claimNo" UniqueName="claimNo"
                                                SortExpression="claimNo" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-HorizontalAlign="Right" ItemStyle-Wrap="false" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <%-- <telerik:GridBoundColumn HeaderText="CPT" DataField="procCode" SortExpression="procCode"
                                                UniqueName="procCode" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="90px" ItemStyle-Width="90px" FilterControlWidth="50px"
                                                ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="false" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true">
                                            </telerik:GridBoundColumn>--%>
                                            <telerik:GridBoundColumn HeaderText="Payer Ctrl #" DataField="Payer_ctrl" UniqueName="Payer_ctrl"
                                                SortExpression="Payer_ctrl" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-HorizontalAlign="left" ItemStyle-Wrap="false" HeaderStyle-Width="150px"
                                                ItemStyle-Width="150px" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="DOS" DataField="DOS" SortExpression="DOS" UniqueName="DOS"
                                                DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" FilterControlWidth="70%"
                                                ItemStyle-HorizontalAlign="Center" HeaderStyle-Wrap="True" CurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Charged" DataField="amtCharge" SortExpression="amtCharge"
                                                DataFormatString="{0:n}" UniqueName="amtCharge" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="110px"
                                                ItemStyle-Width="110px" FilterControlWidth="70%" ItemStyle-HorizontalAlign="Right"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Applied" DataField="paid_amt" SortExpression="paid_amt"
                                                DataFormatString="{0:n}" UniqueName="paid_amt" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="110px" ItemStyle-Width="110px" FilterControlWidth="70%"
                                                ItemStyle-HorizontalAlign="Right" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                HeaderStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridCalculatedColumn HeaderText="Balance" UniqueName="TotalBalance" CurrentFilterFunction="EqualTo"
                                                DataType="System.Decimal" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Right"
                                                DataFormatString="{0:n}" FilterControlWidth="70%" AllowFiltering="true" SortExpression="amtCharge, paid_amt"
                                                DataFields="amtCharge, paid_amt" Expression='{0} - {1}' HeaderStyle-Font-Bold="true"
                                                HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                            </telerik:GridCalculatedColumn>
                                            <telerik:GridBoundColumn HeaderText="Provider" DataField="provName" SortExpression="provName"
                                                UniqueName="provName" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                HeaderStyle-Width="200px" ItemStyle-Width="200px" FilterControlWidth="70%" HeaderStyle-Wrap="false"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Health Center" DataField="hcname" UniqueName="hcname"
                                                SortExpression="hcname" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-HorizontalAlign="Left" ItemStyle-Wrap="false" HeaderStyle-Width="200px"
                                                ItemStyle-Width="200px" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Claim Source" DataField="claimsource" SortExpression="claimsource"
                                                UniqueName="claimsource" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                HeaderStyle-Width="110px" ItemStyle-Width="110px" FilterControlWidth="70%" HeaderStyle-Wrap="false"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbFStatus" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("claimsource").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="FilterClmSourceIndexChanged" Width="100px" MarkFirstMatch="true"
                                                        Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbFStatus_OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" />
                                                            <telerik:RadComboBoxItem Text="ADS" Value="ADS" />
                                                            <telerik:RadComboBoxItem Text="PM" Value="PM" />
                                                            <telerik:RadComboBoxItem Text="EMR" Value="EMR" />
                                                            <telerik:RadComboBoxItem Text="EXTERNAL" Value="EXTERNAL" />
                                                            <telerik:RadComboBoxItem Text="COUNSEL" Value="COUNSEL" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbStatus" runat="server">
                                                        <script type="text/javascript">
                                                            function FilterClmSourceIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("claimsource", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("claimsource", args.get_item().get_value(), "EqualTo");


                                                            }

                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Status" DataField="status" SortExpression="status"
                                                UniqueName="status" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="130px" ItemStyle-Width="130px" FilterControlWidth="90px"
                                                ItemStyle-HorizontalAlign="Left" HeaderStyle-Wrap="false" CurrentFilterFunction="StartsWith">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbClmStatus" runat="server" CheckBoxes="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("status").CurrentFilterValue %>'
                                                        Width="120px" EnableCheckAllItemsCheckBox="true" Localization-AllItemsCheckedString="All Status"
                                                        OnClientDropDownClosing="OnClientDropDownClosing" Localization-CheckAllString="All"
                                                        AutoPostBack="true" OnSelectedIndexChanged="rcbClmStatus_OnSelectedIndexChanged"
                                                        OnPreRender="rcbClmStatus_OnPreRender" MarkFirstMatch="true" Filter="StartsWith"
                                                        ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbClmStatus_OnClientKeyPressing">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="NEW" Value="NEW" />
                                                            <telerik:RadComboBoxItem Text="READY" Value="READY" />
                                                            <telerik:RadComboBoxItem Text="ERROR" Value="ERROR" />
                                                            <telerik:RadComboBoxItem Text="SUBMITTED" Value="SUBMITTED" />
                                                            <telerik:RadComboBoxItem Text="RECONCILE" Value="RECONCILE" />
                                                            <telerik:RadComboBoxItem Text="COMPLETED" Value="COMPLETED" />
                                                            <telerik:RadComboBoxItem Text="UTAB" Value="UTAB" />
                                                            <telerik:RadComboBoxItem Text="CANCEL" Value="CANCEL" />
                                                            <telerik:RadComboBoxItem Text="VOID" Value="VOID" />
                                                            <telerik:RadComboBoxItem Text="RESET" Value="RESET" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </FilterTemplate>
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="First Submit Date" DataField="edi_first_sent_date"
                                                SortExpression="edi_first_sent_date" UniqueName="edi_first_sent_date" DataType="System.DateTime"
                                                DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" FilterControlWidth="70%"
                                                ItemStyle-HorizontalAlign="Center" HeaderStyle-Wrap="True" CurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Last Submit Date" DataField="edi_last_sent_date"
                                                SortExpression="edi_last_sent_date" UniqueName="edi_last_sent_date" DataType="System.DateTime"
                                                DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" FilterControlWidth="70%"
                                                ItemStyle-HorizontalAlign="Center" HeaderStyle-Wrap="true" CurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                        <NestedViewSettings DataSourceID="sdsBillingDetail">
                                            <ParentTableRelation>
                                                <telerik:GridRelationFields DetailKeyField="claimdetno" MasterKeyField="claimdetno" />
                                            </ParentTableRelation>
                                        </NestedViewSettings>
                                        <NestedViewTemplate>
                                            <telerik:RadGrid ID="rgBillingDetail" runat="server" Width="80%" AllowSorting="false"
                                                AutoGenerateColumns="false" CellSpacing="0" GridLines="None" AllowFilteringByColumn="false"
                                                OnItemCommand="rgBillingDetail_OnItemCommand" HeaderStyle-HorizontalAlign="Center"
                                                HeaderStyle-VerticalAlign="Top" OnItemDataBound="rgBillingDetail_OnItemDataBound">
                                                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="None" DataKeyNames="bill_method,amd_clm_det_id"
                                                    ExpandCollapseColumn-Display="false">
                                                    <NoRecordsTemplate>
                                                        <div>
                                                            No records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridExpandColumn UniqueName="ExpandColumn" HeaderStyle-Width="30px" ItemStyle-VerticalAlign="Top">
                                                        </telerik:GridExpandColumn>
                                                        <telerik:GridBoundColumn HeaderText="CPT" DataField="entered_prc_code" SortExpression="entered_prc_code"
                                                            UniqueName="entered_prc_code" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                            ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Left"
                                                            HeaderStyle-Wrap="false">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Charged" DataField="charged" SortExpression="charged"
                                                            DataFormatString="{0:n}" UniqueName="charged" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                            ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Right"
                                                            HeaderStyle-Wrap="false">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Applied" DataField="applied" SortExpression="applied"
                                                            DataFormatString="{0:n}" UniqueName="applied" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                            ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Right"
                                                            HeaderStyle-Wrap="false">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Balance" DataField="balance" SortExpression="balance"
                                                            DataFormatString="{0:n}" UniqueName="balance" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                            ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Right"
                                                            HeaderStyle-Wrap="false">
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                    <NestedViewSettings>
                                                        <ParentTableRelation>
                                                            <telerik:GridRelationFields DetailKeyField="amd_clm_det_id" MasterKeyField="amd_clm_det_id" />
                                                        </ParentTableRelation>
                                                    </NestedViewSettings>
                                                    <NestedViewTemplate>
                                                        <telerik:RadGrid ID="rgBillingDetailAllocation" runat="server" Width="100%" AllowSorting="false"
                                                            CellSpacing="0" GridLines="None" AllowFilteringByColumn="false" OnItemDataBound="rgBillingDetailAllocation_OnItemDataBound">
                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="None">
                                                                <NoRecordsTemplate>
                                                                    <div>
                                                                        No records to display
                                                                    </div>
                                                                </NoRecordsTemplate>
                                                                <Columns>
                                                                    <telerik:GridTemplateColumn HeaderText="Allocation Code" DataField="allocation_code"
                                                                        SortExpression="allocation_code">
                                                                        <ItemTemplate>
                                                                            <asp:LinkButton ID="lnkAllocCode" runat="server" Text='<%#Eval("allocation_code") %>'
                                                                                OnClientClick="return lnkAllocCode_OnClientClick(this)" Style="vertical-align: bottom"></asp:LinkButton>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="False" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="False" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Allocation Date" UniqueName="allocation_date"
                                                                        DataField="serv_date" DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="False" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="False" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Transaction Type" UniqueName="TxnType" HeaderStyle-Font-Bold="true"
                                                                        DataField="txn_type" ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Left"
                                                                        HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false" HeaderStyle-Width="100px"
                                                                        ItemStyle-Width="100px" FilterControlWidth="100px" CurrentFilterFunction="StartsWith"
                                                                        AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Allocation Type" UniqueName="allocation_type"
                                                                        HeaderStyle-Font-Bold="true" DataField="allocation_type" ItemStyle-VerticalAlign="Top"
                                                                        ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                                        HeaderStyle-Width="100px" ItemStyle-Width="100px" HeaderStyle-Wrap="false" Display="false">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Allocation #" UniqueName="allocation_no" DataField="allocation_no">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" Wrap="False" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" Wrap="False" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Origin Alloc #" UniqueName="Origin_no" DataField="Origin_no">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" Wrap="False" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" Wrap="False" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Check #" UniqueName="claimNo" DataField="chk_num"
                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                                        ItemStyle-HorizontalAlign="Right" ItemStyle-Wrap="false" HeaderStyle-Width="70px"
                                                                        ItemStyle-Width="70px" FilterControlWidth="100px" CurrentFilterFunction="EqualTo"
                                                                        AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Check Date" UniqueName="ChkDate" DataField="Check_date"
                                                                        DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-HorizontalAlign="Center"
                                                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Center"
                                                                        ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" FilterControlWidth="100px"
                                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Applied" UniqueName="paidAppDet" HeaderStyle-Font-Bold="true"
                                                                        DataField="paid_applied" ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Right"
                                                                        HeaderStyle-HorizontalAlign="Center" DataFormatString="{0:n}" ItemStyle-Wrap="false"
                                                                        HeaderStyle-Width="100px" ItemStyle-Width="100px" FilterControlWidth="100px"
                                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="User" UniqueName="UserName" HeaderStyle-Font-Bold="true"
                                                                        DataField="user_name" ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Left"
                                                                        HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false" CurrentFilterFunction="StartsWith"
                                                                        AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Memo" UniqueName="memo" HeaderStyle-Font-Bold="true"
                                                                        HeaderStyle-Wrap="true" DataField="memo" ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Left"
                                                                        ItemStyle-Wrap="true" HeaderStyle-HorizontalAlign="Center" CurrentFilterFunction="StartsWith"
                                                                        AutoPostBackOnFilter="true">
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                        <asp:SqlDataSource ID="sdsBillingDetailAllocation" runat="server" ProviderName="System.Data.OracleClient">
                                                        </asp:SqlDataSource>
                                                    </NestedViewTemplate>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsBillingDetail" runat="server" ProviderName="System.Data.OracleClient">
                                            </asp:SqlDataSource>
                                        </NestedViewTemplate>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Button ID="btnBillSelect" runat="server" Text="Hidden" Style="display: none;" />
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfStuID" runat="server" />
                    <asp:HiddenField ID="hfclmHdrid" runat="server" />
                    <asp:HiddenField ID="hfFiltering" runat="server" />
                    <asp:HiddenField ID="hfGrpName" runat="server" />
                    <asp:HiddenField ID="hfBillHisGrpID" runat="server" />
                    <asp:HiddenField ID="hfFilterExp" runat="server" />
                    <UC:ucVWAttachments ID="ucVWAttachments" runat="server" />
                    <asp:HiddenField ID="hfERAFlagRecIdEraId" runat="server" />
                    <asp:Button ID="btnViewAtt" runat="server" Style="display: none" />   
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwInsurance" runat="server" Modal="true" Height="850px" KeepInScreenBounds="true"
            Behaviors="Close, Move" Width="930px" VisibleStatusbar="false" OnClientShow="rwInsurance_OnClientShow"
            OnClientClose="rwInsurance_OnClientClose">
            <ContentTemplate>
                <div id="divInsurance" runat="server">
                    <UC:ucInsuranceInfo ID="ucInsuranceInfo" runat="server" />
                </div>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    <asp:SqlDataSource ID="sdsProvider" runat="server" ProviderName="System.Data.OracleClient"
        SelectCommand=" SELECT
                                              pr.pm_res_id
                                              , pm_pkg.get_resource_name(pr.pm_res_id)  name
                                        FROM
                                              pm_resources pr
                                        WHERE 
                                              resource_type='P'
                                              AND pr.grp_id = :P_GRP_ID
                                       ORDER BY
                                              name">
        <SelectParameters>
            <asp:ControlParameter ControlID="hfBillHisGrpID" PropertyName="Value" Name="P_GRP_ID"
                DbType="Int32" />
        </SelectParameters>
    </asp:SqlDataSource>
    <asp:SqlDataSource ID="sdsPostedClaims" runat="server" ProviderName="System.Data.OracleClient">
    </asp:SqlDataSource>
    <telerik:RadGrid ID="rgHiddenBillingGrid" runat="server" GridLines="None" Style="display: none"
        AutoGenerateColumns="false" HeaderStyle-Font-Bold="true">
        <ExportSettings OpenInNewWindow="true" ExportOnlyData="true" IgnorePaging="true"
            FileName="Billing_History" Pdf-DefaultFontFamily="Arial" Pdf-PageBottomMargin="0.5in"
            Pdf-PageLeftMargin="0.5in" Pdf-PageRightMargin="0.5in" Pdf-PageTopMargin="0.4in">
            <Pdf PaperSize="A4" PageWidth="2850" PageHeight="900" />
        </ExportSettings>
        <MasterTableView Width="100%" EditMode="InPlace" CommandItemDisplay="Top" HeaderStyle-Font-Bold="true"
            HeaderStyle-HorizontalAlign="Center" AllowMultiColumnSorting="true" PagerStyle-AlwaysVisible="true"
            ItemStyle-VerticalAlign="Top" PagerStyle-Mode="NextPrevAndNumeric">
            <Columns>
                <%--  <telerik:GridExpandColumn UniqueName="ExpandColumn" HeaderStyle-Width="25px" ItemStyle-VerticalAlign="Top">
                </telerik:GridExpandColumn>--%>
                <telerik:GridBoundColumn HeaderText="Claim#" DataField="ClaimNo" SortExpression="ClaimNo"
                    UniqueName="ClaimNo" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                    ItemStyle-HorizontalAlign="Right" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                    ItemStyle-Width="90px" FilterControlWidth="50px" CurrentFilterFunction="EqualTo"
                    AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Payer Ctrl#" DataField="Payer_Ctrl" UniqueName="Payer_Ctrl"
                    SortExpression="Payer_Ctrl" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                    ItemStyle-HorizontalAlign="left" ItemStyle-Wrap="false" HeaderStyle-Width="120px"
                    ItemStyle-Width="120px" FilterControlWidth="50%" CurrentFilterFunction="EqualTo"
                    AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="CPT" DataField="CPT" SortExpression="CPT" HeaderStyle-Font-Bold="true"
                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                    ItemStyle-Width="90px" FilterControlWidth="50px" ItemStyle-HorizontalAlign="Left"
                    HeaderStyle-Wrap="false" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="DOS" DataField="DOS" SortExpression="DOS" DataType="System.DateTime"
                    DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                    ItemStyle-Wrap="false" HeaderStyle-Width="90px" ItemStyle-Width="90px" FilterControlWidth="50px"
                    ItemStyle-HorizontalAlign="Center" HeaderStyle-Wrap="false" CurrentFilterFunction="EqualTo"
                    AutoPostBackOnFilter="true">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Charged" DataField="Charged" SortExpression="Charged"
                    DataFormatString="{0:n}" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                    ItemStyle-Wrap="false" HeaderStyle-Width="90px" ItemStyle-Width="90px" FilterControlWidth="50px"
                    ItemStyle-HorizontalAlign="Right" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                    HeaderStyle-Wrap="false">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Applied" DataField="Applied" SortExpression="Applied"
                    DataFormatString="{0:n}" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                    ItemStyle-Wrap="false" HeaderStyle-Width="90px" ItemStyle-Width="90px" FilterControlWidth="50px"
                    ItemStyle-HorizontalAlign="Right" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                    HeaderStyle-Wrap="false">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Balance" DataField="Balance" SortExpression="Balance"
                    DataFormatString="{0:n}" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                    ItemStyle-Wrap="false" HeaderStyle-Width="90px" ItemStyle-Width="90px" FilterControlWidth="50px"
                    ItemStyle-HorizontalAlign="Right" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                    HeaderStyle-Wrap="false">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Bill Method" DataField="Bill Method" SortExpression="Bill Method"
                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                    HeaderStyle-Width="100px" ItemStyle-Width="100px" FilterControlWidth="50px" ItemStyle-HorizontalAlign="Left"
                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Provider" DataField="Provider" SortExpression="Provider"
                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" HeaderStyle-Width="200px"
                    ItemStyle-Width="150px" FilterControlWidth="150px" HeaderStyle-Wrap="false" CurrentFilterFunction="StartsWith"
                    AutoPostBackOnFilter="true">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Health Center" DataField="Health Center" SortExpression="Health Center"
                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Left"
                    ItemStyle-Wrap="false" HeaderStyle-Width="200px" ItemStyle-Width="200px" FilterControlWidth="50%"
                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Claim Source" DataField="Claim Source" SortExpression="Claim Source"
                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" HeaderStyle-Width="120px"
                    ItemStyle-Width="120px" FilterControlWidth="60px" HeaderStyle-Wrap="false" CurrentFilterFunction="StartsWith"
                    AutoPostBackOnFilter="true">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Status" DataField="Status" SortExpression="Status"
                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                    HeaderStyle-Width="130px" ItemStyle-Width="130px" FilterControlWidth="90px" ItemStyle-HorizontalAlign="Left"
                    HeaderStyle-Wrap="false" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="First Submit Date" DataField="edi_first_sent_date"
                    SortExpression="edi_first_sent_date" UniqueName="edi_first_sent_date" DataType="System.DateTime"
                    DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                    ItemStyle-Wrap="false" HeaderStyle-Width="9%" ItemStyle-Width="9%" FilterControlWidth="50%"
                    ItemStyle-HorizontalAlign="Center" HeaderStyle-Wrap="True" CurrentFilterFunction="EqualTo"
                    AutoPostBackOnFilter="true">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Last Submit Date" DataField="edi_last_sent_date"
                    SortExpression="edi_last_sent_date" UniqueName="edi_last_sent_date" DataType="System.DateTime"
                    DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                    ItemStyle-Wrap="false" HeaderStyle-Width="9%" ItemStyle-Width="9%" FilterControlWidth="50%"
                    ItemStyle-HorizontalAlign="Center" HeaderStyle-Wrap="true" CurrentFilterFunction="EqualTo"
                    AutoPostBackOnFilter="true">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Allocation Code" DataField="allocation code">
                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="10%" Wrap="False" />
                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" Wrap="False" />
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Allocation Date" DataField="Allocation Date"
                    DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}">
                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="10%" Wrap="False" />
                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="False" />
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Allocation#" DataField="Allocation #">
                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="10%" Wrap="False" />
                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" Wrap="False" />
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Origin Alloc#" DataField="Origin Alloc #">
                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="10%" Wrap="False" />
                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" Wrap="False" />
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Check#" DataField="Check #" HeaderStyle-HorizontalAlign="Center"
                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Right"
                    ItemStyle-Wrap="false" HeaderStyle-Width="10%" ItemStyle-Width="10%" FilterControlWidth="100px"
                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Check Date" DataField="Check date" DataType="System.DateTime"
                    DataFormatString="{0:MM-dd-yyyy}">
                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="10%" Wrap="False" />
                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="False" />
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Applied Amt" HeaderStyle-Font-Bold="true" DataField="Applied Amt"
                    ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Right" ItemStyle-Wrap="false"
                    HeaderStyle-Width="10%" ItemStyle-Width="10%" FilterControlWidth="100px" CurrentFilterFunction="EqualTo"
                    AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Allocation Type" HeaderStyle-Font-Bold="true"
                    DataField="allocation type" ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Left"
                    HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false" HeaderStyle-Width="20%"
                    ItemStyle-Width="20%" FilterControlWidth="100px" CurrentFilterFunction="StartsWith"
                    AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Transaction Type" HeaderStyle-Font-Bold="true"
                    DataField="Transaction Type" ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Left"
                    HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false" HeaderStyle-Width="20%"
                    ItemStyle-Width="20%" FilterControlWidth="100px" CurrentFilterFunction="StartsWith"
                    AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="User" HeaderStyle-Font-Bold="true" DataField="User"
                    ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign="Center"
                    ItemStyle-Wrap="false" HeaderStyle-Width="20%" ItemStyle-Width="20%" FilterControlWidth="100px"
                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                </telerik:GridBoundColumn>
                <telerik:GridBoundColumn HeaderText="Memo" HeaderStyle-Font-Bold="true" DataField="memo"
                    ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign="Center"
                    ItemStyle-Wrap="false" HeaderStyle-Width="150px" ItemStyle-Width="150px" FilterControlWidth="100px"
                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                </telerik:GridBoundColumn>
            </Columns>
        </MasterTableView>
    </telerik:RadGrid>
    <telerik:RadWindow ID="rwAllocCodeDesc" runat="server" VisibleStatusbar="false" Title="Allocation Description"
        AutoSize="true" Behaviors="Move" KeepInScreenBounds="true" Modal="true">
        <ContentTemplate>
            <table width="500px">
                <tr>
                    <td style="vertical-align: top;">
                        <asp:Label ID="lblAllocCodeDesc" runat="server" SkinID="NoBold">
                        </asp:Label>
                    </td>
                </tr>
                <tr>
                    <td align="center">
                        <telerik:RadButton ID="rbAllocCodeDescOk" runat="server" Text="Ok" OnClientClicked="rbAllocCodeDescOk_OnClientClicked"
                            AutoPostBack="false">
                        </telerik:RadButton>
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
                            HeaderStyle-Font-Bold="true" AllowFilteringByColumn="false" AllowSorting="false">
                            <ClientSettings>
                                <ClientEvents OnCommand="rgEdiClaimHistories_OnCommand" OnRowDataBound="rgEdiClaimHistories_OnRowDataBound" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            </ClientSettings>
                            <MasterTableView Width="100%" ClientDataKeyNames="EDIClmBatID,EdiClmHdrID" Font-Size="8pt">
                                <Columns>
                                    <telerik:GridBoundColumn DataField="StatusDate" FilterControlAltText="Filter StatusDate column"
                                        AutoPostBackOnFilter="true" HeaderText="Date" SortExpression="StatusDate" UniqueName="StatusDate"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <ItemStyle Width="73px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                        <HeaderStyle Width="73px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="ClaimPatAcctNum" FilterControlAltText="Filter ClaimPatAcctNum column"
                                        AutoPostBackOnFilter="true" HeaderText="Pat Acct #" SortExpression="ClaimPatAcctNum"
                                        UniqueName="ClaimPatAcctNum" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <ItemStyle Width="90px" VerticalAlign="Top" HorizontalAlign="Right" />
                                        <HeaderStyle Width="90px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="PayerClmID" FilterControlAltText="Filter PayerClmID column"
                                        AutoPostBackOnFilter="true" HeaderText="Payer Clm ID" SortExpression="PayerClmID"
                                        UniqueName="PayerClmID" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <ItemStyle Width="178px" VerticalAlign="Top" HorizontalAlign="Right" />
                                        <HeaderStyle Width="178px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="Source" FilterControlAltText="Filter Source column"
                                        HeaderText="Source" SortExpression="Source" UniqueName="Source" AllowFiltering="false">
                                        <ItemStyle Width="93px" VerticalAlign="Top" Wrap="true" />
                                        <HeaderStyle Width="93px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="DocType" FilterControlAltText="Filter DocType column"
                                        AutoPostBackOnFilter="true" HeaderText="Doc Type" SortExpression="DocType" UniqueName="DocType"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <ItemStyle Width="100px" VerticalAlign="Top" Wrap="true" />
                                        <HeaderStyle Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="Status" FilterControlAltText="Filter Status column"
                                        HeaderText="Status" SortExpression="Status" UniqueName="Status" AllowFiltering="false">
                                        <ItemStyle Width="80px" VerticalAlign="Top" Wrap="true" />
                                        <HeaderStyle Width="80px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="ClaimStatus" FilterControlAltText="Filter ClaimStatus column"
                                        HeaderText="Clm Status" SortExpression="ClaimStatus" UniqueName="ClaimStatus"
                                        AllowFiltering="false">
                                        <ItemStyle Width="85px" VerticalAlign="Top" Wrap="true" />
                                        <HeaderStyle Width="85px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="Message" FilterControlAltText="Filter Message column"
                                        HeaderText="Message" SortExpression="Source" UniqueName="Message" AllowFiltering="false">
                                        <ItemStyle Width="138px" VerticalAlign="Top" Wrap="true" />
                                        <HeaderStyle Width="138px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="EDIClmBatID" FilterControlAltText="Filter EDIClmBatID column"
                                        AutoPostBackOnFilter="true" HeaderText="Bat #" SortExpression="EDIClmBatID" UniqueName="EDIClmBatID"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                        <ItemStyle Width="50px" VerticalAlign="Top" HorizontalAlign="Right" />
                                        <HeaderStyle Width="50px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn HeaderText="">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="imgBtnPreview" runat="server" ImageUrl="~/Picture/ViewIcon.png"
                                                CommandName="Preview" ToolTip="Preview" OnClientClick="return imgBtnPreview_OnClientClick(this)"/>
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
    <telerik:RadWindow ID="rwUtabHistory" runat="server" Behaviors="Close, Move" KeepInScreenBounds="true"
        Title="Receipt History" Opacity="100" VisibleStatusbar="false" AutoSize="true"
        OnClientShow="rwUtabHistory_OnClientShow" Width="640px" Modal="true">
        <ContentTemplate>
            <table id="tblUtabHistory" runat="server">
                <tr>
                    <td valign="top">
                        <telerik:RadGrid ID="rgUtabHistory" runat="server" AutoGenerateColumns="false" AllowSorting="false"
                            Width="610px">
                            <ClientSettings>
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnCommand="function(){}" />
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
                                    <telerik:GridBoundColumn HeaderText="Type" UniqueName="NotesType" DataField="NotesType"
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
    <telerik:RadWindow ID="rwARHistory" runat="server" Behaviors="Close, Move" KeepInScreenBounds="true"
        Title="AR History" Opacity="100" VisibleStatusbar="false" OnClientClose="rwARHistory_OnClientClose"
        Width="1170px" Modal="true" OnClientShow="rwARHistory_OnClientShow">
        <ContentTemplate>
            <table id="tblARHistory" runat="server" style="table-layout: fixed">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgARHistory" runat="server" AllowFilteringByColumn="false" AutoGenerateColumns="false"
                            HeaderStyle-HorizontalAlign="Center" Width="1130px">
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
                                    <telerik:GridBoundColumn HeaderText="AR Ref #" DataField="pm_ar_queue_txn_id" SortExpression="pm_ar_queue_txn_id"
                                        UniqueName="pm_ar_queue_txn_id" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px" ItemStyle-HorizontalAlign="Right"
                                        HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Resolved On" DataField="last_updated_date" SortExpression="last_updated_date"
                                        DataFormatString="{0:MM-dd-yyyy}" UniqueName="last_updated_date" HeaderStyle-Font-Bold="true"
                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="125px"
                                        ItemStyle-Width="125px" ItemStyle-HorizontalAlign="center" HeaderStyle-Wrap="false"
                                        HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Resolver" DataField="resolver" SortExpression="resolver"
                                        UniqueName="resolver" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px" ItemStyle-HorizontalAlign="Left"
                                        HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Portal User" DataField="PortalUser" SortExpression="PortalUser"
                                        UniqueName="PortalUser" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Left"
                                        HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Response" DataField="response" SortExpression="response"
                                        UniqueName="response" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="true" HeaderStyle-Width="130px" ItemStyle-Width="130px" ItemStyle-HorizontalAlign="Left"
                                        HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Claim Notes" DataField="ThisClaimNotes" SortExpression="ThisClaimNotes"
                                        UniqueName="ThisClaimNotes" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="true" HeaderStyle-Width="150px" ItemStyle-Width="150px" ItemStyle-HorizontalAlign="Left"
                                        HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Notes" DataField="notes" SortExpression="notes"
                                        UniqueName="notes" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="true" HeaderStyle-Width="180px" ItemStyle-Width="180px" ItemStyle-HorizontalAlign="Left"
                                        HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Category" DataField="category" SortExpression="category"
                                        UniqueName="category" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="true" HeaderStyle-Width="120px" ItemStyle-Width="120px" ItemStyle-HorizontalAlign="Left"
                                        HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Owner" DataField="user_name" SortExpression="user_name"
                                        UniqueName="user_name" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Left"
                                        HeaderStyle-Wrap="false" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn HeaderText="System Closed?" DataField="sys_closed" SortExpression="sys_closed"
                                        UniqueName="sys_closed" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="90px" ItemStyle-Width="90px" ItemStyle-HorizontalAlign="center"
                                        HeaderStyle-Wrap="true" HeaderStyle-Font-Size="8pt" ItemStyle-Font-Size="8pt">
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbsysclosed" runat="server" SkinID="NoBold" Onclick="javascript:return false;" />
                                        </ItemTemplate>
                                    </telerik:GridTemplateColumn>
                                    <%--  <telerik:GridCheckBoxColumn DataField="sys_closed" UniqueName="sys_closed" HeaderText="System Closed?"
                                            DataType="System.Boolean">
                                            <HeaderStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" Font-Size="8pt"
                                                Font-Bold="true" />
                                            <ItemStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" Font-Size="8pt" />
                                        </telerik:GridCheckBoxColumn>--%>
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
        OnClientShow="rwReceiptHistory_OnClientShow" Width="410px" Modal="true">
        <ContentTemplate>
            <table id="tblReceiptHistory" runat="server" style="table-layout: fixed;">
                <tr>
                    <td valign="top">
                        <telerik:RadGrid ID="rgReceiptDetail" runat="server" AutoGenerateColumns="false"
                            AllowSorting="false" Width="100%">
                            <ClientSettings>
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnCommand="function(){}" OnRowDataBound="rgReceiptDetail_OnRowDataBound" />
                            </ClientSettings>
                            <MasterTableView HeaderStyle-HorizontalAlign="Center" DataKeyNames="pm_rec_id, ReceiptDate, att_cnt, document_num, amount, era_flag, edi_era_id"
                                ClientDataKeyNames="pm_rec_id, ReceiptDate, att_cnt, document_num, amount, era_flag, edi_era_id"
                                NoMasterRecordsText="There are no records to display">
                                <%--<NoRecordsTemplate>
                                        <div>
                                            There are no records to display
                                        </div>
                                    </NoRecordsTemplate>--%>
                                <Columns>
                                    <telerik:GridTemplateColumn HeaderText="">
                                        <ClientItemTemplate>
                                                 <img id="imgDocRec" src="../Picture/ViewIcon.png" title="Preview" width="20px" style="cursor: pointer" height="20px" onclick="javascript:return imgDocRec_onclick(this);" />
                                        </ClientItemTemplate>
                                        <ItemStyle HorizontalAlign="Center" Width="35px" VerticalAlign="Top" />
                                        <HeaderStyle Width="35px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn HeaderText="Doc Num" UniqueName="document_num" DataField="document_num"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="180px"
                                        ItemStyle-VerticalAlign="Top">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Date" UniqueName="ReceiptDate" DataField="ReceiptDate"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="90px"
                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Amount" UniqueName="amount" DataField="amount"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="90px"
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
    </form>
</body>
</html>
