<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupPlans.aspx.vb" Inherits="Groups_SetupPlans" %>

<%@ Register Src="~/Tools/ucPartySearch.ascx" TagName="ucPartySearch" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucPlanPayrollSchedule.ascx" TagName="ucPlanPayrollSchedule"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .rgAdvPart 
        {
            display: none;
        }
    </style>
</head>
<body>
    <form id="fmPlans" runat="server">
        <telerik:RadScriptManager ID="rsmPlans" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbPlans" runat="server">
            <script type="text/javascript">
                var alertFlag = "YES"; // To restrict showing the alert two times (While getting errors or session expired message) for webservice combobox.
                var currentUpdatedControl = ''; // Store the control ID where the ajax should load
                var PlanSelIndex;   // While row click take the previously selected record selected index and check if there are any changes in child grids, show alert and make the previously selected row as selected.
                var AllowPlanRowSelect = "Y"; // To restrict the rgPlan_OnRowSelecting event twice.
                var lnkPlanFilter = "Y"; // Flag to show, hide and clear filters - Begin
                var lnkNetFilter = "Y";
                var lnkCvgFilter = "Y";
                var lnkCarFilter = "Y";
                var lnkACAFilter = "Y";
                var lnkConFilter = "Y";
                var lnkAltFilter = "Y"; // Flag to show, hide and clear filters - End
                var ValidatFlexPlanAjax = "N";
                var selectFirstItemPlans = "Y";  // While insert or update make that correspondin record to be selected. while other operation first record will be selected. Because based on this record child records are binding.
                var selectFirstItemContacts = "Y";  // While insert or update make that correspondin record to be selected. while other operation first record will be selected. Because based on this record child records are binding.
                var selectFirstItemFlxBen = "Y";  // While insert or update make that correspondin record to be selected. while other operation first record will be selected. Because based on this record child records are binding.
                var IDCardFlag = "Y"; // chKeyIDCard_onclick - This function called twice if double click the ID Card check box in google chrome. Restrict that using this flag.
                var deleteButton;

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    if (document.getElementById("<%= hfSelGrpId.ClientID %>").value == "") {
                        ResizeWindow();
                        BindEmptyGroupGrid();
                        BindEmptyPlanGrid();
                        if (lnkPlanFilter == "Y") {
                            $telerik.findElement($find("<%= rgPlans.ClientID %>").get_element(), "lnkPlanShowFilter").click();
                        }
                        if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNNETWRK") {
                            BindEmptyPlnNetworkGrid()
                            if (lnkNetFilter == "Y") {
                                $telerik.findElement($find("<%= rgPlanNetworks.ClientID %>").get_element(), "lnkPlnNetFilter").click();
                            }
                        }
                        else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCVG") {
                            BindEmptyPlnCoverageGrid()
                            if (lnkCvgFilter == "Y") {
                                $telerik.findElement($find("<%= rgPlanCoverages.ClientID %>").get_element(), "lnkPlnCvgFilter").click();
                            }
                        }
                        else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCAR") {
                            BindEmptyPlnCarrierGrid()
                            if (lnkCarFilter == "Y") {
                                $telerik.findElement($find("<%= rgPlanCarriers.ClientID %>").get_element(), "lnkPlanCarShowFltr").click();
                            }
                        }
                        else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNACACVG") {
                            BindEmptyACACvgGrid()
                            if (lnkACAFilter == "Y") {
                                $telerik.findElement($find("<%= rgACACoverages.ClientID %>").get_element(), "lnkPlanACAShowFltr").click();
                            }
                        }
                        else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCONTACT") {
                            BindEmptyContactGrid()
                            if (lnkConFilter == "Y") {
                                $telerik.findElement($find("<%= rgContacts.ClientID %>").get_element(), "lnkContactLnkFilter").click();
                            }

                        }
                        else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNALTKEYS") {
                            BindrgAltKeysEmptyGrid();
                            if (lnkAltFilter == "Y") {
                                $telerik.findElement($find("<%= rgAltKeys.ClientID %>").get_element(), "lnkAltKeyFilter").click();
                            }
                        }
                    }
                    else {
                        BindGroupGrid(document.getElementById("<%= hfSelGrpId.ClientID %>").value);
                    }
                }


                function onresize() {
                    ResizeWindow();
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

                var browserWinHeight, browserWinWidth;

                function ResizeWindow() {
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
                    GridCreated($find("<%= rgPlans.ClientID %>"), '');
                }

                function GridCreated(sender, args) {
                    var otherCtrolHt = 270;
                    var ContactGridHt = (browserWinHeight - otherCtrolHt) * 0.2;
                    var rgPlans = $find("<%= rgPlans.ClientID %>");

                    if ($find("<%= rtsPlanModule.ClientID %>") != null) {
                        var TabHt = $find("<%= rtsPlanModule.ClientID %>").get_element().clientHeight;
                        var GroupHt = document.getElementById("<%=tblGroupDtl.ClientID %>").clientHeight;
                        var tabGridHt = ((browserWinHeight - GroupHt) - TabHt) * 0.20;
                        var PlanGridHt = (((browserWinHeight - GroupHt) - TabHt) - tabGridHt) * 0.25;
                        var scrollArea = rgPlans.GridDataDiv;
                        var dataHeight = rgPlans.get_masterTableView().get_element().clientHeight;

                        if (scrollArea != null) {
                            if (PlanGridHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = PlanGridHt + "px";
                            }
                        }
                        if (rgPlans.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = rgPlans.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }



                        if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCVG") {
                            if (sender.get_id() == "rgPlanCoverages") {
                                var CvgscrollArea = sender.GridDataDiv;
                                var CvgdataHeight = sender.get_masterTableView().get_element().clientHeight;
                                if (150 > CvgdataHeight) {
                                    CvgscrollArea.style.height = CvgdataHeight + 17 + "px";
                                }
                                else {
                                    CvgscrollArea.style.height = "150px";
                                }
                            }
                        }
                        else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCAR") {
                        if (sender.get_id() == "rgPlanCarriers") {
                            var CarscrollArea = sender.GridDataDiv;
                            var CardataHeight = sender.get_masterTableView().get_element().clientHeight;
                            if (150 > CardataHeight) {
                                CarscrollArea.style.height = CardataHeight + 17 + "px";
                            }
                            else {
                                CarscrollArea.style.height = "150px";
                            }
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNACACVG") {
                        if (sender.get_id() == "rgACACoverages") {
                            var ACAscrollArea = sender.GridDataDiv;
                            var ACAdataHeight = sender.get_masterTableView().get_element().clientHeight;
                            if (150 > ACAdataHeight) {
                                ACAscrollArea.style.height = ACAdataHeight + 17 + "px";
                            }
                            else {
                                ACAscrollArea.style.height = "150px";
                            }
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCONTACT") {
                        if (sender.get_id() == "rgContacts") {
                            var ConscrollArea = sender.GridDataDiv;
                            var CondataHeight = sender.get_masterTableView().get_element().clientHeight;
                            if (150 > CondataHeight) {
                                ConscrollArea.style.height = CondataHeight + 17 + "px";
                            }
                            else {
                                ConscrollArea.style.height = "75px";
                            }
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNALTKEYS") {
                            if (sender.get_id() == "rgAltKeys") {
                                var AltKeyscrollArea = sender.GridDataDiv;
                                var AltKeydataHeight = sender.get_masterTableView().get_element().clientHeight;
                                if (150 > AltKeydataHeight) {
                                    AltKeyscrollArea.style.height = AltKeydataHeight + 17 + "px";
                                }
                                else {
                                    AltKeyscrollArea.style.height = "150px";
                                }
                            }
                        }
                    }
                }
                ///////////////// start Groups Block ////////////////

                function imgbtnFind_OnClientClick(sender) {
                    if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNNETWRK") {
                        var rgPlanNetworks = $find("<%= rgPlanNetworks.ClientID %>").get_masterTableView();
                        var NetworkGridHasChanges = $find("<%= rgPlanNetworks.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanNetworks.ClientID %>").get_masterTableView());
                        if (NetworkGridHasChanges == true) {
                            alert("Please save or cancel Network Changes");
                            return false;
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCVG") {
                        var rgPlanCoverages = $find("<%= rgPlanCoverages.ClientID %>").get_masterTableView();
                        var CvgGridHasChanges = $find("<%= rgPlanCoverages.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanCoverages.ClientID %>").get_masterTableView());
                        if (CvgGridHasChanges == true) {
                            alert("Please save or cancel Coverage Changes");
                            return false;
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNALTKEYS") {
                        var rgAltKeys = $find("<%= rgAltKeys.ClientID %>").get_masterTableView();
                        var AltKeyGridHasChanges = $find("<%= rgAltKeys.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAltKeys.ClientID %>").get_masterTableView());
                        if (AltKeyGridHasChanges == true) {
                            alert("Please save or cancel Alt Keys Changes");
                            return false;
                        }
                    }

                    if ($find("<%= rgGroups.ClientID %>").get_masterTableView().get_dataItems().length >= 0) {
                        ucSearchGroup("", "Y");
                        return false;
                    }
                    return false;
                }

                function lnkFrontImage_OnClientClick(sender, id) {
                    var rgPlans = $find("<%=rgPlans.ClientID%>").get_masterTableView();
                    if (id == "lnkFrontImage") {
                        var rowindex = sender.parentElement.parentElement.rowIndex - 1;
                        rgPlans.clearSelectedItems();
                        rgPlans.get_dataItems()[rowindex].set_selected(true);
                    }
                    document.getElementById("<%= hfPlans.ClientID%>").value = rgPlans.get_selectedItems()[0].getDataKeyValue("pln_id");
                    if (currentUpdatedControl != "")
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    $find("<%= rwImage.ClientID%>").show();
                    $find("<%=rwImage.ClientID%>").set_title("Attachment for plan: " + rgPlans.get_selectedItems()[0].getDataKeyValue("pln_num") + " - Front Image");
                    document.getElementById("<%=btnFrontHidden.ClientID%>").click();
                    currentUpdatedControl = "";
                    return false;
                }

                function lnkBackImage_OnClientClick(sender, id) {
                    var rgPlans = $find("<%= rgPlans.ClientID%>").get_masterTableView();
                    if (id == "lnkBackImage") {
                        var rowindex = sender.parentElement.parentElement.rowIndex - 1;
                        rgPlans.clearSelectedItems();
                        rgPlans.get_dataItems()[rowindex].set_selected(true);
                    }
                    document.getElementById("<%= hfPlans.ClientID%>").value = rgPlans.get_selectedItems()[0].getDataKeyValue("pln_id");
                    if (currentUpdatedControl != "")
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    $find("<%= rwImage.ClientID%>").show();
                    $find("<%=rwImage.ClientID%>").set_title("Attachment for plan: " + rgPlans.get_selectedItems()[0].getDataKeyValue("pln_num") + " - Back Image");
                    document.getElementById("<%=btnBackHidden.ClientID%>").click();
                    currentUpdatedControl = "";
                    return false;
                }

                function rcbPlnGroup_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNNETWRK") {
                        var rgPlanNetworks = $find("<%= rgPlanNetworks.ClientID %>").get_masterTableView();
                        var NetworkGridHasChanges = $find("<%= rgPlanNetworks.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanNetworks.ClientID %>").get_masterTableView());
                        if (NetworkGridHasChanges == true) {
                            alert("Please save or cancel Network Changes");
                            args.set_cancel(true);
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCVG") {
                        var rgPlanCoverages = $find("<%= rgPlanCoverages.ClientID %>").get_masterTableView();
                        var CvgGridHasChanges = $find("<%= rgPlanCoverages.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanCoverages.ClientID %>").get_masterTableView());
                        if (CvgGridHasChanges == true) {
                            alert("Please save or cancel Coverage Changes");
                            args.set_cancel(true);
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNALTKEYS") {
                        var rgAltKeys = $find("<%= rgAltKeys.ClientID %>").get_masterTableView();
                        var AltKeyGridHasChanges = $find("<%= rgAltKeys.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAltKeys.ClientID %>").get_masterTableView());
                        if (AltKeyGridHasChanges == true) {
                            alert("Please save or cancel Alt Keys Changes");
                            args.set_cancel(true);
                        }
                    }
                }

                function rcbPlnGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grpUniversity"] = "N";
                    args.get_context()["Corporate"] = "N";
                }


                function rcbPlnGroup_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("grpnum"));
                            sender.set_value(sender.get_highlightedItem().get_value());
                            sender.commitChanges();
                        }
                    }
                }

                function rcbPlnGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblPlan.ClientID %>"
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        }
                        document.getElementById("<%= hfSelGrpId.ClientID %>").value = sender.get_value();
                        document.getElementById("<%= hfPlnId.ClientID %>").value = "";
                        BindGroupGrid(sender.get_value());
                    }
                }

                function rcbPlnGroup_OnClientSelectedIndexChanging(sender, args) {
                    args.get_item().set_text(args.get_item().get_attributes().getAttribute("grpnum"));
                }


                function rcbPlnGroup_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {
                                //  item.select();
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    return false;
                                }
                            }
                        }
                    }
                }


                function ucSearchGroupResult(grpNum, grpID, ACAReport, GroupName, context) {
                    var rgGroups = $find("<%= rgGroups.ClientID %>").get_masterTableView();
                    var rcbGroup = $find($("[id*='rcbGroup']")[0].id);
                    if (rcbGroup == null) {
                        if ($find($("[id*='rcbGroup']")[1].id) != null) {
                            rcbGroup = $find($("[id*='rcbGroup']")[1].id);
                        }
                        else {
                            rcbGroup = rgGroups.get_dataItems(0)[0].findControl("rcbGroup");
                        }
                    }

                    rcbGroup.get_items().clear();
                    rcbGroup.clearSelection();
                    rcbGroup.set_value(grpID);
                    if (context == "GRIDSEL") {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblPlan.ClientID %>"
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                            document.getElementById("<%= hfSelGrpId.ClientID %>").value = grpID;
                            BindGroupGrid(grpID)
                        }
                    }
                }

                function rcb_OnClientItemsRequested(sender, args) {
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
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    sender.get_items().clear();
                                    sender.hideDropDown();
                                    return false;
                                }
                            }
                        }
                    }
                }


                function BindEmptyGroupGrid() {
                    var rgGroups = $find("<%= rgGroups.ClientID %>").get_masterTableView();
                    rgGroups.set_virtualItemCount(0);
                    rgGroups.set_dataSource(new Array());
                    rgGroups.dataBind();
                }

                function BindEmptyPlanGrid() {
                    var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                    rgPlans.set_virtualItemCount(0);
                    rgPlans.set_dataSource(new Array());
                    rgPlans.dataBind();
                    GridCreated($find("<%= rgPlans.ClientID %>"), '');
                }

                function BindEmptyPlnNetworkGrid() {
                    var rgPlanNetworks = $find("<%= rgPlanNetworks.ClientID %>").get_masterTableView();
                    rgPlanNetworks.set_virtualItemCount(0);
                    rgPlanNetworks.set_dataSource(new Array());
                    rgPlanNetworks.dataBind();
                    rgPlanNetworks_OnGridCreated($find("<%= rgPlanNetworks.ClientID %>"), '');
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }


                function BindEmptyPlnCoverageGrid() {
                    var rgPlanCoverages = $find("<%= rgPlanCoverages.ClientID %>").get_masterTableView();
                    rgPlanCoverages.set_virtualItemCount(0);
                    rgPlanCoverages.set_dataSource(new Array());
                    rgPlanCoverages.dataBind();
                    GridCreated($find("<%= rgPlanCoverages.ClientID %>"), '');
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function BindEmptyPlnCarrierGrid() {
                    var rgPlanCarriers = $find("<%= rgPlanCarriers.ClientID %>").get_masterTableView();
                    rgPlanCarriers.set_virtualItemCount(0);
                    rgPlanCarriers.set_dataSource(new Array());
                    rgPlanCarriers.dataBind();
                    GridCreated($find("<%= rgPlanCarriers.ClientID %>"), '');
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function BindEmptyContactGrid() {
                    var rgContacts = $find("<%= rgContacts.ClientID %>").get_masterTableView();
                    rgContacts.set_virtualItemCount(0);
                    rgContacts.set_dataSource(new Array());
                    rgContacts.dataBind();
                    GridCreated($find("<%= rgContacts.ClientID %>"), '');
                    BindEmptyContactInfoGrid();
                }

                function BindEmptyContactInfoGrid() {
                    var rgContactsInfo = $find("<%= rgContactsInfo.ClientID %>").get_masterTableView();
                    rgContactsInfo.set_virtualItemCount(0);
                    rgContactsInfo.set_dataSource(new Array());
                    rgContactsInfo.dataBind();
                    rgContact_GridCreated($find("<%= rgContactsInfo.ClientID %>"), '');
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function BindEmptyACACvgGrid() {
                    var rgACACoverages = $find("<%= rgACACoverages.ClientID %>").get_masterTableView();
                    rgACACoverages.set_virtualItemCount(0);
                    rgACACoverages.set_dataSource(new Array());
                    rgACACoverages.dataBind();
                    GridCreated($find("<%= rgACACoverages.ClientID %>"), '');
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function BindEmptyFlexPlanTypGrid() {
                    var rgPaidPlnTypes = $find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView();
                    rgPaidPlnTypes.set_virtualItemCount(0);
                    rgPaidPlnTypes.set_dataSource(new Array());
                    rgPaidPlnTypes.dataBind();

                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }


                function BindEmptyPaidInelCodes() {
                    var rgPaidInelCodes = $find("<%= rgPaidInelCodes.ClientID %>").get_masterTableView();
                    rgPaidInelCodes.set_virtualItemCount(0);
                    rgPaidInelCodes.set_dataSource(new Array());
                    rgPaidInelCodes.dataBind();
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function BindGroupGrid(grpID) {
                    var rgGroups = $find("<%= rgGroups.ClientID %>").get_masterTableView();
                    PageMethods.GetGroups(grpID, GetGroupSuccess, GetGroupFailure);
                }

                function hideLoadingPanel() {
                    $find("<%= ralpPlans.ClientID %>").hide("<%= tblPlanDtl.ClientID %>");
                }

                /// function to call Attachment usercontrol
                function imgPlnAttach_OnClientClick(sender) {
                    var ErrorMessage = '';
                    if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNNETWRK") {
                        var rgPlanNetworks = $find("<%= rgPlanNetworks.ClientID %>").get_masterTableView();
                        var NetworkGridHasChanges = $find("<%= rgPlanNetworks.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanNetworks.ClientID %>").get_masterTableView());
                        if (NetworkGridHasChanges == true) {
                            ErrorMessage = "Please save or cancel Network Changes";
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCVG") {
                        var rgPlanCoverages = $find("<%= rgPlanCoverages.ClientID %>").get_masterTableView();
                        var CvgGridHasChanges = $find("<%= rgPlanCoverages.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanCoverages.ClientID %>").get_masterTableView());
                        if (CvgGridHasChanges == true) {
                            ErrorMessage = "Please save or cancel Coverage Changes";
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNALTKEYS") {
                        var rgAltKeys = $find("<%= rgAltKeys.ClientID %>").get_masterTableView();
                        var AltKeyGridHasChanges = $find("<%= rgAltKeys.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAltKeys.ClientID %>").get_masterTableView());
                        if (AltKeyGridHasChanges == true) {
                            ErrorMessage = "Please save or cancel Alt Keys Changes";
                        }
                    }
                    if (ErrorMessage != "") {
                        alert(ErrorMessage);
                        return false;
                    }
                    else {
                        var rgPlans = $find("<%= rgPlans.ClientID %>");
                        var rowindex = sender.getAttribute("RowIndex");
                        var rgPlansMaster = $find("<%= rgPlans.ClientID%>").get_masterTableView();
                        if (rgPlansMaster.get_selectedItems()[0].get_itemIndex() != rowindex) {
                            if (rgPlansMaster.get_dataItems().length > 0) {
                                rgPlansMaster.selectItem(rowindex);
                            }
                        }
                        BindEmptyAttachment();
                        var SelPlnId = rgPlans.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].getDataKeyValue("pln_id");
                        document.getElementById("<%= hfPlnIdToSelAttachment.ClientID %>").value = SelPlnId;

                        document.getElementById("<%= hfAttachmentId.ClientID %>").value = SelPlnId;
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPlnId").value = SelPlnId;
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfGrpId").value = document.getElementById("<%= hfSelGrpId.ClientID %>").value;
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PLN_ID";
                        document.getElementById("<%= ucClientAttachments.ClientID %>_hfShowHierarchy").value = "Y";
                        $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                        GetBindAttachments();
                        //                    selectFirstItemPlans = "N";
                    }
                    return false;
                }

                function ucAttachmentClose() {
                    document.getElementById("<%= hfPlnIdToSelAttachment.ClientID %>").value = "";
                    document.getElementById("<%= hfAttachmentId.ClientID %>").value = "";
                }

                function rtsPlanModule_OnClientTabSelecting(sender, args) {
                    if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNNETWRK") {
                        var rgPlanNetworks = $find("<%= rgPlanNetworks.ClientID %>").get_masterTableView();
                        var NetworkGridHasChanges = $find("<%= rgPlanNetworks.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanNetworks.ClientID %>").get_masterTableView());
                        if (NetworkGridHasChanges == true) {
                            alert("Please save or cancel Network Changes");
                            args.set_cancel(true);
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCVG") {
                        var rgPlanCoverages = $find("<%= rgPlanCoverages.ClientID %>").get_masterTableView();
                        var CvgGridHasChanges = $find("<%= rgPlanCoverages.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanCoverages.ClientID %>").get_masterTableView());
                        if (CvgGridHasChanges == true) {
                            alert("Please save or cancel Coverage Changes");
                            args.set_cancel(true);
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNALTKEYS") {
                        var rgAltKeys = $find("<%= rgAltKeys.ClientID %>").get_masterTableView();
                        var AltKeyGridHasChanges = $find("<%= rgAltKeys.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAltKeys.ClientID %>").get_masterTableView());
                        if (AltKeyGridHasChanges == true) {
                            alert("Please save or cancel Alt Keys Changes");
                            args.set_cancel(true);
                        }
                    }
                }

                function rtsPlanModule_OnClientTabSelected(sender, args) {

                    if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNNETWRK") {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblNetworks.ClientID %>"
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        }
                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            BindEmptyPlnNetworkGrid();
                        }
                        else {
                            BindNetworkGrid();
                        }
                        if (lnkNetFilter == "Y") {
                            $telerik.findElement($find("<%= rgPlanNetworks.ClientID %>").get_element(), "lnkPlnNetFilter").click();
                        }

                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCVG") {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblCoverages.ClientID %>"
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        }
                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            BindEmptyPlnCoverageGrid();
                        }
                        else {
                            BindCoverageGrid();
                        }
                        if (lnkCvgFilter == "Y") {
                            $telerik.findElement($find("<%= rgPlanCoverages.ClientID %>").get_element(), "lnkPlnCvgFilter").click();
                        }
                    }

                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCAR") {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblCarriers.ClientID %>"
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        }
                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            BindEmptyPlnCarrierGrid();
                        }
                        else {
                            BindCarrierGrid();
                        }
                        if (lnkCarFilter == "Y") {
                            $telerik.findElement($find("<%= rgPlanCarriers.ClientID %>").get_element(), "lnkPlanCarShowFltr").click();
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNACACVG") {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblACACoverage.ClientID %>"
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        }
                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            BindEmptyACACvgGrid();
                        }
                        else {
                            BindACACoverageGrid();
                        }
                        if (lnkACAFilter == "Y") {
                            $telerik.findElement($find("<%= rgACACoverages.ClientID %>").get_element(), "lnkPlanACAShowFltr").click();
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCONTACT") {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblContacts.ClientID %>"
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        }
                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            BindEmptyContactGrid();
                        }
                        else {
                            BindContactGrid();
                        }
                        if (lnkConFilter == "Y") {
                            $telerik.findElement($find("<%= rgContacts.ClientID %>").get_element(), "lnkContactLnkFilter").click();
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNALTKEYS") {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblAltKeysCont.ClientID %>"
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        }

                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            BindrgAltKeysEmptyGrid();
                        }
                        else {
                            BindrgAltKeys();
                        }
                        if (lnkAltFilter == "Y") {
                            $telerik.findElement($find("<%= rgAltKeys.ClientID %>").get_element(), "lnkAltKeyFilter").click();
                        }
                    }

                }

                function GetGroupSuccess(result) {
                    var rgGroups = $find("<%= rgGroups.ClientID %>").get_masterTableView();
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgGroups.set_virtualItemCount(result[0].RowCount);
                        rgGroups.set_dataSource(result);
                        rgGroups.dataBind();

                        $find("<%= rgPlans.ClientID %>").get_masterTableView().clearSelectedItems();
                        BindPlanGrid(document.getElementById("<%= hfSelGrpId.ClientID %>").value);
                        if (lnkPlanFilter == "Y") {
                            $telerik.findElement($find("<%= rgPlans.ClientID %>").get_element(), "lnkPlanShowFilter").click();
                        }
                    }
                    else if (result[0].ErrMsg == "NORECORD") {
                        BindEmptyGroupGrid();
                        BindEmptyPlanGrid();
                        if (lnkPlanFilter == "Y") {
                            $telerik.findElement($find("<%= rgPlans.ClientID %>").get_element(), "lnkPlanShowFilter").click();
                        }
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                }

                function BindPlanGrid(GrpID) {
                    var masterTableView = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                    if (currentUpdatedControl == "") {
                        currentUpdatedControl = "<%= tblPlan.ClientID %>"
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                    }
                    PageMethods.GetPlans(GrpID, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetPlanSuccess, GetGroupFailure);
                }

                function BindNetworkGrid() {
                    var PlnID = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pln_id");
                    var rgPlanNetworks = $find("<%= rgPlanNetworks.ClientID %>").get_masterTableView();
                    var NetworkGridHasChanges = $find("<%= rgPlanNetworks.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanNetworks.ClientID %>").get_masterTableView());
                    if (NetworkGridHasChanges == true)
                        ClearBatchEditingChanges($find("<%= rgPlanNetworks.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgPlanNetworks.ClientID %>"));
                    PageMethods.GetPlanNetworks(PlnID, rgPlanNetworks.get_sortExpressions().toString(), rgPlanNetworks.get_filterExpressions().toList(), GetNetworkListSuccess, GetNetworkListFailure);
                }

                function BindCoverageGrid() {
                    var PlnID = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pln_id");
                    var rgPlanCoverages = $find("<%= rgPlanCoverages.ClientID %>").get_masterTableView();
                    var CoverageGridHasChanges = $find("<%= rgPlanCoverages.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanCoverages.ClientID %>").get_masterTableView());
                    if (CoverageGridHasChanges == true)
                        ClearBatchEditingChanges($find("<%= rgPlanCoverages.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgPlanCoverages.ClientID %>"));
                    PageMethods.GetPlanCoverages(PlnID, rgPlanCoverages.get_sortExpressions().toString(), rgPlanCoverages.get_filterExpressions().toList(), GetCoverageListSuccess, GetCoverageListFailure);
                }

                function BindCarrierGrid() {
                    var PlanId = $find("rgPlans").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pln_id");
                    var rgPlanCarriers = $find("<%= rgPlanCarriers.ClientID %>").get_masterTableView();
                    PageMethods.GetPlanCarriers(PlanId, rgPlanCarriers.get_sortExpressions().toString(), rgPlanCarriers.get_filterExpressions().toList(), GetCarrierListSuccess, GetCarrierListFailure);
                }

                function BindACACoverageGrid() {
                    var PlanId = $find("rgPlans").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pln_id");
                    var rgACACoverages = $find("<%= rgACACoverages.ClientID %>").get_masterTableView();
                    PageMethods.GetACACoverage(PlanId, rgACACoverages.get_sortExpressions().toString(), rgACACoverages.get_filterExpressions().toList(), GetACACoverageListSuccess, GetACACoverageListFailure);
                }

                function BindContactGrid() {
                    var PlanId = $find("rgPlans").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pln_id");
                    var rgContacts = $find("<%= rgContacts.ClientID %>").get_masterTableView();
                    PageMethods.GetPlanContacts(PlanId, rgContacts.get_sortExpressions().toString(), rgContacts.get_filterExpressions().toList(), GetContactListSuccess, GetContactListFailure);
                }


                function BindContactInfoGrid() {
                    var ConID = $find("rgContacts").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("ConID");
                    var rgContactsInfo = $find("<%= rgContactsInfo.ClientID %>").get_masterTableView();
                    PageMethods.GetPlanContactInfo(ConID, rgContactsInfo.get_sortExpressions().toString(), rgContactsInfo.get_filterExpressions().toList(), GetContactInfoListSuccess, GetContactInfoListFailure);
                }


                function GetCarrierListSuccess(result) {
                    var rgPlanCarriers = $find("<%= rgPlanCarriers.ClientID %>").get_masterTableView();
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgPlanCarriers.set_virtualItemCount(result[0].RowCount);
                        rgPlanCarriers.set_dataSource(result);
                        rgPlanCarriers.dataBind();
                        rgPlanCarriers.selectItem(rgPlanCarriers.get_dataItems()[0].get_element());
                    }
                    else if (result[0].ErrMsg == "NORECORD") {
                        BindEmptyPlnCarrierGrid()
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                    GridCreated($find("<%= rgPlanCarriers.ClientID %>"), '');
                    if (currentUpdatedControl != "")
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    else
                        $find("<%= ralpPlans.ClientID %>").hide("<%= tblCarriers.ClientID %>");
                    currentUpdatedControl = "";
                }

                function GetCarrierListFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                }

                function GetACACoverageListSuccess(result) {
                    var rgACACoverages = $find("<%= rgACACoverages.ClientID %>").get_masterTableView();
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgACACoverages.set_virtualItemCount(result[0].RowCount);
                        rgACACoverages.set_dataSource(result);
                        rgACACoverages.dataBind();
                        rgACACoverages.selectItem(rgACACoverages.get_dataItems()[0].get_element());
                    }
                    else if (result[0].ErrMsg == "NORECORD") {
                        BindEmptyACACvgGrid()
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                    GridCreated($find("<%= rgACACoverages.ClientID %>"), '');
                    if (currentUpdatedControl != "")
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    else
                        $find("<%= ralpPlans.ClientID %>").hide("<%= tblACACoverage.ClientID %>");
                    currentUpdatedControl = "";
                    if (document.getElementById("<%= hfMode.ClientID %>").value == "EDIT") {
                        showPlanWindow();
                    }
                }

                function GetACACoverageListFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                }

                function GetContactListSuccess(result) {
                    var rgContacts = $find("<%= rgContacts.ClientID %>").get_masterTableView();
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgContacts.set_virtualItemCount(result[0].RowCount);
                        rgContacts.set_dataSource(result);
                        rgContacts.dataBind();

                        if (selectFirstItemContacts == "Y")
                            rgContacts.selectItem(rgContacts.get_dataItems()[0].get_element());
                        else
                            selectFirstItemContacts = "Y";
                    }
                    else if (result[0].ErrMsg == "NORECORD") {
                        BindEmptyContactGrid();
                        rgContacts.clearSelectedItems();
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                    GridCreated($find("<%= rgContacts.ClientID %>"), '');
                    if (currentUpdatedControl != "")
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    else
                        $find("<%= ralpPlans.ClientID %>").hide("<%= tblContacts.ClientID %>");
                    currentUpdatedControl = "";
                    if (document.getElementById("<%= hfMode.ClientID %>").value == "EDIT") {
                        showPlanWindow();
                    }
                }

                function GetContactInfoListFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                }

                function GetContactInfoListSuccess(result) {
                    var rgContactsInfo = $find("<%= rgContactsInfo.ClientID %>").get_masterTableView();
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgContactsInfo.set_virtualItemCount(result[0].RowCount);
                        rgContactsInfo.set_dataSource(result);
                        rgContactsInfo.dataBind();
                        rgContactsInfo.selectItem(rgContactsInfo.get_dataItems()[0].get_element());
                    }
                    else if (result[0].ErrMsg == "NORECORD") {
                        BindEmptyContactInfoGrid();
                    }
                    else {
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result[0].ErrMsg);
                        return false;
                    }
                    rgContact_GridCreated($find("<%= rgContactsInfo.ClientID %>"), '');
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function GetContactListFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                }


                function rgPlan_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        PlanSelIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function rgPlan_OnRowSelecting(sender, args) {
                    if (AllowPlanRowSelect == "Y") {
                        if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNNETWRK") {
                            var rgPlanNetworks = $find("<%= rgPlanNetworks.ClientID %>").get_masterTableView();
                            var NetworkGridHasChanges = $find("<%= rgPlanNetworks.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanNetworks.ClientID %>").get_masterTableView());
                            if (NetworkGridHasChanges == true) {
                                AllowPlanRowSelect = "N";
                                alert("Please save or cancel Network Changes");
                                args.set_cancel(true);
                                sender.get_masterTableView().get_dataItems()[PlanSelIndex].set_selected(true);
                                AllowPlanRowSelect = "Y"
                            }
                        }
                        else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCVG") {
                            var rgPlanCoverages = $find("<%= rgPlanCoverages.ClientID %>").get_masterTableView();
                            var CvgGridHasChanges = $find("<%= rgPlanCoverages.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanCoverages.ClientID %>").get_masterTableView());
                            if (CvgGridHasChanges == true) {
                                alert("Please save or cancel Coverage Changes");
                                AllowPlanRowSelect = "N";
                                args.set_cancel(true);
                                sender.get_masterTableView().get_dataItems()[PlanSelIndex].set_selected(true);
                                AllowPlanRowSelect = "Y"
                            }
                        }
                        else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNALTKEYS") {
                            var rgAltKeys = $find("<%= rgAltKeys.ClientID %>").get_masterTableView();
                            var AltKeyGridHasChanges = $find("<%= rgAltKeys.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAltKeys.ClientID %>").get_masterTableView());
                            if (AltKeyGridHasChanges == true) {
                                alert("Please save or cancel Alt Keys Changes");
                                AllowPlanRowSelect = "N";
                                args.set_cancel(true);
                                sender.get_masterTableView().get_dataItems()[PlanSelIndex].set_selected(true);
                                AllowPlanRowSelect = "Y"
                            }
                        }
                    }
                }

                function rgPlan_OnCommand(sender, args) {
                    var PlnTypCode;
                    var ErrorMessage = '';
                    args.set_cancel(true);
                    var editedIndex = args.get_commandArgument();
                    if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNNETWRK") {
                        var rgPlanNetworks = $find("<%= rgPlanNetworks.ClientID %>").get_masterTableView();
                        var NetworkGridHasChanges = $find("<%= rgPlanNetworks.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanNetworks.ClientID %>").get_masterTableView());
                        if (NetworkGridHasChanges == true) {
                            ErrorMessage = "Please save or cancel Network Changes";
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCVG") {
                        var rgPlanCoverages = $find("<%= rgPlanCoverages.ClientID %>").get_masterTableView();
                        var CvgGridHasChanges = $find("<%= rgPlanCoverages.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanCoverages.ClientID %>").get_masterTableView());
                        if (CvgGridHasChanges == true) {
                            ErrorMessage = "Please save or cancel Coverage Changes";
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNALTKEYS") {
                        var rgAltKeys = $find("<%= rgAltKeys.ClientID %>").get_masterTableView();
                        var AltKeyGridHasChanges = $find("<%= rgAltKeys.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAltKeys.ClientID %>").get_masterTableView());
                        if (AltKeyGridHasChanges == true) {
                            ErrorMessage = "Please save or cancel Alt Keys Changes";
                        }
                    }

                    if (args.get_commandName() == "Edit") {
                        if (ErrorMessage != "") {
                            alert(ErrorMessage);
                            return false;
                        }
                        else {
                            $find("<%= rgPlans.ClientID %>").get_masterTableView().clearSelectedItems();
                            $find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems()[editedIndex].set_selected(true);
 //                       document.getElementById("<%= hfPlnId.ClientID %>").value = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("pln_id");
                            document.getElementById("<%= hfAttachmentId.ClientID %>").value = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("pln_id");
                            var PlnTypID = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("pln_typ_id");
                            var pln_fnd_id = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("pln_fnd_id");
                            PlnTypCode = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("pln_typ_code");

                            var GrpID = document.getElementById("<%= hfSelGrpId.ClientID %>").value;
                            var pln_num = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["pln_num"];

                            var PlanFundTyp = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["pln_fnd_typ_code"];
                            var RateSche = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["rate_schedule_type"];
                            var effective_date = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["effective_date"];
                            var termination_date = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["termination_date"];
                            var cerpass_grp_num = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["cerpass_grp_num"];
                            var Description = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["description"];
                            var secondary_insurance_flag = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["secondary_insurance_flag"];
                            if (secondary_insurance_flag == "Y")
                                document.getElementById("<%=cbSecIns.ClientID %>").checked = true;
                        else if (secondary_insurance_flag == "N")
                            document.getElementById("<%=cbSecIns.ClientID %>").checked = false;
                            var portal_description = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["portal_description"];
                            var external_pln_num = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["external_pln_num"];
                            var policy_number = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["policy_number"];
                            var id_card_flag = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["id_card_flag"];
                            var aca_reporting_flag = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["aca_reporting_flag"];                         

                            var salary_required_flag = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["salary_required_flag"];
                            var non_billable_flag = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["non_billable_flag"];
                            var portal_enroll_flag = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["portal_enroll_flag"];
                            var grand_fathered_plan_flag = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["grand_fathered_plan_flag"];
                            var hdhp_flag = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["hdhp_flag"];
                            var AgeTypId = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["age_determination_type"];
                            var EffDate = new Date(effective_date);
                            var TermDate = new Date(termination_date);
                            var status = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["Status"];

                            $find("<%= rcbPlnTypCode.ClientID %>").get_element().style.display = "none";
                            $find("<%= rcbScheduleType.ClientID %>").get_element().style.display = "none";
                            $find("<%= rdpEffDate.ClientID %>").set_visible(false);
                            $find("<%= rdpTermDate.ClientID %>").set_visible(false);

                            ValidatorEnable(document.getElementById("<%= rfvPlanTypCode.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvSchTyp.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvEffDate.ClientID %>"), false);
                            ValidatorEnable(document.getElementById("<%= rfvTermDate.ClientID %>"), false);

                            document.getElementById("<%= lblManPlanTypCode.ClientID %>").style.display = 'none';
                            document.getElementById("<%= lblManRateType.ClientID %>").style.display = 'none';
                            document.getElementById("<%= lblManEffDate.ClientID %>").style.display = 'none';
                            document.getElementById("<%= lblManTermDate.ClientID %>").style.display = 'none';

                            document.getElementById("<%= lblEditPlanTypes.ClientID %>").innerHTML = PlnTypCode;
                            document.getElementById("<%= lblEditPlanTypes.ClientID %>").style.display = '';
                            document.getElementById("<%= lblEditScheduleType.ClientID %>").innerHTML = RateSche;
                            document.getElementById("<%= lblEditScheduleType.ClientID %>").style.display = '';
                            document.getElementById("<%= lblEditEffDate.ClientID %>").innerHTML = EffDate.format("MM-dd-yyyy");
                            document.getElementById("<%= lblEditEffDate.ClientID %>").style.display = '';
                            document.getElementById("<%= lblEditTermDate.ClientID %>").innerHTML = TermDate.format("MM-dd-yyyy");
                            document.getElementById("<%= lblEditTermDate.ClientID %>").style.display = '';

                            $find("<%= rtbEditPlanNum.ClientID %>").set_value(pln_num);
                            $find("<%= rcbPlnFunTypes.ClientID %>").set_text(PlanFundTyp);
                            $find("<%= rcbPlnFunTypes.ClientID %>").set_value(pln_fnd_id);

                            if ($find("<%= rcbAgeType.ClientID %>").findItemByText(AgeTypId) != null) {
                                $find("<%= rcbAgeType.ClientID %>").findItemByText(AgeTypId).select();
                            }

                            $find("<%= rtbDescription.ClientID %>").set_value(Description);
                            $find("<%= rtbPortDesc.ClientID %>").set_value(portal_description);
                            $find("<%= rtbExtDesc.ClientID %>").set_value(external_pln_num);
                            $find("<%= rtbPolNum.ClientID %>").set_value(policy_number);
                            $find("<%= rtbCerpassGrpNum.ClientID %>").set_value(cerpass_grp_num);
                            document.getElementById("<%= chKeyIDCard.ClientID %>").checked = id_card_flag;
                            document.getElementById("<%= chkAcaRep.ClientID %>").checked = aca_reporting_flag;
                            document.getElementById("<%= chkSalReq.ClientID %>").checked = salary_required_flag;
                            document.getElementById("<%= chkBill.ClientID %>").checked = non_billable_flag;
                            document.getElementById("<%= chkPortEn.ClientID %>").checked = portal_enroll_flag;
                            document.getElementById("<%= chkGrandFather.ClientID %>").checked = grand_fathered_plan_flag;
                            document.getElementById("<%= chkHdhp.ClientID %>").checked = hdhp_flag;
                            document.getElementById("<%= hfPlanStatus.ClientID %>").value = status;

                            document.getElementById("<%= hfPlanMode.ClientID %>").value = "UPDATE";
                            $find("<%= rwPlans.ClientID %>").set_title("Edit Plan: " + PlnTypCode);
                            PlanMode = "UPDATE";
                            var selectedItemIndex = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex();
                            if (selectedItemIndex != editedIndex) {
                                $find("<%= rgPlans.ClientID %>").get_masterTableView().clearSelectedItems();
                            document.getElementById("<%= hfMode.ClientID %>").value = "EDIT"
                            $find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems()[editedIndex].set_selected(true);
                            }
                            else {
                                showPlanWindow();
                            }
                        }
                    }
                    else if (args.get_commandName() == "Delete") {
                        if (ErrorMessage != "") {
                            alert(ErrorMessage);
                            return false;
                        }
                        else {
                            PlnTypCode = $find("rgPlans").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["pln_typ_code"];

                            if (confirm("Are you sure you want to delete the Plan - " + PlnTypCode + "?") == true) {
                                var PlnID = $find("rgPlans").get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pln_id");
                                PlanMode = "DELETE";
                                PageMethods.ManagePlan(PlnID, "", "", "", "", "", "", "", "","", "", "", "", "", "", "", "", "", "", "", "", PlanMode, "", "", ManagePlanSuccess, ManagePlanFailure);
                            }
                        }
                    }
                    else if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if (ErrorMessage != "") {
                            alert(ErrorMessage);
                            return false;
                        }
                        else {
                            if ($find("<%= rgGroups.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            BindPlanGrid(document.getElementById("<%= hfSelGrpId.ClientID %>").value);
                            }
                            else {
                                BindEmptyPlanGrid();
                            }
                        }

                    }
                }

                function GetPlanSuccess(result) {
                    var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                    if (result[0].ErrMsg == "SUCCESS") {

                        // While delete or insert the record from first index, child record not bind properly
                        //                    if ((PlanMode == "DELETE")) {
                        //                        if ($find("rgPlans").get_masterTableView().get_currentPageIndex() == 0) {
                        //                            selectFirstItemPlans = "Y";
                        //                        }
                        //                    }

                        rgPlans.set_virtualItemCount(result[0].RowCount);
                        rgPlans.set_dataSource(result);
                        rgPlans.dataBind();
                        if (selectFirstItemPlans == "Y" && document.getElementById("<%= hfPlnIdToSelAttachment.ClientID %>").value == "")
                            rgPlans.selectItem(rgPlans.get_dataItems()[0].get_element());
                        else {
                            if (document.getElementById("<%= hfPlnId.ClientID %>").value != "") {
                                rgPlans.selectItem(rgPlans.get_dataItems()[0].get_element());
                                document.getElementById("<%= hfPlnId.ClientID %>").value = "";
                            }
                            selectFirstItemPlans = "Y";
                        }
                        GridCreated($find("<%= rgPlans.ClientID %>"), '');
                    }
                    else if (result[0].ErrMsg == "NORECORD") {
                        BindEmptyPlanGrid();
                        if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNNETWRK") {
                            BindEmptyPlnNetworkGrid();
                            if (lnkNetFilter == "Y") {
                                $telerik.findElement($find("<%= rgPlanNetworks.ClientID %>").get_element(), "lnkPlnNetFilter").click();
                        }
                        rgPlanNetworks_OnGridCreated($find("<%= rgPlanNetworks.ClientID %>"), '');
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCVG") {
                        BindEmptyPlnCoverageGrid()
                        if (lnkCvgFilter == "Y") {
                            $telerik.findElement($find("<%= rgPlanCoverages.ClientID %>").get_element(), "lnkPlnCvgFilter").click();
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCAR") {
                        BindEmptyPlnCarrierGrid();
                        if (lnkCarFilter == "Y") {
                            $telerik.findElement($find("<%= rgPlanCarriers.ClientID %>").get_element(), "lnkPlanCarShowFltr").click();
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNACACVG") {
                        BindEmptyACACvgGrid();
                        if (lnkACAFilter == "Y") {
                            $telerik.findElement($find("<%= rgACACoverages.ClientID %>").get_element(), "lnkPlanACAShowFltr").click();
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCONTACT") {
                        BindEmptyContactGrid();
                        BindEmptyContactInfoGrid();
                        if (lnkConFilter == "Y") {
                            $telerik.findElement($find("<%= rgContacts.ClientID %>").get_element(), "lnkContactLnkFilter").click();
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNALTKEYS") {
                        BindrgAltKeysEmptyGrid();
                        if (lnkAltFilter == "Y") {
                            $telerik.findElement($find("<%= rgAltKeys.ClientID %>").get_element(), "lnkAltKeyFilter").click();
                            }
                        }
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                    }
                    else {
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result[0].ErrMsg);
                    }
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    PlanMode = "";
                }

                function GetGroupFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                }


                function rgGroups_OnRowDataBound(sender, args) {
                    var rcbGroup = args.get_item().findElement("rcbGroup");
                    if (rcbGroup != null) {
                        $find(args.get_item().findElement("rcbGroup").id).set_text(args.get_dataItem()["GrpNum"]);
                        $find(args.get_item().findElement("rcbGroup").id).set_value(args.get_dataItem()["GrpID"]);
                    }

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

                function onkeypress(e) {
                    var charInp = window.event.keyCode;
                    if (charInp == 13) {
                        return false;
                    }
                }

                function lnkPlanShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find('<%=rgPlans.ClientID %>').get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        lnkPlanFilter = "N"
                        $telerik.findElement($find("<%= rgPlans.ClientID %>").get_element(), "lnkPlanClrFilter").style.display = '';
                    }
                    else {
                        $find('<%=rgPlans.ClientID %>').get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        lnkPlanFilter = "N"
                        $telerik.findElement($find("<%= rgPlans.ClientID %>").get_element(), "lnkPlanClrFilter").style.display = "none";
                        ClearPlansFilter();
                    }
                    return false;
                }

                function lnkPlanClrFilter_OnClientClick(sender, args) {
                    ClearPlansFilter();
                    return false;
                }

                function ClearPlansFilter() {
                    var rgPlans = $find("<%= rgPlans.ClientID %>");
                    var filterRow = $telerik.$(rgPlans.get_element()).find(".rgFilterRow");
                    var PlanNum = $telerik.findElement(filterRow[0], "pln_num");
                    var pln_typ_code = $telerik.findElement(filterRow[0], "pln_typ_code");
                    var PlanFund = $telerik.findElement(filterRow[0], "PlanFund");
                    var RateSche = $telerik.findElement(filterRow[0], "RateSche");
                    var effective_date = $telerik.findElement(filterRow[0], "effective_date");
                    var termination_date = $telerik.findElement(filterRow[0], "termination_date");
                    var GranFatherFlag = $telerik.findControl(filterRow[0], "rcbGrandFatherFlg");
                    var IDCardFlg = $telerik.findControl(filterRow[0], "rcbIDCardFlg");
                    var SalReqFlg = $telerik.findControl(filterRow[0], "rcbSalReqFlg");
                    var PlanDesc = $telerik.findElement(filterRow[0], "description");
                    var SecondaryIns = $telerik.findControl(filterRow[0], "rcbSecondaryIns");
                    var age_determination_type = $telerik.findControl(filterRow[0], "rcbAgeDeterType");
                    var BillableFlag = $telerik.findControl(filterRow[0], "rcbBillFlg");
                    var PortEnFlg = $telerik.findControl(filterRow[0], "rcbPortEnFlg");
                    var policy_number = $telerik.findElement(filterRow[0], "policy_number");
                    var portal_description = $telerik.findElement(filterRow[0], "portal_description");
                    var external_pln_num = $telerik.findElement(filterRow[0], "external_pln_num");
                    var HdhpFlg = $telerik.findControl(filterRow[0], "rcbHdhpFlg");

                    rgPlans.get_masterTableView().get_filterExpressions().clear();

                    if (PlanNum.value != "" || pln_typ_code.value != "" || PlanFund.value != "" || RateSche.value != "" || effective_date.value != "" || termination_date.value != "" || GranFatherFlag.get_value() != "All" ||
                        IDCardFlg.get_value() != "All" || SalReqFlg.get_value() != "All" || PlanDesc.value != "" || SecondaryIns.get_value() != "All" || age_determination_type.get_value() != "All" || BillableFlag.get_value() != "All" || PortEnFlg.get_value() != "All" ||
                        policy_number.value != "" || portal_description.value != "" || external_pln_num.value != "" || HdhpFlg.get_value() != "All") {
                        BindPlanGrid(document.getElementById("<%= hfSelGrpId.ClientID %>").value);
                    }

                    PlanNum.value = "";
                    pln_typ_code.value = "";
                    PlanFund.value = "";
                    RateSche.value = "";
                    effective_date.value = "";
                    termination_date.value = "";
                    if (GranFatherFlag.get_value() != "All")
                        GranFatherFlag.findItemByText("All").select();

                    if (IDCardFlg.get_value() != "All")
                        IDCardFlg.findItemByText("All").select();

                    if (SalReqFlg.get_value() != "All")
                        SalReqFlg.findItemByText("All").select();

                    PlanDesc.value = "";

                    if (SecondaryIns.get_value() != "All")
                        SecondaryIns.findItemByText("All").select();

                    if (age_determination_type.get_value() != "All")
                        age_determination_type.findItemByText("All").select();

                    if (BillableFlag.get_value() != "All")
                        BillableFlag.findItemByText("All").select();

                    policy_number.value = "";
                    portal_description.value = "";
                    external_pln_num.value = "";

                    if (PortEnFlg.get_value() != "All")
                        PortEnFlg.findItemByText("All").select();

                    if (HdhpFlg.get_value() != "All")
                        HdhpFlg.findItemByText("All").select();

                    return false;
                }

                function imgPlnRefresh_OnClientClick(sender) {
                    if (document.getElementById("<%= hfSelGrpId.ClientID %>").value == "") {
                        BindEmptyPlanGrid()
                    } else {
                        BindPlanGrid(document.getElementById("<%= hfSelGrpId.ClientID %>").value);
                    }
                    return false;
                }

                function imgAddPlan_onClientClick(sender) {
                    var ErrorMessage = '';
                    if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNNETWRK") {
                        var rgPlanNetworks = $find("<%= rgPlanNetworks.ClientID %>").get_masterTableView();
                        var NetworkGridHasChanges = $find("<%= rgPlanNetworks.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanNetworks.ClientID %>").get_masterTableView());
                        if (NetworkGridHasChanges == true) {
                            ErrorMessage = "Please save or cancel Network Changes";
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCVG") {
                        var rgPlanCoverages = $find("<%= rgPlanCoverages.ClientID %>").get_masterTableView();
                        var CvgGridHasChanges = $find("<%= rgPlanCoverages.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanCoverages.ClientID %>").get_masterTableView());
                        if (CvgGridHasChanges == true) {
                            ErrorMessage = "Please save or cancel Coverage Changes";
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNALTKEYS") {
                        var rgAltKeys = $find("<%= rgAltKeys.ClientID %>").get_masterTableView();
                        var AltKeyGridHasChanges = $find("<%= rgAltKeys.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAltKeys.ClientID %>").get_masterTableView());
                        if (AltKeyGridHasChanges == true) {
                            ErrorMessage = "Please save or cancel Alt Keys Changes";
                        }
                    }
                    if (ErrorMessage != "") {
                        alert(ErrorMessage);
                        return false;
                    }
                    else {                        
                        $find("<%= rcbPlnTypCode.ClientID %>").get_element().style.display = "";
                        $find("<%= rcbScheduleType.ClientID %>").get_element().style.display = "";
                        $find("<%= rdpEffDate.ClientID %>").set_visible(true);
                        $find("<%= rdpTermDate.ClientID %>").set_visible(true);

                        ValidatorEnable(document.getElementById("<%= rfvPlanTypCode.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvSchTyp.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvEffDate.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvTermDate.ClientID %>"), true);

                        document.getElementById("<%= lblManPlanTypCode.ClientID %>").style.display = '';
                        document.getElementById("<%= lblManRateType.ClientID %>").style.display = '';
                        document.getElementById("<%= lblManEffDate.ClientID %>").style.display = '';
                        document.getElementById("<%= lblManTermDate.ClientID %>").style.display = '';

                        document.getElementById("<%= lblEditPlanTypes.ClientID %>").style.display = 'none';
                        document.getElementById("<%= lblEditScheduleType.ClientID %>").style.display = 'none';
                        document.getElementById("<%= lblEditEffDate.ClientID %>").style.display = 'none';
                        document.getElementById("<%= lblEditTermDate.ClientID %>").style.display = 'none';

                        $find("<%= rcbPlnTypCode.ClientID %>").clearSelection();
                        $find("<%= rcbPlnFunTypes.ClientID %>").clearSelection();
                        $find("<%= rcbAgeType.ClientID %>").clearSelection();
                        $find("<%= rcbScheduleType.ClientID %>").findItemByValue("STANDARD").select()
                        $find("<%= rcbAgeType.ClientID %>").findItemByText("Rate based on Insured DOB").select()
                        $find("<%= rtbEditPlanNum.ClientID %>").set_value("");
                        $find("<%= rdpEffDate.ClientID %>").set_selectedDate("");
                        $find("<%= rdpTermDate.ClientID %>").set_selectedDate();
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                        $telerik.findElement(document, "cbSecIns").disabled = false;
                        document.getElementById("<%= cbSecIns.ClientID %>").checked = false;
                        document.getElementById("<%= chKeyIDCard.ClientID %>").checked = false;
                        document.getElementById("<%= chkSalReq.ClientID %>").checked = false;
                        document.getElementById("<%= chkBill.ClientID %>").checked = false;
                        $find("<%= rtbPolNum.ClientID %>").set_value("");
                        $find("<%= rtbPortDesc.ClientID %>").set_value("");
                        $find("<%= rtbExtDesc.ClientID %>").set_value("");
                        $find("<%= rtbCerpassGrpNum.ClientID %>").set_value("");
                        document.getElementById("<%= chkPortEn.ClientID %>").checked = true;
                        document.getElementById("<%= chkGrandFather.ClientID %>").checked = false;
                        document.getElementById("<%= chkHdhp.ClientID %>").checked = false;
                        document.getElementById("<%= chkAcaRep.ClientID %>").checked = false;
                        var GroupNum = $find("<%= rgGroups.ClientID %>").get_masterTableView().get_dataItems(0)[0].getDataKeyValue("GrpNum");
                        document.getElementById("<%= hfPlanMode.ClientID %>").value = "INSERT";
                        PlanMode = "INSERT";
                        $find("<%= rwPlans.ClientID %>").set_title("Add Plan- " + GroupNum);
                        $find("<%= rwPlans.ClientID %>").show();
                    }
                    return false;
                }


                function rgPlans_OnRowDataBound(sender, args) {
                    var lblPlanTypes = args.get_item().findElement("lblPlanTypes");
                    var lnkFlex = args.get_item().findElement("lnkFlex");

                    if (args.get_dataItem()["pln_typ_code"] != "FLEX") {
                        if (lblPlanTypes != null) {
                            lblPlanTypes.innerHTML = args.get_dataItem()["pln_typ_code"];
                            lblPlanTypes.style.display = '';
                            lnkFlex.style.display = 'none';
                        }
                    }
                    else if (args.get_dataItem()["pln_typ_code"] == "FLEX") {
                        if (lnkFlex != null) {
                            lnkFlex.innerHTML = args.get_dataItem()["pln_typ_code"];
                            lnkFlex.setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                            lnkFlex.style.display = '';
                            lblPlanTypes.style.display = 'none';
                        }
                    }

                    var secondary_insurance_flag = args.get_dataItem()["secondary_insurance_flag"]
                    var cbSecondary = args.get_item().findElement("cbSecondary");
                    if (cbSecondary != null) {
                        if(secondary_insurance_flag == "Y") {
                            cbSecondary.checked = true;
                        }
                        else {
                            cbSecondary.checked = false;
                        }
                    }
                    if (document.getElementById("<%= hfPlnId.ClientID %>").value == args.get_item().get_dataItem().pln_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                        document.getElementById("<%= hfPlnId.ClientID %>").value = "";
                    }
                    if (document.getElementById("<%= hfPlnIdToSelAttachment.ClientID %>").value == args.get_item().get_dataItem().pln_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }

                    lnkFlex.setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                    args.get_item().findElement("imgPlanAttachment").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                    var lnkFrontImage = args.get_item().findElement("lnkFrontImage");
                    var lnkBackImage = args.get_item().findElement("lnkBackImage");
                    if (args.get_item().get_dataItem().id_card_front[0] != "") {
                        if (args.get_item().get_dataItem().id_card_front.length > 0) {
                            if (lnkFrontImage != null) {
                                lnkFrontImage.style.display = "";
                            }
                        }
                    }
                    else {
                        lnkFrontImage.style.display = "none";
                    }
                    if (args.get_item().get_dataItem().id_card_back[0] != "") {
                        if (args.get_item().get_dataItem().id_card_back.length > 0) {
                            if (lnkBackImage != null) {
                                lnkBackImage.style.display = "";
                            }
                        }
                    }
                    else {
                        lnkBackImage.style.display = "none";
                    }

                }

                function rgPlans_OnRowSelected(sender, args) {
                    if (AllowPlanRowSelect == "Y") {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblPlan.ClientID %>"
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        }
                        if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNNETWRK") {
                            BindNetworkGrid();
                            if (lnkNetFilter == "Y") {
                                $telerik.findElement($find("<%= rgPlanNetworks.ClientID %>").get_element(), "lnkPlnNetFilter").click();
                            }
                        }
                        else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCVG") {
                            BindCoverageGrid();
                            if (lnkCvgFilter == "Y") {
                                $telerik.findElement($find("<%= rgPlanCoverages.ClientID %>").get_element(), "lnkPlnCvgFilter").click();
                            }
                        }
                        else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCAR") {
                            BindCarrierGrid();
                            if (lnkCarFilter == "Y") {
                                $telerik.findElement($find("<%= rgPlanCarriers.ClientID %>").get_element(), "lnkPlanCarShowFltr").click();
                            }
                        }
                        else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNACACVG") {
                            BindACACoverageGrid();
                            if (lnkACAFilter == "Y") {
                                $telerik.findElement($find("<%= rgACACoverages.ClientID %>").get_element(), "lnkPlanACAShowFltr").click();
                            }
                        }
                        else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCONTACT") {
                            BindContactGrid();
                            if (lnkConFilter == "Y") {
                                $telerik.findElement($find("<%= rgContacts.ClientID %>").get_element(), "lnkContactLnkFilter").click();
                            }
                        }
                        else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNALTKEYS") {
                            BindrgAltKeys();
                            if (lnkAltFilter == "Y") {
                                $telerik.findElement($find("<%= rgAltKeys.ClientID %>").get_element(), "lnkAltKeyFilter").click();
                            }
                        }
                    }
                }

                function GetNetworkListSuccess(result) {
                    var rgPlanNetworks = $find("<%= rgPlanNetworks.ClientID %>").get_masterTableView();
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgPlanNetworks.set_virtualItemCount(result[0].RowCount);
                        rgPlanNetworks.set_dataSource(result);
                        rgPlanNetworks.dataBind();
                        rgPlanNetworks.selectItem(rgPlanNetworks.get_dataItems()[0].get_element());

                    }
                    else if (result[0].ErrMsg == "NORECORD") {
                        BindEmptyPlnNetworkGrid()
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                    rgPlanNetworks_OnGridCreated($find("<%= rgPlanNetworks.ClientID %>"), '');
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";

                    if (document.getElementById("<%= hfMode.ClientID %>").value == "EDIT") {
                        showPlanWindow();
                    }
                }

                function GetNetworkListFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                }

                function GetCoverageListSuccess(result) {
                    var rgPlanCoverages = $find("<%= rgPlanCoverages.ClientID %>").get_masterTableView();
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgPlanCoverages.set_virtualItemCount(result[0].RowCount);
                        rgPlanCoverages.set_dataSource(result);
                        rgPlanCoverages.dataBind();
                        rgPlanCoverages.selectItem(rgPlanCoverages.get_dataItems()[0].get_element());
                    }
                    else if (result[0].ErrMsg == "NORECORD") {
                        BindEmptyPlnCoverageGrid();
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                    GridCreated($find("<%= rgPlanCoverages.ClientID %>"), '');
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    if (document.getElementById("<%= hfMode.ClientID %>").value == "EDIT") {
                        showPlanWindow();
                    }
                }


                function GetCoverageListFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                }

                function rbCancel_OnClientClicked(sender, args) {
                    PlanMode = "";
                    $find("<%= rwPlans.ClientID %>").close();
                    return false;
                }

                var PlanMode = "";

                // Modified by Balkis on 27-July-2016
                // 1. Make insert and update using the same page method.
                // 2. Remove term date validation.
                function rbSave_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgPlan")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        var GrpID = document.getElementById("<%= hfSelGrpId.ClientID %>").value;
                        var PlanId, PlnTypeID, PlnNum, FundTypID, RateType, EffDate, TermDate, Descp,Secondary, IDCdFlg, SalReqFlg, AgeDet, BillFlg, PolNum, PortDes, ExtPlnNum, PortEnrFlg, GndFtherdFlg, HDHPFlg, status, AcaRepFlg, CerpassGrpNum;
                        if (PlanMode == "INSERT") {
                            PlanId = "";
                            PlnTypeID = $find("<%= rcbPlnTypCode.ClientID %>").get_value();
                            PlnNum = $find("<%= rtbEditPlanNum.ClientID %>").get_value().trim();
                            FundTypID = $find("<%= rcbPlnFunTypes.ClientID %>").get_value();
                            RateType = $find("<%= rcbScheduleType.ClientID %>").get_value();
                            EffDate = $find("<%= rdpEffDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                            TermDate = $find("<%= rdpTermDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                            Descp = $find("<%= rtbDescription.ClientID %>").get_value().trim();
                            Secondary = document.getElementById("<%= cbSecIns.ClientID %>").checked == true ? "Y" : "N";
                            IDCdFlg = document.getElementById("<%= chKeyIDCard.ClientID %>").checked;
                            SalReqFlg = document.getElementById("<%= chkSalReq.ClientID %>").checked;
                            AgeDet = $find("<%= rcbAgeType.ClientID %>").get_value();
                            BillFlg = document.getElementById("<%= chkBill.ClientID %>").checked;
                            PolNum = $find("<%= rtbPolNum.ClientID %>").get_value().trim();
                            PortDes = $find("<%= rtbPortDesc.ClientID %>").get_value().trim();
                            ExtPlnNum = $find("<%= rtbExtDesc.ClientID %>").get_value().trim();
                            PortEnrFlg = document.getElementById("<%= chkPortEn.ClientID %>").checked;
                            GndFtherdFlg = document.getElementById("<%= chkGrandFather.ClientID %>").checked;
                            HDHPFlg = document.getElementById("<%= chkHdhp.ClientID %>").checked;
                            CerpassGrpNum = $find("<%= rtbCerpassGrpNum.ClientID %>").get_value().trim();
                            AcaRepFlg = document.getElementById("<%= chkAcaRep.ClientID %>").checked;
                            status = "NEW";

                        }
                        else if (PlanMode == "UPDATE") {
                            PlanId = $find("rgPlans").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_id");
                            PlnTypeID = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_typ_id");
                            PlnNum = $find("<%= rtbEditPlanNum.ClientID %>").get_value().trim();
                            FundTypID = $find("<%= rcbPlnFunTypes.ClientID %>").get_value();
                            RateType = document.getElementById("<%= lblEditScheduleType.ClientID %>").innerHTML;
                            EffDate = new Date(document.getElementById("<%= lblEditEffDate.ClientID %>").innerHTML).format("dd-MMM-yyyy");
                            TermDate = new Date(document.getElementById("<%= lblEditTermDate.ClientID %>").innerHTML).format("dd-MMM-yyyy");
                            Descp = $find("<%= rtbDescription.ClientID %>").get_value().trim();
                            Secondary = document.getElementById("<%= cbSecIns.ClientID %>").checked == true ? "Y" : "N";
                            IDCdFlg = document.getElementById("<%= chKeyIDCard.ClientID %>").checked;
                            SalReqFlg = document.getElementById("<%= chkSalReq.ClientID %>").checked;
                            AgeDet = $find("<%= rcbAgeType.ClientID %>").get_value();
                            BillFlg = document.getElementById("<%= chkBill.ClientID %>").checked;
                            PolNum = $find("<%= rtbPolNum.ClientID %>").get_value().trim();
                            PortDes = $find("<%= rtbPortDesc.ClientID %>").get_value().trim();
                            ExtPlnNum = $find("<%= rtbExtDesc.ClientID %>").get_value().trim();
                            PortEnrFlg = document.getElementById("<%= chkPortEn.ClientID %>").checked;
                            GndFtherdFlg = document.getElementById("<%= chkGrandFather.ClientID %>").checked;
                            HDHPFlg = document.getElementById("<%= chkHdhp.ClientID %>").checked;
                            CerpassGrpNum = $find("<%= rtbCerpassGrpNum.ClientID %>").get_value().trim();
                            status = document.getElementById("<%= hfPlanStatus.ClientID %>").value;
                            AcaRepFlg = document.getElementById("<%= chkAcaRep.ClientID %>").checked;
                        }

                        // To calculate whether a plan spans more than a year
                        PageMethods.CalculatePeriod(TermDate, EffDate,
                            function CalculatePeriodSuccess(result) {
                                if (result.split("|")[0] == "SUCCESS") {
                                    if (result.split("|")[1] > 12) {
                                        alert("Warning! You have created a plan that spans more than a year");
                                    }
                                    PageMethods.ManagePlan(PlanId, GrpID, PlnTypeID, PlnNum, FundTypID, RateType, EffDate, TermDate, Descp,Secondary, IDCdFlg, SalReqFlg, AgeDet, BillFlg, PolNum, PortDes, ExtPlnNum, PortEnrFlg, GndFtherdFlg, HDHPFlg, status, PlanMode, AcaRepFlg, CerpassGrpNum, ManagePlanSuccess, ManagePlanFailure);
                                }
                                else {
                                    alert(result.split("|")[1]);
                                    return false;
                                }
                            },
                            function CalculatePeriodFailure(result) {
                                alert(result.get_message());
                            });
                    }
                    return false;
                }

                function CalculatePeriodFailure(result) {
                    alert(result.get_message());
                }

                function ManagePlanSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfPlnId.ClientID %>").value = result.split("|")[1];
                        $find("<%= rwPlans.ClientID %>").close();
                        selectFirstItemPlans = "N"; // While insert or update make that inserted or updated record as selected
                        BindPlanGrid(document.getElementById("<%= hfSelGrpId.ClientID %>").value);
                    }
                    else {
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result.split("|")[1]);
                    }
                }

                function ManagePlanFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                }

                function showPlanWindow() {
                    $find("<%= rwPlans.ClientID %>").show();
                    document.getElementById("<%= hfMode.ClientID %>").value = "";
                }

                //While change the plan type code, check or uncheck ID card flag if the plan type id is in txn_plan_types table
                function rcbPlnTypCode_OnClientSelectedIndexChanged(sender, args) {
                    PageMethods.PlnTypValidation(sender.get_value(),
                        function PlnTypValidationSuccess(result) {
                            if (result.split("|")[0] == "SUCCESS") {
                                if (result.split("|")[1] == "CONFIRM") {
                                    radconfirm("Do you want to turn on ID Card Flag?",
                                        function IDCallBackFn(arg) {
                                            if (arg)
                                                document.getElementById(sender.get_id().replace("rcbPlnTypCode", "chKeyIDCard")).checked = true;
                                            else
                                                document.getElementById(sender.get_id().replace("rcbPlnTypCode", "chKeyIDCard")).checked = false;
                                        }, 300, 70, null, 'Warning!');
                                } else if (result.split("|")[1] == "CLEARIDCHK") {
                                    document.getElementById(sender.get_id().replace("rcbPlnTypCode", "chKeyIDCard")).checked = false;
                                }
                            } else {
                                alert(result.split("|")[1]);
                            }
                        },
                        function PlnTypValidationFailure(result) {
                            alert(result.get_message());
                        });
                    if (sender.get_text() == "MEDVIV") {
                        $telerik.findElement(document, "cbSecIns").checked = false;
                        $telerik.findElement(document, "cbSecIns").disabled = true;
                    }
                    else {
                        $telerik.findElement(document, "cbSecIns").disabled = false;
                    }
                }

                //Validation while changing ID check box
                function chKeyIDCard_onclick(sender) {
                    if (IDCardFlag == "Y") {
                        IDCardFlag = "N";
                        var plnTypID;
                        var rcbPlnTypCode = $find(sender.id.replace("chKeyIDCard", "rcbPlnTypCode"));

                        if (document.getElementById("<%= lblEditPlanTypes.ClientID %>").style.display == "")  // while update
                            plnTypID = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pln_typ_id");
                        else if (rcbPlnTypCode.get_element().style.display == "") // while insert
                            plnTypID = rcbPlnTypCode.get_value();

                        if (plnTypID != "") {
                            PageMethods.IDCardValidation(plnTypID, sender.checked, function IDCardValidationSuccess(result) {
                                IDCardFlag = "Y";
                                if (result.split("|")[0] == "SUCCESS") {
                                    if (result.split("|")[1] == "ALERT") {
                                        sender.checked = false;
                                        alert("You can't set this flag for this Plan Type.");
                                    }
                                    if (result.split("|")[1] == "CONFIRM") {
                                        radconfirm("Warning!! Switch on or Switch off this flag will impact the Cards. <br/>Do you want to proceed?",
                                            function IDCardCallBackFn(arg) {
                                                if (!arg || arg == null) {
                                                    if (sender.checked)
                                                        sender.checked = false;
                                                    else
                                                        sender.checked = true;
                                                }
                                            }, 500, 80, null, 'Warning!');
                                    }
                                } else {
                                    alert(result.split("|")[1]);
                                }
                            }, function IDCardValidationFailure(result) {
                                IDCardFlag = "Y";
                                alert(result.get_message());
                            });
                        }
                        else {
                            //  alert("You cannot set this flag for Plan type");
                            IDCardFlag = "Y";
                            sender.checked = false;
                        }
                    }
                }


                function rcbComboBox_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                            sender.commitChanges();
                        }
                    }
                }

                var NetInsertFlag = "N";
                function NetworkInsert_Click(sender) {
                    var NetworkID = sender.id;
                    var NetWorkGrid = $find("<%= rgPlanNetworks.ClientID %>");
                    var rgPlans = $find("<%= rgPlans.ClientID %>");

                    if (rgPlans.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select a Plan or save if this is a new Plan");
                    }
                    else {
                        var lnkPlnNetFilter = $telerik.findElement($find("<%= rgPlanNetworks.ClientID %>").get_element(), "lnkPlnNetFilter");
                        if (lnkPlnNetFilter.innerHTML == "Hide Filter") {
                            alert("Please hide filter");
                            return false;
                        }
                        // NetCbClear = "N";
                        NetWorkGrid.get_batchEditingManager().addNewRecord(NetWorkGrid.get_masterTableView());
                        GridCreated($find("<%= rgPlanNetworks.ClientID %>"), '');
                    }
                    return false;
                }

                function ibNetwkSaveChanges_OnClientClick(sender) {
                    var NetworkId = '';
                    var NetWorkGrid = $find("<%= rgPlanNetworks.ClientID %>");

                    var PlnID = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_id");
                    var NetGridHasChanges = NetWorkGrid.get_batchEditingManager().hasChanges(NetWorkGrid.get_masterTableView());
                    if (NetGridHasChanges == true) {
                        currentUpdatedControl = "<%= tblNetworks.ClientID %>"
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        var masterTableView = NetWorkGrid.get_masterTableView();
                        var NetWorkGrid = $find("<%= rgPlanNetworks.ClientID %>");
                        var dataItemCount = masterTableView.get_dataItems().length;
                        for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                            var dataItem = masterTableView.get_dataItems()[itemIndex];
                            if (dataItem.get_itemIndexHierarchical() < 0) {
                                var PtyId, network_cell;
                                network_cell = dataItem.get_cell("PtyID");
                                PtyId = NetWorkGrid.get_batchEditingManager().getCellValue(network_cell);
                                if ((NetworkId != "")) {
                                    NetworkId += ",";
                                }
                                NetworkId += PtyId;
                            }
                        }
                        PageMethods.insert_plan_network(PlnID, NetworkId, "", "INSERT", NetworkSaveSuccess, NetworkSaveFailure);
                    }
                    else {
                        alert("No changes to save");
                    }
                    return false;
                }

                function NetworkSaveSuccess(result) {
                    if (result == "SUCCESS") {
                        BindNetworkGrid();
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                    }
                    else if (result.split("|")[0].toString() == "ERROR") {
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result.split("|")[1].toString());
                    }
                }

                function NetworkSaveFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());

                }

                function DeletePlanNetwork(sender) {
                    var rgPlanNetworks = $find("<%= rgPlanNetworks.ClientID %>");
                    var pln_net_id = sender.getAttribute("PlnNetID");
                    var Networks = sender.getAttribute("Networks");
                    if (confirm("Are you sure you want to delete the Network - " + Networks + "?")) {
                        if (rgPlanNetworks.get_batchEditingManager().hasChanges(rgPlanNetworks.get_masterTableView()) == false) {
                            PageMethods.insert_plan_network("", "", pln_net_id, "DELETE", NetworkSaveSuccess, NetworkSaveFailure);
                            currentUpdatedControl = "<%= tblNetworks.ClientID %>";
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function ibNetwkCancelChanges_OnClientClick(sender) {
                    var NetWorkGrid = $find("<%= rgPlanNetworks.ClientID %>");
                    var NetGridHasChanges = NetWorkGrid.get_batchEditingManager().hasChanges(NetWorkGrid.get_masterTableView());
                    if (NetGridHasChanges == true) {
                        if (confirm("There are unsaved changes. Are you sure you want to continue?") == false)
                            return false;
                    }
                    BindNetworkGrid();
                    return false;
                }

                function lnkPlnNetFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        var NetGridHasChanges = $find('<%=rgPlanNetworks.ClientID %>').get_batchEditingManager().hasChanges($find('<%=rgPlanNetworks.ClientID %>').get_masterTableView());
                        if (NetGridHasChanges == true) {
                            alert("Please save or cancel the changes");
                        }
                        else {
                            lnkNetFilter = "N";
                            $find('<%=rgPlanNetworks.ClientID %>').get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgPlanNetworks.ClientID %>").get_element(), "lnkPlnNetClearFilter").style.display = "";
                        }
                        return false;
                    }
                    else {
                        $find('<%=rgPlanNetworks.ClientID %>').get_masterTableView().hideFilterItem();
                        lnkNetFilter = "N";
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPlanNetworks.ClientID %>").get_element(), "lnkPlnNetClearFilter").style.display = "none";
                        ClearNetworkFilter();
                    }
                    return false;
                }

                function lnkPlnNetClearFilter_OnClientClick(sender) {
                    ClearNetworkFilter();
                    return false;
                }

                function ClearNetworkFilter() {
                    var rgPlanNetworks = $find("<%= rgPlanNetworks.ClientID %>");
                    var filterRow = $telerik.$(rgPlanNetworks.get_element()).find(".rgFilterRow");
                    var pty_num = $telerik.findElement(filterRow[0], "Networks");

                    rgPlanNetworks.get_masterTableView().get_filterExpressions().clear();

                    if (pty_num.value != "") {
                        BindNetworkGrid();
                    }
                    pty_num.value = "";

                    return false;
                }


                function RebindGridButton_onClientClick(sender) {
                    var NetGridHasChanges = $find('<%=rgPlanNetworks.ClientID %>').get_batchEditingManager().hasChanges($find('<%=rgPlanNetworks.ClientID %>').get_masterTableView());
                    if (NetGridHasChanges == true) {
                        alert("Please save or cancel the changes");
                    } else {
                        var rgPlans = $find("<%= rgPlans.ClientID %>");
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblNetworks.ClientID %>"
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        }
                        if (rgPlans.get_masterTableView().get_dataItems().length == 0) {
                            BindEmptyPlnNetworkGrid();
                        } else {
                            BindNetworkGrid()
                        }
                    }
                    return false;
                }


                //var NetCbClear = "Y";

                function rgPlanNetworks_OnBatchEditOpened(sender, args) {
                    if (args.get_columnUniqueName() == "Networks") {
                        //                    var NetCell = args.get_cell();
                        //                    var PlnEnrTrm = $telerik.findControl(NetCell, "rcbNetworks")
                        //                    if (PlnEnrTrm != null) {
                        //                        if (NetCbClear == "N") {
                        //                            PlnEnrTrm.clearSelection();
                        //                            NetCbClear = "Y";
                        //                        }
                        //                    }
                        rgPlanNetworks_OnGridCreated($find("<%= rgPlanNetworks.ClientID %>"), '');
                    }
                }

                function rgPlanNetworks_OnRowDataBound(sender, args) {
                    if (args.get_item().findElement("PlanNetDelete") != null) {
                        args.get_item().findElement("PlanNetDelete").setAttribute("PlnNetID", args.get_dataItem()["PlnNetID"]);
                        args.get_item().findElement("PlanNetDelete").setAttribute("Networks", args.get_dataItem()["Networks"]);
                        args.get_item().findElement("PlanNetDelete").setAttribute("onclick", "javascript:return DeletePlanNetwork(this);");
                    }
                }

                function rcbNetworks_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById(sender.get_id().replace("Networks_Insert_rcbNetworks", "PtyID_hfPtyID")).value = "";
                    }
                    else {
                        document.getElementById(sender.get_id().replace("Networks_Insert_rcbNetworks", "PtyID_hfPtyID")).value = sender.get_value();
                    }
                }

                function rgPlanNetworks_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var PlanNetworkChanges = sender.get_batchEditingManager().hasChanges(sender.get_masterTableView());

                    if (args.get_commandName() == "Filter") {
                        if (PlanNetworkChanges == true) {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }

                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        currentUpdatedControl = "<%= tblNetworks.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        BindNetworkGrid();
                        return false;
                    }
                }

                function ClearBatchEditingChanges(sender) {
                    if (sender.get_id() == "rgAltKeys")
                        $find("<%= rlbAltKeyVal.ClientID %>").get_items().clear();

                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
                    sender.repaint();
                    return false;
                }

                function rgPlanNetworks_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (150 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = 150 + "px";
                    }
                    if (sender.get_masterTableView().get_dataItems().length > 0) {
                        sender.get_masterTableView().clearSelectedItems();
                        sender.get_masterTableView().get_dataItems()[0].set_selected(true);
                    }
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

                function rcbCoveragetype_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById(sender.get_id().replace("cvg_typ_code_Insert_rcbCoveragetype", "CvgTypID_hfCvgTypeID")).value = "";
                    }
                    else {
                        document.getElementById(sender.get_id().replace("cvg_typ_code_Insert_rcbCoveragetype", "CvgTypID_hfCvgTypeID")).value = sender.get_value();
                    }
                }

                //  var CvgCbClear = "Y";

                function rgPlanCoverages_OnBatchEditOpened(sender, args) {
                    if (args.get_columnUniqueName() === "cvg_typ_code") {
                        //                    var NetCell = args.get_cell();
                        //                    var PlnCvgValue = $telerik.findControl(NetCell, "rcbCoveragetype")

                        //                    if (PlnCvgValue != null) {
                        //                        if (CvgCbClear == "N") {
                        //                            PlnCvgValue.clearSelection();
                        //                            CvgCbClear = "Y"
                        //                        }
                        //                    }
                        GridCreated($find("<%= rgPlanCoverages.ClientID %>"), '');
                    }
                }

                function rgPlanCoverages_OnRowDataBound(sender, args) {
                    if (args.get_item().findElement("CoverageDelete") != null) {
                        args.get_item().findElement("CoverageDelete").setAttribute("PlnCvgID", args.get_dataItem()["PlnCvgID"]);
                        args.get_item().findElement("CoverageDelete").setAttribute("cvg_typ_code", args.get_dataItem()["cvg_typ_code"]);
                        args.get_item().findElement("CoverageDelete").setAttribute("onclick", "javascript:return DeletePlanCoverage(this);");
                    }
                }

                function CoverageInsert_Click(sender) {
                    var PlanCvgGrid = $find("<%= rgPlanCoverages.ClientID %>");
                    var rgPlans = $find("<%= rgPlans.ClientID %>");

                    if (rgPlans.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select a Plan or save if this is a new Plan");
                    }
                    else {
                        var lnkPlnCvgFilter = $telerik.findElement($find("<%= rgPlanCoverages.ClientID %>").get_element(), "lnkPlnCvgFilter");
                        if (lnkPlnCvgFilter.innerHTML == "Hide Filter") {
                            alert("Please hide filter");
                            return false;
                        }
                        //   CvgCbClear = "N";
                        PlanCvgGrid.get_batchEditingManager().addNewRecord(PlanCvgGrid.get_masterTableView());
                    }
                    return false;
                }

                function ibCvgSaveChanges_OnClientClick(sender) {
                    var CvgId = '';
                    var rgPlanCoverages = $find("<%= rgPlanCoverages.ClientID %>");
                    var PlnID = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pln_id");
                    var PlanCovGridHasChanges = rgPlanCoverages.get_batchEditingManager().hasChanges(rgPlanCoverages.get_masterTableView());
                    if (PlanCovGridHasChanges == true) {
                        currentUpdatedControl = "<%= tblCoverages.ClientID %>"
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        var masterTableView = rgPlanCoverages.get_masterTableView();
                        var dataItemCount = masterTableView.get_dataItems().length;
                        for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                            var dataItem = masterTableView.get_dataItems()[itemIndex];
                            if (dataItem.get_itemIndexHierarchical() < 0) {
                                var CvgTypId, CvgTyp_cell;
                                CvgTyp_cell = dataItem.get_cell("CvgTypID");
                                CvgTypId = rgPlanCoverages.get_batchEditingManager().getCellValue(CvgTyp_cell);
                                if ((CvgId != "")) {
                                    CvgId += ",";
                                }
                                CvgId += CvgTypId;
                            }
                        }
                        PageMethods.insert_plan_coverage(PlnID, CvgId, "", "INSERT", CoverageSaveSuccess, CoverageSaveFailure);
                    }
                    else {
                        alert("No changes to save");
                    }
                    return false;
                }

                function CoverageSaveSuccess(result) {
                    if (result == "SUCCESS") {
                        BindCoverageGrid();
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                    }
                    else if (result.split("|")[0].toString() == "ERROR") {
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result.split("|")[1].toString());
                    }
                }

                function CoverageSaveFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                }

                function DeletePlanCoverage(sender) {
                    var rgPlanCoverages = $find("<%= rgPlanCoverages.ClientID %>");
                    var pln_cvg_id = sender.getAttribute("PlnCvgID");
                    var cvg_typ_code = sender.getAttribute("cvg_typ_code");
                    if (confirm("Are you sure you want to delete the Coverage - " + cvg_typ_code + "?")) {
                        if (rgPlanCoverages.get_batchEditingManager().hasChanges(rgPlanCoverages.get_masterTableView()) == false) {
                            PageMethods.insert_plan_coverage("", "", pln_cvg_id, "DELETE", CoverageSaveSuccess, CoverageSaveFailure);
                            currentUpdatedControl = "<%= tblCoverages.ClientID %>";
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function ibCvgCancelChanges_OnClientClick(sender) {
                    var CoverageGrid = $find("<%= rgPlanCoverages.ClientID %>");
                    var CvgGridHasChanges = CoverageGrid.get_batchEditingManager().hasChanges(CoverageGrid.get_masterTableView());
                    if (CvgGridHasChanges == true) {
                        if (confirm("There are unsaved changes. Are you sure you want to continue?") == false)
                            return false;
                    }
                    BindCoverageGrid();
                    return false;
                }

                function lnkPlnCvgFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        var CvgGridHasChanges = $find('<%=rgPlanCoverages.ClientID %>').get_batchEditingManager().hasChanges($find('<%=rgPlanCoverages.ClientID %>').get_masterTableView());
                        if (CvgGridHasChanges == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else {
                            $find('<%=rgPlanCoverages.ClientID %>').get_masterTableView().showFilterItem();
                            lnkCvgFilter = "N";
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgPlanCoverages.ClientID %>").get_element(), "lnkPlnCvgClearFilter").style.display = "";
                            return false;
                        }
                    }
                    else {
                        $find('<%=rgPlanCoverages.ClientID %>').get_masterTableView().hideFilterItem();
                        lnkCvgFilter = "N";
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPlanCoverages.ClientID %>").get_element(), "lnkPlnCvgClearFilter").style.display = "none";
                        ClearCoverageFilter();
                    }
                    return false;
                }

                function lnkPlnCvgClearFilter_OnClientClick(sender) {
                    ClearCoverageFilter();
                    return false;

                }

                function ClearCoverageFilter() {
                    var rgPlanCoverages = $find("<%= rgPlanCoverages.ClientID %>");
                    var filterRow = $telerik.$(rgPlanCoverages.get_element()).find(".rgFilterRow");
                    var cvg_typ_code = $telerik.findElement(filterRow[0], "cvg_typ_code");

                    rgPlanCoverages.get_masterTableView().get_filterExpressions().clear();

                    if (cvg_typ_code.value != "") {
                        BindCoverageGrid();
                    }
                    cvg_typ_code.value = "";
                    return false;
                }


                function rgPlanCvgReBind_onClientClick(sender) {
                    var CvgGridHasChanges = $find('<%=rgPlanCoverages.ClientID %>').get_batchEditingManager().hasChanges($find('<%=rgPlanCoverages.ClientID %>').get_masterTableView());
                    if (CvgGridHasChanges == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    } else {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblCoverages.ClientID %>"
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        }

                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            BindEmptyPlnCoverageGrid();

                        } else {
                            BindCoverageGrid()
                        }
                    }
                    return false;
                }

                function rgPlanCoverages_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var PlanCoverageChanges = sender.get_batchEditingManager().hasChanges(sender.get_masterTableView());
                    if (args.get_commandName() == "Filter") {
                        if (PlanCoverageChanges == true) {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        currentUpdatedControl = "<%= tblCoverages.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        BindCoverageGrid();
                        return false;
                    }
                }

                function rgPlanCarriers_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var CarEditIndex = args.get_commandArgument();
                    if (args.get_commandName() == "Edit") {
                        $find("<%= rgPlanCarriers.ClientID %>").get_masterTableView().clearSelectedItems();
                        $find("<%= rgPlanCarriers.ClientID %>").get_masterTableView().get_dataItems()[CarEditIndex].set_selected(true);
                        var CarTypCode = $find("<%= rgPlanCarriers.ClientID %>").get_masterTableView().get_dataItems()[CarEditIndex].get_dataItem()["CarTypCode"];
                        var PtyNum = $find("<%= rgPlanCarriers.ClientID %>").get_masterTableView().get_dataItems()[CarEditIndex].get_dataItem()["PtyNum"];
                        var effective_date = $find("<%= rgPlanCarriers.ClientID %>").get_masterTableView().get_dataItems()[CarEditIndex].get_dataItem()["effective_date"];
                        var termination_date;

                        if ($find("<%= rgPlanCarriers.ClientID %>").get_masterTableView().get_dataItems()[CarEditIndex].get_dataItem()["termination_date"] != null) {
                            termination_date = $find("<%= rgPlanCarriers.ClientID %>").get_masterTableView().get_dataItems()[CarEditIndex].get_dataItem()["termination_date"];
                        }
                        else {
                            termination_date = null;
                        }

                        var EffDate = new Date(effective_date);
                        var TermDate;

                        if (termination_date == null) {
                            TermDate = null;
                        }
                        else {
                            TermDate = new Date(termination_date);
                        }

                        var rcbCarrierTypes = $find("<%= rcbCarrierTypes.ClientID %>");
                        var rcbPartyNum = $find("<%= rcbPartyNum.ClientID %>");


                        rcbPartyNum.get_element().style.display = 'none';
                        rcbCarrierTypes.get_element().style.display = 'none';
                        rcbCarrierTypes.set_text(CarTypCode);
                        rcbPartyNum.set_text(PtyNum);
                        //                    rcbCarrierTypes.set_visible(false);
                        //                    rcbPartyNum.set_visible(false);
                        rcbCarrierTypes.get_element().style.display = "none";
                        rcbPartyNum.get_element().style.display = "none";
                        document.getElementById("<%= lblManCarParty.ClientID %>").style.display = 'none';
                        document.getElementById("<%= lblManCarType.ClientID %>").style.display = 'none';
                        document.getElementById("<%= rfvCarTypes.ClientID %>").style.display = 'none';
                        document.getElementById("<%= rfvCarParty.ClientID %>").style.display = 'none';
                        var lblCarrierTypes = document.getElementById("<%= lblCarrierTypes.ClientID %>")
                        var lblPtyNum = document.getElementById("<%= lblPtyNum.ClientID %>")
                        lblCarrierTypes.innerHTML = CarTypCode;
                        lblCarrierTypes.style.display = '';
                        lblPtyNum.innerHTML = PtyNum;
                        lblPtyNum.style.display = '';
                        $find("<%= rdpCarEffDate.ClientID %>").set_selectedDate(EffDate);
                        $find("<%= rdpCarTermDate.ClientID %>").set_selectedDate(TermDate);
                        document.getElementById("<%= lblMode.ClientID %>").innerHTML = "UPDATE";
                        document.getElementById("<%= lblMode.ClientID %>").style.display = 'none';
                        $find("<%= rwPlanCarrier.ClientID %>").set_title("Edit Carrier: " + CarTypCode);
                        $find("<%= rwPlanCarrier.ClientID %>").show();

                    }
                    else if (args.get_commandName() == "Delete") {
                        var CarTypCode = $find("rgPlanCarriers").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["CarTypCode"];
                        if (confirm("Are you sure you want to delete the Carrier Type - " + CarTypCode + "?") == true) {
                            currentUpdatedControl = "<%= tblCarriers.ClientID %>";
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                            var PlnCarID = $find("rgPlanCarriers").get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PlnCarID");
                            PageMethods.insert_update_delete_plan_carriers("", "", "", PlnCarID, "", "", "DELETE", CarrierSaveSucccess, CarrierSaveFailure);
                        }
                    }
                    else if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        currentUpdatedControl = "<%= tblCarriers.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            BindCarrierGrid();
                        }
                        else {
                            BindEmptyPlnCarrierGrid();
                        }
                    }
                }

                function rgPlanCarriers_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfPlnCarSelectId.ClientID %>").value == args.get_item().get_dataItem().PlnCarID) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function AddCarrier_OnClientClick(sender) {
                    var rgPlans = $find("<%= rgPlans.ClientID %>");
                    var lblCarrierTypes = document.getElementById("<%= lblCarrierTypes.ClientID %>")
                    var lblPtyNum = document.getElementById("<%= lblPtyNum.ClientID %>")
                    var rcbCarrierTypes = $find("<%= rwPlanCarrier.ClientID %>" + "_C_rcbCarrierTypes");
                    var rcbPartyNum = $find("<%= rwPlanCarrier.ClientID %>" + "_C_rcbPartyNum");
                    rcbCarrierTypes.get_element().style.display = "";
                    rcbPartyNum.get_element().style.display = "";
                    document.getElementById("<%= lblCarrierTypes.ClientID %>").innerHTML = "";
                    document.getElementById("<%= lblCarrierTypes.ClientID %>").style.display = 'none';
                    document.getElementById("<%= lblPtyNum.ClientID %>").innerHTML = "";
                    document.getElementById("<%= lblPtyNum.ClientID %>").style.display = 'none';
                    document.getElementById("<%= lblManCarType.ClientID %>").style.display = '';
                    document.getElementById("<%= rfvCarTypes.ClientID %>").style.display = '';
                    document.getElementById("<%= rfvCarParty.ClientID %>").style.display = '';
                    document.getElementById("<%= lblManCarParty.ClientID %>").style.display = '';

                    //                rcbCarrierTypes.set_visible(true);
                    //                rcbPartyNum.set_visible(true);

                    if (rgPlans.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select a Plan or save if this is a new Plan");
                        return false;
                    }
                    else {
                        var effective_date = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems(0)[0].get_dataItem()["effective_date"];
                        var termination_date = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems(0)[0].get_dataItem()["termination_date"];

                        var EffDate = new Date(effective_date);
                        var TermDate = new Date(termination_date);
                        rcbCarrierTypes.clearSelection();
                        rcbPartyNum.clearSelection();

                        $find("<%= rdpCarEffDate.ClientID %>").set_selectedDate(EffDate);
                        $find("<%= rdpCarTermDate.ClientID %>").set_selectedDate(TermDate);
                        document.getElementById("<%= lblMode.ClientID %>").innerHTML = "INSERT";
                        document.getElementById("<%= lblMode.ClientID %>").style.display = 'none';
                        $find("<%= rwPlanCarrier.ClientID %>").set_title("Add Carrier: ");
                        $find("<%= rwPlanCarrier.ClientID %>").show();
                    }
                    return false;
                }

                function imgCarCancel_OnClientClick(sender) {
                    $find("<%= rwPlanCarrier.ClientID %>").close();
                    return false;
                }
                function imgCarSave_OnClientClick(sender) {
                    var PlnCarID;
                    var car_typ_id;
                    if (!Page_ClientValidate("vgCarriers")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        currentUpdatedControl = "<%= tblPlanCarriers.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        var PlanId = $find("rgPlans").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pln_id");
                        var car_typ_id = $find("<%= rcbCarrierTypes.ClientID %>").get_value();
                        var PtyId = $find("<%= rcbPartyNum.ClientID %>").get_value();
                        var EffDate = $find("<%= rdpCarEffDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        var TermDate = $find("<%= rdpCarTermDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        var Mode = document.getElementById("<%= lblMode.ClientID %>").innerHTML;
                        if (Mode == "INSERT") {
                            PlnCarID = "";
                            car_typ_id = $find("<%= rcbCarrierTypes.ClientID %>").get_value();
                        }
                        else if (Mode == "UPDATE") {
                            PlnCarID = $find("rgPlanCarriers").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("PlnCarID");
                            car_typ_id = $find("rgPlanCarriers").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("CarTypID");
                        }

                        PageMethods.insert_update_delete_plan_carriers(PlanId, PtyId, car_typ_id, PlnCarID, EffDate, TermDate, Mode, CarrierSaveSucccess, CarrierSaveFailure);
                    }
                    return false;
                }

                function CarrierSaveSucccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwPlanCarrier.ClientID %>").close();
                        document.getElementById("<%= hfPlnCarSelectId.ClientID %>").value = result.split("|")[1];
                        BindCarrierGrid();
                    }
                    else {
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result.split("|")[1]);
                        return false;
                    }
                }

                function CarrierSaveFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                    return false;
                }


                function lnkPlanCarClFltr_OnClientClick(sender) {
                    ClearCarrierFilter();
                    return false;
                }

                function ClearCarrierFilter() {
                    var rgPlanCarriers = $find("<%= rgPlanCarriers.ClientID %>");
                    var filterRow = $telerik.$(rgPlanCarriers.get_element()).find(".rgFilterRow");
                    var CarTypCode = $telerik.findElement(filterRow[0], "CarTypCode");
                    var PtyNum = $telerik.findElement(filterRow[0], "PtyNum");
                    var EffDate = $telerik.findElement(filterRow[0], "effective_date");
                    var TermDate = $telerik.findElement(filterRow[0], "termination_date");

                    rgPlanCarriers.get_masterTableView().get_filterExpressions().clear();

                    if ((CarTypCode.value != "") || (PtyNum.value != "") || (EffDate.value != "") || (TermDate.value != "")) {
                        BindCarrierGrid();
                    }

                    CarTypCode.value = "";
                    PtyNum.value = "";
                    EffDate.value = "";
                    TermDate.value = "";
                }


                function lnkPlanCarShowFltr_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find('<%=rgPlanCarriers.ClientID %>').get_masterTableView().showFilterItem();
                        lnkCarFilter = "N";
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgPlanCarriers.ClientID %>").get_element(), "lnkPlanCarClFltr").style.display = "";
                        return false;
                    }
                    else {
                        $find('<%=rgPlanCarriers.ClientID %>').get_masterTableView().hideFilterItem();
                        lnkCarFilter = "N";
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPlanCarriers.ClientID %>").get_element(), "lnkPlanCarClFltr").style.display = "none";
                        ClearCarrierFilter();
                    }
                    return false;
                }


                function imgPlnCarRefresh_OnClientClick(sender) {
                    var rgPlans = $find("<%= rgPlans.ClientID %>");
                    if (currentUpdatedControl == "") {
                        currentUpdatedControl = "<%= tblCarriers.ClientID %>"
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                    }
                    if (rgPlans.get_masterTableView().get_dataItems().length == 0) {
                        BindEmptyPlnCarrierGrid();

                    } else {
                        BindCarrierGrid();
                    }

                    return false;
                }

                function rcbACACoverages_OnClientSelectedIndexChanged(sender, args) {
                    var rcbACACoverages = sender.get_id();
                    if (args.get_item() != null) {
                        var lblACACoveragesDiscription = args.get_item().get_attributes().getAttribute("description");
                        $find(rcbACACoverages.replace("rcbACACoverages", "rtbACADescription")).set_value(lblACACoveragesDiscription.replace("<em>", "").replace("</em>", ""));
                    }
                    else {
                        $find(rcbACACoverages.replace("rcbACACoverages", "rtbACADescription")).set_value("");
                    }
                }

                function rcbACACoverages_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbACADescription.ClientID %>").set_value("");
                    }
                }

                function rgACACoverages_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfPlnACASelectId.ClientID %>").value == args.get_item().get_dataItem().PlnACACovID) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function rgACACoverages_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var ACAEditIndex = args.get_commandArgument();
                    if (args.get_commandName() == "Edit") {
                        $find("rgACACoverages").get_masterTableView().clearSelectedItems();
                        $find("rgACACoverages").get_masterTableView().get_dataItems()[ACAEditIndex].set_selected(true);

                        var ACACvgTypCode = $find("rgACACoverages").get_masterTableView().get_dataItems()[ACAEditIndex].get_dataItem()["ACACvgTypCode"];
                        var Description = $find("rgACACoverages").get_masterTableView().get_dataItems()[ACAEditIndex].get_dataItem()["Description"];
                        var effective_date = $find("rgACACoverages").get_masterTableView().get_dataItems()[ACAEditIndex].get_dataItem()["effective_date"];
                        var termination_date = $find("rgACACoverages").get_masterTableView().get_dataItems()[ACAEditIndex].get_dataItem()["termination_date"];

                        var EffDate = new Date(effective_date);
                        if ((termination_date != null) && (termination_date != " ")) {
                            var TermDate = new Date(termination_date);
                        }
                        var rcbACACoverages = $find("<%= rcbACACoverages.ClientID %>");
                        var rtbACADescription = $find("<%= rtbACADescription.ClientID %>");
                        rcbACACoverages.set_text(ACACvgTypCode);
                        rtbACADescription.set_value(Description);
                        $find("<%= rcbACACoverages.ClientID %>").get_element().style.display = 'none';
                        document.getElementById("<%= rfvACACoverages.ClientID %>").style.display = 'none';
                        document.getElementById("<%= lblACACoverages.ClientID %>").style.display = 'none';

                        document.getElementById("<%= lblACACode.ClientID %>").innerHTML = ACACvgTypCode;
                        document.getElementById("<%= lblACACode.ClientID %>").style.display = '';

                        $find("<%= rdpACACovEffdate.ClientID %>").set_selectedDate(EffDate);
                        if ((termination_date != null) && (termination_date != " ")) {
                            $find("<%= rdpACACovTerminationdate.ClientID %>").set_selectedDate(TermDate);
                        }
                        else {
                            $find("<%= rdpACACovTerminationdate.ClientID %>").set_selectedDate(null);
                        }
                        document.getElementById("<%= lblACAMode.ClientID %>").innerHTML = "UPDATE";
                        document.getElementById("<%= lblACAMode.ClientID %>").style.display = 'none';
                        $find("<%= rwACACvg.ClientID %>").set_title("Edit ACA Coverage: " + ACACvgTypCode);
                        $find("<%= rwACACvg.ClientID %>").show();

                    }
                    else if (args.get_commandName() == "Delete") {
                        var ACACvgTypCode = $find("rgACACoverages").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["ACACvgTypCode"];
                        if (confirm("Are you sure you want to delete the ACA Coverage - " + ACACvgTypCode + "?") == true) {
                            currentUpdatedControl = "<%= tblACACoverage.ClientID %>";
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                            var PlnACACovID = $find("rgACACoverages").get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PlnACACovID");
                            PageMethods.insert_update_delete_aca_coverages("", "", PlnACACovID, "", "", "DELETE", ACASaveSucccess, ACASaveFailure);
                        }
                    }
                    else if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        currentUpdatedControl = "<%= tblACACoverage.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            BindACACoverageGrid();
                        }
                        else {
                            BindEmptyACACvgGrid();
                        }
                    }
                }

                function AddACACvg_OnClientClick(sender) {
                    var rgPlans = $find("<%= rgPlans.ClientID %>");

                    if (rgPlans.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select a Plan or save if this is a new Plan");
                        return false;
                    }
                    else {
                        var rcbACACoverages = $find("<%= rcbACACoverages.ClientID %>");
                        var rtbACADescription = $find("<%= rtbACADescription.ClientID %>")
                        document.getElementById("<%= lblACACode.ClientID %>").innerHTML = "";
                        document.getElementById("<%= lblACACode.ClientID %>").style.display = 'none';
                        document.getElementById("<%= rfvACACoverages.ClientID %>").style.display = '';
                        document.getElementById("<%= lblACACoverages.ClientID %>").style.display = '';
                        rcbACACoverages.clearSelection();
                        rtbACADescription.set_value("");
                        rcbACACoverages.get_element().style.display = "";
                        rtbACADescription.get_element().style.display = "";
                        $find("<%= rdpACACovEffdate.ClientID %>").set_selectedDate("");
                        $find("<%= rdpACACovTerminationdate.ClientID %>").set_selectedDate("");

                        document.getElementById("<%= lblACAMode.ClientID %>").style.display = 'none';
                        document.getElementById("<%= lblACAMode.ClientID %>").innerHTML = "INSERT";
                        $find("<%= rwACACvg.ClientID %>").set_title("Add ACA Coverage");
                        $find("<%= rwACACvg.ClientID %>").show();
                    }
                    return false;
                }

                function imgACASave_OnClientClick(sender) {
                    var ACACvgId = "";
                    var PlnACACvgId = "";
                    var PlanId = '';
                    if (!Page_ClientValidate("vgACACoverages")) {
                        Page_BlockSubmit = false;
                        return false;
                    }
                    else {
                        currentUpdatedControl = "<%= tblACACoverages.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        var ACAMode = document.getElementById("<%= lblACAMode.ClientID %>").innerHTML;
                        PlanId = $find("rgPlans").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pln_id");

                        if (ACAMode == "INSERT") {
                            ACACvgId = $find("<%= rcbACACoverages.ClientID %>").get_value();
                        }
                        else {
                            PlnACACvgId = $find("rgACACoverages").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("PlnACACovID");
                        }

                        var ACAEffDate = $find("<%= rdpACACovEffdate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");

                        var ACATermDate;
                        if ($find("<%= rdpACACovTerminationdate.ClientID %>").get_selectedDate() == null)
                            ACATermDate = "";
                        else
                            ACATermDate = $find("<%= rdpACACovTerminationdate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");

                        PageMethods.insert_update_delete_aca_coverages(PlanId, ACACvgId, PlnACACvgId, ACAEffDate, ACATermDate, ACAMode, ACASaveSucccess, ACASaveFailure);
                    }
                    return false;
                }

                function ACASaveSucccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwACACvg.ClientID %>").close();
                        document.getElementById("<%= hfPlnACASelectId.ClientID %>").value = result.split("|")[1];
                        BindACACoverageGrid();
                    }
                    else {
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result.split("|")[1]);
                        return false;
                    }
                }

                function ACASaveFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                    return false;
                }

                function imgACACvgCancel_OnClientClick(sender) {
                    $find("<%= rwACACvg.ClientID %>").close();
                    return false;
                }

                // BEGIN - Siddharth

                function lnkPlanACAShowFltr_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgACACoverages.ClientID %>").get_masterTableView().showFilterItem();
                        lnkACAFilter = "N";
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgACACoverages.ClientID %>").get_element(), "lnkPlanACAClFltr").style.display = "";
                        return false;
                    }
                    else {
                        $find("<%= rgACACoverages.ClientID %>").get_masterTableView().hideFilterItem();
                        lnkACAFilter = "N";
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgACACoverages.ClientID %>").get_element(), "lnkPlanACAClFltr").style.display = "none";
                        ClearACAFilter();
                    }
                    return false;
                }


                function lnkPlanACAClFltr_OnClientClick(sender, args) {
                    ClearACAFilter();
                    return false;
                }

                function ClearACAFilter() {
                    var rgACACoverages = $find("<%= rgACACoverages.ClientID %>");
                    var filterRow = $telerik.$(rgACACoverages.get_element()).find(".rgFilterRow");
                    var ACACvgTypCode = $telerik.findElement(filterRow[0], "ACACvgTypCode");
                    var effective_date = $telerik.findElement(filterRow[0], "effective_date");
                    var termination_date = $telerik.findElement(filterRow[0], "termination_date");
                    var Description = $telerik.findElement(filterRow[0], "Description");

                    rgACACoverages.get_masterTableView().get_filterExpressions().clear();

                    if (ACACvgTypCode.value != "" || effective_date.value != "" || termination_date.value != "" || Description.value != "") {
                        BindACACoverageGrid();
                    }

                    ACACvgTypCode.value = "";
                    effective_date.value = "";
                    termination_date.value = "";
                    Description.value = "";
                }


                function imgPlnACARefresh_OnClientClick(sender) {
                    var rgACACoverages = $find("<%= rgACACoverages.ClientID %>");
                    if (currentUpdatedControl == "") {
                        currentUpdatedControl = "<%= tblACACoverage.ClientID %>"
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                    }

                    if (rgACACoverages.get_masterTableView().get_dataItems().length == 0) {
                        BindEmptyACACvgGrid();
                    } else {
                        BindACACoverageGrid();
                    }

                    return false;
                }
                // END - Siddharth

                function rgContacts_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var ConEditIndex = args.get_commandArgument();
                    if (args.get_commandName() == "Edit") {
                        $find("<%=  rgContacts.ClientID %>").get_masterTableView().clearSelectedItems();
                        $find("<%=  rgContacts.ClientID %>").get_masterTableView().get_dataItems()[ConEditIndex].set_selected(true);
                        var ConTypCode = $find("rgContacts").get_masterTableView().get_dataItems()[ConEditIndex].get_dataItem()["ConTypCode"];
                        var FIDSSN = $find("rgContacts").get_masterTableView().get_dataItems()[ConEditIndex].get_dataItem()["FIDSSN"];
                        var Name = $find("rgContacts").get_masterTableView().get_dataItems()[ConEditIndex].get_dataItem()["Name"];
                        var effective_date = $find("rgContacts").get_masterTableView().get_dataItems()[ConEditIndex].get_dataItem()["effective_date"];
                        var termination_date = $find("rgContacts").get_masterTableView().get_dataItems()[ConEditIndex].get_dataItem()["termination_date"];

                        var EffDate = new Date(effective_date);
                        var TermDate;
                        if (termination_date == null)
                            TermDate = null;
                        else
                            TermDate = new Date(termination_date);

                        $find("<%= rcbContactTypes.ClientID %>").set_visible(false);
                        $find("<%= rcbContactTypes.ClientID %>").set_text(ConTypCode);

                        document.getElementById("<%= tdConItem.ClientID %>").style.display = 'none';
                        document.getElementById("<%= imgbtnFindParty.ClientID %>").style.display = 'none';
                        $find("<%= rtbSSN.ClientID %>").set_value(FIDSSN);
                        $find("<%= rtbSelName.ClientID %>").set_value(Name);
                        document.getElementById("<%= lblConTypItem.ClientID %>").style.display = '';
                        document.getElementById("<%= lblConTypItem.ClientID %>").innerHTML = ConTypCode

                        $find("<%= rdpConEffDate.ClientID %>").set_selectedDate(EffDate);
                        $find("<%= rdpConTermDate.ClientID %>").set_selectedDate(TermDate);
                        document.getElementById("<%= lblConMode.ClientID %>").innerHTML = "UPDATE";
                        document.getElementById("<%= lblConMode.ClientID %>").style.display = 'none';
                        $find("<%= rwContacts.ClientID %>").set_title("Edit Contact: " + ConTypCode);
                        $find("<%= rwContacts.ClientID %>").show();
                    }
                    else if (args.get_commandName() == "Delete") {
                        var ConTypCode = $find("rgContacts").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["ConTypCode"];
                        if (confirm("Are you sure you want to delete the Contact - " + ConTypCode + "?") == true) {
                            currentUpdatedControl = "<%= tblContacts.ClientID %>";
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                            var ConID = $find("rgContacts").get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ConID");
                            PageMethods.insert_update_delete_plan_contacts("", "", "", ConID, "", "", "DELETE", ConSaveSuccess, ConSaveFailure);
                        }
                    }
                    else if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        currentUpdatedControl = "<%= tblContacts.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            BindContactGrid();
                        }
                        else {
                            BindEmptyContactGrid();
                        }
                    }
                }

                function rgContacts_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfPlnConSelectId.ClientID %>").value == args.get_item().get_dataItem().ConID) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function rgContacts_OnRowSelected(sender, args) {
                    BindContactInfoGrid()

                }

                function imgAddRecordCon_OnClientClick(sender) {
                    var rgPlans = $find("<%= rgPlans.ClientID %>");

                    if (rgPlans.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select a Plan or save if this is a new Plan");
                        return false;
                    }
                    else {
                        var effective_date = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems(0)[0].get_dataItem()["effective_date"];
                        var termination_date = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems(0)[0].get_dataItem()["termination_date"];

                        var EffDate = new Date(effective_date);
                        var TermDate = new Date(termination_date);
                        document.getElementById("<%= tdConItem.ClientID %>").style.display = '';
                        document.getElementById("<%= imgbtnFindParty.ClientID %>").style.display = '';
                        $find("<%= rcbContactTypes.ClientID %>").set_visible(true);
                        $find("<%= rcbContactTypes.ClientID %>").clearSelection();
                        document.getElementById("<%= lblConTypItem.ClientID %>").style.display = 'none';
                        $find("<%= rdpConEffDate.ClientID %>").set_selectedDate(EffDate);
                        $find("<%= rdpConTermDate.ClientID %>").set_selectedDate("");
                        $find("<%= rtbSSN.ClientID %>").set_value("");
                        $find("<%= rtbSelName.ClientID %>").set_value("");
                        document.getElementById("<% =lblConMode.ClientID %>").innerHTML = 'INSERT';
                        document.getElementById("<%= lblConMode.ClientID %>").style.display = 'none';
                        document.getElementById("<%=hfContactPtyID.ClientID %>").value = '';
                        $find("<%= rwContacts.ClientID %>").set_title("Add Contact");
                        $find("<%= rwContacts.ClientID %>").show();
                    }
                    return false;
                }

                function imgbtnFindParty_OnClientClick(sender) {
                    ucPartySearch();
                    return false;
                }

                function ucPartySearchReturn(selPtyID) {
                    document.getElementById("<%=hfContactPtyID.ClientID %>").value = selPtyID;
                    wsBackStage.GetPartyInfo(selPtyID, GetPartyInfoSuccess, GetParytFailure);
                }

                function GetPartyInfoSuccess(partyInfo) {
                    if (partyInfo != "Error") {
                        $find("<%= rtbSSN.ClientID %>").set_value(partyInfo.split("|")[0]);
                        $find("<%= rtbSelName.ClientID %>").set_value(partyInfo.split("|")[3] + ", " + partyInfo.split("|")[1] + " " + partyInfo.split("|")[2]);
                    }
                    else {
                        alert(partyInfo);
                    }
                }

                function GetParytFailure(result) {
                    alert(result.get_message());
                }


                function imgConCancel_OnClientClick(sender) {
                    $find("<%= rwContacts.ClientID %>").close();
                    return false;
                }

                function imgConSave_OnClientClick(sender) {
                    var ConID = "";
                    var con_pty_id = "";
                    var con_typ_id = "";
                    var PlanId = "";

                    if (!Page_ClientValidate("vgContacts")) {
                        Page_BlockSubmit = false;
                        return false;
                    }
                    else {
                        currentUpdatedControl = "<%= tblConDetails.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        var ConMODE = document.getElementById("<% =lblConMode.ClientID %>").innerHTML;
                        if (ConMODE == "INSERT") {
                            con_pty_id = document.getElementById("<%=hfContactPtyID.ClientID %>").value
                            con_typ_id = $find("<%= rcbContactTypes.ClientID %>").get_value();
                            PlanId = $find("rgPlans").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pln_id");
                        }
                        else {
                            ConID = $find("rgContacts").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("ConID");
                        }

                        var ConEffDate = $find("<%= rdpConEffDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        var ConTermDate;
                        if ($find("<%= rdpConTermDate.ClientID %>").get_selectedDate() == null)
                            ConTermDate = "";
                        else
                            ConTermDate = $find("<%= rdpConTermDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        PageMethods.insert_update_delete_plan_contacts(PlanId, con_pty_id, con_typ_id, ConID, ConEffDate, ConTermDate, ConMODE, ConSaveSuccess, ConSaveFailure);
                    }

                    return false;
                }

                function ConSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwContacts.ClientID %>").close();
                        document.getElementById("<%= hfPlnConSelectId.ClientID %>").value = result.split("|")[1];
                        selectFirstItemContacts = "N";
                        BindContactGrid();
                    }
                    else {
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result.split("|")[1]);
                        return false;
                    }
                }

                function ConSaveFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                    return false;
                }


                function lnkPlanConClFltr_OnClientClick(sender) {
                    ClearContactFilter();
                    return false;
                }

                function ClearContactFilter() {
                    var rgContacts = $find("<%= rgContacts.ClientID %>");
                    var filterRow = $telerik.$(rgContacts.get_element()).find(".rgFilterRow");
                    var ConTypCode = $telerik.findElement(filterRow[0], "ConTypCode");
                    var FIDSSN = $telerik.findElement(filterRow[0], "FIDSSN");
                    var Name = $telerik.findElement(filterRow[0], "Name");
                    var EffDate = $telerik.findElement(filterRow[0], "effective_date");
                    var TermDate = $telerik.findElement(filterRow[0], "termination_date");

                    rgContacts.get_masterTableView().get_filterExpressions().clear();

                    if ((ConTypCode.value != "") || (FIDSSN.value != "") || (Name.value != "") || (EffDate.value != "") || (TermDate.value != "")) {
                        BindContactGrid();
                    }
                    ConTypCode.value = "";
                    FIDSSN.value = "";
                    Name.value = "";
                    EffDate.value = "";
                    TermDate.value = "";
                    return false;
                }


                function lnkPlanConShowFltr_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find('<%=rgContacts.ClientID %>').get_masterTableView().showFilterItem();
                        lnkConFilter = "N";
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgContacts.ClientID %>").get_element(), "lnkContClearFilter").style.display = "";
                        return false;
                    }
                    else {
                        $find('<%=rgContacts.ClientID %>').get_masterTableView().hideFilterItem();
                        lnkConFilter = "N";
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgContacts.ClientID %>").get_element(), "lnkContClearFilter").style.display = "none";
                        ClearContactFilter();
                    }
                    return false;
                }


                function imgPlnConRefresh_OnClientClick(sender) {
                    var rgContacts = $find("<%= rgContacts.ClientID %>");
                    if (currentUpdatedControl == "") {
                        currentUpdatedControl = "<%= tblContacts.ClientID %>"
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                    }
                    if (rgContacts.get_masterTableView().get_dataItems().length == 0) {
                        BindEmptyContactGrid();
                    } else {
                        BindContactGrid();
                    }

                    return false;
                }


                function rgContact_GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (75 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = 75 + "px";
                    }
                }

                function rgContactsInfo_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "InitInsert") {
                        if ($find("<%= rgContacts.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please  add or select Contact");
                        }
                        else {
                            $find("<%= rcbConMethod.ClientID %>").clearSelection();
                            $find("<%= rcbConMethod.ClientID %>").get_items().clear();
                            document.getElementById("<%= lblDtlConInfo.ClientID %>").innerHTML = "";
                            document.getElementById("<%= lblDtlConEffDate.ClientID %>").innerHTML = "";
                            document.getElementById("<%= lblDtlConTermDate.ClientID %>").innerHTML = "";
                            document.getElementById("<%= lblDtlConQlfer.ClientID %>").innerHTML = "";
                            document.getElementById("<%= lblDtlConNotes.ClientID %>").innerHTML = "";
                            $find("<%= rwContactInfo.ClientID %>").show();
                        }
                    }
                    else if (args.get_commandName() == "Delete") {
                        var InfoTypCode = $find("rgContactsInfo").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["InfoTypCode"];
                        var ConConID = $find("rgContactsInfo").get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ConConID");
                        if (confirm("Are you sure you want to delete the Contact Info - " + InfoTypCode + "?") == true) {
                            currentUpdatedControl = "<%= tblContacts.ClientID %>";
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                            PageMethods.insert_update_delete_plan_contact_info("", "", ConConID, "DELETE", ContactInfoSaveSuccess, ContactInfoSaveFailure);
                        }
                    }
                    else if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        currentUpdatedControl = "<%= tblContacts.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        if ($find("<%= rgContacts.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            BindContactInfoGrid();
                        }
                        else {
                            BindEmptyContactInfoGrid();
                        }
                    }
                }

                function rcbConMethod_OnClientItemsRequesting(sender, args) {
                    var ContactPtyID = $find("rgContacts").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("ContactPtyID");
                    args.get_context()["Contact_ptyId"] = ContactPtyID;
                }

                function rgContactsInfo_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfPlnConInofSelectId.ClientID %>").value == args.get_item().get_dataItem().ConConID) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }
                function rcbConMethod_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= lblDtlConInfo.ClientID %>").innerHTML = sender.get_selectedItem().get_attributes().getAttribute("info");
                        document.getElementById("<%= lblDtlConEffDate.ClientID %>").innerHTML = sender.get_selectedItem().get_attributes().getAttribute("effective_date");
                        document.getElementById("<%= lblDtlConTermDate.ClientID %>").innerHTML = sender.get_selectedItem().get_attributes().getAttribute("termination_date");
                        document.getElementById("<%= lblDtlConQlfer.ClientID %>").innerHTML = sender.get_selectedItem().get_attributes().getAttribute("qualifier");
                        document.getElementById("<%= lblDtlConNotes.ClientID %>").innerHTML = sender.get_selectedItem().get_attributes().getAttribute("notes");
                    } else {
                        document.getElementById("<%= lblDtlConInfo.ClientID %>").innerHTML = "";
                        document.getElementById("<%= lblDtlConEffDate.ClientID %>").innerHTML = "";
                        document.getElementById("<%= lblDtlConTermDate.ClientID %>").innerHTML = "";
                        document.getElementById("<%= lblDtlConQlfer.ClientID %>").innerHTML = "";
                        document.getElementById("<%= lblDtlConNotes.ClientID %>").innerHTML = "";
                    }
                }

                function imgConInfoSave_OnClientClick(sender) {
                    if (!Page_ClientValidate("vgContactInfo")) {
                        Page_BlockSubmit = false;
                        return false;
                    }
                    else {
                        currentUpdatedControl = "<%= tblConInfo.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        var ConID = $find("rgContacts").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("ConID");
                        var ConInfoId = $find("<%= rcbConMethod.ClientID %>").get_value();
                        PageMethods.insert_update_delete_plan_contact_info(ConID, ConInfoId, "", "INSERT", ContactInfoSaveSuccess, ContactInfoSaveFailure);
                    }
                    return false;
                }

                function ContactInfoSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwContactInfo.ClientID %>").close();
                        document.getElementById("<%= hfPlnConInofSelectId.ClientID %>").value = result.split("|")[1];
                        BindContactInfoGrid();
                        return false;
                    }
                    else {
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result.split("|")[1]);
                        return false;
                    }
                }

                function ContactInfoSaveFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                    return false;
                }

                function imgConInfoCancel_OnClientClick(sender) {
                    $find("<%= rwContactInfo.ClientID %>").close();
                    return false;
                }

                var altKeyMode = "";

                function rgAltKeys_OnGridCreated(sender, args) {
                    if (sender != null) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (150 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgAltKeys.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgAltKeys.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = 150 + "px";
                            $find("<%= rgAltKeys.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgAltKeys.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                    //                    if ($find("<%= rgAltKeys.ClientID %>") != null) {
                    //                        if ($find("<%= rgAltKeys.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    //                            scrollArea.scrollTop = $find("<%= rgAltKeys.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        //                        }
                        //                    }
                    }
                }

                function rgAltKeys_OnRowDataBound(sender, args) {
                    deleteButton = args.get_item().get_element().children[args.get_item().get_element().children.length - 1].children[0];
                    if (deleteButton != null) {
                        deleteButton.setAttribute("objInsID", args.get_dataItem()["objInsID"]);
                        deleteButton.setAttribute("name", args.get_dataItem()["name"]);
                        deleteButton.setAttribute("onclick", "javascript:return DeleteAltKeys(this);");
                    }
                    if (document.getElementById("<%= hfAltKeySelectID.ClientID %>").value == args.get_item().get_dataItem().objInsID) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }


                function rgAltKeys_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "InitInsert") {
                        document.getElementById("<%= hfObjInsID.clientID %>").value = "";
                    }

                    if (args.get_commandName() == "Edit") {
                        altKeyMode = "Update";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%=hfObjInsID.clientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("objInsID");
                    }
                //                if (args.get_commandName() == "Delete") {
                //                    if (args.get_commandArgument() > -1) {
                //                        if (confirm("Are you sure you want to delete the Alt Key - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("name") + "?")) {
                //                            currentUpdatedControl = "<%= tblAltKeysCont.ClientID %>";
                //                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                    //                            PageMethods.AltKeySave("Delete", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("objInsID"), "", "", "", "", "", AltKeySaveSuccess, AltKeySaveFailure);
                    //                        }
                    //                    }
                    //                }
                    if ((args.get_commandName() == "Sort") || (args.get_commandName() == "Filter")) {
                        currentUpdatedControl = "<%= tblAltKeysCont.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            BindrgAltKeys();
                        }
                        else {
                            BindrgAltKeysEmptyGrid();
                        }
                    }
                }

                function BindrgAltKeysEmptyGrid() {
                    var rgAltKeys = $find("<%= rgAltKeys.ClientID%>").get_masterTableView();
                    rgAltKeys.set_virtualItemCount(0);
                    rgAltKeys.set_dataSource(new Array());
                    rgAltKeys.dataBind();
                    rgAltKeys_OnGridCreated($find("<%= rgAltKeys.ClientID %>"), '');
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function BindrgAltKeys() {
                    var PlnID = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pln_id");
                    var AltKeyGridHasChanges = $find("<%= rgAltKeys.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAltKeys.ClientID %>").get_masterTableView());
                    if (AltKeyGridHasChanges == true)
                        ClearBatchEditingChanges($find("<%= rgAltKeys.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgAltKeys.ClientID %>"));
                    PageMethods.GetAltKeysValue($find("<%= rgAltKeys.ClientID %>").get_masterTableView().get_sortExpressions().toString(), PlnID, $find("<%= rgAltKeys.ClientID %>").get_masterTableView().get_filterExpressions().toList(), GetAltKeysValueSuccess, GetAltKeysValueFailure);
                }

                function GetAltKeysValueSuccess(AltKeyList) {
                    var rgAltKeys = $find("<%= rgAltKeys.ClientID %>").get_masterTableView();
                    if (AltKeyList.length > 0) {
                        if (AltKeyList[0].ErrMsg == "SUCCESS") {
                            rgAltKeys.set_virtualItemCount(AltKeyList[0].RowCount);
                            rgAltKeys.set_dataSource(AltKeyList);
                            rgAltKeys.dataBind();
                            rgAltKeys_OnGridCreated($find("<%= rgAltKeys.ClientID %>"), '');
                            if (rgAltKeys.get_selectedItems().length == 0)
                                rgAltKeys.selectItem(rgAltKeys.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(AltKeyList[0].ErrMsg);
                        }
                    }
                    else {
                        BindrgAltKeysEmptyGrid();
                    }

                    if (currentUpdatedControl == "")
                        $find("<%= ralpPlans.ClientID %>").hide("<%= tblAltKeysCont.ClientID %>");
                    else
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    if (document.getElementById("<%= hfMode.ClientID %>").value == "EDIT") {
                        showPlanWindow();
                    }
                }

                function GetAltKeysValueFailure() {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                }

                var rcbNameOldValue = "";

                function rcbName_OnClientSelectedIndexChanging(sender, args) {
                    rcbNameOldValue = sender.get_value();

                }

                function rcbName_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById(sender.get_id().replace("name_rcbName", "objClsID_hfObjClsID")).value = sender.get_value();

                        if (rcbNameOldValue != "") {
                            if (rcbNameOldValue != sender.get_value()) {
                                var rcbValue = $find(sender.get_id().replace("name_rcbName", "objClsValue_rcbValue"));
                                rcbValue.clearSelection();
                                rcbValue.get_items().clear();
                            }
                        }
                    } else {
                        var rcbValue = $find(sender.get_id().replace("name_rcbName", "objClsValue_rcbValue"));
                        rcbValue.clearSelection();
                        rcbValue.get_items().clear();
                    }
                }

                function rcbValue_OnClientItemsRequesting(sender, args) {
                    var ObjClsId = document.getElementById(sender.get_id().replace("objClsValue_rcbValue", "objClsID_hfObjClsID")).value;
                    args.get_context()["obj_cls_id"] = ObjClsId;
                }

                function rcbValue_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById(sender.get_id().replace("objClsValue_rcbValue", "objValID_hfObjValID")).value = sender.get_value();
                    }
                }

                function rcbValue_OnClientDropDownOpened(sender, args) {
                    sender.requestItems();
                }

                function rcbValue_OnClientItemsRequested(sender, args) {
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
                                    alert("Problem in getting AltKey Value. Please contact administrator");
                                    return false;
                                }
                            }
                        }
                    }
                }

                //            var AltKeysCombo = "Y";
                //            var ObjValCombo = "Y";        

                function lnkAddRcd_OnClientClick(sender) {
                    var rgPlans = $find("<%= rgPlans.ClientID %>");
                    var rgAltKeys = $find("<%= rgAltKeys.ClientID %>");
                    if (rgPlans.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select a Plan or save if this is a new Plan");
                        return false;
                    }
                    else {
                        var lnkAltKeyFilter = $telerik.findElement($find("<%= rgAltKeys.ClientID %>").get_element(), "lnkAltKeyFilter");
                        if (lnkAltKeyFilter.innerHTML == "Hide Filter") {
                            alert("Please hide filter");
                            return false;
                        }
                        //                    ObjValCombo = "N";
                        //                    AltKeysCombo = "N";
                        rgAltKeys.get_batchEditingManager().addNewRecord(rgAltKeys.get_masterTableView());
                        return false;
                    }
                    return false;
                }

                function rgAltKeys_OnBatchEditOpened(sender, args) {

                    //                if (args.get_columnUniqueName() == "name") {
                    //                    var AltKeyCell = args.get_cell();
                    //                    var rcbName = $telerik.findControl(AltKeyCell, "rcbName");
                    //                    if (rcbName != null) {
                    //                        if (AltKeysCombo == "N") {
                    //                            rcbName.clearSelection();
                    //                            AltKeysCombo = "Y"
                    //                        }
                    //                    }
                    //                }

                    //                if (args.get_columnUniqueName() == "objClsValue") {
                    //                    var AltKeyCell = args.get_cell();
                    //                    var rcbValue = $telerik.findControl(AltKeyCell, "rcbValue");
                    //                    if (rcbValue != null) {
                    //                        if (ObjValCombo == "N") {
                    //                            rcbValue.get_items().clear();
                    //                            rcbValue.clearSelection();
                    //                            ObjValCombo = "Y"
                    //                        }
                    //                    }
                    //                }

                    //                if (args.get_columnUniqueName() == "objClsID") {
                    //                    if (args.get_row().id.split("__")[1] > 0)
                    //                        $telerik.findElement(args.get_cell(), "hfObjClsID").value = args.get_row().control.getDataKeyValue("objClsID");
                    //                }

                    //                if (args.get_columnUniqueName() == "objValID") {
                    //                    if (args.get_row().id.split("__")[1] > 0)
                    //                        $telerik.findElement(args.get_cell(), "hfObjValID").value = args.get_row().control.getDataKeyValue("objValID");
                    //                }

                    if (args.get_columnUniqueName() == "effective_date") {
                        var rgPlans = $find("<%= rgPlans.ClientID %>");
                        var rgAltKeys = $find("<%= rgAltKeys.ClientID %>");
                        var effective_date = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems(0)[0].get_dataItem()["effective_date"];
                        var EffDate = new Date(effective_date);

                        var AltKeyCell = args.get_cell();
                        var rdpAltKyEffDate = $telerik.findControl(AltKeyCell, "rdpAltKyEffDate");
                        if (rdpAltKyEffDate != null) {
                            if (rdpAltKyEffDate.get_selectedDate() == null)
                                rdpAltKyEffDate.set_selectedDate(EffDate);
                        }
                        rgAltKeys_OnGridCreated($find("<%= rgAltKeys.ClientID %>"), '');
                    }
                }

                function rgAltKeys_OnBatchEditCellValueChanged(sender, args) {
                    var dataItem = args.get_row().control;
                    if (dataItem.getDataKeyValue("objInsID") != undefined) {
                        if (args.get_columnUniqueName() == "effective_date" || args.get_columnUniqueName() == "termination_date" || args.get_columnUniqueName() == "notes" || args.get_columnUniqueName() == "objValID") {
                            var objInsID = dataItem.getDataKeyValue("objInsID");
                            var old_effective_date = new Date(dataItem.getDataKeyValue("effective_date")).format("MM-dd-yyyy");
                            var old_termination_date;
                            if (dataItem.getDataKeyValue("termination_date") != " ")
                                old_termination_date = new Date(dataItem.getDataKeyValue("termination_date")).format("MM-dd-yyyy");
                            else
                                old_termination_date = "";

                            var old_notes = dataItem.getDataKeyValue("notes");
                            var old_objValID = dataItem.getDataKeyValue("objValID");

                            if (args.get_columnUniqueName() == "effective_date") {
                                var effective_date = args.get_editorValue();
                                var termination_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                var notes = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "notes"));
                                var objValID = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "objValID"));
                            }
                            else if (args.get_columnUniqueName() == "termination_date") {
                                var effective_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                var termination_date = args.get_editorValue();
                                var notes = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "notes"));
                                var objValID = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "objValID"));
                            }
                            else if (args.get_columnUniqueName() == "objValID") {
                                var effective_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                var termination_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                var notes = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "notes"));
                                var objValID = args.get_editorValue();
                            }
                            else {
                                var notes = args.get_editorValue();
                                var effective_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "effective_date"));
                                var termination_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "termination_date"));
                                var objValID = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "objValID"));
                            }

                            //     var objValID = dataItem.getDataKeyValue("objValID");

                            var rlbAltKeyVal = $find("<%= rlbAltKeyVal.ClientID %>");
                            var matchItem = rlbAltKeyVal.findItemByValue(objInsID);

                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(effective_date + "|" + termination_date + "|" + notes + "|" + objValID);
                                item.set_value(objInsID);
                                rlbAltKeyVal.trackChanges();
                                rlbAltKeyVal.get_items().add(item);
                                rlbAltKeyVal.commitChanges();
                            }
                            else {
                                if (effective_date != old_effective_date || termination_date != old_termination_date || notes != old_notes.trim() || objValID != old_objValID) {
                                    matchItem.set_text(effective_date + "|" + termination_date + "|" + notes + "|" + objValID);
                                }
                                else {
                                    rlbAltKeyVal.trackChanges();
                                    rlbAltKeyVal.get_items().remove(matchItem);
                                    rlbAltKeyVal.commitChanges();
                                }
                            }
                        }
                    }
                }


                var AltKeyXml = "";

                function ibAltKeySaveChanges_OnClientClick(sender) {
                    if (!Page_ClientValidate("vgAltKeys")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        AltKeyXml = "";
                        var rgAltKeys = $find("<%= rgAltKeys.ClientID %>");
                        var rgAltKeyChanges = rgAltKeys.get_batchEditingManager().hasChanges(rgAltKeys.get_masterTableView());
                        if (rgAltKeyChanges == true) {
                            currentUpdatedControl = "<%= tblAltKeysCont.ClientID %>";
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                            //for update items
                            var rlbAltKeyVal = $find("<%= rlbAltKeyVal.ClientID %>");
                            var listBoxItemCount = rlbAltKeyVal.get_items().get_count();
                            if (listBoxItemCount > 0) {
                                for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                                    var item = rlbAltKeyVal.getItem(listItemIndex);
                                    FormAltKeyxml(item.get_value(), item.get_text().split("|")[3], item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[2], "UPDATE");
                                }
                            //                        AltKeyXml = "<Plans>" + AltKeyXml + "</Plans>";
                            //                        var PlnID = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pln_id");
                                //                        PageMethods.insert_update_delete_altkeys(AltKeyXml, PlnID, "", AltKeySaveSuccess, AltKeySaveFailure);
                                //                        return false;
                            }
                            var masterTableView = rgAltKeys.get_masterTableView();
                            var dataItemCount = masterTableView.get_dataItems().length;
                            for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                                var dataItem = masterTableView.get_dataItems()[itemIndex];
                                if (dataItem.get_itemIndexHierarchical() < 0) {
                                    var ObjClsId, ObjValId, EffDate, TermDate, Notes, ObjVal_cell, Eff_cell, Term_cell, Note_Cell;
                                    ObjVal_cell = dataItem.get_cell("objValID");
                                    ObjValId = rgAltKeys.get_batchEditingManager().getCellValue(ObjVal_cell);
                                    Eff_cell = dataItem.get_cell("effective_date");
                                    EffDate = rgAltKeys.get_batchEditingManager().getCellValue(Eff_cell);
                                    Term_cell = dataItem.get_cell("termination_date");
                                    TermDate = rgAltKeys.get_batchEditingManager().getCellValue(Term_cell);
                                    Note_Cell = dataItem.get_cell("notes");
                                    Notes = rgAltKeys.get_batchEditingManager().getCellValue(Note_Cell);
                                    FormAltKeyxml(ObjClsId, ObjValId, EffDate, TermDate, Notes, "INSERT");
                                }
                            }

                            AltKeyXml = "<Plans>" + AltKeyXml + "</Plans>";
                            var PlnID = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pln_id");
                            PageMethods.insert_update_delete_altkeys(AltKeyXml, PlnID, "", AltKeySaveSuccess, AltKeySaveFailure);
                            return false;
                        }
                        else {
                            alert("No changes to save");
                        }
                    }
                    return false;
                }

                function FormAltKeyxml(ObjClsId, ObjValId, EffDate, TermDate, Notes, Mode) {
                    var Effective_Date = new Date(EffDate).format("dd-MMM-yy");
                    var termination_Date
                    if (TermDate != "") {
                        termination_Date = new Date(TermDate).format("dd-MMM-yy");
                    }
                    else {
                        termination_Date = "";
                    }

                    AltKeyXml = AltKeyXml + "<AltKeys><EffectiveDate>" + Effective_Date + "</EffectiveDate>";
                    AltKeyXml = AltKeyXml + "<ObjValId>" + ObjValId + "</ObjValId>";
                    AltKeyXml = AltKeyXml + "<TerminationDate>" + termination_Date + "</TerminationDate>";
                    AltKeyXml = AltKeyXml + "<ObjInsId>" + ObjClsId + "</ObjInsId>";
                    AltKeyXml = AltKeyXml + "<Notes>" + Notes + "</Notes>";
                    AltKeyXml = AltKeyXml + "<mode>" + Mode + "</mode></AltKeys>";
                }

                function AltKeySaveSuccess(result) {
                    if (result == "SUCCESS") {
                        BindrgAltKeys();
                    }
                    else {
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result);
                    }
                }

                function AltKeySaveFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                }


                function DeleteAltKeys(sender) {
                    var rgAltKeys = $find("<%= rgAltKeys.ClientID %>");
                    var objInsID = sender.getAttribute("objInsID");
                    var name = sender.getAttribute("name");
                    if (confirm("Are you sure you want to delete the Alt Key - " + name + "?")) {
                        if (rgAltKeys.get_batchEditingManager().hasChanges(rgAltKeys.get_masterTableView()) == false) {
                            currentUpdatedControl = "<%= tblAltKeysCont.ClientID %>";
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                            FormAltKeyxml(objInsID, "", "", "", "", "DELETE")
                            AltKeyXml = "<Plans>" + AltKeyXml + "</Plans>";
                            PageMethods.insert_update_delete_altkeys(AltKeyXml, "", objInsID, AltKeySaveSuccess, AltKeySaveFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function ibAltKeyCancelChanges_OnClientClick(sender) {
                    var rgAltKeys = $find("<%= rgAltKeys.ClientID %>");
                    var rgAltKeyChanges = rgAltKeys.get_batchEditingManager().hasChanges(rgAltKeys.get_masterTableView());

                    if (rgAltKeyChanges == true) {
                        if (confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            BindrgAltKeys();
                        }
                        else {
                            return false;
                        }
                    }
                    else {
                        BindrgAltKeys();
                        return false;
                    }
                    return false;
                }

                function lnkAltKeyFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        var AltKeyGridHasChanges = $find('<%=rgAltKeys.ClientID %>').get_batchEditingManager().hasChanges($find('<%=rgAltKeys.ClientID %>').get_masterTableView());
                        if (AltKeyGridHasChanges == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else {
                            $find("<%= rgAltKeys.ClientID %>").get_masterTableView().showFilterItem();
                            lnkAltFilter = "N";
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgAltKeys.ClientID %>").get_element(), "lnkAltKeyFilter").style.display = "";
                            $telerik.findElement($find("<%= rgAltKeys.ClientID %>").get_element(), "lnkAltKeyClearFilter").style.display = "";
                            return false;
                        }
                    }
                    else {
                        $find("<%= rgAltKeys.ClientID %>").get_masterTableView().hideFilterItem();
                        lnkAltFilter = "N";
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgAltKeys.ClientID %>").get_element(), "lnkAltKeyFilter").style.display = "";
                        $telerik.findElement($find("<%= rgAltKeys.ClientID %>").get_element(), "lnkAltKeyClearFilter").style.display = "none";
                        ClearAltKeyFilter();
                    }
                    return false;
                }


                function lnkAltKeyClearFilter_OnClientClick(sender, args) {
                    ClearAltKeyFilter();
                    return false;
                }

                function ClearAltKeyFilter() {
                    var rgAltKeys = $find("<%= rgAltKeys.ClientID %>");
                    var filterRow = $telerik.$(rgAltKeys.get_element()).find(".rgFilterRow");
                    var name = $telerik.findElement(filterRow[0], "name");
                    var objClsValue = $telerik.findElement(filterRow[0], "objClsValue");
                    var effectivaDate = $telerik.findElement(filterRow[0], "effective_date");
                    var terminationDate = $telerik.findElement(filterRow[0], "termination_date");
                    var notes = $telerik.findElement(filterRow[0], "notes");
                    rgAltKeys.get_masterTableView().get_filterExpressions().clear();

                    if (name.value != "" || objClsValue.value != "" || effectivaDate.value != "" || terminationDate.value != "" || notes.value != "") {
                        BindrgAltKeys();
                    }

                    name.value = "";
                    objClsValue.value = "";
                    effectivaDate.value = "";
                    terminationDate.value = "";
                    notes.value = "";
                }


                function imgAltKeyRefresh_OnClientClick(sender) {
                    var AltKeyGridHasChanges = $find('<%=rgAltKeys.ClientID %>').get_batchEditingManager().hasChanges($find('<%=rgAltKeys.ClientID %>').get_masterTableView());
                    if (AltKeyGridHasChanges == true) {
                        alert("Please save or cancel the changes");
                    } else {
                        var rgAltKeys = $find("<%= rgAltKeys.ClientID %>");
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblAltKeysCont.ClientID %>"
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        }
                        if (rgAltKeys.get_masterTableView().get_dataItems().length == 0) {
                            BindrgAltKeysEmptyGrid();
                        } else {
                            BindrgAltKeys();
                        }
                    }

                    return false;
                }
                // END - Siddharth

                //// Flex Part///
                function lnkFlex_OnClientClick(sender) {
                    var ErrorMessage = '';
                    if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNNETWRK") {
                        var rgPlanNetworks = $find("<%= rgPlanNetworks.ClientID %>").get_masterTableView();
                        var NetworkGridHasChanges = $find("<%= rgPlanNetworks.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanNetworks.ClientID %>").get_masterTableView());
                        if (NetworkGridHasChanges == true) {
                            ErrorMessage = "Please save or cancel Network Changes";
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNCVG") {
                        var rgPlanCoverages = $find("<%= rgPlanCoverages.ClientID %>").get_masterTableView();
                        var CvgGridHasChanges = $find("<%= rgPlanCoverages.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanCoverages.ClientID %>").get_masterTableView());
                        if (CvgGridHasChanges == true) {
                            ErrorMessage = "Please save or cancel Coverage Changes";
                        }
                    }
                    else if ($find("<%= rtsPlanModule.ClientID %>").get_selectedTab().get_value() == "PLNALTKEYS") {
                        var rgAltKeys = $find("<%= rgAltKeys.ClientID %>").get_masterTableView();
                        var AltKeyGridHasChanges = $find("<%= rgAltKeys.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAltKeys.ClientID %>").get_masterTableView());
                        if (AltKeyGridHasChanges == true) {
                            ErrorMessage = "Please save or cancel Alt Keys Changes";
                        }
                    }
                    if (ErrorMessage != "") {
                        alert(ErrorMessage);
                        return false;
                    }
                    else {
                        var rgPlans = $find("<%= rgPlans.ClientID %>");
                        rgPlans.get_masterTableView().clearSelectedItems();
                        rgPlans.get_masterTableView().selectItem(rgPlans.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].get_element());
                        BindFlexPayrollCycle();
                        BindFlexBenefits();
                        BindPlanClaimInfo();
                    }
                    return false;
                }

                function BindFlexPayrollCycle() {
                    var PlanId = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pln_id");
                    var rgPlnPayrolCycle = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView();
                    PageMethods.GetFlexPayrollCycle(PlanId, rgPlnPayrolCycle.get_sortExpressions().toString(), rgPlnPayrolCycle.get_filterExpressions().toList(), GetPayrollCyleListSuccess, GetPayrollCyleListFailure);
                }

                function BindFlexBenefits() {
                    var PlanId = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pln_id");
                    var rgPlanFlexBenefits = $find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView();
                    PageMethods.GetPlanFlexBenefits(PlanId, rgPlanFlexBenefits.get_sortExpressions().toString(), rgPlanFlexBenefits.get_filterExpressions().toList(), GetFlexPlanBenfitSuccess, GetPayrollCyleListFailure);
                }

                function BindPlanClaimInfo() {
                    var PlanId = $find("rgPlans").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pln_id");
                    PageMethods.GetPlanClaimInfo(PlanId, getPlnClaimSuccess, getPlnClaimFailure);
                }

                function getPlnClaimSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[1] == "NORECORD") {
                            $find("<%= rtbBnkDes.ClientID %>").set_value("");
                            $find("<%= rtbManChek.ClientID %>").set_value("");
                            $find("<%= rtbDebCrdDes.ClientID %>").set_value("");
                        }
                        else {
                            $find("<%= rtbBnkDes.ClientID %>").set_value(result.split("|")[2]);
                            $find("<%= rtbManChek.ClientID %>").set_value(result.split("|")[1]);
                            $find("<%= rtbDebCrdDes.ClientID %>").set_value(result.split("|")[3]);
                        }
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                }

                function getPlnClaimFailure(result) {
                    alert(result.get_message());
                }

                function BindFlexPlanTypeGrid() {
                    var PlnFlxBenID = $find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("PlnFlxBenID");
                    var rgPaidPlnTypes = $find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView();
                    PageMethods.GetFlexBenPlanTypes(PlnFlxBenID, rgPaidPlnTypes.get_sortExpressions().toString(), rgPaidPlnTypes.get_filterExpressions().toList(), GetFlexPlanTypeListSuccess, GetPayrollCyleListFailure);
                }

                function BindPaidInelCodeGrid() {
                    var PlnFlxBenID = $find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("PlnFlxBenID");
                    var rgPaidInelCodes = $find("<%= rgPaidInelCodes.ClientID %>").get_masterTableView();
                    PageMethods.GetFlexBenInelCodes(PlnFlxBenID, rgPaidInelCodes.get_sortExpressions().toString(), rgPaidInelCodes.get_filterExpressions().toList(), GetPaidInelCodeListSuccess, GetPayrollCyleListFailure);
                }

                function GetPaidInelCodeListSuccess(result) {
                    var rgPaidInelCodes = $find("<%= rgPaidInelCodes.ClientID %>").get_masterTableView();
                    var PlnTypCode = document.getElementById($telerik.findElement($find("rgPlans").get_masterTableView().get_selectedItems(0)[0].get_cell("pln_typ_code"), "lnkFlex").id).innerHTML;
                    var pln_num = $find("rgPlans").get_masterTableView().get_selectedItems(0)[0].get_dataItem()["pln_num"];
                    var PlanFundTyp = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems(0)[0].get_dataItem()["pln_fnd_typ_code"];
                    var effective_date = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems(0)[0].get_dataItem()["effective_date"];
                    var termination_date = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems(0)[0].get_dataItem()["termination_date"];

                    if (result[0].ErrMsg == "SUCCESS") {
                        rgPaidInelCodes.set_virtualItemCount(result[0].RowCount);
                        rgPaidInelCodes.set_dataSource(result);
                        rgPaidInelCodes.dataBind();
                        rgPaidInelCodes.selectItem(rgPaidInelCodes.get_dataItems()[0].get_element());
                    }
                    else if (result[0].ErrMsg == "NORECORD") {
                        BindEmptyFlexIneCodeGrid()
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                    if (document.getElementById("<%= hfFlexBenMode.ClientID %>").value == "EDIT") {
                        showFlexBenWindow();
                    }
                    else {
                        $find("<%= rwFlex.ClientID %>").set_title("Flex Details for Plan " + pln_num + " (" + PlanFundTyp + ") - Eff: " + effective_date + " Term: " + termination_date);
                        $find("<%= rwFlex.ClientID %>").show();                   
                       
                    }
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";

                }

                function GetFlexPlanTypeListSuccess(result) {
                    var rgPaidPlnTypes = $find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView();
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgPaidPlnTypes.set_virtualItemCount(result[0].RowCount);
                        rgPaidPlnTypes.set_dataSource(result);
                        rgPaidPlnTypes.dataBind();
                        rgPaidPlnTypes.selectItem(rgPaidPlnTypes.get_dataItems()[0].get_element());
                    }
                    else if (result[0].ErrMsg == "NORECORD") {
                        BindEmptyFlexPlanTypGrid();
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                    if (ValidatFlexPlanAjax == "Y") {
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = '';
                    }
                }

                function GetFlexPlanBenfitSuccess(result) {
                    var rgPlanFlexBenefits = $find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView();
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgPlanFlexBenefits.set_virtualItemCount(result[0].RowCount);
                        rgPlanFlexBenefits.set_dataSource(result);
                        rgPlanFlexBenefits.dataBind();
                        if (selectFirstItemFlxBen == "Y")
                            rgPlanFlexBenefits.selectItem(rgPlanFlexBenefits.get_dataItems()[0].get_element());
                        else
                            selectFirstItemFlxBen = "Y";
                    }
                    else if (result[0].ErrMsg == "NORECORD") {
                        BindEmptyFlexBenGrid();
                        BindEmptyFlexPlanTypGrid();
                        BindEmptyFlexIneCodeGrid();
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = '';
                }

                function GetPayrollCyleListSuccess(result) {
                    var rgPlnPayrolCycle = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView();
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgPlnPayrolCycle.set_virtualItemCount(result[0].RowCount);
                        rgPlnPayrolCycle.set_dataSource(result);
                        rgPlnPayrolCycle.dataBind();
                        rgPlnPayrolCycle.selectItem(rgPlnPayrolCycle.get_dataItems()[0].get_element());
                    }
                    else if (result[0].ErrMsg == "NORECORD") {
                        BindEmptyPayrolCycGrid()
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = '';
                }

                function BindEmptyPayrolCycGrid() {
                    var rgPlnPayrolCycle = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView();
                    rgPlnPayrolCycle.set_virtualItemCount(0);
                    rgPlnPayrolCycle.set_dataSource(new Array());
                    rgPlnPayrolCycle.dataBind();
                }


                function BindEmptyFlexBenGrid() {
                    var rgPlanFlexBenefits = $find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView();
                    rgPlanFlexBenefits.set_virtualItemCount(0);
                    rgPlanFlexBenefits.set_dataSource(new Array());
                    rgPlanFlexBenefits.dataBind();

                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }


                function BindEmptyFlexIneCodeGrid() {
                    var rgPaidInelCodes = $find("<%= rgPaidInelCodes.ClientID %>").get_masterTableView();
                    rgPaidInelCodes.set_virtualItemCount(0);
                    rgPaidInelCodes.set_dataSource(new Array());
                    rgPaidInelCodes.dataBind();

                    var PlnTypCode = document.getElementById($telerik.findElement($find("rgPlans").get_masterTableView().get_selectedItems(0)[0].get_cell("pln_typ_code"), "lnkFlex").id).innerHTML;
                    var pln_num = $find("rgPlans").get_masterTableView().get_selectedItems(0)[0].get_dataItem()["pln_num"];

                    var PlanFundTyp = $find("rgPlans").get_masterTableView().get_selectedItems(0)[0].get_dataItem()["pln_fnd_typ_code"];
                    var effective_date = $find("rgPlans").get_masterTableView().get_selectedItems(0)[0].get_dataItem()["effective_date"];
                    var termination_date = $find("rgPlans").get_masterTableView().get_selectedItems(0)[0].get_dataItem()["termination_date"];

                    $find("<%= rwFlex.ClientID %>").set_title("Flex Details for Plan " + pln_num + " (" + PlanFundTyp + ") - Eff: " + effective_date + " Term: " + termination_date);
                    $find("<%= rwFlex.ClientID %>").show();                   
                }

                function GetPayrollCyleListFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = '';
                    alert(result.get_message());
                }

                function rwFlex_OnClientClose(sender, args) {
                    document.getElementById("<%= tblPayCycInsert.ClientID %>").style.display = 'none';
                    document.getElementById("<%= tblPayCycContent.ClientID %>").style.display = '';
                }

                function rwFlex_OnClientShow(sender, args) {
                    rgPaid_OnGridCreated($find("<%= rgPlnPayrolCycle.ClientID %>"), '');
                }

                function rgPlnPayrolCycle_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var PayCyIndex = args.get_commandArgument();
                    if (args.get_commandName() == "InitInsert") {
                        document.getElementById("<%= tblPayCycInsert.ClientID %>").style.display = '';
                        document.getElementById("<%= tblPayCycContent.ClientID %>").style.display = 'none';
                        var rpbPayroll = $find("<%= rpbPayroll.ClientID %>").findItemByValue("rpiPayroll");
                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditCyType").innerHTML = "";
                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditCyType").style.display = 'none';
                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditCyEffDate").innerHTML = "";
                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditCyEffDate").style.display = 'none';
                        rpbPayroll.findControl("rcbCycleType").clearSelection();
                        rpbPayroll.findControl("rcbCycleType").set_visible(true);
                        rpbPayroll.findControl("rdpPlnCyclEffDate").set_visible(true);
                        rpbPayroll.findControl("rcbDayOfWeek").set_visible(true);
                        rpbPayroll.findControl("rntbDayOfMoth").set_visible(true);
                        rpbPayroll.findControl("rntbDayOfMothSem").set_visible(true);

                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditDayofWeek").style.display = 'none';
                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditDayOfMonth").style.display = 'none';
                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditDayOfMonthSemi").style.display = 'none';
                        rpbPayroll.findControl("rdpPlnCyclEffDate").set_selectedDate("");
                        rpbPayroll.findControl("rcbDayOfWeek").clearSelection();
                        rpbPayroll.findControl("rntbDayOfMoth").set_value("");
                        rpbPayroll.findControl("rntbDayOfMothSem").set_value("");
                        rpbPayroll.findControl("rdpPlnCyclTermDate").set_selectedDate("");
                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "hfPayCycMode").value = "INSERT";
                    }
                    else if (args.get_commandName() == "Edit") {
                        $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().clearSelectedItems();
                        $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_dataItems()[PayCyIndex].set_selected(true);
                        var CycTypId = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_dataItems()[PayCyIndex].getDataKeyValue("CycTypId");
                        var CycTypCode = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_dataItems()[PayCyIndex].get_dataItem()["CycTypCode"];
                        var effective_date = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_dataItems()[PayCyIndex].get_dataItem()["effective_date"];
                        var DayOfWeek = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_dataItems()[PayCyIndex].get_dataItem()["DayOfWeek"];
                        var DayofMonth = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_dataItems()[PayCyIndex].get_dataItem()["DayofMonth"];
                        var DayOfMonthSemi = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_dataItems()[PayCyIndex].get_dataItem()["DayOfMonthSemi"];
                        var TermDate = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_dataItems()[PayCyIndex].get_dataItem()["termination_date"];
                        var rpbPayroll = $find("<%= rpbPayroll.ClientID %>").findItemByValue("rpiPayroll");
                        rpbPayroll.findControl("rcbCycleType").set_visible(false);
                        rpbPayroll.findControl("rcbCycleType").set_value(CycTypId);
                        rpbPayroll.findControl("rcbCycleType").set_text(CycTypCode);
                        var effDate = new Date(effective_date).format("dd-MM-yyyy");
                        rpbPayroll.findControl("rdpPlnCyclEffDate").get_dateInput().set_value(effDate);
                        rpbPayroll.findControl("rdpPlnCyclEffDate").set_visible(false);

                        if (TermDate != null) {
                            var TerminationDate = new Date(TermDate).format("MM-dd-yyyy");
                            rpbPayroll.findControl("rdpPlnCyclTermDate").get_dateInput().set_value(TerminationDate);
                        }
                        else {
                            rpbPayroll.findControl("rdpPlnCyclTermDate").get_dateInput().set_value("");
                        }

                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditCyType").style.display = '';
                    ///  $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditCyType").style.display = '';
                        rpbPayroll.findControl("rcbDayOfWeek").set_visible(false);
                        rpbPayroll.findControl("rntbDayOfMoth").set_visible(false);
                        rpbPayroll.findControl("rntbDayOfMothSem").set_visible(false);
                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditCyType").innerHTML = CycTypCode;
                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditCyType").style.display = '';
                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditCyEffDate").innerHTML = effective_date;
                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditCyEffDate").style.display = '';
                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblImpCycEffDate").style.display = 'none';
                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblrfCycType").style.display = 'none';

                        if (DayOfWeek != null) {
                            $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditDayofWeek").innerHTML = DayOfWeek
                        }
                        else {
                            $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditDayofWeek").innerHTML = '';
                        }

                        if (DayofMonth != null) {
                            $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditDayOfMonth").innerHTML = DayofMonth
                        }
                        else {
                            $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditDayOfMonth").innerHTML = '';
                        }

                        if (DayOfMonthSemi != null) {
                            $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditDayOfMonthSemi").innerHTML = DayOfMonthSemi
                        }
                        else {
                            $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditDayOfMonthSemi").innerHTML = '';
                        }
                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditDayofWeek").style.display = '';
                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditDayOfMonth").style.display = '';
                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "lblEditDayOfMonthSemi").style.display = '';
                        $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "hfPayCycMode").value = "UPDATE";
                        document.getElementById("<%= tblPayCycInsert.ClientID %>").style.display = '';
                        document.getElementById("<%= tblPayCycContent.ClientID %>").style.display = 'none';
                    }
                    else if (args.get_commandName() == "Delete") {
                        var CycTypCode = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["CycTypCode"];
                        var PlnCycleID = $find("rwFlex_C_rgPlnPayrolCycle").get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PlnCycleID");

                        if (confirm("Are you sure you want to delete the Cycle Type -" + CycTypCode + "?") == true) {
                            currentUpdatedControl = "<%= tblPayCycContent.ClientID %>";
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                            PageMethods.payroll_transactions("", "", "", "", "", "", "", "", "", "", PlnCycleID, "DELETE", PayrollCycleSaveSuccess, PayrollCycleSaveFailure);
                        }
                    }

                    else if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "RebindGrid") {
                        currentUpdatedControl = "<%= tblPayCycContent.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        if ($find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            BindFlexPayrollCycle();
                        }
                        else {
                            BindEmptyPayrolCycGrid();
                        }
                    }
                }

                function imgFlexSave_OnClientClick(sender) {
                    var l_old_term_date = "";
                    if (!Page_ClientValidate("vgPayCycle")) {
                        Page_BlockSubmit = false;
                        return false;
                    }
                    else {
                        var rpbPayroll = $find("<%= rpbPayroll.ClientID %>").findItemByValue("rpiPayroll");
                        var rcbCycleType = rpbPayroll.findControl("rcbCycleType").get_value();
                        var rcbCycleTypCode = rpbPayroll.findControl("rcbCycleType").get_text();
                        var PayCycleeffective_date = rpbPayroll.findControl("rdpPlnCyclEffDate").get_selectedDate().format("yyyy-MM-dd");
                        var rcbDayOfWeek = rpbPayroll.findControl("rcbDayOfWeek").get_value();
                        var rntbDayOfMoth = rpbPayroll.findControl("rntbDayOfMoth").get_value();
                        var rntbDayOfMothSem = rpbPayroll.findControl("rntbDayOfMothSem").get_value();
                        if (rpbPayroll.findControl("rdpPlnCyclTermDate").get_selectedDate() == null)
                            var PayCycletermination_date = "";
                        else
                            var PayCycletermination_date = rpbPayroll.findControl("rdpPlnCyclTermDate").get_selectedDate().format("yyyy-MM-dd");

                        var pln_effective_date = $find("rgPlans").get_masterTableView().get_selectedItems(0)[0].get_dataItem()["effective_date"];
                        var pln_termination_date = $find("rgPlans").get_masterTableView().get_selectedItems(0)[0].get_dataItem()["termination_date"];
                        var Mode = $telerik.findElement($find("<%= rpbPayroll.ClientID %>").get_element(), "hfPayCycMode").value

                        var PlanId = $find("rgPlans").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pln_id");

                        if (Mode == "INSERT") {
                            //validate_payroll_cycle_dates                       
                            wsGroups.validate_payrol_cycle_dates(PayCycleeffective_date, PayCycletermination_date, pln_effective_date, pln_termination_date,
                                function getCycleSuccess(result) {
                                    if (result == "SUCCESS") {
                                        currentUpdatedControl = "<%= tblPayCycInsert.ClientID %>";
                                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                                        PageMethods.payroll_transactions(PlanId, rcbCycleType, rcbCycleTypCode, rcbDayOfWeek, rntbDayOfMoth, rntbDayOfMothSem, PayCycleeffective_date, PayCycletermination_date, pln_effective_date, pln_termination_date, "", Mode, PayrollCycleSaveSuccess, PayrollCycleSaveFailure);
                                    }
                                    else {
                                        alert(result);
                                    }
                                }, getfailure);
                        }
                        else {

                            var PlnCycleID = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("PlnCycleID");
                            var CycTypId = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("CycTypId");
                            var DayOfWeek = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("DayOfWeek");
                            var DayofMonth = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("DayofMonth");
                            var DayOfMonthSemi = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("DayOfMonthSemi");
                            var lblEditCyEffDate = new Date($telerik.findElement(rpbPayroll.get_element(), "lblEditCyEffDate").innerHTML).format("yyyy-MM-dd");

                            wsGroups.validate_payrol_cycle_dates(lblEditCyEffDate, PayCycletermination_date, pln_effective_date, pln_termination_date,
                                function getCycleUpSuccess(result) {
                                    if (result == "SUCCESS") {
                                        if (PayCycletermination_date != "") {
                                            wsGroups.termination_message(PayCycletermination_date, PlnCycleID, function getEditSuccess(result) {
                                                if (result == "SUCCESS") {
                                                    currentUpdatedControl = "<%= tblPayCycInsert.ClientID %>";
                                                $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                                                PageMethods.payroll_transactions(PlanId, CycTypId, rcbCycleTypCode, DayOfWeek, DayofMonth, DayOfMonthSemi, lblEditCyEffDate, PayCycletermination_date, pln_effective_date, pln_termination_date, PlnCycleID, Mode, PayrollCycleSaveSuccess, PayrollCycleSaveFailure);
                                            }
                                            else if (result == "PLAN_TERMED") {
                                                alert("You have terminated this plan.  Any payroll contributions made on or after this date will be deleted from the system when you save this record");
                                                currentUpdatedControl = "<%= tblPayCycInsert.ClientID %>";
                                                $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                                                PageMethods.payroll_transactions(PlanId, CycTypId, rcbCycleTypCode, DayOfWeek, DayofMonth, DayOfMonthSemi, lblEditCyEffDate, PayCycletermination_date, pln_effective_date, pln_termination_date, PlnCycleID, Mode, PayrollCycleSaveSuccess, PayrollCycleSaveFailure);
                                            }
                                            else {
                                                alert(result);
                                            }
                                        }, getfailure);
                                    }
                                    else {
                                        currentUpdatedControl = "<%= tblPayCycInsert.ClientID %>";
                                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                                            PageMethods.payroll_transactions(PlanId, CycTypId, rcbCycleTypCode, DayOfWeek, DayofMonth, DayOfMonthSemi, lblEditCyEffDate, PayCycletermination_date, pln_effective_date, pln_termination_date, PlnCycleID, Mode, PayrollCycleSaveSuccess, PayrollCycleSaveFailure);
                                        }
                                    }
                                    else {
                                        alert(result);
                                    }

                                }, getfailure);
                        }
                    }

                    return false;
                }

                function getfailure(result) {
                    alert(result.get_message());
                }

                function PayrollCycleSaveSuccess(result) {
                    if (result == "SUCCESS") {
                        document.getElementById("<%= tblPayCycInsert.ClientID %>").style.display = 'none';
                        document.getElementById("<%= tblPayCycContent.ClientID %>").style.display = '';
                        BindFlexPayrollCycle();
                    }
                    else {
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result);
                    }

                }

                function PayrollCycleSaveFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                }

                function imgFlexCancel_OnClientClick(sender) {
                    //  validatePayrolCycle = "Y";
                    document.getElementById("<%= tblPayCycInsert.ClientID %>").style.display = 'none';
                    document.getElementById("<%= tblPayCycContent.ClientID %>").style.display = '';
                    return false;
                }


                function rbPayrolSchedule_OnClientClicked(sender, args) {
                    var planrowIndex = sender.get_element().parentElement.parentElement.rowIndex - 1;
                    $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_dataItems()[planrowIndex].set_selected(true);
                    document.getElementById("<%=ucPlanPayrollSchedule.ClientID %>_hfPayCyId").value = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("PlnCycleID");
                    ucPlanPayrollSchedule();
                }

                function rgPaid_OnGridCreated(sender, args) {
                    if ($find("<%= rgPlnPayrolCycle.ClientID %>") != null) {
                        var rgPlnPayrolCycleScrollArea = $find("<%= rgPlnPayrolCycle.ClientID %>").GridDataDiv;
                        var rgPlnPayrolCycledataHeight = $find("<%= rgPlnPayrolCycle.ClientID %>").get_masterTableView().get_element().clientHeight;
                    }

                    if ($find("<%= rgPlanFlexBenefits.ClientID %>") != null) {
                        var rgPlanFlexBenefitsScrollArea = $find("<%= rgPlanFlexBenefits.ClientID %>").GridDataDiv;
                        var rgPlanFlexBenefitsDataHeight = $find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().get_element().clientHeight;
                    }

                    if ($find("<%= rgPaidPlnTypes.ClientID %>") != null) {
                        var rgPaidPlnTypesScrollArea = $find("<%= rgPaidPlnTypes.ClientID %>").GridDataDiv;
                        var rgPaidPlnTypesDataHeight = $find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView().get_element().clientHeight;
                    }

                    if ($find("<%= rgPaidInelCodes.ClientID %>") != null) {
                        var rgPaidInelCodesScrollArea = $find("<%= rgPaidInelCodes.ClientID %>").GridDataDiv;
                        var rgPaidInelCodesDataHeight = $find("<%= rgPaidInelCodes.ClientID %>").get_masterTableView().get_element().clientHeight;
                    }

                    if (rgPlnPayrolCycleScrollArea != null) {
                        if (75 > rgPlnPayrolCycledataHeight) {
                            rgPlnPayrolCycleScrollArea.style.height = rgPlnPayrolCycledataHeight + 17 + "px";
                        }
                        else {
                            rgPlnPayrolCycleScrollArea.style.height = "75px";
                        }
                    }

                    if (rgPlanFlexBenefitsScrollArea != null) {
                        if (75 > rgPlanFlexBenefitsDataHeight) {
                            rgPlanFlexBenefitsScrollArea.style.height = rgPlanFlexBenefitsDataHeight + 17 + "px";
                        }
                        else {
                            rgPlanFlexBenefitsScrollArea.style.height = "75px";
                        }
                    }

                    if (rgPaidPlnTypesScrollArea != null) {
                        if (75 > rgPaidPlnTypesDataHeight) {
                            rgPaidPlnTypesScrollArea.style.height = rgPaidPlnTypesDataHeight + 17 + "px";
                        }
                        else {
                            rgPaidPlnTypesScrollArea.style.height = "75px";
                        }
                    }

                    if (rgPaidInelCodesScrollArea != null) {
                        if (75 > rgPaidInelCodesDataHeight) {
                            rgPaidInelCodesScrollArea.style.height = rgPaidInelCodesDataHeight + 17 + "px";
                        }
                        else {
                            rgPaidInelCodesScrollArea.style.height = "75px";
                        }
                    }
                }

                function rgPlanFlexBenefits_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfFlexBenId.ClientID %>").value == args.get_item().get_dataItem().PlnFlxBenID) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                        document.getElementById("<%= hfFlexBenId.ClientID %>").value = "";
                    }
                }

                function rgPlanFlexBenefits_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var editedIndex = args.get_commandArgument();
                    if (args.get_commandName() == "InitInsert") {
                        document.getElementById("<%= hfFlexBen.ClientID %>").value = "INSERT";
                        document.getElementById("<%= lblEditFlexType.ClientID %>").innerHTML = '';
                        document.getElementById("<%= lblEditFlexType.ClientID %>").style.display = 'none';
                        $find("<%= rcbFlexType.ClientID %>").clearSelection();
                        $find("<%= rcbFlexType.ClientID %>").set_visible(true);
                        $find("<%= rntbMaxAmt.ClientID %>").set_value(0);
                        $find("<%= rntbExtDosDays.ClientID %>").set_value(0);
                        $find("<%= rntbExtSubmDays.ClientID %>").set_value(0);
                        $find("<%= rntbPrcsOrder.ClientID %>").set_value(0);
                        $find("<%= rcbAccAssign.ClientID %>").clearSelection();
                        $find("<%= rcbAccAssign.ClientID %>").findItemByValue("D").select();
                        $find("<%= rcbMaxUnit.ClientID %>").clearSelection();
                        $find("<%= rcbMaxUnit.ClientID %>").findItemByValue("ANNUAL").select();
                        $find("<%= rcbRecMethod.ClientID %>").findItemByValue("CONTRIBUTION").select();

                        document.getElementById("<%= cbFlexIntFlag.ClientID %>").checked = false;
                        document.getElementById("<%= cbAlwContriFlg.ClientID %>").checked = true;
                        document.getElementById("<%= cbAlwOverdrFlg.ClientID %>").checked = false;
                        document.getElementById("<%= cbAlwRollFlg.ClientID %>").checked = false;
                        document.getElementById("<%= cbAlwDiffFlg.ClientID %>").checked = true;
                        document.getElementById("<%= cbDebitCrd.ClientID %>").checked = false;


                        $find("<%= rwFlexBenefit.ClientID %>").set_title("Add Flex Benefit:");
                        $find("<%= rwFlexBenefit.ClientID %>").show();
                    }
                    else if (args.get_commandName() == "Edit") {
                        var DataItems = $find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()]
                        var FlxBenId = $find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().get_dataItems(0)[args.get_commandArgument()].getDataKeyValue("FlxBenId");
                        document.getElementById("<%= hfFlexBen.ClientID %>").value = "UPDATE";
                        var rcbFlexType = $find("<%= rcbFlexType.ClientID %>")
                        rcbFlexType.set_text(DataItems.get_dataItem()["FlexBenCode"]);
                        rcbFlexType.set_value(FlxBenId);
                        $find("<%= rcbFlexType.ClientID %>").set_visible(false);
                        document.getElementById("<%= rfvFlexType.ClientID %>").style.display = 'none';
                        document.getElementById("<%= lblFlxTyp.ClientID %>").style.display = 'none';
                        document.getElementById("<%= lblEditFlexType.ClientID %>").innerHTML = DataItems.get_dataItem()["FlexBenCode"];
                        document.getElementById("<%= lblEditFlexType.ClientID %>").style.display = '';

                        $find("<%= rntbMaxAmt.ClientID %>").set_value(DataItems.get_dataItem()["MaxAmount"]);
                        $find("<%= rcbMaxUnit.ClientID %>").findItemByValue(DataItems.get_dataItem()["MaxUnit"]).select();
                        $find("<%= rcbRecMethod.ClientID %>").findItemByValue(DataItems.get_dataItem()["ReconcileMethod"]).select();
                        if (DataItems.get_dataItem()["FlxIntgrtnFlag"] == true) {
                            document.getElementById("<%= cbFlexIntFlag.ClientID %>").checked = true
                        }
                        else {
                            document.getElementById("<%= cbFlexIntFlag.ClientID %>").checked = false
                        }

                        if (DataItems.get_dataItem()["AutoContFlag"] == true) {
                            document.getElementById("<%= cbAlwContriFlg.ClientID %>").checked = true
                        }
                        else {
                            document.getElementById("<%= cbAlwContriFlg.ClientID %>").checked = false
                        }

                        if (DataItems.get_dataItem()["AllowOvrDrftFlag"] == true) {
                            document.getElementById("<%= cbAlwOverdrFlg.ClientID %>").checked = true
                        }
                        else {
                            document.getElementById("<%= cbAlwOverdrFlg.ClientID %>").checked = false
                        }

                        if (DataItems.get_dataItem()["AllowRolOvrFlag"] == true) {
                            document.getElementById("<%= cbAlwRollFlg.ClientID %>").checked = true
                        }
                        else {
                            document.getElementById("<%= cbAlwRollFlg.ClientID %>").checked = false
                        }

                        if (DataItems.get_dataItem()["AllowDifCycFlag"] == true) {
                            document.getElementById("<%= cbAlwDiffFlg.ClientID %>").checked = true
                        }
                        else {
                            document.getElementById("<%= cbAlwDiffFlg.ClientID %>").checked = false
                        }

                        if (DataItems.get_dataItem()["DebitCardIntFlag"] == true) {
                            document.getElementById("<%= cbDebitCrd.ClientID %>").checked = true
                        }
                        else {
                            document.getElementById("<%= cbDebitCrd.ClientID %>").checked = false
                        }

                        $find("<%= rntbExtDosDays.ClientID %>").set_value(DataItems.get_dataItem()["ExtDosDays"]);
                        $find("<%= rntbExtSubmDays.ClientID %>").set_value(DataItems.get_dataItem()["ExtSubmsnDays"]);
                        $find("<%= rntbPrcsOrder.ClientID %>").set_value(DataItems.get_dataItem()["ProcessOrder"]);
                        $find("<%= rcbAccAssign.ClientID %>").findItemByText(DataItems.get_dataItem()["AcceptAssgnmt"]).select();
                        $find("<%= rwFlexBenefit.ClientID %>").set_title("Edit Flex Benefit: " + DataItems.get_dataItem()["FlexBenCode"]);
                        var selectedItemIndex = $find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex();
                        if (selectedItemIndex != editedIndex) {
                            $find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().clearSelectedItems();
                            document.getElementById("<%= hfFlexBenMode.ClientID %>").value = "EDIT"
                            $find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().get_dataItems()[editedIndex].set_selected(true);
                        }
                        else {
                            showFlexBenWindow();
                        }
                    }
                    else if (args.get_commandName() == "Delete") {
                        var FlexBenCode = $find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().get_dataItems(0)[args.get_commandArgument()].get_dataItem()["FlexBenCode"];
                        var PlnFlxBenID = $find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().get_dataItems(0)[args.get_commandArgument()].getDataKeyValue("PlnFlxBenID");
                        if (confirm("Are you sure you want to delete the Flex Benefit Type -" + FlexBenCode + "?") == true) {
                            currentUpdatedControl = "<%= tblFlexPlan.ClientID %>";
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                            PageMethods.insert_update_delete_flex_benefits("", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", PlnFlxBenID, "DELETE", FlexBenSaveSuccess, FlexBenSaveFailure)
                        }
                    }

                    else if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "RebindGrid") {
                        currentUpdatedControl = "<%= tblFlexPlan.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        if ($find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            BindFlexBenefits();
                        }
                        else {
                            BindEmptyFlexBenGrid();
                        }
                    }
                }

                function showFlexBenWindow() {
                    $find("<%= rcbFlexType.ClientID %>").set_visible(false);
                    document.getElementById("<%= rfvFlexType.ClientID %>").style.display = 'none';
                    document.getElementById("<%= lblFlxTyp.ClientID %>").style.display = 'none';
                    $find("<%= rwFlexBenefit.ClientID %>").show();
                    document.getElementById("<%= hfFlexBenMode.ClientID %>").value = "";
                }

                function rgPlanFlexBenefits_OnRowSelected(sender, args) {
                    if (currentUpdatedControl == "") {
                        currentUpdatedControl = "<%= tblFlexPlan.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                    }
                    BindFlexPlanTypeGrid();
                    BindPaidInelCodeGrid();
                }

                function imgFlxBenSave_OnClientClicking(sender) {
                    var pln_flx_ben_id;
                    var FlexMode;
                    var credit_card_payment_flag = false;
                    if (!Page_ClientValidate("vgPlanFlexBene")) {
                        Page_BlockSubmit = false;
                        return false;
                    }
                    else {
                        currentUpdatedControl = "<%= tblFlexBenCont.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        var PlanId = $find("rgPlans").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("pln_id");
                        var rcbFlexType = $find("<%= rcbFlexType.ClientID %>").get_value();
                        var rntbMaxAmt = $find("<%= rntbMaxAmt.ClientID %>").get_value();
                        var rcbMaxUnit = $find("<%= rcbMaxUnit.ClientID %>").get_value();
                        var rcbRecMethod = $find("<%= rcbRecMethod.ClientID %>").get_value();
                        var cbFlexIntFlag = document.getElementById("<%= cbFlexIntFlag.ClientID %>").checked;
                        var cbAlwContriFlg = document.getElementById("<%= cbAlwContriFlg.ClientID %>").checked;
                        var cbAlwOverdrFlg = document.getElementById("<%= cbAlwOverdrFlg.ClientID %>").checked;
                        var cbAlwRollFlg = document.getElementById("<%= cbAlwRollFlg.ClientID %>").checked;
                        var cbAlwDiffFlg = document.getElementById("<%= cbAlwDiffFlg.ClientID %>").checked;
                        var cbDebitCrd = document.getElementById("<%= cbDebitCrd.ClientID %>").checked;
                        var rntbExtDosDays = $find("<%= rntbExtDosDays.ClientID %>").get_value();
                        var rntbExtSubmDays = $find("<%= rntbExtSubmDays.ClientID %>").get_value();
                        var rntbPrcsOrder = $find("<%= rntbPrcsOrder.ClientID %>").get_value();
                        var rcbAccAssign = $find("<%= rcbAccAssign.ClientID %>").get_value();
                        FlexMode = document.getElementById("<%= hfFlexBen.ClientID %>").value
                        if (FlexMode == "UPDATE") {
                            pln_flx_ben_id = $find("<%= rgPlanFlexBenefits.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("PlnFlxBenID");
                            credit_card_payment_flag = $find("rwFlex_C_rgPlanFlexBenefits").get_masterTableView().get_selectedItems()[0].get_dataItem().CreditCardIntFlag;
                        }
                        else {
                            pln_flx_ben_id = ""
                        }
                        PageMethods.insert_update_delete_flex_benefits(PlanId, rcbFlexType, rntbMaxAmt, rcbMaxUnit, cbFlexIntFlag, cbAlwDiffFlg, cbAlwContriFlg, cbAlwOverdrFlg, cbAlwRollFlg, rntbExtDosDays, rntbExtSubmDays, rcbRecMethod, cbDebitCrd, credit_card_payment_flag, rcbAccAssign, rntbPrcsOrder, pln_flx_ben_id, FlexMode, FlexBenSaveSuccess, FlexBenSaveFailure)
                    }
                    return false;
                }

                function FlexBenSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwFlexBenefit.ClientID %>").close();
                        document.getElementById("<%= hfFlexBenId.ClientID %>").value = result.split("|")[1];
                        selectFirstItemFlxBen = "N";
                        BindFlexBenefits();
                    }
                    else {
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = '';
                        alert(result.split("|")[1]);
                    }
                }

                function FlexBenSaveFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = '';
                    alert(result.get_message());
                }

                function imgFlxBenCancel_OnClientClicked(sender) {
                    $find("<%= rwFlexBenefit.ClientID %>").close();
                    return false;
                }

                function rgPaidPlnTypes_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfPlanTypeSelectId.ClientID %>").value == args.get_item().get_dataItem().PlnFlxBenID) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function rgPaidPlnTypes_OnCommand(sender, args) {
                    var EditIndex = args.get_commandArgument();
                    args.set_cancel(true);
                    if (args.get_commandName() == "InitInsert") {
                        if ($find("<%= rgPlanFlexBenefits.ClientId %>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please add or select Flex Benefit");
                            return false;
                        }
                        else {
                            document.getElementById("<%= hfPlnTypMode.ClientID %>").value = "INSERT";
                            $find("<%= rcbPaidPlnTypes.ClientId %>").set_visible(true);
                            $find("<%= rcbPaidPlnTypes.ClientId %>").clearSelection();
                            document.getElementById("<%= lblPaidPln.ClientID %>").style.display = '';
                            document.getElementById("<%= rfvPaidPlanTyp.ClientID %>").style.display = '';
                            document.getElementById("<%= lblEditPlanType.ClientID %>").style.display = 'none';
                            document.getElementById("<%= lblEditPlanType.ClientID %>").innerHTML = '';
                            document.getElementById("<%= lblEditPlanDesc.ClientID %>").innerHTML = '';
                            document.getElementById("<%= cbAllowDeductible.ClientId %>").checked = true;
                            document.getElementById("<%= cbAllowCopay.ClientId %>").checked = true;
                            $find("<%= rwFlexPlanTypes.ClientID %>").set_title("Add Paid Plan Type: ")
                            $find("<%= rwFlexPlanTypes.ClientID %>").show();
                        }
                    }

                    else if (args.get_commandName() == "Edit") {
                        $find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView().clearSelectedItems();
                        $find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView().get_dataItems()[EditIndex].set_selected(true);
                        var DataItems = $find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()]
                        document.getElementById("<%= hfPlnTypMode.ClientID %>").value = "UPDATE";
                        var PlnTypCode = $find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView().get_dataItems(0)[EditIndex].get_dataItem()["PlnTypCode"];
                        var PlnTypId = $find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("PlnTypId");
                        $find("<%= rcbPaidPlnTypes.ClientId %>").set_text(PlnTypCode);
                        $find("<%= rcbPaidPlnTypes.ClientId %>").set_value(PlnTypId);
                        $find("<%= rcbPaidPlnTypes.ClientId %>").set_visible(false);
                        $find("<%= rcbPaidPlnTypes.ClientId %>").get_element().style.display = 'none';

                        document.getElementById("<%= lblPaidPln.ClientID %>").style.display = 'none';
                        document.getElementById("<%= rfvPaidPlanTyp.ClientID %>").style.display = 'none';
                        if (DataItems.get_dataItem()["AllowCopay"] == true) {
                            document.getElementById("<%= cbAllowCopay.ClientId %>").checked = true;
                        }
                        else {
                            document.getElementById("<%= cbAllowCopay.ClientId %>").checked = false;
                        }

                        if (DataItems.get_dataItem()["AllowDedble"] == true) {
                            document.getElementById("<%= cbAllowDeductible.ClientId %>").checked = true;
                        }
                        else {
                            document.getElementById("<%= cbAllowDeductible.ClientId %>").checked = false;
                        }
                        document.getElementById("<%= lblEditPlanType.ClientID %>").innerHTML = $find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView().get_dataItems(0)[EditIndex].get_dataItem()["PlnTypCode"];
                        document.getElementById("<%= lblEditPlanDesc.ClientID %>").innerHTML = $find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView().get_dataItems(0)[EditIndex].get_dataItem()["Description"];
                        document.getElementById("<%= lblEditPlanType.ClientID %>").style.display = '';
                        $find("<%= rwFlexPlanTypes.ClientID %>").set_title("Edit Paid Plan Type: " + PlnTypCode)
                        $find("<%= rwFlexPlanTypes.ClientID %>").show();
                    }

                    else if (args.get_commandName() == "Delete") {
                        var PlnTypCode = $find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView().get_dataItems(0)[EditIndex].get_dataItem()["PlnTypCode"];
                        var flx_ben_typ_id = $find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView().get_dataItems(0)[args.get_commandArgument()].getDataKeyValue("FlxBenTypId");
                        if (confirm("Are you sure you want to delete the Plan Type -" + PlnTypCode + "?") == true) {
                            currentUpdatedControl = "<%= tblPaidPlan.ClientID %>";
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                            PageMethods.insert_update_delete_plan_types("", "", "", "", flx_ben_typ_id, "DELETE", PlanTypeSaveSuccess, PlanTypeSaveFailure)
                        }
                    }

                    else if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "RebindGrid") {
                        currentUpdatedControl = "<%= tblPaidPlan.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        ValidatFlexPlanAjax = "Y";
                        if ($find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            BindFlexPlanTypeGrid();
                        }
                        else {
                            BindEmptyFlexPlanTypGrid();
                        }
                    }
                }


                function imgPlnTypeSave_OnClientClicking(sender) {
                    if (!Page_ClientValidate("vgPaidPlnTypes")) {
                        Page_BlockSubmit = false;
                        return false;
                    }
                    else {
                        currentUpdatedControl = "<%= tblPlnTypDtl.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        var rcbPaidPlnTypes = $find("<%= rcbPaidPlnTypes.ClientId %>");
                        var cbAllowCopay = document.getElementById("<%= cbAllowCopay.ClientId %>").checked
                        var cbAllowDeductible = document.getElementById("<%= cbAllowDeductible.ClientId %>").checked
                        var pln_flx_ben_id = $find("<%= rgPlanFlexBenefits.ClientId %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("PlnFlxBenID");
                        var PlanTypMode = document.getElementById("<%= hfPlnTypMode.ClientId %>").value;

                        if (PlanTypMode == "UPDATE") {
                            var PlnTypId = $find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("PlnTypId");
                            var flx_ben_typ_id = $find("<%= rgPaidPlnTypes.ClientID %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("FlxBenTypId");
                        }
                        else {
                            var flx_ben_typ_id = '';
                            var PlnTypId = rcbPaidPlnTypes.get_value();
                        }
                        PageMethods.insert_update_delete_plan_types(PlnTypId, cbAllowCopay, cbAllowDeductible, pln_flx_ben_id, flx_ben_typ_id, PlanTypMode, PlanTypeSaveSuccess, PlanTypeSaveFailure)
                    }
                    return false;
                }

                function imgPlnTypeCancel_OnClientClicked(sender) {
                    $find("<%= rwFlexPlanTypes.ClientID %>").close();
                    return false;
                }


                function PlanTypeSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwFlexPlanTypes.ClientID %>").close();
                        ValidatFlexPlanAjax = "Y";
                        document.getElementById("<%= hfPlanTypeSelectId.ClientID %>").value = result.split("|")[1];
                        BindFlexPlanTypeGrid();
                    }
                    else {
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = '';
                        alert(result.split("|")[1]);
                    }
                }

                function PlanTypeSaveFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = '';
                    alert(result.get_message());
                }

                function rcbPaidPlnTypes_OnClientSelectedIndexChanged(sender, eventArgs) {
                    var senderID = sender.get_element().id;
                    if (sender.get_selectedItem() == null) {
                        document.getElementById(senderID.replace("rcbPaidPlnTypes", "lblEditPlanDesc")).innerHTML = "";
                    } else {
                        var lblPlnDescItem = sender.get_selectedItem().get_attributes().getAttribute("description");
                        document.getElementById(senderID.replace("rcbPaidPlnTypes", "lblEditPlanDesc")).innerHTML = lblPlnDescItem;
                    }
                }

                function rcbPaidIneCde_OnClientSelectedIndexChanged(sender, args) {
                    var senderID = sender.get_element().id;
                    if (sender.get_selectedItem() == null) {
                        document.getElementById(senderID.replace("rcbPaidIneCde", "lblCmtDes")).innerHTML = "";
                    } else {
                        var lblComment = sender.get_selectedItem().get_attributes().getAttribute("Comment");
                        document.getElementById(senderID.replace("rcbPaidIneCde", "lblCmtDes")).innerHTML = lblComment;
                    }
                }

                function rgPaidInelCodes_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "InitInsert") {
                        if ($find("<%= rgPlanFlexBenefits.ClientId %>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please add or select Flex Benefit");
                        }
                        else {
                            $find("<%= rcbPaidIneCde.ClientId %>").clearSelection();
                            document.getElementById("<%= lblCmtDes.ClientId %>").innerHTML = "";
                            $find("<%= rwInelCode.ClientID %>").show();
                        }
                    }
                    else if (args.get_commandName() == "Delete") {
                        var InelCode = $find("<%= rgPaidInelCodes.ClientID %>").get_masterTableView().get_dataItems(0)[args.get_commandArgument()].get_dataItem()["IneCode"];
                        var flx_ine_id = $find("<%= rgPaidInelCodes.ClientID %>").get_masterTableView().get_dataItems(0)[args.get_commandArgument()].getDataKeyValue("FlxIneId");
                        if (confirm("Are you sure you want to delete the Inel Code -" + InelCode + "?") == true) {
                            currentUpdatedControl = "<%= tb1PaidPlanInel.ClientID %>";
                            $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                            PageMethods.insert_delete_inel_codes("", "", flx_ine_id, "DELETE", PayableInelCodeSaveSuccess, PayableInelCodeSaveFailure)
                        }
                    }
                    else if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "RebindGrid") {
                        currentUpdatedControl = "<%= tb1PaidPlanInel.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        if ($find("<%= rgPaidInelCodes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            BindPaidInelCodeGrid();
                        }
                        else {
                            BindEmptyFlexIneCodeGrid();
                        }
                    }
                }

                function lnkInelComment_OnClientClick(sender) {
                    var CSRowIndex = sender.getAttribute("RowIndex");
                    $find("<%= rgPaidInelCodes.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgPaidInelCodes.ClientID %>").get_masterTableView().get_dataItems()[CSRowIndex].set_selected(true);
                    var comment = document.getElementById(sender.id).innerHTML;
                    $find("<%= rtbInelComment.ClientID %>").set_value(comment);
                    $find("<%=rwInelComment.ClientID %>").show();
                    return false;
                }


                function imgIneSave_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgPaidInelCodes")) {
                        Page_BlockSubmit = false;
                        return false;
                    }
                    else {
                        currentUpdatedControl = "<%= tblIneCode.ClientID %>";
                        $find("<%= ralpPlans.ClientID %>").show(currentUpdatedControl);
                        var Ine_id = $find("<%= rcbPaidIneCde.ClientId %>").get_value();
                        var pln_flx_ben_id = $find("<%= rgPlanFlexBenefits.ClientId %>").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("PlnFlxBenID");
                        PageMethods.insert_delete_inel_codes(Ine_id, pln_flx_ben_id, "", "INSERT", PayableInelCodeSaveSuccess, PayableInelCodeSaveFailure)
                    }

                    return false;
                }

                function PayableInelCodeSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfInelCodeeSelectId.ClientId %>").value = result.split("|")[1];
                        $find("<%= rwInelCode.ClientID %>").close();
                        BindPaidInelCodeGrid();
                    }
                    else {
                        $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result.split("|")[1]);
                        return false;
                    }
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    return false;
                }

                function PayableInelCodeSaveFailure(result) {
                    $find("<%= ralpPlans.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                }

                function imgIneCancel_OnClientClicked(sender, args) {
                    $find("<%= rwInelCode.ClientID %>").hide();
                    return false;
                }
                function rgPaidInelCodes_OnRowDataBound(sender, args) {
                    var lnkCSComment = args.get_item().findElement("lnkInelComment");
                    var lblCSComment = args.get_item().findElement("lblInelComment");

                    if (args.get_dataItem()["cment"].length > 20) {
                        if (lnkCSComment != null) {
                            lnkCSComment.innerHTML = args.get_dataItem()["cment"];
                            lnkCSComment.setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                            lnkCSComment.style.display = '';
                            lblCSComment.style.display = 'none';
                        }
                    }
                    else if (args.get_dataItem()["cment"].length < 20) {
                        if (lnkCSComment != null) {
                            lblCSComment.innerHTML = args.get_dataItem()["cment"]
                            lnkCSComment.setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                            lblCSComment.style.display = '';
                            lnkCSComment.style.display = 'none';
                        }
                    }
                    if (document.getElementById("<%= hfInelCodeeSelectId.ClientId %>").value == args.get_item().get_dataItem().FlxIneId) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function rbClose_OnClientClicking(sender, args) {
                    $find("<%= rwFlex.ClientID %>").close();
                   return false;
                }
              
            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpPlans" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampPlans" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpPlans" />
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="btnFrontHidden">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="divImage" LoadingPanelID="ralpPlans" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
                <telerik:AjaxSetting AjaxControlID="btnBackHidden">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="divImage" LoadingPanelID="ralpPlans" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadWindowManager ID="rwmPlans" runat="server" Localization-Cancel="No" Localization-OK="Yes"
            Skin="Web20">
        </telerik:RadWindowManager>
        <div>
            <table id="tblPlan" cellpadding="0" cellspacing="0" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td>
                        <asp:HiddenField ID="hfPlnIdToSelAttachment" runat="server" />
                        <asp:HiddenField ID="hfAttachmentId" runat="server" />
                        <asp:HiddenField ID="hfSelGrpId" runat="server" />
                        <asp:HiddenField ID="hfPlnId" runat="server" />
                        <asp:HiddenField ID="hfTermPlan" runat="server" />
                        <asp:HiddenField ID="hfFlx" runat="server" />
                        <asp:HiddenField ID="hfPlnCarSelectId" runat="server" />
                        <asp:HiddenField ID="hfPlnACASelectId" runat="server" />
                        <asp:HiddenField ID="hfPlnConSelectId" runat="server" />
                        <asp:HiddenField ID="hfPlnConInofSelectId" runat="server" />
                        <asp:HiddenField ID="hfMode" runat="server" />
                        <asp:HiddenField ID="hfFlexBenMode" runat="server" />
                        <asp:HiddenField ID="hfContactPtyID" runat="server" />
                        <asp:HiddenField ID="hfFlexBenId" runat="server" />
                        <asp:HiddenField ID="hfPlanTypeSelectId" runat="server" />
                        <asp:HiddenField ID="hfInelCodeeSelectId" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <table id="tblPlanDtl" runat="server" cellpadding="0" cellspacing="0" style="table-layout: fixed; 
                            width: 100%">
                            <tr>
                                <td valign="top" style="width: 4%">
                                    <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                        ToolTip="Search Group" TabIndex="0" Style="cursor: pointer" Width="20px" Height="20px"
                                        OnClientClick="return imgbtnFind_OnClientClick(this)" />
                                </td>
                                <td style="padding-left: 1%">
                                    <div>
                                        <table id="tblGroupDtl" runat="server" cellpadding="0" cellspacing="0" style="table-layout: fixed; 
                                            width: 95%">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgGroups" runat="server" AllowSorting="false" AutoGenerateColumns="False"
                                                        GridLines="None" Width="100%">
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="false" />
                                                            <ClientEvents OnCommand="function (){}" OnRowDataBound="rgGroups_OnRowDataBound" />
                                                        </ClientSettings>
                                                        <MasterTableView EditMode="InPlace" DataKeyNames="GrpID" ClientDataKeyNames="GrpID , GrpNum"
                                                            CommandItemDisplay="None" Width="100%">
                                                            <NoRecordsTemplate>
                                                                <div align="left" style="width: 100%">
                                                                    <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                                                        Width="150px" DropDownWidth="400px" OnClientSelectedIndexChanged="rcbPlnGroup_OnClientSelectedIndexChanged"
                                                                        OnClientKeyPressing="rcbPlnGroup_OnClientKeyPressing" OnClientSelectedIndexChanging="rcbPlnGroup_OnClientSelectedIndexChanging"
                                                                        OnClientItemsRequesting="rcbPlnGroup_OnClientItemsRequesting" OnClientItemsRequested="rcbPlnGroup_OnClientItemsRequested"
                                                                        EnableTextSelection="true" TabIndex="1" AutoPostBack="false" EnableLoadOnDemand="true"
                                                                        OnClientDropDownOpening="rcbPlnGroup_OnClientDropDownOpening" HighlightTemplatedItems="true"
                                                                        MarkFirstMatch="true" Filter="StartsWith">
                                                                        <HeaderTemplate>
                                                                            <table>
                                                                                <tr>
                                                                                    <td align="left" style="width: 80px;">
                                                                                        <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                                    </td>
                                                                                    <td align="left">
                                                                                        <asp:Label ID="lblGroupName" runat="server" Text="Name">
                                                                                        </asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </HeaderTemplate>
                                                                        <ClientItemTemplate>
                                                                           <table >
                                                                            <tr>
                                                                                <td align="left" style="width: 80px;">
                                                                                   #= Text #
                                                                                </td>
                                                                                <td align="left" >
                                                                                    #= Attributes.name #     
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                        </ClientItemTemplate>
                                                                        <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                                                                        </WebServiceSettings>
                                                                    </telerik:RadComboBox>
                                                                </div>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridTemplateColumn DataField="grp_num" UniqueName="grp_num" HeaderText="Group Num"
                                                                    HeaderStyle-Font-Bold="true">
                                                                    <ItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                                                            OnClientSelectedIndexChanging="rcbPlnGroup_OnClientSelectedIndexChanging" Width="150px"
                                                                            DropDownWidth="400px" OnClientItemsRequested="rcbPlnGroup_OnClientItemsRequested"
                                                                            OnClientKeyPressing="rcbPlnGroup_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbPlnGroup_OnClientSelectedIndexChanged"
                                                                            OnClientItemsRequesting="rcbPlnGroup_OnClientItemsRequesting" OnClientDropDownOpening="rcbPlnGroup_OnClientDropDownOpening"
                                                                            TabIndex="1" AutoPostBack="false" EnableLoadOnDemand="true" Filter="StartsWith"
                                                                            EnableTextSelection="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                            <HeaderTemplate>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td align="left" style="width: 80px;">
                                                                                            <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left">
                                                                                            <asp:Label ID="lblGroupName" runat="server" Text="Name">
                                                                                            </asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </HeaderTemplate>
                                                                            <ClientItemTemplate>
                                                                              <table>
                                                                                <tr>
                                                                                    <td align="left" style="width: 80px;">
                                                                                       #= Text #
                                                                                    </td>
                                                                                    <td align="left" >
                                                                                        #= Attributes.name #     
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                            </ClientItemTemplate>
                                                                            <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                                                                            </WebServiceSettings>
                                                                        </telerik:RadComboBox>
                                                                    </ItemTemplate>
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="17%" Wrap="false" />
                                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="17%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridBoundColumn DataField="Name" FilterControlAltText="Filter Name  column"
                                                                    AutoPostBackOnFilter="true" HeaderText="Group" SortExpression="Name" UniqueName="name">
                                                                    <HeaderStyle Width="280px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                    <ItemStyle Width="280px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridCheckBoxColumn DataField="SchoolFlag" HeaderText="School?" UniqueName="SchFlag"
                                                                    HeaderStyle-Font-Bold="true" Display="true">
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="5%" Wrap="false" />
                                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="5%" />
                                                                </telerik:GridCheckBoxColumn>
                                                                <telerik:GridCheckBoxColumn DataField="k_12_flag" HeaderText="K-12?" UniqueName="K12Flag"
                                                                    HeaderStyle-Font-Bold="true" Display="true">
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="5%" Wrap="false" />
                                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="5%" />
                                                                </telerik:GridCheckBoxColumn>
                                                                <telerik:GridCheckBoxColumn DataField="CorpFlag" HeaderText="Corporate?" UniqueName="CorporateFlag"
                                                                    HeaderStyle-Font-Bold="true" Display="true">
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="5%" Wrap="false" />
                                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="5%" />
                                                                </telerik:GridCheckBoxColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                                                </td>
                                            </tr>
                                        </table>
                                    </div>
                                </td>
                            </tr>
                            <tr>
                                <td style="padding-top: 1px;" colspan="2">
                                    <telerik:RadGrid ID="rgPlans" runat="server" CellSpacing="0" GridLines="None" AllowSorting="True"
                                        Width="100%" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                        PagerStyle-AlwaysVisible="true" AllowPaging="true" PageSize="10" AutoGenerateColumns="False"
                                        AllowFilteringByColumn="true">
                                        <PagerStyle Mode="NumericPages" />
                                        <GroupingSettings CaseSensitive="false" />
                                        <ValidationSettings ValidationGroup="vgPlans" />
                                        <ClientSettings EnablePostBackOnRowClick="false">
                                            <Selecting AllowRowSelect="true" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                            <ClientEvents OnCommand="rgPlan_OnCommand" OnRowDataBound="rgPlans_OnRowDataBound"
                                                OnRowSelected="rgPlans_OnRowSelected" OnRowSelecting="rgPlan_OnRowSelecting"
                                                OnRowClick="rgPlan_OnRowClick" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="pln_id" AllowMultiColumnSorting="true"
                                            InsertItemPageIndexAction="ShowItemOnFirstPage" Width="100%" ClientDataKeyNames=" pln_num, id_card_front, id_card_back, pln_id,pln_typ_id,pln_fnd_id,pln_typ_code,termination_date,effective_date"
                                            CommandItemDisplay="Top">
                                            <CommandItemTemplate>
                                                <table id="tb1PlanTemplate" runat="server" width="100%">
                                                    <tr>
                                                        <td style="width: 20px">
                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                ToolTip="Add Plan" OnClientClick="return imgAddPlan_onClientClick(this);" CommandName="InitInsert" />
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddPlan_onClientClick(this);"
                                                                CommandName="InitInsert" Text="Add Plan "></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                            <asp:LinkButton ID="lnkPlanClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkPlanClrFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                            <asp:LinkButton ID="lnkPlanShowFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkPlanShowFilter_OnClientClick(this);"
                                                                CommandName="ShowFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgPlnRefresh_OnClientClick(this);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                    InsertText="Save" UpdateText="Update">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                        Width="60px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="60px" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridTemplateColumn HeaderText="" UniqueName="PlanAttachment" AllowFiltering="false">
                                                    <ItemTemplate>
                                                        <asp:ImageButton ID="imgPlanAttachment" runat="server" ToolTip="Attachments" ImageUrl="~/Picture/paper_clip.png"
                                                            CommandName="PlnAttachment" Width="18px" Height="18px" OnClientClick="return imgPlnAttach_OnClientClick(this);" />
                                                    </ItemTemplate>
                                                    <HeaderStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn HeaderText="Type" SortExpression="pln_typ_code" DataField="pln_typ_code"
                                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                    UniqueName="pln_typ_code">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPlanTypes" SkinID="NoBold" runat="server" />
                                                        <asp:LinkButton ID="lnkFlex" runat="server" ForeColor="#0000ff" OnClientClick="return lnkFlex_OnClientClick(this);"></asp:LinkButton>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                        Width="100px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="pln_num" FilterControlAltText="Filter pln_num  column"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                    HeaderText="Plan Num" SortExpression="pln_num" UniqueName="pln_num">
                                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="pln_fnd_typ_code" FilterControlAltText="Filter pln_fnd_typ_code  column"
                                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Funding Type"
                                                    CurrentFilterFunction="StartsWith" SortExpression="pln_fnd_typ_code" UniqueName="PlanFund">
                                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="rate_schedule_type" FilterControlAltText="Filter rate_schedule_type  column"
                                                    AutoPostBackOnFilter="true" HeaderText="Rate Type" SortExpression="rate_schedule_type"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%" UniqueName="RateSche">
                                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridDateTimeColumn DataField="effective_date" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                                    FilterControlWidth="70%" HeaderStyle-Width="120px" DataType="System.DateTime"
                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                    SortExpression="effective_date" FilterDateFormat="MM-dd-yyyy" UniqueName="effective_date"
                                                    ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                                    ItemStyle-Wrap="false">
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridDateTimeColumn DataField="termination_date" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                    FilterControlWidth="70%" HeaderStyle-Width="120px" DataType="System.DateTime"
                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                    SortExpression="termination_date" FilterDateFormat="MM-dd-yyyy" UniqueName="termination_date"
                                                    ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                                    ItemStyle-Wrap="false">
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description  column"
                                                    AutoPostBackOnFilter="true" HeaderText="Description" SortExpression="description"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="90%" UniqueName="description">
                                                    <HeaderStyle Width="370px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                    <ItemStyle Width="370px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="cerpass_grp_num" FilterControlAltText="Filter cerpass_grp_num"
                                                    AutoPostBackOnFilter="true" HeaderText="Cerpass Group Num" SortExpression="cerpass_grp_num"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%" UniqueName="Cergrpnum">
                                                    <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="false"/>
                                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn HeaderText="Card" DataField="id_card_front" UniqueName="id_card_front" HeaderStyle-Font-Bold="true">
                                                    <ItemTemplate>
                                                        <asp:LinkButton ID="lnkFrontImage" runat="server" ForeColor="Blue" Text="Front" OnClientClick="return lnkFrontImage_OnClientClick(this, 'lnkFrontImage');"></asp:LinkButton>
                                                    </ItemTemplate>
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="80px" Wrap="false" />
                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="80px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="id_card_back" UniqueName="id_card_back">
                                                    <ItemTemplate>
                                                        <asp:LinkButton ID="lnkBackImage" runat="server" ForeColor="Blue" Text="Back" OnClientClick="return lnkBackImage_OnClientClick(this,'lnkBackImage');"></asp:LinkButton>
                                                    </ItemTemplate>
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="80px" Wrap="false" />
                                                    <HeaderStyle Width="80px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn HeaderText="Secondary Insurance?" HeaderStyle-Font-Bold="true" DataField="secondary_insurance_flag"
                                                    UniqueName="secondary_insurance_flag" Display="true" SortExpression="secondary_insurance_flag">
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="150px" Wrap="false"/>
                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="150px" Wrap="false"/>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbSecondary" runat="server" Enabled="false"/>
                                                    </ItemTemplate>
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbSecondaryIns" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("secondary_insurance_flag").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbSecondaryIns_OnClientSelectedIndexChanged" Width="100%"
                                                            MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbSecondaryIns" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbSecondaryIns_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("secondary_insurance_flag", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("secondary_insurance_flag", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridCheckBoxColumn DataField="id_card_flag" HeaderText="ID Card?" UniqueName="id_card_flag"
                                                    HeaderStyle-Font-Bold="true" Display="true">
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="80px" Wrap="false" />
                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="80px" />
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbIDCardFlg" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("id_card_flag").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbIDCardFlg_OnClientSelectedIndexChanged" Width="100%"
                                                            MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbIDCardFlg" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbIDCardFlg_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("id_card_flag", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("id_card_flag", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                </telerik:GridCheckBoxColumn>
                                                <telerik:GridCheckBoxColumn DataField="aca_reporting_flag" HeaderText="ACA Rep?"
                                                    UniqueName="aca_reporting_flag" HeaderStyle-Font-Bold="true" Display="true">
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="80px" Wrap="false" />
                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="80px" />
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbACARepflag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("aca_reporting_flag").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbACARepflag_OnClientSelectedIndexChanged" Width="100%"
                                                            MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbACARepflag" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbACARepflag_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("aca_reporting_flag", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("aca_reporting_flag", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                </telerik:GridCheckBoxColumn>
                                                <telerik:GridCheckBoxColumn DataField="salary_required_flag" HeaderText="Salary Req?"
                                                    UniqueName="salary_required_flag" CurrentFilterFunction="StartsWith" HeaderStyle-Font-Bold="true"
                                                    Display="true">
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" Wrap="false" />
                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbSalReqFlg" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("salary_required_flag").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbSalReqFlg_OnClientSelectedIndexChanged" Width="100%"
                                                            MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbSalReqFlg" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbSalReqFlg_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("salary_required_flag", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("salary_required_flag", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                </telerik:GridCheckBoxColumn>
                                                <telerik:GridBoundColumn DataField="age_determination_type" FilterControlAltText="Filter age_determination_type  column"
                                                    AutoPostBackOnFilter="true" HeaderText="Age Determination" SortExpression="age_determination_type"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="80%" UniqueName="age_determination_type">
                                                    <HeaderStyle Width="220px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                    <ItemStyle Width="220px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbAgeDeterType" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("age_determination_type").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbAgeDeterType_OnClientSelectedIndexChanged" Width="100%"
                                                            MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Rate based on Insured DOB" Value="I" />
                                                                <telerik:RadComboBoxItem Text="Rate based on Dependant DOB" Value="D" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbAgeDeterType" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbAgeDeterType_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("age_determination_type", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("age_determination_type", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                </telerik:GridBoundColumn>
                                                <telerik:GridCheckBoxColumn DataField="non_billable_flag" HeaderText="Not Billed?"
                                                    FilterControlWidth="70%" SortExpression="non_billable_flag" FilterControlAltText="Filter non_billable_flag column"
                                                    UniqueName="non_billable_flag" CurrentFilterFunction="StartsWith" HeaderStyle-Font-Bold="true"
                                                    Display="true">
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="80px" Wrap="false" />
                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="80px" />
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbBillFlg" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("non_billable_flag").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbBillFlg_OnClientSelectedIndexChanged" Width="100%"
                                                            MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbBillFlg" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbBillFlg_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("non_billable_flag", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("non_billable_flag", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                </telerik:GridCheckBoxColumn>
                                                <telerik:GridBoundColumn DataField="policy_number" FilterControlAltText="Filter policy_number  column"
                                                    AutoPostBackOnFilter="true" HeaderText="Policy Num" SortExpression="policy_number"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="80%" UniqueName="policy_number">
                                                    <HeaderStyle Width="220px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                    <ItemStyle Width="220px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="portal_description" FilterControlAltText="Filter portal_description column"
                                                    AutoPostBackOnFilter="true" HeaderText="Portal Description" SortExpression="portal_description"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="85%" UniqueName="portal_description">
                                                    <HeaderStyle Width="280px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                    <ItemStyle Width="280px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="external_pln_num" FilterControlAltText="Filter external_pln_num column"
                                                    AutoPostBackOnFilter="true" HeaderText="External Pln Num" SortExpression="external_pln_num"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="75%" UniqueName="external_pln_num">
                                                    <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                    <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridCheckBoxColumn DataField="portal_enroll_flag" HeaderText="Portal Enroll?"
                                                    FilterControlWidth="70%" SortExpression="portal_enroll_flag" FilterControlAltText="Filter portal_enroll_flag column"
                                                    UniqueName="portal_enroll_flag" CurrentFilterFunction="StartsWith" HeaderStyle-Font-Bold="true"
                                                    Display="true">
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="110px" Wrap="false" />
                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="110px" />
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbPortEnFlg" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("portal_enroll_flag").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbPortEnFlg_OnClientSelectedIndexChanged" Width="100%"
                                                            MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbPortEnFlg" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbPortEnFlg_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("portal_enroll_flag", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("portal_enroll_flag", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                </telerik:GridCheckBoxColumn>
                                                <telerik:GridCheckBoxColumn HeaderText="Grandfathered?" FilterControlWidth="70%"
                                                    DataField="grand_fathered_plan_flag" UniqueName="grand_fathered_plan_flag" SortExpression="grand_fathered_plan_flag"
                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter grand_fathered_plan_flag column">
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="110px" Wrap="false" />
                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="110px" Font-Bold="true" />
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbGrandFatherFlg" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("grand_fathered_plan_flag").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbGrandFatherFlg_OnClientSelectedIndexChanged"
                                                            Width="100%" MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbGrandFatherFlg" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbGrandFatherFlg_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("grand_fathered_plan_flag", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("grand_fathered_plan_flag", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                </telerik:GridCheckBoxColumn>
                                                <telerik:GridCheckBoxColumn HeaderText="HDHP?" FilterControlWidth="70%" DataField="hdhp_flag"
                                                    UniqueName="hdhp_flag" SortExpression="hdhp_flag" AutoPostBackOnFilter="true"
                                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter hdhp_flag column">
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="110px" Wrap="false" />
                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="110px" Font-Bold="true" />
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbHdhpFlg" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("hdhp_flag").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbHdhpFlg_OnClientSelectedIndexChanged" Width="100%"
                                                            MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbHdhpFlg" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbHdhpFlg_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("hdhp_flag", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("hdhp_flag", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                </telerik:GridCheckBoxColumn>
                                                <telerik:GridBoundColumn DataField="Status" HeaderText="Status" UniqueName="Status"
                                                    Display="false">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                    UniqueName="DeletePlans">
                                                    <HeaderStyle Wrap="false" Width="50px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                            <EditFormSettings>
                                                <EditColumn ButtonType="ImageButton" />
                                            </EditFormSettings>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                            <tr>
                                <td style="padding-top: 1px;" colspan="2">
                                    <telerik:RadTabStrip ID="rtsPlanModule" runat="server" MultiPageID="rmpPlanModule"
                                        OnClientTabSelecting="rtsPlanModule_OnClientTabSelecting" SelectedIndex="0" AutoPostBack="false"
                                        OnClientTabSelected="rtsPlanModule_OnClientTabSelected">
                                        <Tabs>
                                            <telerik:RadTab Text="Networks" runat="server" PageViewID="rpvNetworks" Value="PLNNETWRK"
                                                Selected="true">
                                            </telerik:RadTab>
                                            <telerik:RadTab Text="Coverages" runat="server" PageViewID="rpvCoverages" Value="PLNCVG">
                                            </telerik:RadTab>
                                            <telerik:RadTab Text="Carriers" runat="server" PageViewID="rpvCarriers" Value="PLNCAR">
                                            </telerik:RadTab>
                                            <telerik:RadTab Text="ACA Coverages" runat="server" PageViewID="rpvAcaCoverages"
                                                Value="PLNACACVG">
                                            </telerik:RadTab>
                                            <telerik:RadTab Text="Contacts" runat="server" PageViewID="rpvContacts" Value="PLNCONTACT">
                                            </telerik:RadTab>
                                            <telerik:RadTab Text="Alt Keys" runat="server" PageViewID="rpvAltKeys" Value="PLNALTKEYS">
                                            </telerik:RadTab>
                                        </Tabs>
                                    </telerik:RadTabStrip>
                                    <telerik:RadMultiPage ID="rmpPlanModule" runat="server" SelectedIndex="0">
                                        <telerik:RadPageView ID="rpvNetworks" runat="server">
                                            <div id="divNetworks" runat="server">
                                                <table id="tblNetworks" runat="server" width="100%" cellpadding="0" cellspacing="0">
                                                    <tr>
                                                        <td>
                                                            <telerik:RadGrid ID="rgPlanNetworks" runat="server" Width="50%" GroupPanelPosition="Top"
                                                                resolvedrendermode="Classic" AllowAutomaticUpdates="false" AllowSorting="true"
                                                                AllowFilteringByColumn="true" AllowAutomaticInserts="false" AllowAutomaticDeletes="false">
                                                                <ClientSettings>
                                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" />
                                                                    <Selecting AllowRowSelect="true" />
                                                                    <ClientEvents OnCommand="rgPlanNetworks_OnCommand" OnGridCreated="rgPlanNetworks_OnGridCreated"
                                                                        OnBatchEditOpened="rgPlanNetworks_OnBatchEditOpened" OnRowDataBound="rgPlanNetworks_OnRowDataBound" />
                                                                </ClientSettings>
                                                                <ValidationSettings EnableValidation="true" ValidationGroup="vgNetworks" />
                                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PlnNetID,PlnID" CommandItemDisplay="Top"
                                                                    ClientDataKeyNames="PlnNetID,PlnID,Networks" EditMode="Batch" BatchEditingSettings-EditType="Row"
                                                                    BatchEditingSettings-OpenEditingEvent="Click">
                                                                    <CommandItemSettings AddNewRecordText="Add Networks" />
                                                                    <CommandItemTemplate>
                                                                        <table width="100%">
                                                                            <tr>
                                                                                <td style="width: 20px">
                                                                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                        ToolTip="Add Network" OnClientClick="return NetworkInsert_Click(this);" />
                                                                                </td>
                                                                                <td style="width: 70px; white-space: nowrap">
                                                                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Network" OnClientClick="return NetworkInsert_Click(this);"></asp:LinkButton>
                                                                                </td>
                                                                                <td style="width: 20px">
                                                                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                                                        ToolTip="Save Changes" OnClientClick="return ibNetwkSaveChanges_OnClientClick(this);" />
                                                                                </td>
                                                                                <td style="width: 75px; white-space: nowrap;">
                                                                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibNetwkSaveChanges_OnClientClick(this);"></asp:LinkButton>
                                                                                </td>
                                                                                <td style="width: 20px">
                                                                                    <asp:ImageButton ID="ibNetwkCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                                        ToolTip="Cancel Changes" OnClientClick="return ibNetwkCancelChanges_OnClientClick(this);" />
                                                                                </td>
                                                                                <td align="left" style="white-space: nowrap;">
                                                                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibNetwkCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                                                </td>
                                                                                <td style="width: 70px; white-space: nowrap;" align="right">
                                                                                    <asp:LinkButton ID="lnkPlnNetClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkPlnNetClearFilter_OnClientClick(this)"></asp:LinkButton>
                                                                                </td>
                                                                                <td align="right" style="width: 63px; white-space: nowrap;">
                                                                                    <asp:LinkButton ID="lnkPlnNetFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkPlnNetFilter_OnClientClick(this)"></asp:LinkButton>
                                                                                </td>
                                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                        Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return RebindGridButton_onClientClick(this)" />
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </CommandItemTemplate>
                                                                    <Columns>
                                                                        <telerik:GridTemplateColumn DataField="Networks" FilterControlAltText="Filter Networks column"
                                                                            DataType="System.String" SortExpression="Networks" HeaderText="Networks" UniqueName="Networks"
                                                                            AutoPostBackOnFilter="true" FilterControlWidth="50%" CurrentFilterFunction="StartsWith"
                                                                            AllowFiltering="true">
                                                                            <InsertItemTemplate>
                                                                                <telerik:RadComboBox ID="rcbNetworks" runat="server" DataTextField="pty_num" DataValueField="pty_id"
                                                                                    ChangeTextOnKeyBoardNavigation="true" MarkFirstMatch="true" Filter="StartsWith"
                                                                                    EnableLoadOnDemand="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                                                    OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientDropDownClosed="rcbNetworks_OnClientDropDownClosed"
                                                                                    HighlightTemplatedItems="true" EmptyMessage="Select">
                                                                                    <WebServiceSettings Path="SetupPlans.aspx" Method="GetNetworks">
                                                                                    </WebServiceSettings>
                                                                                </telerik:RadComboBox>
                                                                                <asp:Label ID="lblImpNwk" SkinID="clserror" runat="server" Text="*"></asp:Label><br />
                                                                                <asp:RequiredFieldValidator ID="rfvNetwork" ForeColor="Red" runat="server" ErrorMessage="Please select Network"
                                                                                    InitialValue="" ControlToValidate="rcbNetworks" Display="Dynamic" ValidationGroup="vgNetworks"></asp:RequiredFieldValidator>
                                                                            </InsertItemTemplate>
                                                                            <EditItemTemplate>
                                                                            </EditItemTemplate>
                                                                            <ClientItemTemplate>
                                                                        #= Networks #
                                                                            </ClientItemTemplate>
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                                        </telerik:GridTemplateColumn>
                                                                        <telerik:GridTemplateColumn DataField="PtyID" FilterControlAltText="Filter PtyID column"
                                                                            HeaderText="" SortExpression="PtyID" UniqueName="PtyID">
                                                                            <InsertItemTemplate>
                                                                                <asp:HiddenField ID="hfPtyID" runat="server" />
                                                                            </InsertItemTemplate>
                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                        </telerik:GridTemplateColumn>
                                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                            UniqueName="PlanNetDelete">
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                        </telerik:GridButtonColumn>
                                                                    </Columns>
                                                                    <EditFormSettings>
                                                                        <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                                                                        </EditColumn>
                                                                    </EditFormSettings>
                                                                    <BatchEditingSettings EditType="Row" SaveAllHierarchyLevels="true" />
                                                                </MasterTableView>
                                                            </telerik:RadGrid>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </div>
                                        </telerik:RadPageView>
                                        <telerik:RadPageView ID="rpvCoverages" runat="server">
                                            <div id="divCoverages" runat="server">
                                                <table id="tblCoverages" runat="server" width="100%" cellpadding="0" cellspacing="0">
                                                    <tr>
                                                        <td>
                                                            <telerik:RadGrid ID="rgPlanCoverages" runat="server" AllowAutomaticInserts="True"
                                                                AllowFilteringByColumn="true" AllowAutomaticDeletes="True" GroupPanelPosition="Top"
                                                                AllowSorting="true" AllowAutomaticUpdates="false" Width="50%" resolvedrendermode="Classic">
                                                                <ValidationSettings ValidationGroup="vgCoverages" EnableValidation="true" EnableModelValidation="true"
                                                                    CommandsToValidate="PerformInsert" />
                                                                <ClientSettings>
                                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                    <Selecting AllowRowSelect="true" />
                                                                    <ClientEvents OnCommand="rgPlanCoverages_OnCommand" OnGridCreated="GridCreated" OnBatchEditOpened="rgPlanCoverages_OnBatchEditOpened"
                                                                        OnRowDataBound="rgPlanCoverages_OnRowDataBound" />
                                                                </ClientSettings>
                                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PlnCvgID,PlnID" CommandItemDisplay="Top"
                                                                    ClientDataKeyNames="PlnCvgID,PlnID, cvg_typ_code" EditMode="Batch" BatchEditingSettings-EditType="Row"
                                                                    BatchEditingSettings-OpenEditingEvent="Click">
                                                                    <CommandItemSettings AddNewRecordText="Add Coverages" />
                                                                    <CommandItemTemplate>
                                                                        <table width="100%">
                                                                            <tr>
                                                                                <td style="width: 20px">
                                                                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                        ToolTip="Add Coverage" OnClientClick="return CoverageInsert_Click(this);" />
                                                                                </td>
                                                                                <td style="width: 70px; white-space: nowrap">
                                                                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Coverage" OnClientClick="return CoverageInsert_Click(this);"></asp:LinkButton>
                                                                                </td>
                                                                                <td style="width: 20px">
                                                                                    <asp:ImageButton ID="ibCvgSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                                                        ToolTip="Save Changes" OnClientClick="return ibCvgSaveChanges_OnClientClick(this);" />
                                                                                </td>
                                                                                <td style="width: 75px; white-space: nowrap;">
                                                                                    <asp:LinkButton ID="lbCvgSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibCvgSaveChanges_OnClientClick(this);"></asp:LinkButton>
                                                                                </td>
                                                                                <td style="width: 20px">
                                                                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                                        ToolTip="Cancel Changes" OnClientClick="return ibCvgCancelChanges_OnClientClick(this);" />
                                                                                </td>
                                                                                <td align="left" style="white-space: nowrap;">
                                                                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibCvgCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                                                </td>
                                                                                <td style="width: 70px; white-space: nowrap;" align="right">
                                                                                    <asp:LinkButton ID="lnkPlnCvgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                        OnClientClick="return lnkPlnCvgClearFilter_OnClientClick(this)"></asp:LinkButton>
                                                                                </td>
                                                                                <td align="right" style="width: 63px; white-space: nowrap;">
                                                                                    <asp:LinkButton ID="lnkPlnCvgFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                                        OnClientClick="return lnkPlnCvgFilter_OnClientClick(this)"></asp:LinkButton>
                                                                                </td>
                                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return rgPlanCvgReBind_onClientClick(this);" />
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </CommandItemTemplate>
                                                                    <Columns>
                                                                        <telerik:GridTemplateColumn DataField="cvg_typ_code" FilterControlAltText="Filter cvg_typ_code column"
                                                                            DataType="System.String" SortExpression="cvg_typ_code" HeaderText="Code" UniqueName="cvg_typ_code"
                                                                            AutoPostBackOnFilter="true" FilterControlWidth="50%" CurrentFilterFunction="StartsWith"
                                                                            AllowFiltering="true">
                                                                            <InsertItemTemplate>
                                                                                <telerik:RadComboBox ID="rcbCoveragetype" runat="server" ChangeTextOnKeyBoardNavigation="true"
                                                                                    DataTextField="cvg_typ_code" DataValueField="cvg_typ_id" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                                                    EnableLoadOnDemand="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                                                    OnClientDropDownClosed="rcbCoveragetype_OnClientDropDownClosed" MarkFirstMatch="true"
                                                                                    Filter="StartsWith" HighlightTemplatedItems="true" EmptyMessage="Select">
                                                                                    <WebServiceSettings Path="SetupPlans.aspx" Method="GetCoverages">
                                                                                    </WebServiceSettings>
                                                                                </telerik:RadComboBox>
                                                                                <asp:Label ID="lblImpCvg" SkinID="clserror" runat="server" Text="*"></asp:Label><br />
                                                                                <asp:RequiredFieldValidator ID="rfvCoverage" ForeColor="Red" runat="server" ErrorMessage="Please select Coverage"
                                                                                    InitialValue="" ControlToValidate="rcbCoveragetype" Display="Dynamic" ValidationGroup="vgCoverages"></asp:RequiredFieldValidator>
                                                                            </InsertItemTemplate>
                                                                            <EditItemTemplate>
                                                                            </EditItemTemplate>
                                                                            <ClientItemTemplate>
                                                                        #= cvg_typ_code #
                                                                            </ClientItemTemplate>
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                                        </telerik:GridTemplateColumn>
                                                                        <telerik:GridTemplateColumn DataField="CvgTypID" FilterControlAltText="Filter CvgTypID column"
                                                                            HeaderText="" SortExpression="CvgTypID" UniqueName="CvgTypID">
                                                                            <InsertItemTemplate>
                                                                                <asp:HiddenField ID="hfCvgTypeID" runat="server" />
                                                                            </InsertItemTemplate>
                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                        </telerik:GridTemplateColumn>
                                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                            UniqueName="CoverageDelete">
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                        </telerik:GridButtonColumn>
                                                                    </Columns>
                                                                    <EditFormSettings>
                                                                        <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                                                                        </EditColumn>
                                                                    </EditFormSettings>
                                                                    <BatchEditingSettings EditType="Row" SaveAllHierarchyLevels="true" />
                                                                </MasterTableView>
                                                            </telerik:RadGrid>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </div>
                                        </telerik:RadPageView>
                                        <telerik:RadPageView ID="rpvCarriers" runat="server">
                                            <div id="divCarriers" runat="server">
                                                <table id="tblCarriers" runat="server" width="100%" cellpadding="0" cellspacing="0">
                                                    <tr>
                                                        <td>
                                                            <telerik:RadGrid ID="rgPlanCarriers" runat="server" AllowAutomaticDeletes="True"
                                                                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowSorting="True"
                                                                Width="100%" AutoGenerateColumns="False" AllowFilteringByColumn="true">
                                                                <ValidationSettings ValidationGroup="vgCarriers" />
                                                                <ClientSettings>
                                                                    <Selecting AllowRowSelect="true" />
                                                                    <ClientEvents OnGridCreated="GridCreated" OnCommand="rgPlanCarriers_OnCommand" OnRowDataBound="rgPlanCarriers_OnRowDataBound" />
                                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                </ClientSettings>
                                                                <MasterTableView EditMode="InPlace" CommandItemDisplay="Top" AutoGenerateColumns="False"
                                                                    ClientDataKeyNames="PlnID,PlnCarID,CarTypID,PtyID" DataKeyNames="PlnCarID" AllowMultiColumnSorting="true">
                                                                    <RowIndicatorColumn FilterControlAltText="Filter RowIndicator coloum" Visible="true">
                                                                    </RowIndicatorColumn>
                                                                    <ExpandCollapseColumn FilterControlAltText="Filter ExpandColumn column" Visible="true"
                                                                        Created="true">
                                                                    </ExpandCollapseColumn>
                                                                    <CommandItemSettings AddNewRecordText="Add Carriers" />
                                                                    <CommandItemTemplate>
                                                                        <table id="tb1PlanCarrierTmplte" runat="server" width="100%">
                                                                            <tr>
                                                                                <td style="width: 20px">
                                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                        ToolTip="Add Carrier" CommandName="InitInsert" OnClientClick="return AddCarrier_OnClientClick(this);" />
                                                                                </td>
                                                                                <td style="white-space: nowrap;" align="left">
                                                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Carrier "
                                                                                        OnClientClick="return AddCarrier_OnClientClick(this);"></asp:LinkButton>
                                                                                </td>
                                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                    <asp:LinkButton ID="lnkPlanCarClFltr" runat="server" Text="Clear Filter" OnClientClick="return lnkPlanCarClFltr_OnClientClick(this);"
                                                                                        CommandName="ClearFilter">
                                                                                    </asp:LinkButton>
                                                                                </td>
                                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                    <asp:LinkButton ID="lnkPlanCarShowFltr" runat="server" Text="Hide Filter" OnClientClick="return lnkPlanCarShowFltr_OnClientClick(this);"
                                                                                        CommandName="ShowFilter">
                                                                                    </asp:LinkButton>
                                                                                </td>
                                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                                    <asp:ImageButton ID="imgPlnCarRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgPlnCarRefresh_OnClientClick(this);" />
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </CommandItemTemplate>
                                                                    <Columns>
                                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                                            InsertText="Save" UpdateText="Update">
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                                                Width="60px" />
                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="60px" />
                                                                        </telerik:GridEditCommandColumn>
                                                                        <telerik:GridBoundColumn DataField="CarTypCode" FilterControlAltText="Filter CarTypCode  column"
                                                                            AutoPostBackOnFilter="true" HeaderText="Carrier Type" SortExpression="CarTypCode"
                                                                            FilterControlWidth="85%" UniqueName="CarTypCode" CurrentFilterFunction="StartsWith">
                                                                            <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                            <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                        </telerik:GridBoundColumn>
                                                                        <telerik:GridBoundColumn DataField="PtyNum" FilterControlAltText="Filter PtyNum  column"
                                                                            FilterControlWidth="85%" AutoPostBackOnFilter="true" HeaderText="Party Num" SortExpression="PtyNum"
                                                                            UniqueName="PtyNum" CurrentFilterFunction="StartsWith">
                                                                            <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                            <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                        </telerik:GridBoundColumn>
                                                                        <telerik:GridDateTimeColumn DataField="effective_date" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                            FilterControlWidth="70%" HeaderStyle-Width="120px" DataType="System.DateTime"
                                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                                            SortExpression="effective_date" FilterDateFormat="MM-dd-yyyy" UniqueName="effective_date"
                                                                            ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px"
                                                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                                                            ItemStyle-Wrap="false">
                                                                        </telerik:GridDateTimeColumn>
                                                                        <telerik:GridDateTimeColumn DataField="termination_date" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                            FilterControlWidth="70%" HeaderStyle-Width="120px" DataType="System.DateTime"
                                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                                            SortExpression="termination_date" FilterDateFormat="MM-dd-yyyy" UniqueName="termination_date"
                                                                            ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px"
                                                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                                                            ItemStyle-Wrap="false">
                                                                        </telerik:GridDateTimeColumn>
                                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                            UniqueName="DeleteCarrier">
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                                        </telerik:GridButtonColumn>
                                                                    </Columns>
                                                                </MasterTableView>
                                                            </telerik:RadGrid>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </div>
                                        </telerik:RadPageView>
                                        <telerik:RadPageView ID="rpvAcaCoverages" runat="server">
                                            <div>
                                                <table id="tblACACoverage" runat="server" width="100%" style="table-layout: fixed"
                                                    cellpadding="0" cellspacing="0">
                                                    <tr>
                                                        <td>
                                                            <telerik:RadGrid ID="rgACACoverages" runat="server" AllowAutomaticDeletes="True"
                                                                AllowFilteringByColumn="true" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                                                AllowSorting="True" Width="100%">
                                                                <ValidationSettings ValidationGroup="vgACACoverages"></ValidationSettings>
                                                                <ClientSettings>
                                                                    <Selecting AllowRowSelect="true" />
                                                                    <ClientEvents OnGridCreated="GridCreated" OnRowDataBound="rgACACoverages_OnRowDataBound"
                                                                        OnCommand="rgACACoverages_OnCommand" />
                                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                                                                </ClientSettings>
                                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PlnACACovID" EditMode="InPlace"
                                                                    ClientDataKeyNames="PlnACACovID,PlnID,ACACvgTypID" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                                    <RowIndicatorColumn FilterControlAltText="Filter RowIndicator coloum" Visible="true">
                                                                    </RowIndicatorColumn>
                                                                    <CommandItemSettings AddNewRecordText="Add ACA Coverage" ShowAddNewRecordButton="true" />
                                                                    <CommandItemTemplate>
                                                                        <table id="tb1ACACoveragesTmplte" runat="server" width="100%">
                                                                            <tr>
                                                                                <td style="width: 20px">
                                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                        ToolTip="Add ACA Coverage" CommandName="InitInsert" OnClientClick="return AddACACvg_OnClientClick(this);" />
                                                                                </td>
                                                                                <td style="white-space: nowrap;">
                                                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add ACA Coverage"
                                                                                        OnClientClick="return AddACACvg_OnClientClick(this);"></asp:LinkButton>
                                                                                </td>
                                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                    <asp:LinkButton ID="lnkPlanACAClFltr" runat="server" Text="Clear Filter" OnClientClick="return lnkPlanACAClFltr_OnClientClick(this);"
                                                                                        CommandName="ClearFilter">
                                                                                    </asp:LinkButton>
                                                                                </td>
                                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                    <asp:LinkButton ID="lnkPlanACAShowFltr" runat="server" Text="Hide Filter" OnClientClick="return lnkPlanACAShowFltr_OnClientClick(this);"
                                                                                        CommandName="ShowFilter">
                                                                                    </asp:LinkButton>
                                                                                </td>
                                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                                    <asp:ImageButton ID="imgPlnACARefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgPlnACARefresh_OnClientClick(this);" />
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </CommandItemTemplate>
                                                                    <Columns>
                                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                                            CancelText="Cancel" UniqueName="ACACoveragesEdit">
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                        </telerik:GridEditCommandColumn>
                                                                        <telerik:GridBoundColumn DataField="ACACvgTypCode" FilterControlAltText="Filter ACACvgTypCode  column"
                                                                            AutoPostBackOnFilter="true" HeaderText="ACA Coverage" SortExpression="ACACvgTypCode"
                                                                            AllowSorting="true" FilterControlWidth="80%" UniqueName="ACACvgTypCode" CurrentFilterFunction="StartsWith">
                                                                            <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                            <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                        </telerik:GridBoundColumn>
                                                                        <telerik:GridDateTimeColumn DataField="effective_date" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                            FilterControlWidth="70%" HeaderStyle-Width="120px" DataType="System.DateTime"
                                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                                            SortExpression="effective_date" FilterDateFormat="MM-dd-yyyy" UniqueName="effective_date"
                                                                            ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px"
                                                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                                                            ItemStyle-Wrap="false">
                                                                        </telerik:GridDateTimeColumn>
                                                                        <telerik:GridDateTimeColumn DataField="termination_date" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                            FilterControlWidth="70%" HeaderStyle-Width="120px" DataType="System.DateTime"
                                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                                            SortExpression="termination_date" FilterDateFormat="MM-dd-yyyy" UniqueName="termination_date"
                                                                            ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px"
                                                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                                                            ItemStyle-Wrap="false">
                                                                        </telerik:GridDateTimeColumn>
                                                                        <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter Description  column"
                                                                            AutoPostBackOnFilter="true" HeaderText="Description" SortExpression="Description"
                                                                            FilterControlWidth="80%" UniqueName="Description" CurrentFilterFunction="StartsWith">
                                                                            <HeaderStyle Width="220px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                            <ItemStyle Width="220px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                                        </telerik:GridBoundColumn>
                                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                            UniqueName="DeleteACACoverages">
                                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                        </telerik:GridButtonColumn>
                                                                    </Columns>
                                                                </MasterTableView>
                                                            </telerik:RadGrid>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </div>
                                        </telerik:RadPageView>
                                        <telerik:RadPageView ID="rpvContacts" runat="server">
                                            <table id="tblContacts" runat="server" width="100%" style="table-layout: fixed" cellpadding="0"
                                                cellspacing="0">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgContacts" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                                            AllowAutomaticUpdates="True" AllowSorting="True" AutoGenerateColumns="False"
                                                            Width="100%" AllowFilteringByColumn="true" GroupPanelPosition="Top">
                                                            <ValidationSettings ValidationGroup="vgContacts" />
                                                            <ClientSettings EnablePostBackOnRowClick="false" ClientEvents-OnCommand="rgContacts_OnCommand">
                                                                <Selecting AllowRowSelect="true" />
                                                                <Scrolling AllowScroll="true" ScrollHeight="150px" UseStaticHeaders="true" />
                                                                <ClientEvents OnGridCreated="GridCreated" OnRowSelected="rgContacts_OnRowSelected"
                                                                    OnRowDataBound="rgContacts_OnRowDataBound" />
                                                            </ClientSettings>
                                                            <MasterTableView EditMode="InPlace" DataKeyNames="ConID,ConTypID,PlnID" ClientDataKeyNames="ConID,ConTypID,PlnID,ConTypCode,ContactPtyID"
                                                                AllowMultiColumnSorting="true" Width="100%" CommandItemDisplay="Top">
                                                                <CommandItemSettings AddNewRecordText="Add Contact" />
                                                                <CommandItemTemplate>
                                                                    <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                                                        <tr>
                                                                            <td style="width: 20px">
                                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                    ToolTip="Add Contact" OnClientClick=" return imgAddRecordCon_OnClientClick(this);"
                                                                                    CommandName="InitInsert" />
                                                                            </td>
                                                                            <td style="white-space: nowrap;">
                                                                                <asp:LinkButton ID="lnkAddBtn" CommandName="InitInsert" OnClientClick="return imgAddRecordCon_OnClientClick(this);"
                                                                                    runat="server" Text="Add Contact" SkinID="NoBold"></asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkContClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkPlanConClFltr_OnClientClick(this);"
                                                                                    CommandName="ClearFilter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkContactLnkFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkPlanConShowFltr_OnClientClick(this);"
                                                                                    CommandName="ShowFilter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgPlnConRefresh_OnClientClick(this);" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ContactEdit"
                                                                        InsertText="Save" UpdateText="Update">
                                                                        <HeaderStyle Width="50px" Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Center" Width="50px" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridEditCommandColumn>
                                                                    <telerik:GridBoundColumn DataField="ConTypCode" FilterControlAltText="Filter ConTypCode column"
                                                                        FilterControlWidth="80%" AutoPostBackOnFilter="true" HeaderText="Type" SortExpression="ConTypCode"
                                                                        UniqueName="ConTypCode" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                        <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="FIDSSN" FilterControlAltText="Filter FIDSSN  column"
                                                                        FilterControlWidth="80%" AutoPostBackOnFilter="true" HeaderText="SSN" SortExpression="FIDSSN"
                                                                        UniqueName="FIDSSN" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                        <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="Name" FilterControlAltText="Filter Name  column"
                                                                        FilterControlWidth="80%" AutoPostBackOnFilter="true" HeaderText="Name" SortExpression="Name"
                                                                        UniqueName="Name" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                        <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn DataField="effective_date" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                        FilterControlWidth="70%" HeaderStyle-Width="120px" DataType="System.DateTime"
                                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                                        SortExpression="effective_date" FilterDateFormat="MM-dd-yyyy" UniqueName="effective_date"
                                                                        ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px"
                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                                                        ItemStyle-Wrap="false">
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridDateTimeColumn DataField="termination_date" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                        FilterControlWidth="70%" HeaderStyle-Width="120px" DataType="System.DateTime"
                                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                                        SortExpression="termination_date" FilterDateFormat="MM-dd-yyyy" UniqueName="termination_date"
                                                                        ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px"
                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                                                        ItemStyle-Wrap="false">
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                        UniqueName="DeleteContact" ConfirmTextFormatString="Are you sure you want to delete this Contact - {0}?">
                                                                        <HeaderStyle Width="50px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" Wrap="true" />
                                                                    </telerik:GridButtonColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgContactsInfo" runat="server" AllowPaging="false" AllowSorting="True"
                                                            AllowFilteringByColumn="false" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                                            AllowAutomaticDeletes="true" Width="100%" AutoGenerateColumns="False" CellSpacing="0"
                                                            GridLines="None">
                                                            <ValidationSettings ValidationGroup="vgContactsInfo" />
                                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                                <Selecting AllowRowSelect="true" />
                                                                <Scrolling UseStaticHeaders="true" ScrollHeight="150px" AllowScroll="true" />
                                                                <ClientEvents OnCommand="rgContactsInfo_OnCommand" OnRowDataBound="rgContactsInfo_OnRowDataBound" />
                                                            </ClientSettings>
                                                            <MasterTableView EditMode="InPlace" AllowMultiColumnSorting="true" Width="100%" CommandItemDisplay="Top"
                                                                ClientDataKeyNames="ConConID,ConInfID,ConID">
                                                                <CommandItemSettings AddNewRecordText="Add Contact Info" RefreshText="Refresh" />
                                                                <Columns>
                                                                    <telerik:GridBoundColumn DataField="InfoTypCode" FilterControlAltText="Filter InfoTypCode column"
                                                                        AutoPostBackOnFilter="true" HeaderText="Contact Method" SortExpression="InfoTypCode"
                                                                        UniqueName="InfoTypCode">
                                                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="Info" FilterControlAltText="Filter Info  column"
                                                                        AutoPostBackOnFilter="true" HeaderText="Info" SortExpression="Info" UniqueName="Info">
                                                                        <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                        <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="effective_date" FilterControlAltText="Filter effective_date  column"
                                                                        AutoPostBackOnFilter="true" HeaderText="Eff Date" SortExpression="effective_date"
                                                                        UniqueName="effective_date">
                                                                        <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                        <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="termination_date" FilterControlAltText="Filter termination_date  column"
                                                                        AutoPostBackOnFilter="true" HeaderText="Term Date" SortExpression="termination_date"
                                                                        UniqueName="termination_date">
                                                                        <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                        <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="Qualifier" FilterControlAltText="Filter Qualifier  column"
                                                                        AutoPostBackOnFilter="true" HeaderText="Qualifier" SortExpression="Qualifier"
                                                                        UniqueName="Qualifier">
                                                                        <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                        <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="Notes" FilterControlAltText="Filter Notes  column"
                                                                        AutoPostBackOnFilter="true" HeaderText="Notes" SortExpression="Notes" UniqueName="Notes">
                                                                        <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                        <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                        UniqueName="DeleteContactInfo" ConfirmTextFormatString="Are you sure you want to delete this Contact Info?">
                                                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="25px" Wrap="false" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="25px" Wrap="false" />
                                                                    </telerik:GridButtonColumn>
                                                                </Columns>
                                                                <EditFormSettings>
                                                                    <EditColumn FilterControlAltText="Filter EditCommandColumn column" UniqueName="ContactInfoEdit">
                                                                    </EditColumn>
                                                                </EditFormSettings>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                            </table>
                                        </telerik:RadPageView>
                                        <telerik:RadPageView ID="rpvAltKeys" runat="server" Width="100%">
                                            <table id="tblAltKeysCont" runat="server" width="100%" style="table-layout: fixed"
                                                cellpadding="0" cellspacing="0">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgAltKeys" runat="server" GridLines="None" GroupPanelPosition="Top"
                                                            AllowFilteringByColumn="true" ResolvedRenderMode="Classic" Width="100%"
                                                            AllowSorting="true" ValidationSettings-ValidationGroup="vgAltKeys">
                                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                                <Scrolling UseStaticHeaders="true" AllowScroll="true" FrozenColumnsCount="3" />
                                                                <Selecting AllowRowSelect="true" />
                                                                <ClientEvents OnGridCreated="rgAltKeys_OnGridCreated" OnCommand="rgAltKeys_OnCommand"
                                                                    OnBatchEditCellValueChanged="rgAltKeys_OnBatchEditCellValueChanged" OnRowDataBound="rgAltKeys_OnRowDataBound"
                                                                    OnBatchEditOpened="rgAltKeys_OnBatchEditOpened" />
                                                            </ClientSettings>
                                                            <MasterTableView EditMode="Batch" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                                BatchEditingSettings-OpenEditingEvent="Click" BatchEditingSettings-EditType="Row"
                                                                ClientDataKeyNames="objInsID,name,objClsValue,effective_date,termination_date,notes,objValID,objClsID">
                                                                <CommandItemSettings AddNewRecordText="Add Alt Key" />
                                                                <NoRecordsTemplate>
                                                                    <left>
                                                                No records to display 
                                                                </left>
                                                                </NoRecordsTemplate>
                                                                <CommandItemTemplate>
                                                                    <table id="tblAltKeyCmItmTmplte" runat="server" width="100%">
                                                                        <tr>
                                                                            <td style="width: 100px">
                                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                    Style="vertical-align: top;" OnClientClick=" return lnkAddRcd_OnClientClick(this);"
                                                                                    CommandName="InitInsert" ToolTip="Add Alt Key" />
                                                                                <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return lnkAddRcd_OnClientClick(this);"
                                                                                    Style="vertical-align: top;" CommandName="InitInsert" Text="Add Alt Key" SkinID="NoBold"></asp:LinkButton>
                                                                            </td>
                                                                            <td style="width: 100px">
                                                                                <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                                                    CausesValidation="true" ValidationGroup="vgAltKeys" ToolTip="Save Changes" Style="vertical-align: top;"
                                                                                    OnClientClick="return ibAltKeySaveChanges_OnClientClick(this)" />
                                                                                <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save Changes" CausesValidation="true"
                                                                                    ValidationGroup="vgAltKeys" OnClientClick="return ibAltKeySaveChanges_OnClientClick(this)"
                                                                                    Style="vertical-align: top;"></asp:LinkButton>
                                                                            </td>
                                                                            <td>
                                                                                <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                                    ToolTip="Cancel Changes" OnClientClick="return ibAltKeyCancelChanges_OnClientClick(this)" />
                                                                                <asp:LinkButton ID="lbCancelChanges" runat="server" Style="vertical-align: top;"
                                                                                    Text="Cancel Changes" OnClientClick="return ibAltKeyCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px">
                                                                                <asp:LinkButton ID="lnkAltKeyClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkAltKeyClearFilter_OnClientClick(this);"
                                                                                    CommandName="ClearFilter" Style="display: none">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="width: 63px; white-space: nowrap;">
                                                                                <asp:LinkButton ID="lnkAltKeyFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkAltKeyFilter_OnClientClick(this);"
                                                                                    CommandName="ShowFilter"></asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgAltKeyRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgAltKeyRefresh_OnClientClick(this);" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridTemplateColumn DataField="name" FilterControlAltText="Filter name column"
                                                                        DataType="System.String" HeaderText="Alt Key" SortExpression="name" UniqueName="name"
                                                                        AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                                                        AllowFiltering="true">
                                                                        <EditItemTemplate>
                                                                            <telerik:RadComboBox ID="rcbName" runat="server" AutoPostBack="false" TabIndex="301"
                                                                                EnableLoadOnDemand="true" DataTextField="name" DataValueField="obj_cls_id" MarkFirstMatch="True"
                                                                                OnClientItemsRequested="rcb_OnClientItemsRequested" HighlightTemplatedItems="True"
                                                                                DropDownWidth="350px" Width="80%" OnClientSelectedIndexChanging="rcbName_OnClientSelectedIndexChanging"
                                                                                OnClientDropDownClosed="rcbName_OnClientDropDownClosed" EmptyMessage="Select"
                                                                                Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                                                <WebServiceSettings Path="SetupPlans.aspx" Method="GetAltKeyName">
                                                                                </WebServiceSettings>
                                                                            </telerik:RadComboBox>
                                                                            <asp:Label ID="lblrfvAltKeys" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvAltKeys" runat="server" Display="Dynamic" ControlToValidate="rcbName"
                                                                                InitialValue="" ErrorMessage="Please select Alt Key" ForeColor="Red" ValidationGroup="vgAltKeys"></asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <ClientItemTemplate>
                                                                     #= name #
                                                                        </ClientItemTemplate>
                                                                        <HeaderStyle Width="210px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                                        <ItemStyle Width="210px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="objClsID" FilterControlAltText="Filter ObjClsID column"
                                                                        HeaderText="" SortExpression="ObjClsID" UniqueName="objClsID">
                                                                        <EditItemTemplate>
                                                                            <asp:HiddenField ID="hfObjClsID" runat="server" />
                                                                        </EditItemTemplate>
                                                                        <ClientItemTemplate>
                                                                            #=objClsID#
                                                                        </ClientItemTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn FilterControlAltText="Filter objClsValue column" FilterControlWidth="70%"
                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" SortExpression="objClsValue"
                                                                        DataType="System.String" UniqueName="objClsValue" HeaderText="Value" DataField="objClsValue"
                                                                        AllowSorting="true">
                                                                        <ClientItemTemplate>
                                                                      #= objClsValue #
                                                                        </ClientItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <telerik:RadComboBox ID="rcbValue" runat="server" MarkFirstMatch="true" TabIndex="302"
                                                                                DropDownWidth="200px" OnClientItemsRequesting="rcbValue_OnClientItemsRequesting"
                                                                                EnableLoadOnDemand="true" AutoPostBack="false" ChangeTextOnKeyBoardNavigation="true"
                                                                                OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" OnClientItemsRequested="rcbValue_OnClientItemsRequested"
                                                                                OnClientDropDownClosed="rcbValue_OnClientDropDownClosed" OnClientDropDownOpened="rcbValue_OnClientDropDownOpened"
                                                                                Width="70%">
                                                                                <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetAltKeysValue">
                                                                                </WebServiceSettings>
                                                                            </telerik:RadComboBox>
                                                                            <asp:Label ID="lblrfvValue" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvAltValue" runat="server" ControlToValidate="rcbValue"
                                                                                InitialValue="" ErrorMessage="Please select Value" ForeColor="Red" Display="Dynamic"
                                                                                ValidationGroup="vgAltKeys"></asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="200px"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="objValID" FilterControlAltText="Filter objValID column"
                                                                        HeaderText="" SortExpression="objValID" UniqueName="objValID">
                                                                        <InsertItemTemplate>
                                                                            <asp:HiddenField ID="hfObjValID" runat="server" />
                                                                        </InsertItemTemplate>
                                                                        <ClientItemTemplate>
                                                                            #=objValID#
                                                                        </ClientItemTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn FilterControlAltText="Filter effective_date column" FilterControlWidth="70%"
                                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" SortExpression="effective_date"
                                                                        DataType="System.String" UniqueName="effective_date" HeaderText="Eff Date" DataField="effective_date"
                                                                        AllowSorting="true">
                                                                        <ClientItemTemplate>
                                                                      #= effective_date #
                                                                        </ClientItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <telerik:RadDatePicker ID="rdpAltKyEffDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                                Culture="en-US" Width="100px">
                                                                                <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                    TabIndex="303">
                                                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                            <asp:Label ID="lblrfvEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvAltEffDate" runat="server" ControlToValidate="rdpAltKyEffDate"
                                                                                Display="Dynamic" ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgAltKeys"></asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="120px"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn FilterControlAltText="Filter termination_date column"
                                                                        FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                                        SortExpression="termination_date" DataType="System.String" UniqueName="termination_date"
                                                                        HeaderText="Term Date" DataField="termination_date" AllowSorting="true">
                                                                        <ClientItemTemplate>
                                                                      #= termination_date #
                                                                        </ClientItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <telerik:RadDatePicker ID="rdpAltKyTermDate" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                                runat="server" Culture="en-US" Width="100px">
                                                                                <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                    AutoPostBack="false" TabIndex="304">
                                                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                        </EditItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="120px"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="notes" FilterControlAltText="Filter notes column"
                                                                        FilterControlWidth="90%" HeaderText="Notes" SortExpression="notes" UniqueName="notes"
                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                        <EditItemTemplate>
                                                                            <telerik:RadTextBox ID="rtbNotes" Style="text-transform: uppercase" runat="server"
                                                                                TabIndex="305" LabelWidth="64px" MaxLength="80" Resize="None" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                Width="90%">
                                                                            </telerik:RadTextBox>
                                                                        </EditItemTemplate>
                                                                        <ClientItemTemplate>
                                                                      #= notes #
                                                                        </ClientItemTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px"
                                                                            Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="true" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                        UniqueName="DeleteAltKey">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                    </telerik:GridButtonColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                        <telerik:RadListBox ID="rlbAltKeyVal" runat="server" Style="display: none;">
                                                        </telerik:RadListBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <asp:HiddenField ID="hfObjInsID" runat="server" />
                                                        <asp:HiddenField ID="hfAltKeySelectID" runat="server" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </telerik:RadPageView>
                                    </telerik:RadMultiPage>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <table id="tblContactInfo" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwContactInfo" runat="server" Modal="true" VisibleStatusbar="false"
                            Title="Add Contact Info" Behaviors="Move, Close" Width="900px" Height="180px">
                            <ContentTemplate>
                                <table id="tblConInfo" runat="server" width="100%">
                                    <tr align="left">
                                        <td style="width: 120px;" valign="top">
                                            <asp:Label ID="lblConMethod" runat="server" Text="Contact Method"></asp:Label>
                                        </td>
                                        <td style="width: 120px;" valign="top">
                                            <asp:Label ID="lblConInfo" runat="server" Text="Info"></asp:Label>
                                        </td>
                                        <td style="width: 120px;" valign="top">
                                            <asp:Label ID="lblConInfoEffDate" runat="server" Text="Eff Date"></asp:Label>
                                        </td>
                                        <td style="width: 120px;" valign="top">
                                            <asp:Label ID="lblConInfoTermDate" runat="server" Text="Term Date"></asp:Label>
                                        </td>
                                        <td style="width: 120px;" valign="top">
                                            <asp:Label ID="lblConQualifier" runat="server" Text="Qualifier"></asp:Label>
                                        </td>
                                        <td style="width: 120px;" valign="top">
                                            <asp:Label ID="lblConNotes" runat="server" Text="Notes"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width: 120px;">
                                            <telerik:RadComboBox ID="rcbConMethod" runat="server" DataValueField="con_inf_id"
                                                EnableLoadOnDemand="true" OnClientItemsRequesting="rcbConMethod_OnClientItemsRequesting"
                                                OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbConMethod_OnClientSelectedIndexChanged"
                                                AutoPostBack="false" HighlightTemplatedItems="true" DropDownWidth="800px" Width="120px"
                                                Filter="StartsWith" DataTextField="inf_typ_code" EmptyMessage="Select" MarkFirstMatch="true"
                                                TabIndex="1">
                                                <HeaderTemplate>
                                                    <table id="tblConHdr" width="800px" runat="server">
                                                        <tr>
                                                            <td align="center" style="width: 100px; max-width: 100px; min-width: 100px;">
                                                                <asp:Label ID="lblhdrCode" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                            <td align="center" style="width: 150px; max-width: 150px; min-width: 150px;">
                                                                <asp:Label ID="lblhdrInfo" runat="server" Text="Info">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="center" style="width: 100px; max-width: 100px; min-width: 100px;">
                                                                <asp:Label ID="lblhdrEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px; max-width: 100px; min-width: 100px;" align="center">
                                                                <asp:Label ID="lblhdrTermDate" runat="server" Text="Term Date"></asp:Label>
                                                            </td>
                                                            <td style="width: 150px; max-width: 150px; min-width: 150px;" align="center">
                                                                <asp:Label ID="lblQualifier" runat="server" Text="Qualifier"></asp:Label>
                                                            </td>
                                                            <td style="width: 150px; max-width: 150px; min-width: 150px;" align="center">
                                                                <asp:Label ID="lblNotes" runat="server" Text="Notes"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                            <table>
                                                <tr>
                                                    <td style="width: 100px; max-width: 100px; min-width: 100px;">
                                                        #= Text #
                                                    </td>
                                                    <td style="width: 150px; max-width: 150px; min-width: 150px;">
                                                        #= Attributes.info #
                                                    </td>
                                                    <td align="center" style="width: 100px; max-width: 100px; min-width: 100px;">
                                                        #= Attributes.effective_date #
                                                    </td>
                                                    <td align="center" style="width: 100px; max-width: 100px; min-width: 100px;">
                                                        #= Attributes.termination_date #
                                                    </td>
                                                    <td style="width: 150px; max-width: 150px; min-width: 150px;">
                                                        #= Attributes.qualifier #
                                                    </td>
                                                    <td style="width: 150px; max-width: 150px; min-width: 150px;">
                                                        #= Attributes.notes #
                                                    </td>
                                                </tr>
                                            </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="SetupPlans.aspx" Method="GetContactInfo">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblManConMethod" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvConMethod" runat="server" ControlToValidate="rcbConMethod"
                                                InitialValue="" ErrorMessage="Please select Contact Method" ForeColor="Red" ValidationGroup="vgContactInfo"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" style="width: 120px; vertical-align: top">
                                            <asp:Label ID="lblDtlConInfo" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 120px;">
                                            <asp:Label ID="lblDtlConEffDate" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 120px;">
                                            <asp:Label ID="lblDtlConTermDate" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 120px;">
                                            <asp:Label ID="lblDtlConQlfer" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 120px;">
                                            <asp:Label ID="lblDtlConNotes" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" align="center" colspan="5">
                                            <asp:ImageButton ID="imgConInfoSave" runat="server" CommandName="PerformInsert" ToolTip="Save"
                                                OnClientClick="return imgConInfoSave_OnClientClick(this);" TabIndex="5" ValidationGroup="vgContactInfo"
                                                CausesValidation="true" ImageUrl="~/Picture/Update.gif" Style="vertical-align: middle;" />
                                            <asp:ImageButton ID="imgConInfoCancel" runat="server" CommandName="Cancel" ToolTip="Cancel the Changes"
                                                OnClientClick="return imgConInfoCancel_OnClientClick(this);" TabIndex="6" ImageUrl="~/Picture/Cancel.gif"
                                                Style="vertical-align: middle;" />
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <table id="tblConWnd" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwContacts" runat="server" Modal="true" VisibleStatusbar="false"
                            Title="Add Contact" Behaviors="Move, Close" Width="600px" Height="220px">
                            <ContentTemplate>
                                <table id="tblConDetails" runat="server" width="100%">
                                    <tr align="left">
                                        <td valign="top">
                                            <asp:Label ID="lblConType" runat="server" Text="Type:"></asp:Label>
                                        </td>
                                        <td id="tdConItem" runat="server" valign="top" colspan="2">
                                            <telerik:RadComboBox ID="rcbContactTypes" runat="server" EmptyMessage="Select" DataValueField="con_typ_id"
                                                EnableLoadOnDemand="true" MarkFirstMatch="true" DataTextField="con_typ_code"
                                                OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                AppendDataBoundItems="true" Filter="StartsWith" Width="150px" TabIndex="1">
                                                <WebServiceSettings Path="SetupPlans.aspx" Method="GetContactTypes">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblManConType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvConType" runat="server" ControlToValidate="rcbContactTypes"
                                                InitialValue="" ErrorMessage="Please select Contact Type" ForeColor="Red" ValidationGroup="vgContacts"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblConTypItem" runat="server" SkinID="NoBold" Style="display: none;"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblSSN" runat="server" Text="SSN:"></asp:Label>
                                        </td>
                                        <td valign="top" style="border: 0px;">
                                            <asp:ImageButton ID="imgbtnFindParty" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                Width="18px" Height="18px" OnClientClick="return imgbtnFindParty_OnClientClick(this)"
                                                TabIndex="2" />
                                            <telerik:RadTextBox ID="rtbSSN" runat="server" SkinID="NoBold" Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" MaxLength="12" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblErrSSn" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvSSn" runat="server" ControlToValidate="rtbSSN"
                                                ErrorMessage="Please select SSN" ForeColor="Red" ValidationGroup="vgContacts"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                            <UC:ucPartySearch ID="ucPartySearch" runat="server" />
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblNameCaption" runat="server" Text="Name:"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbSelName" runat="server" SkinID="NoBold" Width="200px"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ReadOnly="true" MaxLength="12">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr align="left">
                                        <td valign="top">
                                            <asp:Label ID="lblConEffDate" runat="server" Text="Eff Date:"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpConEffDate" runat="server" Width="100px" AutoPostBack="false"
                                                MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                                <DateInput ID="diConEffDate" runat="server" TabIndex="4">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblManConEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvConEffDate" runat="server" ControlToValidate="rdpConEffDate"
                                                ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgContacts"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblConTermDate" runat="server" Text="Term Date:"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpConTermDate" runat="server" Width="100px" AutoPostBack="false"
                                                MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                                <DateInput ID="diConTermDate" runat="server" TabIndex="5">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="3">
                                        </td>
                                        <td valign="top" style="width: 100px;">
                                            <asp:CompareValidator ID="cvValTermDate" runat="server" ControlToCompare="rdpConEffDate"
                                                ErrorMessage="Term date must be greater than or equal to effective date" Display="Dynamic"
                                                Operator="GreaterThanEqual" ControlToValidate="rdpConTermDate" ForeColor="Red"
                                                ValidationGroup="vgContacts" Type="Date"></asp:CompareValidator>
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td colspan="4" valign="top">
                                            <asp:ImageButton ID="imgConSave" runat="server" CommandName="PerformInsert" ToolTip="Save"
                                                OnClientClick="return imgConSave_OnClientClick(this);" TabIndex="5" ValidationGroup="vgContacts"
                                                CausesValidation="true" ImageUrl="~/Picture/Update.gif" Style="vertical-align: middle;" />
                                            <asp:ImageButton ID="imgConCancel" runat="server" CommandName="Cancel" ToolTip="Cancel the Changes"
                                                OnClientClick="return imgConCancel_OnClientClick(this);" TabIndex="6" ImageUrl="~/Picture/Cancel.gif"
                                                Style="vertical-align: middle;" />
                                            <asp:Label ID="lblConMode" runat="server" Style="display: none;"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <table id="tblCarrierWnd" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwPlanCarrier" runat="server" Modal="true" VisibleStatusbar="false"
                            Title="Add Carrier" Behaviors="Move, Close" Width="600px" Height="200px">
                            <ContentTemplate>
                                <table id="tblPlanCarriers" runat="server" width="100%">
                                    <tr>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblCarrierType" runat="server" Text="Carrier Type:"></asp:Label>
                                        </td>
                                        <td valign="top" align="left" style="width: 100px; white-space: nowrap;">
                                            <telerik:RadComboBox ID="rcbCarrierTypes" runat="server" DataTextField="car_typ_code"
                                                DataValueField="car_typ_id" EmptyMessage="Select" EnableLoadOnDemand="true" Style="text-transform: uppercase"
                                                OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                MarkFirstMatch="true" Filter="StartsWith" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                AppendDataBoundItems="true" ClientEvents-OnKeyPress="RestrictEnterKey" Width="110px"
                                                TabIndex="1">
                                                <WebServiceSettings Path="SetupPlans.aspx" Method="GetCarriers">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblManCarType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:Label ID="lblCarrierTypes" runat="server" SkinID="NoBold" Style="display: none;"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvCarTypes" runat="server" ControlToValidate="rcbCarrierTypes"
                                                ErrorMessage="<br />Please select Carrier Type" ForeColor="Red" ValidationGroup="vgCarriers"
                                                InitialValue="" Display="Dynamic">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" style="white-space: nowrap;">
                                            <asp:Label ID="lblPartyNum" runat="server" Text="Party Num:"></asp:Label>
                                        </td>
                                        <td valign="top" align="left" style="white-space: nowrap;">
                                            <telerik:RadComboBox ID="rcbPartyNum" runat="server" EnableLoadOnDemand="true" DataValueField="pty_id"
                                                MarkFirstMatch="true" Filter="StartsWith" DataTextField="pty_num" AppendDataBoundItems="true"
                                                OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" Style="text-transform: uppercase"
                                                OnClientItemsRequested="rcb_OnClientItemsRequested" Width="58%" EmptyMessage="Select"
                                                DropDownWidth="200px" TabIndex="2">
                                                <WebServiceSettings Path="SetupPlans.aspx" Method="GetPartyNum">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblManCarParty" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:Label ID="lblPtyNum" runat="server" SkinID="NoBold" Style="display: none;"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvCarParty" runat="server" ControlToValidate="rcbPartyNum"
                                                ErrorMessage="<br />Please select Party Num" ForeColor="Red" ValidationGroup="vgCarriers"
                                                InitialValue="" Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" align="left" style="white-space: nowrap;">
                                            <asp:Label ID="lblEffectiveDate" runat="server" Text="Eff Date:"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 100px; white-space: nowrap;">
                                            <telerik:RadDatePicker ID="rdpCarEffDate" runat="server" AutoPostBack="false" MinDate="01/01/1900"
                                                MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy" Width="100px">
                                                <DateInput ID="diCarEffDate" runat="server" TabIndex="3">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblManCarEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvCarEffDate" runat="server" ControlToValidate="rdpCarEffDate"
                                                ErrorMessage="<br />Please enter Effective Date" ForeColor="Red" ValidationGroup="vgCarriers"
                                                Display="Dynamic">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" style="white-space: nowrap;">
                                            <asp:Label ID="lblTerminationDate" runat="server" Text="Term Date:"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpCarTermDate" runat="server" AutoPostBack="false" MinDate="01/01/1900"
                                                MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy" Width="100px">
                                                <DateInput ID="diCarTermDate" runat="server" TabIndex="4">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblrfvTermDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvCarTermDate" runat="server" ControlToValidate="rdpCarTermDate"
                                                Display="Dynamic" ErrorMessage="</br>Please enter Term date" ForeColor="Red"
                                                ValidationGroup="vgCarriers"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="3">
                                        </td>
                                        <td valign="top" style="width: 200px">
                                            <asp:CompareValidator ID="cvCarTermDate" runat="server" ControlToValidate="rdpCarTermDate"
                                                ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="vgCarriers"
                                                Type="Date" ControlToCompare="rdpCarEffDate" ErrorMessage="Term Date should be greater than or equal to effective Date"></asp:CompareValidator>
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td colspan="4" valign="top">
                                            <asp:ImageButton ID="imgCarSave" runat="server" CommandName="PerformInsert" ToolTip="Save"
                                                OnClientClick="return imgCarSave_OnClientClick(this);" TabIndex="5" ValidationGroup="vgCarriers"
                                                CausesValidation="true" ImageUrl="~/Picture/Update.gif" Style="vertical-align: middle;" />
                                            <asp:ImageButton ID="imgCarCancel" runat="server" CommandName="Cancel" ToolTip="Cancel the Changes"
                                                OnClientClick="return imgCarCancel_OnClientClick(this);" TabIndex="6" ImageUrl="~/Picture/Cancel.gif"
                                                Style="vertical-align: middle;" />
                                            <asp:Label ID="lblMode" runat="server" Style="display: none;"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <table id="tblACACvgwnd" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwACACvg" runat="server" Modal="true" VisibleStatusbar="false"
                            Title="Add ACA Coverage" Behaviors="Move, Close" Width="600px" Height="180px">
                            <ContentTemplate>
                                <table id="tblACACoverages" runat="server" width="100%">
                                    <tr>
                                        <td valign="top" style="width: 100px; white-space: nowrap;">
                                            <asp:Label ID="lblACACoverage" runat="server" Text="ACA Coverage:"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 100px; white-space: nowrap;">
                                            <telerik:RadComboBox ID="rcbACACoverages" runat="server" TabIndex="1" OnClientSelectedIndexChanged="rcbACACoverages_OnClientSelectedIndexChanged"
                                                DropDownWidth="750px" DataTextField="aca_cvg_typ_code" DataValueField="aca_cov_id"
                                                EnableLoadOnDemand="true" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                OnClientTextChange="rcbACACoverages_OnClientTextChange" EmptyMessage="Select"
                                                Width="120px" HighlightTemplatedItems="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                ChangeTextOnKeyBoardNavigation="true" MarkFirstMatch="true" Filter="StartsWith">
                                                <HeaderTemplate>
                                                    <table width="700px">
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                                <asp:Label ID="lblACACov" runat="server" Text="ACA Coverage"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 380px;">
                                                                <asp:Label ID="lblACACoverage" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                            <td align="center" style="width: 110px;">
                                                                <asp:Label ID="lblACAExludeFlg" runat="server" Text="Exclude?"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                            <table width="700px">
                                                 <tr>
                                                    <td align="left" style="width: 80px;">
                                                          #= Text #
                                                    </td>
                                                    <td align="left" style="width: 380px;  white-space: nowrap">
                                                        #= Attributes.description #  
                                                    </td>
                                                    <td align="center" style="width: 110px">
                                                      #= Attributes.exclude_report_flag #   
                                                    </td>
                                                </tr>
                                            </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="SetupPlans.aspx" Method="GetACACvgType">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblACACode" runat="server" Style="display: none;" SkinID="NoBold"></asp:Label>
                                            <asp:Label ID="lblACACoverages" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvACACoverages" runat="server" ControlToValidate="rcbACACoverages"
                                                Display="Dynamic" ErrorMessage="<br />Please select ACA Coverage" ValidationGroup="vgACACoverages"
                                                InitialValue="" ForeColor="Red"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" style="width: 70px;">
                                            <asp:Label ID="lblDescription" runat="server" Text="Description:"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 100px;" align="left">
                                            <telerik:RadTextBox ID="rtbACADescription" runat="server" ReadOnly="true" Width="240px"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width: 100px; white-space: nowrap;">
                                            <asp:Label ID="lblACAEffDate" runat="server" Text="Eff Date:"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 100px; white-space: nowrap;" align="left">
                                            <telerik:RadDatePicker ID="rdpACACovEffdate" runat="server" AutoPostBack="false"
                                                MinDate="01-01-1900" MaxDate="01-01-3000" DateInput-DateFormat="MM-dd-yyyy" DateInput-TabIndex="2"
                                                Width="120px" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblEffeDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvACACvgEffDate" runat="server" ControlToValidate="rdpACACovEffdate"
                                                ErrorMessage="<br />Please enter Eff Date" ForeColor="Red" ValidationGroup="vgACACoverages"
                                                Display="Dynamic">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" style="width: 100px; white-space: nowrap;">
                                            <asp:Label ID="lblACATermDate" runat="server" Text="Term Date:"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 100px;" align="left">
                                            <telerik:RadDatePicker ID="rdpACACovTerminationdate" runat="server" AutoPostBack="false"
                                                MinDate="01-01-1900" MaxDate="01-01-3000" DateInput-DateFormat="MM-dd-yyyy" Width="120px">
                                                <DateInput ID="diTermdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    TabIndex="3">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 250px;" colspan="3">
                                        </td>
                                        <td valign="top" style="width: 250px">
                                            <asp:CompareValidator ID="cvACATermDate" runat="server" ControlToCompare="rdpACACovEffdate"
                                                ErrorMessage="Term date must be  greater than or <br/> equal To effective date"
                                                Display="Dynamic" Operator="GreaterThanEqual" ControlToValidate="rdpACACovTerminationdate"
                                                ForeColor="Red" ValidationGroup="vgACACoverages" Type="Date"></asp:CompareValidator>
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td valign="top" colspan="4">
                                            <asp:ImageButton ID="imgACASave" runat="server" CommandName="PerformInsert" ToolTip="Save"
                                                OnClientClick="return imgACASave_OnClientClick(this);" TabIndex="4" ValidationGroup="vgACACoverages"
                                                CausesValidation="true" ImageUrl="~/Picture/Update.gif" Style="vertical-align: middle;" />
                                            <asp:ImageButton ID="imgACACancel" runat="server" CommandName="Cancel" ToolTip="Cancel the Changes"
                                                OnClientClick="return imgACACvgCancel_OnClientClick(this);" TabIndex="5" ImageUrl="~/Picture/Cancel.gif"
                                                Style="vertical-align: middle;" />
                                            <asp:Label ID="lblACAMode" runat="server" Style="display: none"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <table id="tblFlexBenefits" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwFlexBenefit" runat="server" Modal="true" VisibleStatusbar="false"
                            Title="Add Flex Benefit" Behaviors="Move, Close" Width="700px" Height="300px">
                            <ContentTemplate>
                                <table id="tblFlexBenCont" runat="server" width="100%">
                                    <tr align="center">
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblFlxType" runat="server" Text="Flex Type: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadComboBox ID="rcbFlexType" runat="server" EmptyMessage="Select" DataTextField="flx_ben_type"
                                                OnClientItemsRequested="rcb_OnClientItemsRequested" DataValueField="flx_ben_id"
                                                EnableLoadOnDemand="true" AppendDataBoundItems="true" Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                AutoPostBack="false" MarkFirstMatch="true" HighlightTemplatedItems="true" Width="100px"
                                                DropDownWidth="400px" TabIndex="51">
                                                <HeaderTemplate>
                                                    <table width="425px">
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblHdrFlxType" runat="server" Text="Flex Type"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 325px;">
                                                                <asp:Label ID="lblHdrFlxDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                            <table width="425px">
                                                <tr>
                                                    <td align="left" style="width: 100px;">
                                                     #= Text #
                                                    </td>
                                                    <td align="left" style="width: 325px;">
                                                    #= Attributes.description #   
                                                    </td>
                                                </tr>
                                            </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="SetupPlans.aspx" Method="GetPlanFlexBenefitType">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblEditFlexType" SkinID="NoBold" runat="server" Style="display: none" />
                                            <asp:Label ID="lblFlxTyp" runat="server" Text="*" SkinID="clserror">
                                            </asp:Label>
                                            <br>
                                            <asp:RequiredFieldValidator ID="rfvFlexType" runat="server" ControlToValidate="rcbFlexType"
                                                ForeColor="Red" ValidationGroup="vgPlanFlexBene" ErrorMessage="Please select Flex Type"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblMaxAmt" runat="server" Text="Max Amount: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadNumericTextBox ID="rntbMaxAmt" runat="server" LabelWidth="64px" MaxLength="12"
                                                NumberFormat-DecimalDigits="2" Width="100px" TabIndex="52" Style="text-align: right;">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblMaxAmount" runat="server" Text="*" SkinID="clserror">
                                            </asp:Label>
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvMaxAmount" runat="server" ControlToValidate="rntbMaxAmt"
                                            Display="Dynamic" ErrorMessage="Please enter Max Amount" ForeColor="Red" ValidationGroup="vgPlanFlexBene"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblMaxUnit" runat="server" Text="Max Unit: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadComboBox ID="rcbMaxUnit" runat="server" Width="90px" TabIndex="53" MarkFirstMatch="true"
                                                Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="Annual" Value="ANNUAL" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Half Yearly" Value="HALF-YEARLY" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Quartely" Value="QUARTERLY" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Monthly" Value="MONTHLY" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblImpMaxUnit" runat="server" Text="*" SkinID="clserror">
                                            </asp:Label>
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvMaxUnit" runat="server" ControlToValidate="rcbMaxUnit"
                                            Display="Dynamic" ErrorMessage="Please enter Max Unit" ForeColor="Red" ValidationGroup="vgPlanFlexBene"></asp:RequiredFieldValidator>
                                        </td>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblReconMethod" runat="server" Text="Reconcile Method: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadComboBox ID="rcbRecMethod" runat="server" Width="120px" TabIndex="54"
                                                MarkFirstMatch="true" Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="Contribution" Value="CONTRIBUTION"
                                                        Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Check Register" Value="CHECK_REGISTER" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblRecMethod" runat="server" Text="*" SkinID="clserror">
                                            </asp:Label>
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvRecMethod" runat="server" ControlToValidate="rcbRecMethod"
                                            Display="Dynamic" ErrorMessage="Please select Reconcile Method" ForeColor="Red"
                                            ValidationGroup="vgPlanFlexBene"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblFlxIntg" runat="server" Text="Flex Integration?: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="cbFlexIntFlag" runat="server" TabIndex="55" />
                                        </td>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblAutoCont" runat="server" Text="Auto Contribution?: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="cbAlwContriFlg" runat="server" Checked="true" TabIndex="56" />
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblAllowOvrDrft" runat="server" Text="Allow OverDraft?: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="cbAlwOverdrFlg" runat="server" TabIndex="57" />
                                        </td>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblAllRolover" runat="server" Text="Allow Rollover?: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="cbAlwRollFlg" runat="server" TabIndex="58" />
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblAllwDifCycle" runat="server" Text="Allow Diff Cycle?: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="cbAlwDiffFlg" runat="server" Checked="true" TabIndex="59" />
                                        </td>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblDebitCrdInt" runat="server" Text="Debit Card Interface?: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="cbDebitCrd" runat="server" TabIndex="60" />
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblExtDosDays" runat="server" Text="Ext DOS Days: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadNumericTextBox ID="rntbExtDosDays" runat="server" MaxLength="3" NumberFormat-DecimalDigits="0"
                                                Width="40px" TabIndex="61">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblImpExtDosDays" runat="server" Text="*" SkinID="clserror">
                                            </asp:Label>
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvExtDosDays" runat="server" ControlToValidate="rntbExtDosDays"
                                            Display="Dynamic" ErrorMessage="Please enter Ext DOS Days" ForeColor="Red" ValidationGroup="vgPlanFlexBene"></asp:RequiredFieldValidator>
                                        </td>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblExtSubmDays" runat="server" Text="Ext Submission Days: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadNumericTextBox ID="rntbExtSubmDays" runat="server" MaxLength="3" NumberFormat-DecimalDigits="0"
                                                Width="40px" TabIndex="62">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblImpExtSubmDays" runat="server" Text="*" SkinID="clserror">
                                            </asp:Label>
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvExtSubmDays" runat="server" ControlToValidate="rntbExtSubmDays"
                                            Display="Dynamic" ErrorMessage="Please enter Ext Submission Days" ForeColor="Red"
                                            ValidationGroup="vgPlanFlexBene"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblProcOrder" runat="server" Text="Order: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadNumericTextBox ID="rntbPrcsOrder" runat="server" MaxLength="1" NumberFormat-DecimalDigits="0"
                                                Width="30px" TabIndex="63">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblPrcsOrder" runat="server" Text="*" SkinID="clserror">
                                            </asp:Label>
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvPrcsOrder" runat="server" ControlToValidate="rntbPrcsOrder"
                                            Display="Dynamic" ErrorMessage="Please enter Order" ForeColor="Red" ValidationGroup="vgPlanFlexBene"></asp:RequiredFieldValidator>
                                        </td>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblAssgnmet" runat="server" Text="Assignment: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadComboBox ID="rcbAccAssign" runat="server" Width="90px" TabIndex="64"
                                                MarkFirstMatch="true" Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="EMPLOYEE" Value="D" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="PROVIDER" Value="A" />
                                                    <telerik:RadComboBoxItem runat="server" Text="ORIGINAL" Value="O" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblAccAssign" runat="server" Text="*" SkinID="clserror">
                                            </asp:Label>
                                            <br>
                                            <asp:RequiredFieldValidator ID="rfvAccAssign" runat="server" ControlToValidate="rcbAccAssign"
                                                Display="Dynamic" ErrorMessage="Please select Assignment" ForeColor="Red" ValidationGroup="vgPlanFlexBene"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td colspan="4" align="center">
                                            <asp:ImageButton ID="imgFlxBenSave" runat="server" OnClientClick="return imgFlxBenSave_OnClientClicking(this);"
                                                CommandName="PerformInsert" ToolTip="Save" TabIndex="65" ValidationGroup="vgPlanFlexBene"
                                                CausesValidation="true" ImageUrl="~/Picture/Update.gif" Style="vertical-align: middle;" />
                                            <asp:HiddenField ID="hfFlexBen" runat="server" />
                                            <asp:ImageButton ID="imgFlxBenCancel" runat="server" CommandName="Cancel" ToolTip="Cancel the Changes"
                                                OnClientClick="return imgFlxBenCancel_OnClientClicked(this); " TabIndex="66"
                                                ImageUrl="~/Picture/Cancel.gif" Style="vertical-align: middle;" />
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <table id="tblIneCodeEff" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwInelCode" runat="server" Modal="true" VisibleStatusbar="false"
                            Title="Add Inel Code" Behaviors="Move, Close" Width="800px" Height="150px">
                            <ContentTemplate>
                                <table id="tblIneCode" runat="server" width="100%">
                                    <tr align="center">
                                        <td valign="top">
                                            <asp:Label ID="lblIneCode" runat="server" Text="Inel Code: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadComboBox ID="rcbPaidIneCde" runat="server" EmptyMessage="Select" DataTextField="ine_code"
                                                OnClientItemsRequested="rcb_OnClientItemsRequested" DataValueField="ine_id" OnClientSelectedIndexChanged="rcbPaidIneCde_OnClientSelectedIndexChanged"
                                                EnableLoadOnDemand="true" AppendDataBoundItems="true" Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                AutoPostBack="false" MarkFirstMatch="true" HighlightTemplatedItems="true" Width="100px"
                                                DropDownWidth="450px" TabIndex="1051">
                                                <HeaderTemplate>
                                                    <table width="425px">
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblHdrIneCode" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 325px;">
                                                                <asp:Label ID="lblHdrIneDesc" runat="server" Text="Comment"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                            <table width="425px">
                                                <tr>
                                                    <td align="left" style="width: 100px;">
                                                     #= Text #
                                                    </td>
                                                    <td align="left" style="width: 325px;">
                                                    #= Attributes.Comment #   
                                                    </td>
                                                </tr>
                                            </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="SetupPlans.aspx" Method="GetInelCode">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblReqPaidIneCde" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvPaidIneCde" runat="server" ControlToValidate="rcbPaidIneCde"
                                                ForeColor="Red" ValidationGroup="vgPaidInelCodes" ErrorMessage="Please select Inel Code"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblCmt" runat="server" Text="Comment: "></asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblCmtDes" runat="server" SkinID="NoBold" TabIndex="1052" Width="500px"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr valign="top" align="center">
                                        <td colspan="4" align="center">
                                            <asp:ImageButton ID="imgIneSave" runat="server" OnClientClick="return imgIneSave_OnClientClicking(this);"
                                                CommandName="PerformInsert" ToolTip="Save" TabIndex="1053" ValidationGroup="vgPaidInelCodes"
                                                CausesValidation="true" ImageUrl="~/Picture/Update.gif" Style="vertical-align: middle;" />
                                            <asp:ImageButton ID="imgIneCancel" runat="server" CommandName="Cancel" ToolTip="Cancel the Changes"
                                                OnClientClick="return imgIneCancel_OnClientClicked(this); " TabIndex="1054" ImageUrl="~/Picture/Cancel.gif"
                                                Style="vertical-align: middle;" />
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <table id="tblFlexPlanTypes" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwFlexPlanTypes" runat="server" Modal="true" VisibleStatusbar="false"
                            Behaviors="Move, Close" Width="550px" Height="150px">
                            <ContentTemplate>
                                <table id="tblPlnTypDtl" runat="server" width="100%">
                                    <tr align="center">
                                        <td valign="top">
                                            <asp:Label ID="lblFlxPlnTyp" runat="server" Text="Plan Type: "></asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <telerik:RadComboBox ID="rcbPaidPlnTypes" runat="server" EmptyMessage="Select" DataTextField="pln_typ_code"
                                                OnClientItemsRequested="rcb_OnClientItemsRequested" DataValueField="pln_typ_id"
                                                OnClientSelectedIndexChanged="rcbPaidPlnTypes_OnClientSelectedIndexChanged" EnableLoadOnDemand="true"
                                                AppendDataBoundItems="true" Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                AutoPostBack="false" MarkFirstMatch="true" HighlightTemplatedItems="true" Width="125px"
                                                DropDownWidth="400px" TabIndex="1041">
                                                <HeaderTemplate>
                                                    <table width="425px">
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblHdrPlnType" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 325px;">
                                                                <asp:Label ID="lblHdrPlnDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                            <table width="425px">
                                                <tr>
                                                    <td align="left" style="width: 100px;">
                                                     #= Text #
                                                    </td>
                                                    <td align="left" style="width: 325px;">
                                                    #= Attributes.description #   
                                                    </td>
                                                </tr>
                                            </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="SetupPlans.aspx" Method="GetFlexPlanType">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblEditPlanType" SkinID="NoBold" runat="server" Style="display: none" />
                                            <asp:Label ID="lblPaidPln" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvPaidPlanTyp" runat="server" ControlToValidate="rcbPaidPlnTypes"
                                                ErrorMessage=" <br />Please select Plan Type" ForeColor="Red" ValidationGroup="vgPaidPlnTypes"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblDesc" runat="server" Text="Description: "></asp:Label>
                                        </td>
                                        <td valign="top" align="left">
                                            <asp:Label ID="lblEditPlanDesc" runat="server" SkinID="NoBold" TabIndex="1042" Width="200px"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td align="right">
                                            <asp:Label ID="lblCopay" runat="server" Text="Copay?: "></asp:Label>
                                        </td>
                                        <td align="left">
                                            <asp:CheckBox ID="cbAllowCopay" runat="server" Checked="true" TabIndex="1043" />
                                        </td>
                                        <td align="right">
                                            <asp:Label ID="lblDed" runat="server" Text="Ded?: "></asp:Label>
                                        </td>
                                        <td align="left">
                                            <asp:CheckBox ID="cbAllowDeductible" runat="server" Checked="true" TabIndex="1044" />
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td colspan="4" align="center">
                                            <asp:ImageButton ID="imgPlnTypeSave" runat="server" OnClientClick="return imgPlnTypeSave_OnClientClicking(this);"
                                                CommandName="PerformInsert" ToolTip="Save" TabIndex="1045" ValidationGroup="vgPaidPlnTypes"
                                                CausesValidation="true" ImageUrl="~/Picture/Update.gif" Style="vertical-align: middle;" />
                                            <asp:HiddenField ID="hfPlnTypMode" runat="server" />
                                            <asp:ImageButton ID="imgPlnTypeCancel" runat="server" CommandName="Cancel" ToolTip="Cancel the Changes"
                                                OnClientClick="return imgPlnTypeCancel_OnClientClicked(this); " TabIndex="1046"
                                                ImageUrl="~/Picture/Cancel.gif" Style="vertical-align: middle;" />
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <table id="tblPlansWnd" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwPlans" runat="server" Modal="true" VisibleStatusbar="false"
                            Title="Add Plan" Behaviors="Move, Close" Width="700px" Height="350px">
                            <ContentTemplate>
                                <table width="100%">
                                    <tr align="center">
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblPlnTypCode" runat="server" Text="Type: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadComboBox runat="server" ID="rcbPlnTypCode" Filter="StartsWith" AppendDataBoundItems="true"
                                                DataTextField="pln_typ_code" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" Width="130px" DataValueField="pln_typ_id"
                                                TabIndex="1" DropDownWidth="130px" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                EnableLoadOnDemand="true" EmptyMessage="Select" OnClientSelectedIndexChanged="rcbPlnTypCode_OnClientSelectedIndexChanged">
                                                <WebServiceSettings Path="SetupPlans.aspx" Method="GetPlanType">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblManPlanTypCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:Label ID="lblEditPlanTypes" SkinID="NoBold" runat="server" Style="display: none" />
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvPlanTypCode" runat="server" ControlToValidate="rcbPlnTypCode"
                                                EnableClientScript="true" InitialValue="" ErrorMessage="Please select Plan Type Code"
                                                ForeColor="Red" ValidationGroup="vgPlan" Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblPlnTyp" runat="server" Text="Plan Num: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbEditPlanNum" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="100px" MaxLength="10" Style="text-transform: uppercase;" TabIndex="2">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManPlanNum" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvPlanNum" runat="server" ControlToValidate="rtbEditPlanNum"
                                                EnableClientScript="true" ErrorMessage="Please enter Plan Num" ForeColor="Red"
                                                ValidationGroup="vgPlan" Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr align="center" valign="top">
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblPlnFunTypes" runat="server" Text="Funding Type: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadComboBox runat="server" ID="rcbPlnFunTypes" Filter="StartsWith" AppendDataBoundItems="true"
                                                DataTextField="pln_fnd_typ_code" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                EnableLoadOnDemand="true" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" Width="130px" DataValueField="pln_fnd_id"
                                                DropDownWidth="130px" TabIndex="3">
                                                <WebServiceSettings Path="SetupPlans.aspx" Method="GetPlanFundType">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblManPlanFunTyp" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvPlanFunTyp" runat="server" ControlToValidate="rcbPlnFunTypes"
                                                EnableClientScript="true" InitialValue="" ErrorMessage="Please select Plan Funding Type"
                                                ForeColor="Red" ValidationGroup="vgPlan" Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblRateType" runat="server" Text="Rate Type: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadComboBox ID="rcbScheduleType" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                HighlightTemplatedItems="true" Width="130px" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                TabIndex="4">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="STANDARD" Value="STANDARD" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="VOLUNTARY" Value="VOLUNTARY" />
                                                    <telerik:RadComboBoxItem Text="ANCILLARY" Value="ANCILLARY" />
                                                    <telerik:RadComboBoxItem Text="INDIVIDUAL" Value="INDIVIDUAL" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblManRateType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:Label ID="lblEditScheduleType" runat="server" SkinID="NoBold" Style="display: none"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvSchTyp" runat="server" ControlToValidate="rcbScheduleType"
                                                EnableClientScript="true" ErrorMessage="Please Select Rate Type" ForeColor="Red"
                                                ValidationGroup="vgPlan" InitialValue="" Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblEffDate" runat="server" Text="Eff Date: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadDatePicker ID="rdpEffDate" runat="server" Width="100px" AutoPostBack="false"
                                                MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy" DateInput-TabIndex="5"
                                                DateInput-ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblEditEffDate" runat="server" SkinID="NoBold" Style="display: none"></asp:Label>
                                            <asp:Label ID="lblManEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpEffDate"
                                                ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgPlan"
                                                EnableClientScript="true" Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblTermDate" runat="server" Text="Term Date: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="100px" AutoPostBack="false"
                                                MinDate="01-01-1900" MaxDate="01-01-3000" DateInput-DateFormat="MM-dd-yyyy" DateInput-TabIndex="6"
                                                DateInput-ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblEditTermDate" runat="server" SkinID="NoBold" Style="display: none"></asp:Label>
                                            <asp:Label ID="lblManTermDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvTermDate" runat="server" ControlToValidate="rdpTermDate"
                                                EnableClientScript="true" ErrorMessage="Please enter Term Date" ForeColor="Red"
                                                ValidationGroup="vgPlan" Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblDescrip" runat="server" Text="Description: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbDescription" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="200px" MaxLength="60" Style="text-transform: uppercase;" TabIndex="7">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDescription"
                                                ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgPlan"
                                                EnableClientScript="true" Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>

                                        <td align="center" valign="top" colspan="2">
                                            <asp:Label ID="lblSecondary" runat="server" Text="Secondary Insurance?:" Style="vertical-align: top;" SkinID="custom" Font-Bold="true"></asp:Label>
                                            <asp:CheckBox ID="cbSecIns" runat="server" TabIndex="8"/>
                                            <asp:Label ID="lblId" runat="server" Text="ID Card?: " Style="vertical-align: top;" SkinID="custom" Font-Bold="true"></asp:Label>
                                            <asp:CheckBox ID="chKeyIDCard" runat="server" onclick="return chKeyIDCard_onclick(this);"
                                                TabIndex="9"/>
                                            <asp:Label ID="lblAcaRep" runat="server" Text="ACA Rep?: " SkinID="custom" Font-Bold="true"
                                                Style="vertical-align: top;"></asp:Label>
                                            <asp:CheckBox ID="chkAcaRep" runat="server" TabIndex="10" />
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblSalaryReq" runat="server" Text="Salary Req?: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="chkSalReq" runat="server" TabIndex="11" />
                                        </td>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblAgeDet" runat="server" Text="Age Determination: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadComboBox ID="rcbAgeType" runat="server" Width="200px" TabIndex="12">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="Rate based on Insured DOB" Value="I" />
                                                    <telerik:RadComboBoxItem Text="Rate based on Dependant DOB" Value="D" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblBilled" runat="server" Text="Not Billed?: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="chkBill" runat="server" TabIndex="13" />
                                        </td>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblPolyNum" runat="server" Text="Policy Num: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbPolNum" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="14" Width="200px" MaxLength="30" Style="text-transform: uppercase;">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblPortDes" runat="server" Text="Portal Description: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbPortDesc" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="200px" MaxLength="512" Style="text-transform: uppercase;" TabIndex="15">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lbExtDes" runat="server" Text="External Pln Num: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbExtDesc" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                MaxLength="10" Width="200px" Style="text-transform: uppercase;" TabIndex="16">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblPortEn" runat="server" Text="Portal Enroll?: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="chkPortEn" runat="server" Checked="true" TabIndex="17" />
                                        </td>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblGrndFather" runat="server" Text="Grandfathered?: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="chkGrandFather" runat="server" TabIndex="18" />
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblHDHP" runat="server" Text="HDHP?: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="chkHdhp" runat="server" TabIndex="19" />
                                        </td>
                                        <td align="right" valign="top">
                                            <asp:Label ID="lblCerpassGroupNum" runat="server" Text="Cerpass Group Num:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbCerpassGrpNum" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                MaxLength="10" Width="200px" Style="text-transform: uppercase;" TabIndex="20">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td colspan="4" align="center" valign="top">
                                            <asp:ImageButton ID="imgBtnSave" runat="server" OnClientClick="return rbSave_OnClientClicking(this);"
                                                CommandName="PerformInsert" ToolTip="Save" TabIndex="20" ValidationGroup="vgPlan"
                                                CausesValidation="true" ImageUrl="~/Picture/Update.gif" Style="vertical-align: middle;" />
                                            <asp:HiddenField ID="hfPlanMode" runat="server" />
                                            <asp:ImageButton ID="imgBtnCancel" runat="server" CommandName="Cancel" ToolTip="Cancel the Changes"
                                                OnClientClick="return rbCancel_OnClientClicked(this); " TabIndex="21" ImageUrl="~/Picture/Cancel.gif"
                                                Style="vertical-align: middle;" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:HiddenField ID="hfPlanStatus" runat="server" />
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <table>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwInelComment" runat="server" Title="Comment" Width="600px"
                            Modal="true" Height="200px" VisibleStatusbar="false" Behaviors="Close,Resize,Move">
                            <ContentTemplate>
                                <telerik:RadTextBox ID="rtbInelComment" ReadOnly="true" runat="server" TextMode="MultiLine"
                                    Width="575px" Height="150px">
                                </telerik:RadTextBox>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <table id="tblFlex" runat="server" cellpadding="0" cellspacing="0">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td>
                                    <telerik:RadWindow ID="rwFlex" runat="server" Modal="true" VisibleStatusbar="false"
                                        Behaviors="Move, Close" Width="920px" Height="460px" OnClientShow="rwFlex_OnClientShow"
                                        OnClientClose="rwFlex_OnClientClose" CenterIfModal="true">
                                        <ContentTemplate>
                                            <table id="tblFlexPlan" runat="server" width="100%" cellpadding="0" cellspacing="0"
                                                style="table-layout: fixed;">
                                                <tr>
                                                    <td>
                                                        <table id="tblPayCycle" runat="server" width="100%" style="table-layout: fixed;"
                                                            cellpadding="0" cellspacing="0">
                                                            <tr>
                                                                <td>
                                                                    <table id="tblPayCycInsert" runat="server" style="display: none; table-layout: fixed">
                                                                        <tr>
                                                                            <td>
                                                                                <telerik:RadPanelBar ID="rpbPayroll" runat="server" Width="100%">
                                                                                    <Items>
                                                                                        <telerik:RadPanelItem runat="server" Text="" Font-Bold="true" ChildGroupCssClass="splitterItem"
                                                                                            PostBack="false" Value="rpiPayroll" Expanded="true">
                                                                                            <HeaderTemplate>
                                                                                                <table cellpadding="0" cellspacing="0" style="width: 100%; table-layout: fixed">
                                                                                                    <tr>
                                                                                                        <td style="width: 5%">
                                                                                                            <asp:Label ID="lblEdit" runat="server" Text=""></asp:Label>
                                                                                                        </td>
                                                                                                        <td style="width: 13%;" align="center">
                                                                                                            <asp:Label ID="lblCycType" runat="server" Text="Cycle Type"></asp:Label>
                                                                                                        </td>
                                                                                                        <td style="width: 12%" align="center">
                                                                                                            <asp:Label ID="lblEffDtHdr" runat="server" Text="Eff Date"></asp:Label>
                                                                                                        </td>
                                                                                                        <td style="width: 14%" align="center">
                                                                                                            <asp:Label ID="lblDayHdr" runat="server" Text="Day"></asp:Label>
                                                                                                        </td>
                                                                                                        <td style="width: 11%" align="center">
                                                                                                            <asp:Label ID="lblDayMonHdr" runat="server" Text="Day 1 (Month)"> </asp:Label>
                                                                                                        </td>
                                                                                                        <td style="width: 13%" align="center">
                                                                                                            <asp:Label ID="lblDaySemHdr" runat="server" Text="Day 2 (Semi Mon)"></asp:Label>
                                                                                                        </td>
                                                                                                        <td style="width: 10%" align="center">
                                                                                                            <asp:Label ID="lblTermDtHdr" runat="server" Text="Term Date"></asp:Label>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                </table>
                                                                                            </HeaderTemplate>
                                                                                            <ContentTemplate>
                                                                                                <table cellpadding="0" cellspacing="0" style="width: 100%; table-layout: fixed">
                                                                                                    <tr>
                                                                                                        <td align="center" style="width: 5%; white-space: nowrap; vertical-align: top; padding-top: 5px">
                                                                                                            <asp:ImageButton ID="ibSave" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/Save.gif"
                                                                                                                ToolTip="Save" ValidationGroup="vgPayCycle" TabIndex="107" OnClientClick="return imgFlexSave_OnClientClick(this);" />
                                                                                                            <asp:ImageButton ID="ibCancel" runat="server" TabIndex="108" Height="18px" Width="18px"
                                                                                                                ImageUrl="~/Picture/Cancel.gif" ToolTip="Cancel" OnClientClick="return imgFlexCancel_OnClientClick(this);" />
                                                                                                            <asp:HiddenField ID="hfPayCycMode" runat="server" />
                                                                                                        </td>
                                                                                                        <td style="width: 13%; vertical-align: top; padding-top: 2px" align="center">
                                                                                                            <telerik:RadComboBox ID="rcbCycleType" runat="server" EmptyMessage="Select" DataTextField="cyc_typ_code"
                                                                                                                EnableLoadOnDemand="true" DataValueField="cyc_typ_id" MarkFirstMatch="true" Filter="StartsWith"
                                                                                                                OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                                                                                Width="100px" HighlightTemplatedItems="true" DropDownWidth="400px" TabIndex="101">
                                                                                                                <HeaderTemplate>
                                                                                                                    <table width="400px">
                                                                                                                        <tr>
                                                                                                                            <td align="left" style="width: 100px;">
                                                                                                                                <asp:Label ID="lblHdrCycType" runat="server" Text="Cycle Type"></asp:Label>
                                                                                                                            </td>
                                                                                                                            <td align="left" style="width: 250px;">
                                                                                                                                <asp:Label ID="lblHdrCycDesc" runat="server" Text="Description"></asp:Label>
                                                                                                                            </td>
                                                                                                                        </tr>
                                                                                                                    </table>
                                                                                                                </HeaderTemplate>
                                                                                                                <ClientItemTemplate>
                                                                                                                  <table width="425px">
                                                                                                                        <tr>
                                                                                                                            <td align="left" style="width: 100px;">
                                                                                                            #= Text #
                                                                                                                            </td>
                                                                                                                            <td align="left" style="width: 250px;">
                                                                                                                #= Attributes.description #   
                                                                                                                            </td>
                                                                                                                        </tr>
                                                                                                                    </table>
                                                                                                                </ClientItemTemplate>
                                                                                                                <WebServiceSettings Path="SetupPlans.aspx" Method="GetCycleTypes">
                                                                                                                </WebServiceSettings>
                                                                                                            </telerik:RadComboBox>
                                                                                                            <asp:Label ID="lblEditCyType" runat="server" TabIndex="1" SkinID="NoBold" Style="display: none;"></asp:Label>
                                                                                                            <asp:Label ID="lblrfCycType" runat="server" Text="*" ForeColor="Red">
                                                                                                            </asp:Label>
                                                                                                            <asp:RequiredFieldValidator ID="rfvCycleTyp" runat="server" ControlToValidate="rcbCycleType"
                                                                                                                ForeColor="Red" Display="Dynamic" ErrorMessage="</br>Please select Cycle Type"
                                                                                                                ValidationGroup="vgPayCycle"></asp:RequiredFieldValidator>
                                                                                                        </td>
                                                                                                        <td style="width: 12%; vertical-align: top; padding-top: 2px" align="center">
                                                                                                            <telerik:RadDatePicker ID="rdpPlnCyclEffDate" runat="server" Width="100px" AutoPostBack="false"
                                                                                                                DateInput-DisplayDateFormat="MM-dd-yyyy" MinDate="01/01/1900" MaxDate="01/01/3000"
                                                                                                                DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" DateInput-DateFormat="MM-dd-yyyy"
                                                                                                                DateInput-TabIndex="102">
                                                                                                            </telerik:RadDatePicker>
                                                                                                            <asp:Label ID="lblEditCyEffDate" runat="server" TabIndex="102" SkinID="NoBold" Style="display: none;"></asp:Label>
                                                                                                            <asp:Label ID="lblImpCycEffDate" runat="server" Text="*" SkinID="clserror">
                                                                                                            </asp:Label>
                                                                                                            </br>
                                                                                                        <asp:RequiredFieldValidator ID="rfvFlexEffDate" runat="server" ControlToValidate="rdpPlnCyclEffDate"
                                                                                                            ForeColor="Red" Display="Dynamic" ErrorMessage="Please enter Eff Date" ValidationGroup="vgPayCycle"></asp:RequiredFieldValidator>
                                                                                                        </td>
                                                                                                        <td style="width: 14%; vertical-align: top; padding-top: 2px" align="center">
                                                                                                            <telerik:RadComboBox ID="rcbDayOfWeek" runat="server" EmptyMessage="Select" ResolvedRenderMode="Classic"
                                                                                                                AppendDataBoundItems="True" Width="90px" TabIndex="103" MarkFirstMatch="true"
                                                                                                                Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                                                                                <Items>
                                                                                                                    <telerik:RadComboBoxItem runat="server" Text="Select" Value="" />
                                                                                                                    <telerik:RadComboBoxItem runat="server" Text="Monday" Value="MONDAY" />
                                                                                                                    <telerik:RadComboBoxItem runat="server" Text="Tuesday" Value="TUESDAY" />
                                                                                                                    <telerik:RadComboBoxItem runat="server" Text="Wednesday" Value="WEDNESDAY" />
                                                                                                                    <telerik:RadComboBoxItem runat="server" Text="Thursday" Value="THURSDAY" />
                                                                                                                    <telerik:RadComboBoxItem runat="server" Text="Friday" Value="FRIDAY" />
                                                                                                                </Items>
                                                                                                            </telerik:RadComboBox>
                                                                                                            <asp:Label ID="lblEditDayofWeek" runat="server" TabIndex="13" SkinID="NoBold" Style="display: none;"></asp:Label>
                                                                                                        </td>
                                                                                                        <td style="width: 13%; vertical-align: top; padding-top: 2px;" align="center">
                                                                                                            <telerik:RadNumericTextBox ID="rntbDayOfMoth" runat="server" LabelWidth="64px" Resize="None"
                                                                                                                MaxValue="28" MinValue="1" MaxLength="2" NumberFormat-DecimalDigits="0" NumberFormat-NegativePattern="n"
                                                                                                                ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-AllowRounding="true"
                                                                                                                ResolvedRenderMode="Classic" Width="30px" TabIndex="104">
                                                                                                            </telerik:RadNumericTextBox>
                                                                                                            <asp:Label ID="lblEditDayOfMonth" runat="server" TabIndex="104" SkinID="NoBold" Style="display: none;"></asp:Label>
                                                                                                        </td>
                                                                                                        <td style="width: 13%; vertical-align: top; padding-top: 2px;" align="center">
                                                                                                            <telerik:RadNumericTextBox ID="rntbDayOfMothSem" runat="server" LabelWidth="64px"
                                                                                                                MaxValue="28" MinValue="1" MaxLength="2" Resize="None" ResolvedRenderMode="Classic"
                                                                                                                ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-AllowRounding="true"
                                                                                                                NumberFormat-DecimalDigits="0" TabIndex="105" NumberFormat-NegativePattern="n"
                                                                                                                Width="30px">
                                                                                                            </telerik:RadNumericTextBox>
                                                                                                            <asp:Label ID="lblEditDayOfMonthSemi" runat="server" TabIndex="105" SkinID="NoBold"
                                                                                                                Style="display: none;"></asp:Label>
                                                                                                        </td>
                                                                                                        <td style="width: 10%; vertical-align: top; padding-top: 2px;" align="center">
                                                                                                            <telerik:RadDatePicker ID="rdpPlnCyclTermDate" runat="server" Width="100px" AutoPostBack="false"
                                                                                                                MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                                                DateInput-TabIndex="106" DateInput-DateFormat="MM-dd-yyyy">
                                                                                                            </telerik:RadDatePicker>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                </table>
                                                                                            </ContentTemplate>
                                                                                        </telerik:RadPanelItem>
                                                                                    </Items>
                                                                                </telerik:RadPanelBar>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td>
                                                                    <table id="tblPayCycContent" runat="server" style="table-layout: fixed">
                                                                        <tr>
                                                                            <td>
                                                                                <telerik:RadGrid ID="rgPlnPayrolCycle" runat="server" AllowSorting="true" GroupPanelPosition="Top"
                                                                                    ResolvedRenderMode="Classic" Width="100%" AllowAutomaticInserts="true" AllowAutomaticDeletes="true"
                                                                                    AllowAutomaticUpdates="true">
                                                                                    <ValidationSettings CommandsToValidate="PerformInsert, Update" EnableModelValidation="true" />
                                                                                    <ClientSettings>
                                                                                        <Selecting AllowRowSelect="true" />
                                                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="70px" />
                                                                                        <ClientEvents OnCommand="rgPlnPayrolCycle_OnCommand" />
                                                                                    </ClientSettings>
                                                                                    <MasterTableView AllowMultiColumnSorting="true" AllowFilteringByColumn="false" AutoGenerateColumns="False"
                                                                                        ClientDataKeyNames="PlnId,PlnCycleID,CycTypId,effective_date,DayOfWeek,DayofMonth,DayOfMonthSemi,termination_date"
                                                                                        Width="100%" EditMode="InPlace" CommandItemDisplay="Top">
                                                                                        <CommandItemSettings ShowAddNewRecordButton="true" AddNewRecordText="Add Payroll Cycle"
                                                                                            RefreshText="Refresh" />
                                                                                        <Columns>
                                                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="FlexPlanEditCmdColumn"
                                                                                                InsertText="Save" UpdateText="Update" HeaderStyle-Wrap="false" HeaderStyle-VerticalAlign="Top"
                                                                                                HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="20px">
                                                                                                <ItemStyle Wrap="false" VerticalAlign="Top" Width="20px" />
                                                                                            </telerik:GridEditCommandColumn>
                                                                                            <telerik:GridBoundColumn DataField="CycTypCode" FilterControlAltText="Filter CycTypCode  column"
                                                                                                AutoPostBackOnFilter="true" HeaderText="Cycle Type" SortExpression="CycTypCode"
                                                                                                UniqueName="CycTypCode">
                                                                                                <HeaderStyle Width="60px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                                <ItemStyle Width="60px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="effective_date" FilterControlAltText="Filter effective_date  column"
                                                                                                AutoPostBackOnFilter="true" HeaderText="Eff Date" SortExpression="effective_date"
                                                                                                UniqueName="effective_date">
                                                                                                <HeaderStyle Width="50px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                                <ItemStyle Width="50px" HorizontalAlign="Center" VerticalAlign="top" Wrap="false" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="DayOfWeek" FilterControlAltText="Filter DayOfWeek  column"
                                                                                                AutoPostBackOnFilter="true" HeaderText="Day" SortExpression="DayOfWeek" UniqueName="DayOfWeek">
                                                                                                <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                                <ItemStyle Width="90px" HorizontalAlign="Center" VerticalAlign="top" Wrap="false" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="DayofMonth" FilterControlAltText="Filter DayofMonth  column"
                                                                                                AutoPostBackOnFilter="true" HeaderText="Day 1 (Month)" SortExpression="DayofMonth"
                                                                                                UniqueName="DayofMonth">
                                                                                                <HeaderStyle Width="50px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                                <ItemStyle Width="50px" HorizontalAlign="Right" VerticalAlign="top" Wrap="false" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="DayOfMonthSemi" FilterControlAltText="Filter DayOfMonthSemi  column"
                                                                                                AutoPostBackOnFilter="true" HeaderText="Day 2 (Semi Mon)" SortExpression="DayOfMonthSemi"
                                                                                                UniqueName="DayOfMonthSemi">
                                                                                                <HeaderStyle Width="70px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                                <ItemStyle Width="70px" HorizontalAlign="Right" VerticalAlign="top" Wrap="false" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="termination_date" FilterControlAltText="Filter termination_date  column"
                                                                                                AutoPostBackOnFilter="true" HeaderText="Term Date" SortExpression="termination_date"
                                                                                                UniqueName="termination_date">
                                                                                                <HeaderStyle Width="50px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                                <ItemStyle Width="50px" HorizontalAlign="Center" VerticalAlign="top" Wrap="false" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridTemplateColumn UniqueName="PayrolSchColmn">
                                                                                                <ItemTemplate>
                                                                                                    <telerik:RadButton ID="rbPayrolSchedule" runat="server" Text="Schedule" AutoPostBack="false"
                                                                                                        OnClientClicked="rbPayrolSchedule_OnClientClicked">
                                                                                                    </telerik:RadButton>
                                                                                                </ItemTemplate>
                                                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                                            </telerik:GridTemplateColumn>
                                                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                                                UniqueName="DeleteFlexPlans">
                                                                                                <HeaderStyle Wrap="false" HorizontalAlign="Center" Width="20px" />
                                                                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="20px" />
                                                                                            </telerik:GridButtonColumn>
                                                                                        </Columns>
                                                                                    </MasterTableView>
                                                                                </telerik:RadGrid>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td align="center">
                                                                    <table id="tblPlanFlexBen" runat="server" style="table-layout: fixed; width: 100%">
                                                                        <tr>
                                                                            <td align="center">
                                                                                <telerik:RadGrid ID="rgPlanFlexBenefits" runat="server" AllowSorting="true" GroupPanelPosition="Top"
                                                                                    Width="100%" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                                                                    AutoGenerateColumns="false" PageSize="50">
                                                                                    <ValidationSettings ValidationGroup="vgPlanFlexBene" CommandsToValidate="PerformInsert, Update"
                                                                                        EnableModelValidation="true" />
                                                                                    <ClientSettings EnablePostBackOnRowClick="false">
                                                                                        <Selecting AllowRowSelect="true" />
                                                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" ScrollHeight="150px" />
                                                                                        <ClientEvents OnCommand="rgPlanFlexBenefits_OnCommand" OnGridCreated="rgPaid_OnGridCreated"
                                                                                            OnRowSelected="rgPlanFlexBenefits_OnRowSelected" OnRowDataBound="rgPlanFlexBenefits_OnRowDataBound" />
                                                                                    </ClientSettings>
                                                                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="PlnFlxBenID" ClientDataKeyNames="FlxBenId,PlnFlxBenID,PlnId"
                                                                                        Width="100%" CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true"
                                                                                        PageSize="50">
                                                                                        <CommandItemSettings AddNewRecordText="Add Flex Benefit" RefreshText="Refresh" />
                                                                                        <Columns>
                                                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="FlexBeneEditCmdColumn"
                                                                                                InsertText="Save" UpdateText="Update" HeaderStyle-Wrap="false" HeaderStyle-VerticalAlign="Top"
                                                                                                HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center">
                                                                                                <HeaderStyle Width="30px" Wrap="false" />
                                                                                                <ItemStyle Wrap="false" VerticalAlign="Top" Width="30px" />
                                                                                            </telerik:GridEditCommandColumn>
                                                                                            <telerik:GridBoundColumn DataField="FlexBenCode" FilterControlAltText="Filter FlexBenCode column"
                                                                                                AutoPostBackOnFilter="true" HeaderText="Flex Type" SortExpression="FlexBenCode"
                                                                                                UniqueName="FlexBenCode">
                                                                                                <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                                <ItemStyle Width="80px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="MaxAmount" FilterControlAltText="Filter MaxAmount column"
                                                                                                DataFormatString="{0:n2}" AutoPostBackOnFilter="true" HeaderText="Max Amount"
                                                                                                SortExpression="MaxAmount" UniqueName="MaxAmount">
                                                                                                <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                                <ItemStyle Width="90px" HorizontalAlign="Right" VerticalAlign="top" Wrap="false" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="MaxUnit" FilterControlAltText="Filter MaxUnit column"
                                                                                                AutoPostBackOnFilter="true" HeaderText="Max Unit" SortExpression="MaxUnit" UniqueName="MaxUnit">
                                                                                                <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                                <ItemStyle Width="90px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="ReconcileMethod" FilterControlAltText="Filter ReconcileMethod column"
                                                                                                AutoPostBackOnFilter="true" HeaderText="Reconcile Method" SortExpression="ReconcileMethod"
                                                                                                UniqueName="ReconcileMethod">
                                                                                                <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                                <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridCheckBoxColumn DataField="FlxIntgrtnFlag" HeaderText="Flex Integration?"
                                                                                                UniqueName="FlxIntgrtnFlag" HeaderStyle-Font-Bold="true" Display="true">
                                                                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" Wrap="false" />
                                                                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                                                                            </telerik:GridCheckBoxColumn>
                                                                                            <telerik:GridCheckBoxColumn DataField="AutoContFlag" HeaderText="Auto Contribution?"
                                                                                                UniqueName="AutoContFlag" HeaderStyle-Font-Bold="true" Display="true">
                                                                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" Wrap="false" />
                                                                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                                                                            </telerik:GridCheckBoxColumn>
                                                                                            <telerik:GridCheckBoxColumn DataField="AllowOvrDrftFlag" HeaderText="Allow OverDraft?"
                                                                                                UniqueName="AllowOvrDrftFlag" HeaderStyle-Font-Bold="true" Display="true">
                                                                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" Wrap="false" />
                                                                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                                                                            </telerik:GridCheckBoxColumn>
                                                                                            <telerik:GridCheckBoxColumn DataField="AllowRolOvrFlag" HeaderText="Allow Rollover?"
                                                                                                UniqueName="AllowRolOvrFlag" HeaderStyle-Font-Bold="true" Display="true">
                                                                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" Wrap="false" />
                                                                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                                                                            </telerik:GridCheckBoxColumn>
                                                                                            <telerik:GridCheckBoxColumn DataField="AllowDifCycFlag" HeaderText="Allow Diff Cycle?"
                                                                                                UniqueName="AllowDifCycFlag" HeaderStyle-Font-Bold="true" Display="true">
                                                                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" Wrap="false" />
                                                                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                                                                            </telerik:GridCheckBoxColumn>
                                                                                            <telerik:GridCheckBoxColumn DataField="DebitCardIntFlag" HeaderText="Debit Card Interface?"
                                                                                                UniqueName="DebitCardIntFlag" HeaderStyle-Font-Bold="true" Display="true">
                                                                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" Wrap="false" />
                                                                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                                                                            </telerik:GridCheckBoxColumn>
                                                                                            <telerik:GridBoundColumn DataField="ExtDosDays" FilterControlAltText="Filter ExtDosDays column"
                                                                                                AutoPostBackOnFilter="true" HeaderText="Ext DOS Days" SortExpression="ExtDosDays"
                                                                                                UniqueName="ExtDosDays">
                                                                                                <HeaderStyle Width="85px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                                <ItemStyle Width="85px" HorizontalAlign="Right" VerticalAlign="top" Wrap="false" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="ExtSubmsnDays" FilterControlAltText="Filter ExtSubmsnDays column"
                                                                                                AutoPostBackOnFilter="true" HeaderText="Ext Submission Days" SortExpression="ExtSubmsnDays"
                                                                                                UniqueName="ExtSubmsnDays">
                                                                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                                                                                <ItemStyle Width="100px" HorizontalAlign="Right" VerticalAlign="top" Wrap="false" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="ProcessOrder" FilterControlAltText="Filter ProcessOrder column"
                                                                                                AutoPostBackOnFilter="true" HeaderText="Order" SortExpression="ProcessOrder"
                                                                                                UniqueName="ProcessOrder">
                                                                                                <HeaderStyle Width="55px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                                <ItemStyle Width="55px" HorizontalAlign="Right" VerticalAlign="top" Wrap="false" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridBoundColumn DataField="AcceptAssgnmt" FilterControlAltText="Filter AcceptAssgnmt column"
                                                                                                AutoPostBackOnFilter="true" HeaderText="Assignment" SortExpression="AcceptAssgnmt"
                                                                                                UniqueName="AcceptAssgnmt">
                                                                                                <HeaderStyle Width="95px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                                <ItemStyle Width="95px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                                            </telerik:GridBoundColumn>
                                                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                                                UniqueName="DeleteFlexBenefPlans" ConfirmTextFormatString="Are you sure you want to delete this Flex Benefit - {0}?">
                                                                                                <HeaderStyle Wrap="false" HorizontalAlign="Center" Width="30px" />
                                                                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="30px" />
                                                                                            </telerik:GridButtonColumn>
                                                                                        </Columns>
                                                                                    </MasterTableView>
                                                                                </telerik:RadGrid>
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
                                                                                <asp:Label ID="lblBank" runat="server" Text="Bank"></asp:Label>
                                                                                <telerik:RadTextBox ID="rtbBnkDes" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                                </telerik:RadTextBox>
                                                                            </td>
                                                                            <td>
                                                                                <asp:Label ID="lblManChek" runat="server" Text="Manual Checks"></asp:Label>
                                                                                <telerik:RadTextBox ID="rtbManChek" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                                </telerik:RadTextBox>
                                                                            </td>
                                                                            <td>
                                                                                <asp:Label ID="lblDebCrd" runat="server" Text="Debit Card"></asp:Label>
                                                                                <telerik:RadTextBox ID="rtbDebCrdDes" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                                </telerik:RadTextBox>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td>
                                                                    <table>
                                                                        <tr>
                                                                            <td width="55%" valign="top">
                                                                                <table id="tblPaidPlan" runat="server" style="table-layout: fixed" width="100%" cellpadding="0"
                                                                                    cellspacing="0">
                                                                                    <tr>
                                                                                        <td valign="top">
                                                                                            <telerik:RadGrid ID="rgPaidPlnTypes" runat="server" AllowSorting="true" GridLines="None"
                                                                                                GroupPanelPosition="Top" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                                                                                AllowAutomaticUpdates="True" Width="100%" PageSize="25">
                                                                                                <ValidationSettings ValidationGroup="vgPaidPlnTypes" CommandsToValidate="PerformInsert, Update"
                                                                                                    EnableModelValidation="true" />
                                                                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                                                                    <Selecting AllowRowSelect="true" EnableDragToSelectRows="true" />
                                                                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="70px" FrozenColumnsCount="2" />
                                                                                                    <ClientEvents OnCommand="rgPaidPlnTypes_OnCommand" OnRowDataBound="rgPaidPlnTypes_OnRowDataBound"
                                                                                                        OnGridCreated="rgPaid_OnGridCreated" />
                                                                                                </ClientSettings>
                                                                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PlnFlxBenID" Width="100%"
                                                                                                    ClientDataKeyNames="PlnFlxBenID,PlnTypId,FlxBenTypId" EditMode="InPlace" CommandItemDisplay="Top"
                                                                                                    AllowMultiColumnSorting="true" PageSize="25">
                                                                                                    <CommandItemSettings ShowAddNewRecordButton="true" AddNewRecordText="Add Paid Plan Type"
                                                                                                        RefreshText="Refresh" />
                                                                                                    <Columns>
                                                                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditPaidPlansTypes"
                                                                                                            InsertText="Save" UpdateText="Update" HeaderStyle-Wrap="false" HeaderStyle-VerticalAlign="Top"
                                                                                                            HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="30px">
                                                                                                            <ItemStyle Wrap="false" VerticalAlign="Top" Width="30px" />
                                                                                                        </telerik:GridEditCommandColumn>
                                                                                                        <telerik:GridBoundColumn DataField="PlnTypCode" FilterControlAltText="Filter PlnTypCode  column"
                                                                                                            AutoPostBackOnFilter="true" HeaderText="Plan Type" SortExpression="PlnTypCode"
                                                                                                            UniqueName="PlnTypCode">
                                                                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                                            <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                                                        </telerik:GridBoundColumn>
                                                                                                        <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter Description  column"
                                                                                                            AutoPostBackOnFilter="true" HeaderText="Description" SortExpression="Description"
                                                                                                            UniqueName="Description">
                                                                                                            <HeaderStyle Width="140px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                                            <ItemStyle Width="140px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                                                                        </telerik:GridBoundColumn>
                                                                                                        <telerik:GridCheckBoxColumn DataField="AllowDedble" HeaderText="Ded?" UniqueName="AllowDedble"
                                                                                                            HeaderStyle-Font-Bold="true" Display="true">
                                                                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="40px" Wrap="false" />
                                                                                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="40px" />
                                                                                                        </telerik:GridCheckBoxColumn>
                                                                                                        <telerik:GridCheckBoxColumn DataField="AllowCopay" HeaderText="Copay?" UniqueName="AllowCopay"
                                                                                                            HeaderStyle-Font-Bold="true" Display="true">
                                                                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="40px" Wrap="false" />
                                                                                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="40px" />
                                                                                                        </telerik:GridCheckBoxColumn>
                                                                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                                                            UniqueName="DeletePaidPlansTypes" ConfirmTextFormatString="Are you sure you want to delete this Paid Plan Type - {0}?">
                                                                                                            <HeaderStyle Wrap="false" HorizontalAlign="Center" Width="20px" />
                                                                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="20px" />
                                                                                                        </telerik:GridButtonColumn>
                                                                                                    </Columns>
                                                                                                </MasterTableView>
                                                                                            </telerik:RadGrid>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </td>
                                                                            <td width="35%" valign="top">
                                                                                <table id="tb1PaidPlanInel" runat="server" style="table-layout: fixed" width="100%"
                                                                                    cellpadding="0" cellspacing="0">
                                                                                    <tr>
                                                                                        <td>
                                                                                            <telerik:RadGrid ID="rgPaidInelCodes" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                                                                                Width="100%" AllowAutomaticInserts="true" AllowAutomaticDeletes="true" AllowAutomaticUpdates="true"
                                                                                                AllowSorting="true" PageSize="25">
                                                                                                <ValidationSettings ValidationGroup="vgPaidInelCodes" />
                                                                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="80px" FrozenColumnsCount="1" />
                                                                                                    <ClientEvents OnCommand="rgPaidInelCodes_OnCommand" OnRowDataBound="rgPaidInelCodes_OnRowDataBound"
                                                                                                        OnGridCreated="rgPaid_OnGridCreated" />
                                                                                                    <Selecting AllowRowSelect="true" />
                                                                                                </ClientSettings>
                                                                                                <MasterTableView AllowMultiColumnSorting="true" AllowFilteringByColumn="false" AutoGenerateColumns="False"
                                                                                                    ClientDataKeyNames="FlxIneId,PlnFlxBenID,IneId" Width="100%" EditMode="InPlace"
                                                                                                    CommandItemDisplay="Top" DataKeyNames="FlxIneId" PageSize="25">
                                                                                                    <CommandItemSettings ShowAddNewRecordButton="true" AddNewRecordText="Add Paid Inel Code"
                                                                                                        RefreshText="Refresh" />
                                                                                                    <Columns>
                                                                                                        <telerik:GridBoundColumn DataField="IneCode" FilterControlAltText="Filter IneCode column"
                                                                                                            AutoPostBackOnFilter="true" HeaderText="Inel Code" SortExpression="IneCode" UniqueName="IneCode">
                                                                                                            <HeaderStyle Width="60px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                                            <ItemStyle Width="60px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                                                        </telerik:GridBoundColumn>
                                                                                                        <telerik:GridTemplateColumn DataField="cment" FilterControlAltText="Filter cment column"
                                                                                                            HeaderText="Comment" SortExpression="cment" UniqueName="cment" FilterControlWidth="70%"
                                                                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                                                            <ItemTemplate>
                                                                                                                <asp:LinkButton ID="lnkInelComment" runat="server" Width="20px" OnClientClick="return lnkInelComment_OnClientClick(this)"
                                                                                                                    ForeColor="Blue">
                                                                                                                </asp:LinkButton>
                                                                                                                <asp:Label ID="lblInelComment" runat="server" SkinID="NoBold"></asp:Label>
                                                                                                            </ItemTemplate>
                                                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                                                                Width="100px" />
                                                                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                                                                        </telerik:GridTemplateColumn>
                                                                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                                                            UniqueName="DeletePaidInelCodes" ConfirmTextFormatString="Are you sure you want to delete this Paid Inel Code - {0}?">
                                                                                                            <HeaderStyle Wrap="false" HorizontalAlign="Center" Width="20px" />
                                                                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="20px" />
                                                                                                        </telerik:GridButtonColumn>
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
                                                        </table>
                                                    </td>
                                                </tr>
                                               <tr align="center">
                                                            <td valign="top" >
                                                                <telerik:RadButton ID="rbClose" runat="server" ToolTip="Close" Text="Close" AutoPostBack="false"
                                                                    Width="70px"  OnClientClicking="rbClose_OnClientClicking" >
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                            </table>
                                        </ContentTemplate>
                                    </telerik:RadWindow>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <telerik:RadWindow ID="rwImage" runat="server" Modal="true" Width="500" VisibleStatusbar="false" AutoSize="true"
                                        KeepInScreenBounds="true" Behaviors="Move,close">
                                        <ContentTemplate>
                                            <div id="divImage" runat="server">
                                                <telerik:RadBinaryImage ID="rbiImage" runat="server" Height="300" Width="500" AutoAdjustImageControlSize="false" />
                                            </div>
                                        </ContentTemplate>
                                    </telerik:RadWindow>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:HiddenField ID="hfPlans" runat="server" />
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <asp:Button ID="btnFrontHidden" runat="server" Style="display: none" />
            <asp:Button ID="btnBackHidden" runat="server" Style="display: none" />
        </div>
        <div id="divAttach" runat="server">
            <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
        </div>
        <UC:ucPlanPayrollSchedule ID="ucPlanPayrollSchedule" runat="server" />
    </form>
</body>
</html>
