<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GroupPayrollTxn.aspx.vb"
    Inherits="ASO_GroupPayrollTxn" %>

<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmGroupPayrollTxn" runat="server">
    <telerik:RadScriptManager ID="rsmGroupPayrollTxn" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpGroupPayrollTxn" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramGroupPayrollTxn" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblGroupPayrollTxn">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblGroupPayrollTxn" LoadingPanelID="ralpGroupPayrollTxn" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpGroupPayrollTxn" />
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rbTxnHistory">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblGroupPayrollTxn" LoadingPanelID="ralpGroupPayrollTxn" />
                    <telerik:AjaxUpdatedControl ControlID="tblTxnHist" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblTxnHistory">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblTxnHistory" LoadingPanelID="ralpGroupPayrollTxn" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="btnHdrHistory">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblGroupPayrollTxn" LoadingPanelID="ralpGroupPayrollTxn" />
                    <telerik:AjaxUpdatedControl ControlID="tblHist" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblSchedule">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblSchedule" LoadingPanelID="ralpGroupPayrollTxn" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbGroupPayrollTxn" runat="server">
        <script type="text/javascript">
            var alertFlag = "YES";

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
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

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbGroup_ClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById("<%= hfGRPID.ClientID %>").value = "";
                    $find(sender.get_id().replace("rcbGroup", "rntbHeadCount")).set_value("");
                    $find(sender.get_id().replace("rcbGroup", "rtbCycle")).set_value("");
                    $find(sender.get_id().replace("rcbGroup", "rdpASODraftDate")).set_selectedDate("");
                    $find(sender.get_id().replace("rcbGroup", "rdpPayDraftDate")).set_selectedDate("");
                    $find(sender.get_id().replace("rcbGroup", "rtbDescription")).set_value("");
                    $find(sender.get_id().replace("rcbGroup", "rcbPayrollDate")).set_text("");
                    $find(sender.get_id().replace("rcbGroup", "rcbPayrollDate")).clearSelection();
                    $find(sender.get_id().replace("rcbGroup", "rcbPayrollDate")).get_items().clear();
                    $find(sender.get_id().replace("rcbGroup", "rtbGroupNum")).set_value("");
                    $find(sender.get_id().replace("rcbGroup", "rtbASOFeeMethod")).set_value("")
                    $find(sender.get_id().replace("rcbGroup", "rbInsert")).set_enabled(true);
                }
            }

            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfGRPID.ClientID %>").value = sender.get_value();
                    args.get_item().set_text(args.get_item().get_attributes().getAttribute("NAME"));                    
                    $find(sender.get_id().replace("rcbGroup", "rtbGroupNum")).set_value(args.get_item().get_attributes().getAttribute("GRP_NUM"));
                    $find(sender.get_id().replace("rcbGroup", "rcbPayrollDate")).set_text("");
                    $find(sender.get_id().replace("rcbGroup", "rcbPayrollDate")).clearSelection();
                    $find(sender.get_id().replace("rcbGroup", "rcbPayrollDate")).get_items().clear();
                    $find(sender.get_id().replace("rcbGroup", "rtbCycle")).set_value("");
                    $find(sender.get_id().replace("rcbGroup", "rtbASOFeeMethod")).set_value("");
                    $find(sender.get_id().replace("rcbGroup", "rntbHeadCount")).set_value("");
                    $find(sender.get_id().replace("rcbGroup", "rdpASODraftDate")).set_selectedDate("");
                    $find(sender.get_id().replace("rcbGroup", "rdpPayDraftDate")).set_selectedDate("");
                    $find(sender.get_id().replace("rcbGroup", "rtbDescription")).set_value("");
                    $find(sender.get_id().replace("rcbGroup", "rbInsert")).set_enabled(true);
                }
            }

            function rcbGroup_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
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
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                return false;
                            }
                            sender.get_items().clear();
                            sender.hideDropDown();
                        }
                    }
                }
            }

            function rgASOServices_OnCommand(sender, args) {
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                    var rgASOServices = $find("<%= rgASOServices.ClientID %>");
                    if (rgASOServices.get_batchEditingManager().hasChanges(rgASOServices.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes.");
                        args.set_cancel(true);
                    }
                }
            }

            function rgASOServices_OnGridCreated(sender, args) {
                var decidedHt;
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
                var otherCtrolHt = 300;
                var decidedHt = (browserWinHeight - otherCtrolHt);
                if ($find("<%= rgASOServices.ClientID %>") != null) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgASOServices.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgASOServices.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgASOServices.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgASOServices.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                    if ($find("<%= rgASOServices.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgASOServices.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            }

            function rgGroups_OnGridCreated(sender, args) {
                var decidedHt = 250;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }
                }
            }

            function rgGroups_OnCommand(sender, args) {
                BindBatchGrid();
                args.set_cancel(true);
            }

            function rwGroups_OnClientShow(sender, args) {
                rgGroups_OnGridCreated($find("<%= rgGroups.ClientID %>"), '');
                $find("<%= rwGroups.ClientID %>").set_height(document.getElementById("<%= tblGroups.ClientID %>").clientHeight + 100 + "px");
            }

            function imgFindGroupsASO_OnClientClick(sender) {
                var rgASOServices = $find("<%= rgASOServices.ClientID %>");
                if (rgASOServices.get_batchEditingManager().hasChanges(rgASOServices.get_masterTableView()) == true) {
                    alert("Please save or cancel the changes.");
                    return false;
                } else {
                    $find("<%= rtbGroup.ClientID%>").set_value("");
                    $find("<%= rtbGroupNo.ClientID%>").set_value("");
                    $find("<%= rdpPayrollDate.ClientID%>").set_selectedDate("");
                    rgGroups_OnGridCreated($find("<%= rgGroups.ClientID %>"), '');
                    $find("<%= rwGroups.ClientID %>").show();
                    BindrgGroupsEmptyGrid();
                    $find("<%= rtbGroup.ClientID%>").focus();
                    return false;
                }
            }

            function BindrgGroupsEmptyGrid() {
                $find("<%= rgGroups.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%= rgGroups.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgGroups.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwGroups.ClientID %>").set_height(230);
                $find("<%= rgGroups.ClientID %>").GridDataDiv.style.height = "50px"
            }

            function BindBatchGrid() {
                $find("<%= ralpGroupPayrollTxn.ClientID %>").show("<%= rgGroups.ClientID %>");
                var filterCond = "";
                var masterTableView = $find("<%= rgGroups.ClientID %>").get_masterTableView();

                if ($find("<%= rtbGroup.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND grp.NAME like '" + $find("<%= rtbGroup.ClientID %>").get_value() + "%'";
                }

                if ($find("<%= rtbGroupNo.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND grp.GRP_NUM like '" + $find("<%= rtbGroupNo.ClientID %>").get_value() + "%'";
                }

                if ($find("<%= rdpPayrollDate.ClientID%>").get_selectedDate() != null) {
                    filterCond = filterCond + " AND gash.PAYROLL_DATE  = '" + $find("<%= rdpPayrollDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
                }

                PageMethods.GetGroups(masterTableView.get_sortExpressions().toString(), filterCond, GetGroupsSuccess, GetGroupsFailure);
                $find("<%= ralpGroupPayrollTxn.ClientID %>").hide("<%= rgGroups.ClientID %>");
            }

            function GetGroupsSuccess(GrpList) {
                var rgGroups = $find("<%= rgGroups.ClientID %>").get_masterTableView();

                if (GrpList.length > 0) {

                    if (GrpList[0].ErrMsg == "SUCCESS") {
                        rgGroups.set_dataSource(GrpList)
                        rgGroups.dataBind();
                    }
                    else {
                        alert(GrpList[0].ErrMsg);
                    }
                }

                else {
                    BindrgGroupsEmptyGrid();
                }
                rgGroups_OnGridCreated($find('<%= rgGroups.ClientID %>'), '');
                $find("<%=rwGroups.ClientID %>").show();
                $find('<%= ralpGroupPayrollTxn.ClientID %>').hide('<%= rgGroups.ClientID %>');
            }

            function GetGroupsFailure(GrpList) {
                alert(GrpList.get_message());
            }

            function rbGroups_OnClientClicked(sender, args) {
                if ($find("<%= rtbGroup.ClientID%>").get_value() != "" || $find("<%= rtbGroupNo.ClientID%>").get_value() != "" || $find("<%= rdpPayrollDate.ClientID%>").get_selectedDate() != null) {
                    $find("<%= ralpGroupPayrollTxn.ClientID %>").show("<%= rgGroups.ClientID %>");
                    BindBatchGrid();
                }
            }

            function rgGroups_OnRowSelected(sender, args) {
                document.getElementById("<%= hfGRPID.ClientID %>").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("GRP_ID");
                document.getElementById("<%= hfGrpASOHdrId.ClientID %>").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("GRP_ASO_HDR_ID");
                $find("<%= rwGroups.ClientID%>").close();
                document.getElementById("<%=btnGrpSelect.ClientID %>").click();
            }

            function imgASOAttachment_OnClientClick(sender, itemindex) {
                var rgASOServices = $find("<%= rgASOServices.ClientID %>");
                if (rgASOServices.get_batchEditingManager().hasChanges(rgASOServices.get_masterTableView()) == true) {
                    alert("Please save or cancel the changes.");
                    return false;
                }
                else {
                    $find("<% =rgASOServices.ClientID %>").clearSelectedItems();
                    $find("<%= rgASOServices.ClientID %>").get_masterTableView().get_dataItems()[itemindex].set_selected(true);
                    var GrpASOTxnId = $find("<%= rgASOServices.ClientID %>").get_masterTableView().get_dataItems()[itemindex].getDataKeyValue("GRP_ASO_TXN_ID");
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "GRP_ASO_TXN_ID"
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfGrpASOTxnId").value = GrpASOTxnId;
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();
                    return false;
                }
            }

            function rcbPayrollDate_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {                    
                    $find(sender.get_id().replace("rcbPayrollDate", "rtbCycle")).set_value($telerik.findElement(sender.get_highlightedItem().get_element(), "lblCycleType").innerHTML);
                }
            }

            function rcbPayrollDate_OnClientItemsRequesting(sender, args) {
                args.get_context()["GrpID"] = $find(sender.get_id().replace("rcbPayrollDate", "rcbGroup")).get_value();
            }

            //=============== Hdr History - Begin ==================

            function rgHistory_OnGridCreated(sender, args) {
                var decidedHt = 250;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var rwHistory = $find("<%= rwHistory.ClientID %>");
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }
                }
                if ($find("<%= rwHistory.ClientID %>") != null) {
                    $find("<%= rwHistory.ClientID %>").set_height(document.getElementById("<%= tblSchedule.ClientID %>").clientHeight + 50);
                }
            }

            function rbHistory_OnClientClicking(sender, args) {
                var rgASOServices = $find("<%= rgASOServices.ClientID %>");
                if (rgASOServices.get_batchEditingManager().hasChanges(rgASOServices.get_masterTableView()) == true) {
                    alert("Please save or cancel the changes.");
                    args.set_cancel(true);
                }
                else {
                    if (document.getElementById("<%= hfGrpASOHdrId.ClientID %>").value == 0) {
                        alert("Please select a Group");
                        args.set_cancel(true);
                    }
                    else {
                        document.getElementById("<%= btnHdrHistory.ClientID %>").click();
                    }
                }
            }

            function rwHistory_OnClientShow(sender, args) {
                rgHistory_OnGridCreated($find("<%= rgHistory.ClientID %>"), '');
                $find("<%= rwHistory.ClientID %>").set_height(document.getElementById("<%= tblSchedule.ClientID %>").clientHeight + 65 + "px");

            }
            //=============== Hdr History - End ==================           

            //=============== Txn History - Begin ==================
            function rgTxnHistory_OnGridCreated(sender, args) {
                var decidedHt = 250;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }
                }
                if ($find("<%= rwTxnHistory.ClientID %>") != null) {
                    $find("<%= rwTxnHistory.ClientID %>").set_height(document.getElementById("<%= tblTxnHistory.ClientID %>").clientHeight + 50);
                }
            }

            function rwTxnHistory_OnClientShow(sender, args) {
                rgTxnHistory_OnGridCreated($find("<%= rgTxnHistory.ClientID %>"), '');
                $find("<%= rwTxnHistory.ClientID %>").set_height(document.getElementById("<%= tblTxnHistory.ClientID %>").clientHeight + 65 + "px");
            }

            function rbTxnHistory_OnClientClicking(sender, args) {
                var rgASOServices = $find("<%= rgASOServices.ClientID %>");
                if (rgASOServices.get_batchEditingManager().hasChanges(rgASOServices.get_masterTableView()) == true) {
                    alert("Please save or cancel the changes.");
                    args.set_cancel(true);
                }
                else {
                    if ($find("rgASOServices").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a Aso Service Txns");
                        args.set_cancel(true);
                    }
                }
            }
            //=============== Txn History - End ==================            

            function imgSaveCommChanges_Click(sender, args) {          
                var DataItems = $find('<%=rgASOServices.ClientID %>').get_masterTableView().get_dataItems();
                var TotalCount = 0;
                var ApproveCount = 0;
                var VerifyCount = 0;
                var item;
                for (item = 0; item < DataItems.length; item++) {
                    TotalCount = TotalCount + 1;
                    if (DataItems[item].findElement("lblStatusCode").innerHTML == "VERIFIED") {
                        VerifyCount = VerifyCount + 1;
                    }
                    else if (DataItems[item].findElement("lblStatusCode").innerHTML == "APPROVED") {
                        ApproveCount = ApproveCount + 1;
                    }
                }
                if (ApproveCount != 0 && TotalCount != ApproveCount) {
                    alert("Please Approve ALL the Services");
                    return false;
                }
                if (VerifyCount != 0 && TotalCount != VerifyCount) {
                    alert("Please Verify ALL the Services");
                    return false;
                }
                $find('<%=rgASOServices.ClientID %>').get_batchEditingManager().saveChanges($find('<%=rgASOServices.ClientID %>').get_masterTableView());
                return false;
            }

            function imgCommCancelChanges_OnClientClick(sender, args) {                
                var rgASOServices = $find("<%= rgASOServices.ClientID %>");
                if (rgASOServices.get_batchEditingManager().hasChanges(rgASOServices.get_masterTableView())) {
                    if (!confirm("There are Unsaved changes. Are you sure you want to continue?")) {
                        return false;
                    }
                }
                rgASOServices.get_batchEditingManager().cancelChanges(rgASOServices.get_masterTableView());
                return false;
            }

            function rcbIStatus_OnClientSelectedIndexChanged(sender, args) {                
                if (sender.get_text() == "NEW") {
                    $find(sender.get_id().replace("status_rcbIStatus", "ServiceAmount_rntbEditAmount"))._textBoxElement.readOnly = false;
                }
                else
                    $find(sender.get_id().replace("status_rcbIStatus", "ServiceAmount_rntbEditAmount"))._textBoxElement.readOnly = true;
            }

            function rcbPayrollDate_OnClientDropDownOpening(sender, args) {                
                if ($find(sender.get_id().replace("rcbPayrollDate", "rcbGroup")).get_value() == "") {
                    alert("Please select a Group");
                    args.set_cancel(true);
                }   
                else {
                    sender.get_items().clear();
                    sender.requestItems("", true);
                }
            }

            function rntbEditAmount_OnBlur(sender, args) {
                var TotalServiceAmt = 0;
                var TotalAsoDraftAmt = 0;
                var TotalPayrollAmt = 0;
                var i, row, ServiceAmtCell, ServiceAmtCellValue;
                var rgASOServices = $find('<%=rgASOServices.ClientID %>');
                if (rgASOServices.get_masterTableView().get_dataItems().length != 0) {
                    for (i = 0; i < rgASOServices.get_masterTableView().get_dataItems().length; i++) {
                        row = rgASOServices.get_masterTableView().get_dataItems()[i];
                        ServiceAmtCell = row.get_cell("ServiceAmount");
                        ServiceAmtCellValue = rgASOServices.get_batchEditingManager().getCellValue(ServiceAmtCell);

                        if ($telerik.findControl(rgASOServices.get_masterTableView().get_dataItems()[i].get_element(), "rntbEditAmount") != undefined) {
                            TotalServiceAmt = parseFloat(TotalServiceAmt) + $telerik.findControl(rgASOServices.get_masterTableView().get_dataItems()[i].get_element(), "rntbEditAmount").get_value();
                        }
                        else {
                            var ServiceAmt = 0;
                            if (ServiceAmtCellValue != "")
                                ServiceAmt = ServiceAmtCellValue

                            TotalServiceAmt = parseFloat(TotalServiceAmt) + parseFloat(numberFormat(ServiceAmt));
                        }
                        if ($telerik.findElement(rgASOServices.get_masterTableView().get_dataItems()[i].get_element(), "cbASOFlag").checked == true) {
                            row = rgASOServices.get_masterTableView().get_dataItems()[i];
                            ServiceAmtCell = row.get_cell("ServiceAmount");
                            ServiceAmtCellValue = rgASOServices.get_batchEditingManager().getCellValue(ServiceAmtCell);

                            if ($telerik.findControl(rgASOServices.get_masterTableView().get_dataItems()[i].get_element(), "rntbEditAmount") != undefined) {
                                TotalAsoDraftAmt = parseFloat(TotalAsoDraftAmt) + $telerik.findControl(rgASOServices.get_masterTableView().get_dataItems()[i].get_element(), "rntbEditAmount").get_value();
                            }
                            else {
                                var ServiceAmt = 0;
                                if (ServiceAmtCellValue != "")
                                    ServiceAmt = ServiceAmtCellValue

                                TotalAsoDraftAmt = parseFloat(TotalAsoDraftAmt) + parseFloat(numberFormat(ServiceAmt));
                            }
                        }
                        if ($telerik.findElement(rgASOServices.get_masterTableView().get_dataItems()[i].get_element(), "cbPayFlag").checked == true) {
                            row = rgASOServices.get_masterTableView().get_dataItems()[i];
                            ServiceAmtCell = row.get_cell("ServiceAmount");
                            ServiceAmtCellValue = rgASOServices.get_batchEditingManager().getCellValue(ServiceAmtCell);

                            if ($telerik.findControl(rgASOServices.get_masterTableView().get_dataItems()[i].get_element(), "rntbEditAmount") != undefined) {
                                TotalPayrollAmt = parseFloat(TotalPayrollAmt) + $telerik.findControl(rgASOServices.get_masterTableView().get_dataItems()[i].get_element(), "rntbEditAmount").get_value();
                            }
                            else {
                                var ServiceAmt = 0;
                                if (ServiceAmtCellValue != "")
                                    ServiceAmt = ServiceAmtCellValue

                                TotalPayrollAmt = parseFloat(TotalPayrollAmt) + parseFloat(numberFormat(ServiceAmt));
                            }
                        }
                    }
                    $telerik.findControl(document, "rntbTotSerAmt").set_value(TotalAsoDraftAmt);
                    $telerik.findControl(document, "rntbASODraftAmt").set_value(TotalServiceAmt);
                    $telerik.findControl(document, "rntbPayrollDraftAmt").set_value(TotalPayrollAmt);
                }
            }

            function numberFormat(currency) {
                var curr = currency.toString().split(".");
                var number = curr[0].replace(/[^0-9]/g, '');
                if (curr[0].indexOf("-") != -1)
                    number = "-" + number;
                if (curr[1] != undefined)
                    return number + "." + curr[1];
                else
                    return number;
            }

            function alertMessage(sender, args) {
                var rgASOServices = $find("<%= rgASOServices.ClientID %>");
                if (rgASOServices.get_batchEditingManager().hasChanges(rgASOServices.get_masterTableView()) == true) {
                    alert("Please save or cancel the changes.");
                    return false;
                }
            }

            function alertMessage_OnClientClicking(sender, args) {
                var rgASOServices = $find("<%= rgASOServices.ClientID %>");
                if (!Page_ClientValidate("valGrpPayrollHdr")) {
                    args.set_cancel(true);
                }
                if (rgASOServices.get_batchEditingManager().hasChanges(rgASOServices.get_masterTableView()) == true) {
                    alert("Please save or cancel the changes.");
                    args.set_cancel(true);
                }
            }

            function rbCancel_OnClientClicking(sender, args) {
                var rgASOServices = $find("<%= rgASOServices.ClientID %>");
                if (rgASOServices.get_batchEditingManager().hasChanges(rgASOServices.get_masterTableView()) == true) {
                    alert("Please save or cancel the changes.");
                    args.set_cancel(true);
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblGroupPayrollTxn" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <asp:Button ID="btnGrpSelect" runat="server" Style="display: none;" />
                    <asp:HiddenField ID="hfGRPID" runat="server" />
                    <asp:HiddenField ID="hfGrpASOHdrId" runat="server" />                    
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>                            
                            <td>
                            <table width="100%" id="tblGroupAsoHdr">                            
                                   <tr>
                                        <td valign = "top">
                                                <asp:ImageButton ID="imgFindGroupsASO" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                Width="18px" Height="18px" ToolTip="Search Group" OnClientClick=" return imgFindGroupsASO_OnClientClick(this);" />
                                        </td>
                                        <td valign="top">
                                                <asp:Label ID="lbGroup" runat="server" Text="Group"></asp:Label>
                                        </td>
                                        <td valign="top">
                                                <telerik:RadComboBox ID="rcbGroup" runat="server" Width="260px" MarkFirstMatch="true"
                                                 SelectedValue='<%# Bind("GRP_ID") %>' HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                 Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" DropDownWidth="450px"
                                                 TabIndex="1" AppendDataBoundItems="true" AutoPostBack="false" OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed"
                                                 Height="100px" DataValueField="GRP_ID" DataTextField="NAME" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                                                 OnClientItemsRequesting="rcbGroup_ClientItemsRequesting" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
                                                 EnableLoadOnDemand="true">
                                                 <HeaderTemplate>
                                                   <table width="100%" style="table-layout: fixed;">
                                                     <tr>
                                                         <td align="left" style="width: 60%" valign="top">
                                                            <asp:Label ID="lblLOVName" runat="server" Text="Name"></asp:Label>
                                                          </td>
                                                          <td align="left" valign="top">
                                                            <asp:Label ID="lblLOVGrpNum" runat="server" Text="Group Num"></asp:Label>
                                                          </td>
                                                     </tr>
                                                     </table>
                                                   </HeaderTemplate>
                                                   <ClientItemTemplate>
                                                      <table width="100%" style="table-layout: fixed;">
                                                         <tr>
                                                            <td align="left" style="width: 60%;" valign="top">
                                                                   #= Attributes.NAME #
                                                            </td>                                                                   
                                                            <td align="left" valign="top">
                                                                   #= Attributes.GRP_NUM #
                                                            </td>
                                                         </tr>
                                                       </table>
                                                     </ClientItemTemplate>
                                                     <WebServiceSettings Path="GroupPayrollTxn.aspx" Method="GetGrp">
                                                     </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblGrp" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvGroup" runat ="server" Display ="Dynamic" ControlToValidate ="rcbGroup" 
                                                    ErrorMessage ="<br>Please select Group" ForeColor ="Red" ValidationGroup ="valGrpPayrollHdr"></asp:RequiredFieldValidator>
                                                </td>
                                                <td style="width: 80px;" valign="top">
                                                    <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>                                                    
                                                </td>
                                                <td width="150px" valign="top">
                                                    <telerik:RadTextBox ID="rtbGroupNum" runat="server" ReadOnly  ="true"  ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Width="140px" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top" style="white-space: nowrap">
                                                    <asp:Label ID="lbPayrollDate" runat="server" Text="Payroll Date"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbPayrollDate" runat="server" Width="100px" MarkFirstMatch="true"
                                                        TabIndex="2" AutoPostBack="true" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPayrollDate_OnClientItemsRequesting"
                                                        OnItemsRequested="rcbPayrollDate_OnItemsRequested" HighlightTemplatedItems="true"
                                                        Height="200px" OnClientKeyPressing="OnClientKeyPressing" OnSelectedIndexChanged="rcbPayrollDate_OnSelectedIndexChanged"
                                                        OnClientSelectedIndexChanged="rcbPayrollDate_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                        ChangeTextOnKeyBoardNavigation="true" DataTextField="PayrollDate" DataValueField="aso_pay_sch_id"
                                                        OnClientDropDownOpening="rcbPayrollDate_OnClientDropDownOpening" DropDownWidth="340px"
                                                        AppendDataBoundItems="true">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 100px;" align="left" valign="top">
                                                                        <asp:Label ID="lblHdrDay" runat="server" Text="Day"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;" align="left" valign="top">
                                                                        <asp:Label ID="lblHdrPayrollDate" runat="server" Text="Payroll Date"></asp:Label>
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                        <asp:Label ID="lblHdrCycleType" runat="server" Text="Cycle Type"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 100px;" align="left" valign="top">
                                                                        <asp:Label ID="lblDay" runat="server" SkinID="NoBold" Text='<%# Eval("schedule_date") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;" align="left" valign="top">
                                                                        <asp:Label ID="lblPayrollDate" runat="server" SkinID="NoBold" Text='<%# Eval("PayrollDate") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;" valign="top">
                                                                        <asp:Label ID="lblCycleType" runat="server" SkinID="NoBold" Text='<%# Eval("CycleType") %>'></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblPayroll" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvPayrollDate" runat="server" ErrorMessage="Please select Payroll Date"
                                                        ValidationGroup="valGrpPayrollHdr" ControlToValidate="rcbPayrollDate" Display="Dynamic"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif" style= "display : none "
                                                        OnClientClick="return alertMessage(this);" CommandName="InitInsert" OnClick="AddNewRecordButton_OnClick "
                                                        ToolTip="Insert" Width="18px" Height="18px" />
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblCycle" runat="server" Text="Cycle"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbCycle" runat="server" ReadOnly  ="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Width="100px" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td valign="top" style="white-space: nowrap">
                                                    <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbStatus" runat="server" Width="140px" MarkFirstMatch="true"
                                                        TabIndex="3" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                        Filter="StartsWith" SelectedValue='<%# Bind("STATUS") %>' DropDownWidth="200px"
                                                        OnClientKeyPress="OnClientKeyPressing" AppendDataBoundItems="true" AutoPostBack="false"
                                                        EnableLoadOnDemand="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="NEW" Value="NEW" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="IN-PROCESS" Value="IN-PROCESS" />
                                                            <telerik:RadComboBoxItem runat="server" Text="COMPLETED" Value="COMPLETED" />
                                                            <telerik:RadComboBoxItem runat="server" Text="CANCELLED" Value="CANCELLED" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td valign="top" style="white-space: nowrap">
                                                    <asp:Label ID="lblASOFeeMethod" runat="server" Text="ASO Fee Method"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbASOFeeMethod" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Width="100px" onkeydown="PreventBackSpaceTemp(this, event);" Text='<%# Bind("EDAS_FEE_METHOD") %>'>
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblHeadCount" runat="server" Text="Headcount"></asp:Label>
                                                </td>
                                                <td valign="top">                                                
                                                    <telerik:RadNumericTextBox ID="rntbHeadCount" runat="server" TabIndex="4" Style="text-align: right;"
                                                        Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("HEADCOUNT_PERCENTAGE") %>'
                                                        onkeydown="PreventBackSpaceTemp(this, event);" NumberFormat-GroupSeparator="">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblHead" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvHeadCount" runat="server" Display="Dynamic" ValidationGroup="valGrpPayrollHdr"
                                                        ErrorMessage="<br>Please enter HeadCount" ControlToValidate="rntbHeadCount" ForeColor="Red"></asp:RequiredFieldValidator>
                                                    <asp:RangeValidator ID="rvHeadCount" runat="server" Display="Dynamic" ValidationGroup="valGrpPayrollHdr"
                                                        Font-Size="Small" ForeColor="Red" ControlToValidate="rntbHeadCount"></asp:RangeValidator>
                                                </td>
                                                <td valign="top" width="100px">
                                                    <asp:Label ID="lblASODraftDate" runat="server" Text="ASO Draft Date"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadDatePicker ID="rdpASODraftDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"  MaxDate="01-01-3000" MinDate="01-01-1800"
                                                        Enabled ="false" DbSelectedDate='<%# Bind("EDAS_DRAFT_DATE")%>' Width="100px">
                                                        <DateInput ID="diDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            ReadOnly="true">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblAsoDraft" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvIAsoDraft" Display="Dynamic" runat="server" ForeColor="Red"
                                                        ValidationGroup="valGrpPayrollHdr" ControlToValidate="rdpASODraftDate" ErrorMessage="<br/>Please Select ASO Draft Date"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblPayDraftDate" runat="server" Text="Pay Draft Date"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadDatePicker ID="rdpPayDraftDate" runat="server" DbSelectedDate='<%# Bind("PAY_PROV_DRAFT_DATE")%>'
                                                        Enabled="false" DateInput-DateFormat="MM-dd-yyyy" Width="100px"  MaxDate="01-01-3000" MinDate="01-01-1800">
                                                        <DateInput ID="diPayDraft" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            ReadOnly="true">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                        MaxLength="80" Style="text-transform: uppercase" TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Width="300px" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblDes" runat="server" Text="*" ForeColor="Red"></asp:Label>                                                    
                                                    <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ForeColor="Red" ControlToValidate="rtbDescription"
                                                        Display="Dynamic" ValidationGroup="valGrpPayrollHdr" ErrorMessage="<br>Please enter Description"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadButton ID="rbInsert" runat="server" Text="Save" ValidationGroup="valGrpPayrollHdr" AutoPostBack ="true"  
                                                        Width="45px" ToolTip="Save" TabIndex="6" OnClientClicking="alertMessage_OnClientClicking">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID= "rbUpdate" runat ="server" Text ="Update" AutoPostBack ="true" Visible = "false" CausesValidation ="false" ValidationGroup ="valGrpPayrollHdr" 
                                                    Width ="45px" ToolTip ="Update" TabIndex ="6" OnClientClicking ="alertMessage_OnClientClicking"></telerik:RadButton>                                                    
                                                    <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" TabIndex="7" ToolTip="Cancel" OnClientClicking="rbCancel_OnClientClicking"
                                                        Width="45px">
                                                    </telerik:RadButton>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadButton ID="rbHistory" runat="server" Text="History" TabIndex="8" OnClientClicking="rbHistory_OnClientClicking"
                                                        AutoPostBack="false" ToolTip="Enter value for History" Width ="45px">                                                        
                                                    </telerik:RadButton>                                                                                                      
                                                </td>
                                            </tr>
                                        </table>
                                 <asp:SqlDataSource ID="sdsPayrollDate" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
                                                             gaps.aso_pay_sch_id                                aso_pay_sch_id 
                                                             ,TO_CHAR(gaps.schedule_date, 'Day')                schedule_date
                                                             ,TO_CHAR (gaps.schedule_date,'MM-dd-yyyy')         PayrollDate   
                                                             ,ct.cyc_typ_code                                   CycleType
                                                      FROM
                                                             group_aso_pay_schedules		                    gaps
                                                             JOIN group_aso_payrolls		                    gap ON ( gap.grp_aso_pay_id = gaps.grp_aso_pay_id )
                                                             JOIN cycle_types		                            ct  ON ( ct.cyc_typ_id = gap.cyc_typ_id)
                                                      WHERE
                                                             gaps.grp_aso_pay_id IN(
                                                                                    SELECT
                                                                                        gapl.grp_aso_pay_id 
                                                                                    FROM
                                                                                        group_aso_payrolls      gapl
                                                                                    WHERE
                                                                                        gapl.grp_id = :P_GRP_ID
                                                                                  )
                                                            AND gaps.schedule_date &gt; TRUNC(sysdate)
                                                      ORDER BY
                                                              gaps.schedule_date ASC ">
                                    <SelectParameters>
                                        <asp:Parameter Name="P_GRP_ID" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                                
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgASOServices" runat="server" AllowSorting="True" AllowPaging="false"
                                    DataSourceID="sdsASOTxns" Width="100%" AllowFilteringByColumn="false" ShowFooter="true"
                                    GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowAutomaticUpdates="true">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings EnablePostBackOnRowClick="false">
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgASOServices_OnGridCreated" OnCommand="rgASOServices_OnCommand" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" FrozenColumnsCount="2" />
                                    </ClientSettings>
                                    <ValidationSettings ValidationGroup ="valGrpPayroll" />
                                    <MasterTableView AutoGenerateColumns="False" DataSourceID="sdsASOTxns" EditMode="Batch"
                                        AllowMultiColumnSorting="true" ClientDataKeyNames="GRP_ASO_TXN_ID"
                                        DataKeyNames="GRP_ASO_TXN_ID,GRP_ASO_ID " CommandItemDisplay="Top" ShowGroupFooter="true">
                                        <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="padding-left: 10px; white-space: nowrap; width: 3px" valign="top">
                                                        <asp:Label ID="lblASOServices" runat="server" Text="ASO Services"></asp:Label>
                                                    </td>
                                                    <td style="width: 10px; white-space: nowrap;" valign="top">
                                                        <asp:ImageButton ID="imgSaveCommChanges" runat="server" CommandName="Update" ImageUrl="~/Picture/Save.gif" ToolTip ="Save changes" style="display: none "
                                                            OnClientClick="return imgSaveCommChanges_Click(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap; width: 75px" valign="top">
                                                        <asp:LinkButton ID="lbSaveCommChanges" runat="server" Text="Save changes" CommandName="Update" style="display: none "
                                                            OnClientClick="return imgSaveCommChanges_Click(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap; width: 10px" valign="top">
                                                        <asp:ImageButton ID="imgCommCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif" ToolTip ="Cancel changes" style="display: none "
                                                            CommandName="Cancel" OnClientClick="return imgCommCancelChanges_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap;" valign="top">
                                                        <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" CommandName="Cancel" style="display: none "
                                                            OnClientClick="return imgCommCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap" valign="top">
                                                        <asp:LinkButton ID="lnkASOServices" runat="server" CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="70px" style="white-space: nowrap" valign="top">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return alertMessage(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="63px" style="white-space: nowrap" valign="top">
                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return alertMessage(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;" valign="top">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return alertMessage(this)" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" UniqueName="RepAttachmentColumn"
                                                AllowFiltering="false" Display="true">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgASOAttachment" runat="server" ToolTip="Attachments" ImageUrl="~/Picture/paper_clip.png"
                                                        Width="18px" Height="18px" />
                                                </ItemTemplate>
                                                <HeaderStyle VerticalAlign="Top" Wrap="false" Width="50px"></HeaderStyle>
                                                <ItemStyle HorizontalAlign="Center" Wrap="false" Width="50px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="Service" FilterControlAltText="Filter Service column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Service"
                                                SortExpression="Service" UniqueName="Service" FilterControlWidth="70%">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblServicecode" SkinID="NoBold" runat="server" Text='<%# Eval("Service") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ServiceAmount" FilterControlAltText="Filter ServiceAmount column"
                                                AutoPostBackOnFilter="True" DataType="System.Decimal" CurrentFilterFunction="EqualTo"
                                                HeaderText="Service Amount" SortExpression="ServiceAmount" UniqueName="ServiceAmount"
                                                FilterControlWidth="70%">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblServiceamount" SkinID="NoBold" runat="server" Text='<%# String.Format("{0:n2}",Eval("ServiceAmount")) %>'
                                                        Style="text-align: right;"></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblServAmt" runat="server" SkinID="NoBold" Style="text-align: right;"></asp:Label>
                                                    <telerik:RadNumericTextBox ID="rntbEditAmount" MaxLength="10" Width="80%" runat="server"
                                                        NumberFormat-DecimalDigits="2" EnabledStyle-HorizontalAlign="Right" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" ClientEvents-OnBlur="rntbEditAmount_OnBlur"
                                                        Text='<%# String.Format("{0:n2}",Eval("ServiceAmount")) %>'>
                                                    </telerik:RadNumericTextBox>
                                                    <asp:RangeValidator ID="rvServiceAmount" runat="server" ControlToValidate="rntbEditAmount"
                                                        Display="Dynamic" ValidationGroup="valGrpPayroll" ErrorMessage="<br/>Field must be of form<br/>999,999.99"
                                                        MinimumValue="-999999.99" MaximumValue="999999.99" ForeColor="Red" Type="Currency"></asp:RangeValidator>
                                                </EditItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="status" FilterControlAltText="Filter status column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                                HeaderText="Status" SortExpression="status" UniqueName="status">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblStatusCode" runat="server" SkinID="NoBold" Text='<%# Eval("status") %>'></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbIStatus" runat="server" Width="95%" DataSourceID="sdsStatus"
                                                        OnClientSelectedIndexChanged="rcbIStatus_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                                                        HighlightTemplatedItems="true" DataTextField="aso_status_code" DataValueField="aso_status_code"
                                                        ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith" AutoPostBack="false"
                                                        OnClientKeyPressing="OnClientKeyPressing" DropDownWidth="200px" AppendDataBoundItems="true"
                                                        EnableLoadOnDemand="true">
                                                        <HeaderTemplate>
                                                            <table width="100%" style="table-layout: fixed;">
                                                                <tr>
                                                                    <td align="left" style="width: 80px" valign="top">
                                                                        <asp:Label ID="lblLOVStatus" runat="server" Text="Status"></asp:Label>
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                        <asp:Label ID="lblLOVDesc" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px" valign="top">
                                                                        <asp:Label ID="lblStatus" runat="server" SkinID="NoBold" Text='<%# Eval("aso_status_code") %>'></asp:Label>
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                        <asp:Label ID="lblDesc" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="Remarks" FilterControlAltText="Filter Remarks column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                                HeaderText="Remarks" SortExpression="Remarks" UniqueName="Remarks">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRemarks" runat="server" SkinID="custom" Style="text-transform: uppercase"
                                                        Text='<%# Eval("Remarks") %>'></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbEditRemarks" runat="server" Text='<%# Bind("Remarks") %>'
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DocReq" FilterControlAltText="Filter DocReq column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                                HeaderText="Doc</br>Req?" SortExpression="DocReq" UniqueName="DocReq">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbDocReq" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DocReq").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbDocReq_OnClientSelectedIndexChanged" Width="50px"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                        HighlightTemplatedItems="true" CurrentFilterFunction="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbDocReq" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbDocReq_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("DocReq", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("DocReq", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbDocReq" runat="server" Enabled="false" Checked='<%# IIF(Eval("DocReq")="Y","True","False") %>'
                                                        SkinID="NoBold" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ASODraft" FilterControlAltText="Filter ASODraft column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                                HeaderText="ASO</br>Draft" SortExpression="ASODraft" UniqueName="ASODraft">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbASO" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ASODraft").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbConfirmASO_OnClientSelectedIndexChanged" Width="50px"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                        HighlightTemplatedItems="true" CurrentFilterFunction="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbASO" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbConfirmASO_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("ASODraft", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("ASODraft", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbASOFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("ASODraft")="Y","True","False") %>'
                                                        SkinID="NoBold" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PayDraft" FilterControlAltText="Filter PayDraft column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                                HeaderText="Pay</br>Draft?" SortExpression="PayDraft" UniqueName="PayDraft">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbPayFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("PayDraft")="Y","True","False") %>'
                                                        SkinID="NoBold" />
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbPay" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PayDraft").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbPay_OnClientSelectedIndexChanged" Width="50px"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                        HighlightTemplatedItems="true" CurrentFilterFunction="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbPay" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbPay_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("PayDraft", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("PayDraft", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="Paid" FilterControlAltText="Filter Paid column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                                HeaderText="Paid</br>Out?" SortExpression="Paid" UniqueName="Paid">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbPaidFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("Paid")="Y","True","False") %>'
                                                        SkinID="NoBold" />
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbPaid" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Paid").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbPaid_OnClientSelectedIndexChanged" Width="50px"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                        HighlightTemplatedItems="true" CurrentFilterFunction="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbPaid" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbPaid_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("Paid", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("Paid", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="recipient" FilterControlAltText="Filter recipient column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="80%"
                                                HeaderText="Recipient" SortExpression="recipient" UniqueName="recipient">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRecipient" runat="server" SkinID="NoBold" Text='<%# Eval("recipient") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="true" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="Address" FilterControlAltText="Filter Address column"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="80%"
                                                HeaderText="Recipient Address" SortExpression="Address" UniqueName="ADDRESS">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRecAdd" runat="server" SkinID="NoBold" Text='<%# Bind("Address") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="true" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="SchDays" FilterControlAltText="Filter SchDays column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                                HeaderText="Sch Days" SortExpression="SchDays" UniqueName="SchDays">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblSchDays" runat="server" SkinID="NoBold" Text='<%# Bind("SchDays") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="80px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PaymentMethod" FilterControlAltText="Filter PaymentMethod column"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                                HeaderText="Payment Method" SortExpression="PaymentMethod" UniqueName="PaymentMethod">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblPaymentMethod" runat="server" SkinID="NoBold" Text='<%# Eval("PaymentMethod") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsASOTxns" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	                                                        gast.grp_aso_txn_id 
	                                                        , gast.service_amount                                                       ServiceAmount
	                                                        , gast.remarks                                                              Remarks
	                                                        , ass.aso_status_code                                                       status
	                                                        , (SELECT p.pty_num FROM parties p WHERE gast.pty_id = p.pty_id )           recipient
	                                                        , gas.support_doc_required                                                  DocReq
                                                            , gas.draft_by_edas                                                         ASODraft
	                                                        , gas.draft_by_payroll_provider                                             PayDraft
	                                                        , gas.paid_out                                                              Paid
	                                                        , gas.payment_sch_days                                                      SchDays
	                                                        , gas.payment_method                                                        PaymentMethod
	                                                        , ast.aso_code                                                              Service
                                                            ,clm_pkg.get_address(gast.add_id)                                           Address 
                                                            ,gast.add_id                                                                ADD_ID
                                                            , gast.grp_aso_id
                                                    FROM
	                                                        group_aso_service_txns	gast
	                                                        JOIN group_aso_services gas      ON  ( gas.grp_aso_id = gast.grp_aso_id )
                                                            JOIN aso_service_status ass      ON  ( ass.aso_srv_sta_id = gast.aso_srv_sta_id )
                                                            JOIN aso_service_types  ast      ON  ( ast.ast_id = gas.ast_id  )
                                                         WHERE
	                                                        gast.grp_aso_hdr_id=:P_GRP_ASO_HDR_ID
                                                         ORDER BY
	                                                        gas.seq_number ">
                                    <SelectParameters>
                                        <asp:ControlParameter Name="P_GRP_ASO_HDR_ID" ControlID="hfGrpASOHdrId" PropertyName="Value"
                                            DefaultValue="0" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                                <asp:SqlDataSource ID="sdsStatus" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT 
                                                        aso_srv_sta_id
                                                       ,aso_status_code
                                                       ,description 
                                                FROM 
                                                        aso_service_status 
                                                WHERE aso_status_code IN ('NEW', 'VERIFIED', 'APPROVED')"></asp:SqlDataSource>
                            </td>
                        </tr>
                        <tr>
                            <td align="right">
                                <telerik:RadButton ID="rbTxnHistory" runat="server" Text="History" OnClientClicking="rbTxnHistory_OnClientClicking" Width ="45px">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadDataForm ID="rdfTotalAmount" runat="server" DataSourceID="sdsTotals"
                                    DataSourceCount="0">
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td width="120px" align="left" valign="top">
                                                    <asp:Label ID="lblTotSerAmt" runat="server" Text="Total Service Amt"></asp:Label>
                                                </td>
                                                <td width="130px" align="left" valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbTotSerAmt" runat="server" ReadOnly="true" Style="text-align: right;"
                                                        NumberFormat-DecimalDigits="2" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Text='<%# Bind("TotalService") %>' onkeydown="PreventBackSpaceTemp(this, event);"
                                                        MaxLength="12">
                                                    </telerik:RadNumericTextBox>&nbsp;
                                                </td>
                                                <td align="left" width="120px" valign="top">
                                                    <asp:Label ID="lblASODraftAmt" runat="server" Text="ASO Draft Amt"></asp:Label>&nbsp;
                                                </td>
                                                <td align="left" width="130px" valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbASODraftAmt" runat="server" Style="text-align: right;"
                                                        Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" Text='<%# Bind("aso_amount") %>'
                                                        NumberFormat-DecimalDigits="2" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        MaxLength="12">
                                                    </telerik:RadNumericTextBox>&nbsp;
                                                </td>
                                                <td width="120px" align="left" valign="top">
                                                    <asp:Label ID="lblPayrollDraftAmt" runat="server" Text="Payroll Draft Amt"></asp:Label>&nbsp;
                                                </td>
                                                <td align="left" width="130px" valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbPayrollDraftAmt" runat="server" Style="text-align: right;"
                                                        Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" Text='<%# Bind("pay_amount") %>'
                                                        NumberFormat-DecimalDigits="2" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        MaxLength="12">
                                                    </telerik:RadNumericTextBox>&nbsp;
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadDataForm>
                            </td>
                        </tr>
                    </table>
                    <asp:SqlDataSource ID="sdsTotals" runat="server" ProviderName="System.Data.OracleClient">
                    </asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblGroup" runat="server" width="100%">
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwGroups" runat="server" AutoSize="True" Behaviors="Move,Close"
                                    DestroyOnClose="true" Modal="True" Title="Find Groups" KeepInScreenBounds="true"
                                    VisibleStatusbar="false" OnClientShow="rwGroups_OnClientShow">
                                    <ContentTemplate>
                                        <table id="tblGroups" runat="server">
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblGroup" runat="server" Text="Group">
                                                    </asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbGroup" runat="server" Width="170px" TabIndex="1">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group #">
                                                    </asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbGroupNo" runat="server" Width="170px" TabIndex="2">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblPayrollDate" runat="server" Text="Payroll Date">
                                                    </asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadDatePicker ID="rdpPayrollDate" runat="server" Width="120px"  MaxDate="01-01-3000" MinDate="01-01-1800">
                                                        <DateInput ID="DIPayrolldate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                </td>
                                            </tr>
                                        </table>
                                        <table width="100%">
                                            <tr>
                                                <td align="center">
                                                    <telerik:RadButton ID="rbGroups" runat="server" AutoPostBack="false" Text="Find"
                                                        Width="50px" TabIndex="4" OnClientClicked="rbGroups_OnClientClicked">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td colspan="4">
                                                    <telerik:RadGrid ID="rgGroups" runat="server" AllowFilteringByColumn="false" GridLines="None"
                                                        ResolvedRenderMode="Classic" AutoGenerateColumns="False" AllowMultiRowSelection="false"
                                                        Width="800px" AllowSorting="true" GroupPanelPosition="Top">
                                                        <ClientSettings Selecting-AllowRowSelect="true">
                                                            <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="150px" />
                                                            <ClientEvents OnGridCreated="rgGroups_OnGridCreated" OnRowSelected="rgGroups_OnRowSelected"
                                                                OnCommand="rgGroups_OnCommand" />
                                                        </ClientSettings>
                                                        <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="False" CommandItemDisplay="None"
                                                            ClientDataKeyNames="GRP_ID,GRP_ASO_HDR_ID" DataKeyNames="GRP_ID,GRP_ASO_HDR_ID"
                                                            TableLayout="Auto">
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No records to display.
                                                                </center>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                                                </telerik:GridClientSelectColumn>
                                                                <telerik:GridBoundColumn DataField="GRP_ASO_HDR_ID" FilterControlAltText="Filter GRP_ASO_HDR_ID column"
                                                                    HeaderText="Grp aso ID" SortExpression="GRP_ASO_HDR_ID" UniqueName="GRP_ASO_HDR_ID"
                                                                    Visible="false">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                                    <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="GRP_ID" FilterControlAltText="Filter GRP_ID column"
                                                                    HeaderText="Grp ID" SortExpression="GRP_ID" UniqueName="GRP_ID" Visible="false">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                                    <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                                                    HeaderText="Group" SortExpression="NAME" UniqueName="NAME">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="190px" />
                                                                    <ItemStyle Width="190px" HorizontalAlign="left" VerticalAlign="Top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                                                    HeaderText="Group #" SortExpression="GRP_NUM" UniqueName="GRP_NUM">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                    <ItemStyle Width="100px" HorizontalAlign="left" VerticalAlign="Top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="PAYROLL_DATE" FilterControlAltText="Filter PAYROLL_DATE column"
                                                                    HeaderText="Payroll Date" SortExpression="PAYROLL_DATE" UniqueName="PAYROLL_DATE"
                                                                    DataFormatString="{0:dd-MON-yy}">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="STATUS" FilterControlAltText="Filter STATUS column"
                                                                    HeaderText="Status" SortExpression="STATUS" UniqueName="STATUS" Visible="false">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                                    <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="EDAS_FEE_METHOD" FilterControlAltText="Filter EDAS_FEE_METHOD column"
                                                                    HeaderText="Aso Fee Method" SortExpression="EDAS_FEE_METHOD" UniqueName="EDAS_FEE_METHOD"
                                                                    Visible="false">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                                    <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="HEADCOUNT_PERCENTAGE" FilterControlAltText="Filter HEADCOUNT_PERCENTAGE column"
                                                                    HeaderText="Head Count" SortExpression="HEADCOUNT_PERCENTAGE" UniqueName="HEADCOUNT_PERCENTAGE"
                                                                    Visible="false">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                                    <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="EDAS_DRAFT_DATE" FilterControlAltText="Filter EDAS_DRAFT_DATE column"
                                                                    HeaderText="ASO Draft Date" SortExpression="EDAS_DRAFT_DATE" UniqueName="EDAS_DRAFT_DATE"
                                                                    Visible="false">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                                    <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="PAY_PROV_DRAFT_DATE" FilterControlAltText="Filter PAY_PROV_DRAFT_DATE column"
                                                                    HeaderText="Pay Draft Date" SortExpression="PAY_PROV_DRAFT_DATE" UniqueName="PAY_PROV_DRAFT_DATE"
                                                                    Visible="false">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                                    <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                                    Visible="false">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                                    <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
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
                </td>
            </tr>
        </table>
        <table id="tblHist" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwHistory" runat="server" Title="Payroll History" Width="500px"
                        AutoSize="true" Behaviors="Close, Move" Modal="true" VisibleStatusbar="false"
                        Visible="true" DestroyOnClose="true" Top="10" KeepInScreenBounds="true" OnClientShow="rwHistory_OnClientShow">
                        <ContentTemplate>
                            <table id="tblSchedule" runat="server" width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgHistory" runat="server" AutoGenerateColumns="false" DataSourceID="sdsGroupAsoServHdrHist"
                                            Width="550px" GroupPanelPosition="Top" GridLines="None" AllowPaging="true" PageSize="10"
                                            AllowSorting="true" AllowFilteringByColumn="false" AllowMultiRowSelection="false">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                                                <ClientEvents OnGridCreated="rgHistory_OnGridCreated" />
                                            </ClientSettings>
                                            <MasterTableView EditMode="InPlace" DataSourceID="sdsGroupAsoServHdrHist" AutoGenerateColumns="false"
                                                AllowSorting="true" AllowMultiColumnSorting="true" DataKeyNames="GRP_SRV_HIST_ID"
                                                CommandItemDisplay="Top">
                                                <CommandItemTemplate>
                                                    <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="5%" style="white-space: nowrap; width: 20px" valign="top">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </CommandItemTemplate>
                                                <CommandItemSettings ShowAddNewRecordButton="false" />
                                                <NoRecordsTemplate>
                                                    <div style="text-align: left">
                                                        No Records to display.
                                                    </div>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridDateTimeColumn DataField="TXN_DATETIME" DataType="System.DateTime" FilterControlAltText="Filter TXN_DATETIME column"
                                                        HeaderText="Txn Datetime" SortExpression="TXN_DATETIME" UniqueName="TXN_DATETIME"
                                                        CurrentFilterFunction="EqualTo" PickerType="None" FilterDateFormat="MM-dd-yyyy"
                                                        AutoPostBackOnFilter="true" DataFormatString="{0:MM-dd-yyyy hh:mm:ss tt}" FilterControlWidth="70%"
                                                        EnableTimeIndependentFiltering="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                            Wrap="False" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="False" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridTemplateColumn DataField="STATUS" FilterControlAltText="Filter STATUS column"
                                                        HeaderText="Status" SortExpression="STATUS" UniqueName="STATUS" AllowFiltering="True"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="EqualTo"
                                                        AllowSorting="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblstatus" runat="server" SkinID="NoBold" Text='<%# Bind("STATUS")%>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="150px" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="CREATED_BY" FilterControlAltText="Filter CREATED_BY column"
                                                        HeaderText="User" SortExpression="CREATED_BY" UniqueName="CREATED_BY" AllowFiltering="True"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="EqualTo"
                                                        AllowSorting="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lbliUser" runat="server" SkinID="NoBold" Text='<%# Bind("CREATED_BY")%>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="150px" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="GRP_SRV_HIST_ID" FilterControlAltText="Filter GRP_SRV_HIST_ID column"
                                                        HeaderText="Bank Account" SortExpression="GRP_SRV_HIST_ID" UniqueName="GRP_SRV_HIST_ID"
                                                        AllowFiltering="True" Display="false" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                        AllowSorting="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblGrpServHisTD" runat="server" SkinID="NoBold" Text='<%# Eval("GRP_SRV_HIST_ID") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="0px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="GRP_ASO_HDR_ID" FilterControlAltText="Filter GRP_ASO_HDR_ID column"
                                                        HeaderText="Grp Aso Hdr Id" SortExpression="GRP_ASO_HDR_ID" UniqueName="GRP_ASO_HDR_ID"
                                                        AllowFiltering="True" Display="false" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                        AllowSorting="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblGrpAsoHdrID" runat="server" SkinID="NoBold" Text='<%# Eval("GRP_ASO_HDR_ID") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="0px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                                    </telerik:GridTemplateColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>                                        
                                        <asp:SqlDataSource ID="sdsGroupAsoServHdrHist" runat ="server"  ProviderName ="System.Data.OracleClient"
                                        SelectCommand ="SELECT 
	                                                         grp_srv_hist_id    GRP_SRV_HIST_ID
	                                                        ,txn_datetime       TXN_DATETIME
	                                                        ,status             STATUS
	                                                        ,created_by         CREATED_BY
	                                                        ,grp_aso_hdr_id     GRP_ASO_HDR_ID
                                                        FROM
	                                                        group_aso_serv_hdr_hist
                                                        WHERE
	                                                        GRP_ASO_HDR_ID =:P_GRP_ASO_HDR_ID ">
                                        <SelectParameters>
                                            <asp:ControlParameter ControlID="hfGrpASOHdrId" Name="P_GRP_ASO_HDR_ID" DbType="Int32" PropertyName="Value" />
                                        </SelectParameters></asp:SqlDataSource>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <table id="tblTxnHist" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwTxnHistory" runat="server" Title="Txn History" AutoSize="true"
                        Width="500px" Behaviors="Close, Move" Modal="true" VisibleStatusbar="false" DestroyOnClose="true"
                        Top="10" KeepInScreenBounds="true" OnClientShow="rwTxnHistory_OnClientShow" Visible="true">
                        <ContentTemplate>
                            <table id="tblTxnHistory" runat="server" width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgTxnHistory" runat="server" AutoGenerateColumns="false" DataSourceID="sdsAsoServTxnHist"
                                            AllowPaging="true" PageSize="7" Width="470px" GroupPanelPosition="Top" GridLines="None"
                                            AllowSorting="true" AllowFilteringByColumn="false" AllowMultiRowSelection="false">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                                                <ClientEvents OnGridCreated="rgTxnHistory_OnGridCreated" />
                                            </ClientSettings>
                                            <MasterTableView EditMode="InPlace" DataSourceID="sdsAsoServTxnHist" AutoGenerateColumns="false"
                                                DataKeyNames="ASO_TXN_HIST_ID" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                <CommandItemSettings ShowAddNewRecordButton="false" />
                                                <CommandItemTemplate>
                                                    <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </CommandItemTemplate>
                                                <NoRecordsTemplate>
                                                    <div style="text-align: left">
                                                        No Records to display.
                                                    </div>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridDateTimeColumn DataField="TXN_DATETIME" DataType="System.DateTime" FilterControlAltText="Filter TXN_DATETIME column"
                                                        HeaderText="Date" SortExpression="TXN_DATETIME" UniqueName="TXN_DATETIME" CurrentFilterFunction="EqualTo"
                                                        PickerType="None" FilterDateFormat="MM-dd-yyyy" AutoPostBackOnFilter="true" DataFormatString="{0:MM-dd-yyyy hh:mm:ss tt}"
                                                        FilterControlWidth="70%" EnableTimeIndependentFiltering="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                            Wrap="False" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="False" />
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridTemplateColumn DataField="ASO_STATUS_CODE" FilterControlAltText="Filter ASO_STATUS_CODE column"
                                                        HeaderText="Status" SortExpression="ASO_STATUS_CODE" UniqueName="ASO_STATUS_CODE"
                                                        AllowFiltering="True" AutoPostBackOnFilter="true" FilterControlWidth="80%" AllowSorting="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblASOServiceStatusCode" runat="server" SkinID="NoBold" Text='<%# Bind("ASO_STATUS_CODE")%>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="150px" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="CREATED_BY" FilterControlAltText="Filter CREATED_BY column"
                                                        HeaderText="User" SortExpression="CREATED_BY" UniqueName="CREATED_BY" AllowFiltering="True"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="70%" AllowSorting="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblCreatedBy" runat="server" SkinID="NoBold" Text='<%# Bind("CREATED_BY")%>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                            Width="150px" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ASO_TXN_HIST_ID" FilterControlAltText="Filter ASO_TXN_HIST_ID column"
                                                        HeaderText="Srv Sta ID" SortExpression="ASO_TXN_HIST_ID" UniqueName="ASO_TXN_HIST_ID"
                                                        AllowFiltering="True" Display="false" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                        AllowSorting="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblASOTxnHistID" runat="server" SkinID="NoBold" Text='<%# Eval("ASO_TXN_HIST_ID") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="0px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ASO_SRV_STA_ID" FilterControlAltText="Filter ASO_SRV_STA_ID column"
                                                        HeaderText="Srv Sta ID" SortExpression="ASO_SRV_STA_ID" UniqueName="ASO_SRV_STA_ID"
                                                        AllowFiltering="True" Display="false" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                        AllowSorting="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblASOServStaTD" runat="server" SkinID="NoBold" Text='<%# Eval("ASO_SRV_STA_ID") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="0px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="GRP_ASO_TXN_ID" FilterControlAltText="Filter GRP_ASO_TXN_ID column"
                                                        HeaderText="Grp Aso Txn Id" SortExpression="GRP_ASO_TXN_ID" UniqueName="GRP_ASO_TXN_ID"
                                                        AllowFiltering="True" Display="false" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                        AllowSorting="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblGrpAsoTxnID" runat="server" SkinID="NoBold" Text='<%# Eval("GRP_ASO_TXN_ID") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                            Width="0px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="0px" />
                                                    </telerik:GridTemplateColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>                                        
                                        <asp:SqlDataSource ID="sdsAsoServTxnHist" runat ="server" ProviderName ="System.Data.OracleClient" 
                                        SelectCommand = "SELECT
	                                                        asth.txn_datetime               TXN_DATETIME
	                                                        ,asth.created_by                CREATED_BY
	                                                        ,asth.aso_txn_hist_id           ASO_TXN_HIST_ID
	                                                        ,asth.aso_srv_sta_id            ASO_SRV_STA_ID
	                                                        ,asth.grp_aso_txn_id            GRP_ASO_TXN_ID
	                                                        ,ass.aso_status_code            ASO_STATUS_CODE
                                                        FROM
	                                                         ASO_SERVICE_TXN_HISTORY  asth
	                                                        JOIN ASO_SERVICE_STATUS ass ON (ASS.ASO_SRV_STA_ID = ASTH.ASO_SRV_STA_ID)
                                                        WHERE
	                                                        GRP_ASO_TXN_ID = :P_GRP_ASO_TXN_ID
                                                        ORDER BY
                                                            asth.txn_datetime" >                                         
                                         <SelectParameters>
                                                <asp:ControlParameter ControlID="rgASOServices" DbType="Int32" PropertyName="SelectedValue"
                                                    Name="P_GRP_ASO_TXN_ID" />
                                         </SelectParameters></asp:SqlDataSource>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <asp:Button ID="btnHdrHistory" runat="server" Style="display: none;" />
    </div>
    <div id="divAttachment" runat="server">
        <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
    </div>
    </form>
</body>
</html>
