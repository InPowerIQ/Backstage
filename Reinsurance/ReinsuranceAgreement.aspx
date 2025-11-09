<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReinsuranceAgreement.aspx.vb"
    Inherits="Reinsurance_ReinsuranceAgreement" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .SmallCheckbox input
        {
            width: 18px;
            height: 12px;
        }
        div.RadGrid .rgRow > td, div.RadGrid .rgAltRow > td, div.RadGrid .rgEditRow > td, div.RadGrid .rgFooter > td
        {
            padding-top: 1px;
            padding-bottom: 1px;
        }
    </style>
</head>
<body>
    <form id="frmReinsuranceAgreement" runat="server">
    <telerik:RadScriptManager ID="rsmReinsuranceAgreement" runat="server" EnablePageMethods="true"
        AsyncPostBackTimeout="9000">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpReinsuranceAgreement" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbReinsuranceAgreement" runat="server">
            <script type="text/javascript" language="javascript">
                var repLocID = "";
                var cov = "";
                var covDescription = "";
                var plnNum = "";
                var planDescription = "";
                var planEff = "";
                var planTerm = "";
                var plnType = "";
                var repLocation = "";
                var repLocDescrition = "";
                var plnCvgID = "";
                var alertFlag = "YES";
                var ProcessFlag = "N";
                var ReinsAggXML = "";
                var PlanTypesXML = "";
                var BenExclsXML = "";
                var AttachPointXML = "";
                var AggregateXML = "";
                var SpecificXML = "";
                var RiskPoolXML = "";
                var RepPeriodsXML = "";
                var TiersXML = "";

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().hideFilterItem();
                        $telerik.findElement($find("<%= rgReinsAgreement.ClientID %>").get_element(), "lnkReinsAggClearFilter").style.display = "none";
                        BindEmptyReinsAgreementGrid();
                    }
                }

                document.oncontextmenu = function () {
                    return false;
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

                function rgRadGrid_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                    }
                    var decideHeight = (browserWinHeight - 320) * 0.44;

                    if (decideHeight < 50)
                        decideHeight = 50;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHeight > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decideHeight + "px";
                        sender.GridHeaderDiv.style.marginRight = "17px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                        args.set_cancel(true);
                    }
                }

                function FilterRestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        if (document.activeElement.className == "riTextBox riFocused riHover")
                            document.activeElement.blur();
                        if (document.activeElement.className == "riTextBox riFocused")
                            document.activeElement.blur();
                        if (document.activeElement.className == "rgFilterBox")
                            document.activeElement.control.get_element().blur();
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

                function RadComboBox_OnClientDropDownOpening(sender, args) {
                    sender.requestItems();
                }

                function RadComboBox_OnClientItemsRequested(sender, args) {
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
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function CheckInsUpdChanges() {
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "PLANTYPES") {
                        if ($find("<%= rgPlanTypes.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanTypes.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "BENEFITEXCLS") {
                        if ($find("<%= rgBenefitExcls.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "AGGREGATE") {
                        if ($find("<%= rgAggregate.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAggregate.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgAggregate.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgAggregate.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "ATTACHMENTPOINTS") {
                        if ($find("<%= rgAttachmentPoints.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachmentPoints.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "REPORTINGPERIODS") {
                        if ($find("<%= rgRepPeriods.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRepPeriods.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgRepPeriods.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgRepPeriods.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "SPECIFIC") {
                        if ($find("<%= rgSpecific.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgSpecific.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgSpecific.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgSpecific.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "RISKPOOL") {
                        if ($find("<%= rgRiskPool.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRiskPool.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgRiskPool.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgRiskPool.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "TIERS") {
                        if ($find("<%= rgTiers.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTiers.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgTiers.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgTiers.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                    }
                }

                // ---- Group Selection Part Start ---- //

                function rbFind_OnClientClicked(sender, args) {
                    if ($find("<%= rgReinsAgreement.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "PLANTYPES") {
                            if ($find("<%= rgPlanTypes.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanTypes.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else if ($find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                            }
                        }
                        else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "BENEFITEXCLS") {
                            if ($find("<%= rgBenefitExcls.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else if ($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                            }
                        }
                        else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "AGGREGATE") {
                            if ($find("<%= rgAggregate.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAggregate.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else if ($find("<%= rgAggregate.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgAggregate.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                            }
                        }
                        else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "ATTACHMENTPOINTS") {
                            if ($find("<%= rgAttachmentPoints.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachmentPoints.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "REPORTINGPERIODS") {
                            if ($find("<%= rgRepPeriods.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRepPeriods.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else if ($find("<%= rgRepPeriods.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgRepPeriods.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                            }
                        }
                        else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "SPECIFIC") {
                            if ($find("<%= rgSpecific.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgSpecific.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else if ($find("<%= rgSpecific.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgSpecific.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                            }
                        }
                        else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "RISKPOOL") {
                            if ($find("<%= rgRiskPool.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRiskPool.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else if ($find("<%= rgRiskPool.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgRiskPool.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                            }
                        }
                        else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "TIERS") {
                            if ($find("<%= rgTiers.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTiers.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else if ($find("<%= rgTiers.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgTiers.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                            }
                        }
                    }
                    ucSearchGroup("", "N");
                    return false;
                }

                function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                    $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").set_text(GrpNum);
                    $find("<%= rtbName.clientID %>").set_value(grpname);
                    document.getElementById("<%= hfGroupId.ClientID %>").value = GrpID;
                    BindReinsAgreementGrid();
                }

                function rcbGrp_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_value();
                        BindReinsAgreementGrid();
                    }
                }

                function rcbGrp_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                        BindEmptyReinsAgreementGrid();
                    }
                }

                function rcbGrp_DropDownOpening(sender, args) {
                    if ($find("<%= rgReinsAgreement.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "PLANTYPES") {
                            if ($find("<%= rgPlanTypes.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanTypes.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                            else if ($find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                }
                            }
                        }
                        else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "BENEFITEXCLS") {
                            if ($find("<%= rgBenefitExcls.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                            else if ($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                }
                            }
                        }
                        else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "AGGREGATE") {
                            if ($find("<%= rgAggregate.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAggregate.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                            else if ($find("<%= rgAggregate.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgAggregate.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                }
                            }
                        }
                        else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "ATTACHMENTPOINTS") {
                            if ($find("<%= rgAttachmentPoints.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachmentPoints.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                        }
                        else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "REPORTINGPERIODS") {
                            if ($find("<%= rgRepPeriods.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRepPeriods.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                            else if ($find("<%= rgRepPeriods.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgRepPeriods.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                }
                            }
                        }
                        else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "SPECIFIC") {
                            if ($find("<%= rgSpecific.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgSpecific.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                            else if ($find("<%= rgSpecific.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgSpecific.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                }
                            }
                        }
                        else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "RISKPOOL") {
                            if ($find("<%= rgRiskPool.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRiskPool.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                            else if ($find("<%= rgRiskPool.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgRiskPool.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                }
                            }
                        }
                        else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "TIERS") {
                            if ($find("<%= rgTiers.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTiers.ClientID %>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                            else if ($find("<%= rgTiers.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgTiers.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                }
                            }
                        }
                    }
                }

                // ---- Group Selection Part End ---- //

                function rtsReinsAgreement_OnClientTabSelecting(sender, args) {
                    if ($find("<%= rgReinsAgreement.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else if (sender.get_selectedTab().get_value() == "PLANTYPES") {
                            if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length > 0) {
                                if ($find("<%= rgPlanTypes.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanTypes.ClientID %>").get_masterTableView()) == true) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                }
                                else if ($find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                    if ($find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                        alert("Please save or cancel the changes");
                                        args.set_cancel(true);
                                    }
                                }
                            }
                        }
                        else if (sender.get_selectedTab().get_value() == "BENEFITEXCLS") {
                            if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length > 0) {
                                if ($find("<%= rgBenefitExcls.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView()) == true) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                }
                                else if ($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                    if ($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                        alert("Please save or cancel the changes");
                                        args.set_cancel(true);
                                    }
                                }
                            }
                        }
                        else if (sender.get_selectedTab().get_value() == "AGGREGATE") {
                            if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length > 0) {
                                if ($find("<%= rgAggregate.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAggregate.ClientID %>").get_masterTableView()) == true) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                }
                                else if ($find("<%= rgAggregate.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                    if ($find("<%= rgAggregate.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                        alert("Please save or cancel the changes");
                                        args.set_cancel(true);
                                    }
                                }
                            }
                        }
                        else if (sender.get_selectedTab().get_value() == "ATTACHMENTPOINTS") {
                            if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length > 0) {
                                if ($find("<%= rgAttachmentPoints.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachmentPoints.ClientID %>").get_masterTableView()) == true) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                }
                                else if ($find("<%= rgAttachmentPoints.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                    if ($find("<%= rgAttachmentPoints.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                        alert("Please save or cancel the changes");
                                        args.set_cancel(true);
                                    }
                                }
                            }
                        }
                        else if (sender.get_selectedTab().get_value() == "REPORTINGPERIODS") {
                            if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length > 0) {
                                if ($find("<%= rgRepPeriods.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRepPeriods.ClientID %>").get_masterTableView()) == true) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                }
                                else if ($find("<%= rgRepPeriods.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                    if ($find("<%= rgRepPeriods.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                        alert("Please save or cancel the changes");
                                        args.set_cancel(true);
                                    }
                                }
                            }
                        }
                        else if (sender.get_selectedTab().get_value() == "SPECIFIC") {
                            if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length > 0) {
                                if ($find("<%= rgSpecific.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgSpecific.ClientID %>").get_masterTableView()) == true) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                }
                                else if ($find("<%= rgSpecific.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                    if ($find("<%= rgSpecific.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                        alert("Please save or cancel the changes");
                                        args.set_cancel(true);
                                    }
                                }
                            }
                        }
                        else if (sender.get_selectedTab().get_value() == "RISKPOOL") {
                            if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length > 0) {
                                if ($find("<%= rgRiskPool.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRiskPool.ClientID %>").get_masterTableView()) == true) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                }
                                else if ($find("<%= rgRiskPool.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                    if ($find("<%= rgRiskPool.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                        alert("Please save or cancel the changes");
                                        args.set_cancel(true);
                                    }
                                }
                            }
                        }
                        else if (sender.get_selectedTab().get_value() == "TIERS") {
                            if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length > 0) {
                                if ($find("<%= rgTiers.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTiers.ClientID %>").get_masterTableView()) == true) {
                                    alert("Please save or cancel the changes");
                                    args.set_cancel(true);
                                }
                                else if ($find("<%= rgTiers.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                    if ($find("<%= rgTiers.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                        alert("Please save or cancel the changes");
                                        args.set_cancel(true);
                                    }
                                }
                            }
                        }
                    }
                }

                function rtsReinsAgreement_OnClientTabSelected(sender, args) {
                    if (sender.get_selectedTab().get_value() == "PLANTYPES") {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length == 0) {
                            BindEmptyPlanTypesGrid();
                        }
                        else {
                            BindPlanTypesGrid();
                        }
                    }
                    else if (sender.get_selectedTab().get_value() == "BENEFITEXCLS") {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length == 0) {
                            BindEmptyBenefitExclsGrid();
                        }
                        else {
                            BindBenefitExclsGrid();
                        }
                        $find("<%= rgBenefitExcls.ClientID %>").get_masterTableView().hideFilterItem();
                        $telerik.findElement($find("<%= rgBenefitExcls.ClientID %>").get_element(), "lnkBenefitClearFilter").style.display = "none";
                    }
                    else if (sender.get_selectedTab().get_value() == "AGGREGATE") {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length == 0) {
                            BindEmptyAggregateGrid();
                        }
                        else {
                            BindAggregateGrid();
                        }
                        $find("<%= rgAggregate.ClientID %>").get_masterTableView().hideFilterItem();
                        $telerik.findElement($find("<%= rgAggregate.ClientID %>").get_element(), "lnkAggregateClearFilter").style.display = "none";
                    }
                    else if (sender.get_selectedTab().get_value() == "ATTACHMENTPOINTS") {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length == 0) {
                            BindEmptyAttachPointsGrid();
                        }
                        else {
                            BindAttachPointsGrid();
                        }
                        $find("<%= rgAttachmentPoints.ClientID %>").get_masterTableView().hideFilterItem();
                        $telerik.findElement($find("<%= rgAttachmentPoints.ClientID %>").get_element(), "lnkAttachClearFilter").style.display = "none";
                    }
                    else if (sender.get_selectedTab().get_value() == "REPORTINGPERIODS") {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length == 0) {
                            BindEmptyRepPeriodsGrid();
                        }
                        else {
                            BindRepPeriodsGrid();
                        }
                        $find("<%= rgRepPeriods.ClientID %>").get_masterTableView().hideFilterItem();
                        $telerik.findElement($find("<%= rgRepPeriods.ClientID %>").get_element(), "lnkRPeriodsClearFilter").style.display = "none";
                    }
                    else if (sender.get_selectedTab().get_value() == "SPECIFIC") {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length == 0) {
                            BindEmptySpecificGrid();
                        }
                        else {
                            BindSpecificGrid();
                        }
                        $find("<%= rgSpecific.ClientID %>").get_masterTableView().hideFilterItem();
                        $telerik.findElement($find("<%= rgSpecific.ClientID %>").get_element(), "lnkSpecificClearFilter").style.display = "none";
                    }
                    else if (sender.get_selectedTab().get_value() == "RISKPOOL") {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length == 0) {
                            BindEmptyRiskPoolGrid();
                        }
                        else {
                            BindRiskPoolGrid();
                        }
                        $find("<%= rgRiskPool.ClientID %>").get_masterTableView().hideFilterItem();
                        $telerik.findElement($find("<%= rgRiskPool.ClientID %>").get_element(), "lnkRPoolClearFilter").style.display = "none";
                    }
                    else if (sender.get_selectedTab().get_value() == "TIERS") {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length == 0) {
                            BindEmptyTiersGrid();
                        }
                        else {
                            BindTiersGrid();
                        }
                        $find("<%= rgTiers.ClientID %>").get_masterTableView().hideFilterItem();
                        $telerik.findElement($find("<%= rgTiers.ClientID %>").get_element(), "lnkTiersClearFilter").style.display = "none";
                    }
                }

                // ---- Reinsurance Agreement Grid Start ---- //

                function BindEmptyReinsAgreementGrid() {
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView();
                    rgReinsAgreement.clearSelectedItems();
                    rgReinsAgreement.set_virtualItemCount(0);
                    rgReinsAgreement.set_dataSource(new Array());
                    rgReinsAgreement.dataBind();
                    rgRadGrid_OnGridCreated($find("<%= rgReinsAgreement.ClientID %>"), '');
                    var rtsReinsAgreement = $find("<%= rtsReinsAgreement.ClientID %>");
                    if (rtsReinsAgreement != null) {
                        if (rtsReinsAgreement.get_selectedTab().get_value() == "PLANTYPES") {
                            $find("<%= rgPlanTypes.ClientID %>").get_masterTableView().hideFilterItem();
                            $telerik.findElement($find("<%= rgPlanTypes.ClientID %>").get_element(), "lnkPlanClearFilter").style.display = "none";
                            BindEmptyPlanTypesGrid();
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "BENEFITEXCLS") {
                            BindEmptyBenefitExclsGrid();
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "AGGREGATE") {
                            BindEmptyAggregateGrid();
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "ATTACHMENTPOINTS") {
                            BindEmptyAttachPointsGrid();
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "REPORTINGPERIODS") {
                            BindEmptyRepPeriodsGrid();
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "SPECIFIC") {
                            BindEmptySpecificGrid();
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "RISKPOOL") {
                            BindEmptyRiskPoolGrid();
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "TIERS") {
                            BindEmptyTiersGrid();
                        }
                    }
                }

                function BindReinsAgreementGrid() {
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value != "") {
                        $find("<%= ralpReinsuranceAgreement.ClientID %>").show("<%= tblReinsuranceAgreement.ClientID %>");
                        var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                        rgReinsAgreement.get_masterTableView().clearSelectedItems();
                        DeleteNegativeIndexItem(rgReinsAgreement);
                        var filterExpressions = rgReinsAgreement.get_masterTableView().get_filterExpressions();

                        PageMethods.GetReinsAgreements(rgReinsAgreement.get_masterTableView().get_currentPageIndex(), rgReinsAgreement.get_masterTableView().get_pageSize(), document.getElementById("<%= hfGroupId.ClientID %>").value, rgReinsAgreement.get_masterTableView().get_sortExpressions().toString(), filterExpressions.toList(), GetBindReinsAgreementSuccess, GetBindReinsAgreementFailure);
                    }
                }

                function GetBindReinsAgreementSuccess(result) {
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgReinsAgreement.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgReinsAgreement.get_masterTableView().set_dataSource(result);
                            rgReinsAgreement.get_masterTableView().dataBind();
                            rgRadGrid_OnGridCreated(rgReinsAgreement, '');
                            rgReinsAgreement.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyReinsAgreementGrid();
                    }
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                }

                function GetBindReinsAgreementFailure(result) {
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                    alert(result.get_message());
                }

                function rgReinsAgreement_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                        else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            CheckInsUpdChanges();
                        }
                        BindReinsAgreementGrid();
                        return false;
                    }
                }

                function rgReinsAgreement_OnRowDataBound(sender, args) {
                    var lblTryDesc = args.get_item().findElement("lblTryDesc");
                    var lblCarrierName = args.get_item().findElement("lblCarrierName");
                    var lblEffDate = args.get_item().findElement("lblEffDate");
                    var lblTermDate = args.get_item().findElement("lblTermDate");

                    if (args.get_item().get_dataItem().description != null)
                        lblTryDesc.innerHTML = args.get_dataItem()["description"];
                    else
                        lblTryDesc.innerHTML = "";

                    if (args.get_item().get_dataItem().name != null)
                        lblCarrierName.innerHTML = args.get_dataItem()["name"];
                    else
                        lblCarrierName.innerHTML = "";

                    if (args.get_item().get_dataItem().effective_date != null)
                        lblEffDate.innerHTML = args.get_dataItem()["effective_date"];
                    else
                        lblEffDate.innerHTML = "";

                    if (args.get_item().get_dataItem().termination_date != null)
                        lblTermDate.innerHTML = args.get_dataItem()["termination_date"];
                    else
                        lblTermDate.innerHTML = "";

                    if (args.get_item().findElement("DeleteReinsuranceAgreement") != null) {
                        args.get_item().findElement("DeleteReinsuranceAgreement").setAttribute("rag_id", args.get_dataItem()["rag_id"]);
                        args.get_item().findElement("DeleteReinsuranceAgreement").setAttribute("rag_type", args.get_dataItem()["rag_type"]);
                        args.get_item().findElement("DeleteReinsuranceAgreement").setAttribute("onclick", "javascript:return DeleteReinsAggRecord(this);");
                    }
                }

                function rgReinsAgreement_OnRowSelected(sender, args) {
                    var rtsReinsAgreement = $find("<%= rtsReinsAgreement.ClientID %>");
                    if (rtsReinsAgreement != null) {
                        if (rtsReinsAgreement.get_selectedTab().get_value() == "PLANTYPES") {
                            BindPlanTypesGrid();
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "BENEFITEXCLS") {
                            BindBenefitExclsGrid();
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "AGGREGATE") {
                            BindAggregateGrid();
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "ATTACHMENTPOINTS") {
                            BindAttachPointsGrid();
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "REPORTINGPERIODS") {
                            BindRepPeriodsGrid();
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "SPECIFIC") {
                            BindSpecificGrid();
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "RISKPOOL") {
                            BindRiskPoolGrid();
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "TIERS") {
                            BindTiersGrid();
                        }
                    }
                }

                function rgReinsAgreement_OnRowSelecting(sender, args) {
                    if (sender.get_batchEditingManager().hasChanges(sender.get_masterTableView())) {
                        sender.ClientSettings.EnablePostBackOnRowClick = false;
                        args.set_cancel(true);
                    }
                }

                function rgReinsAgreement_OnBatchEditOpening(sender, args) {
                    if (window.event != null) {
                        if (window.event.which != undefined) {
                            if (window.event.which == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        } else {
                            if (window.event.button == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        }
                    }

                    if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "PLANTYPES") {
                        if ($find("<%= rgPlanTypes.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanTypes.ClientID %>").get_masterTableView()) == true) {
                            if (args.get_columnUniqueName() == "rag_type") {
                                alert("Please save or cancel the changes");
                            }
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                if (args.get_columnUniqueName() == "rag_type") {
                                    alert("Please save or cancel the changes");
                                }
                                args.set_cancel(true);
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "BENEFITEXCLS") {
                        if ($find("<%= rgBenefitExcls.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView()) == true) {
                            if (args.get_columnUniqueName() == "rag_type") {
                                alert("Please save or cancel the changes");
                            }
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                if (args.get_columnUniqueName() == "rag_type") {
                                    alert("Please save or cancel the changes");
                                }
                                args.set_cancel(true);
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "AGGREGATE") {
                        if ($find("<%= rgAggregate.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAggregate.ClientID %>").get_masterTableView()) == true) {
                            if (args.get_columnUniqueName() == "rag_type") {
                                alert("Please save or cancel the changes");
                            }
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rgAggregate.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgAggregate.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                if (args.get_columnUniqueName() == "rag_type") {
                                    alert("Please save or cancel the changes");
                                }
                                args.set_cancel(true);
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "ATTACHMENTPOINTS") {
                        if ($find("<%= rgAttachmentPoints.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachmentPoints.ClientID %>").get_masterTableView()) == true) {
                            if (args.get_columnUniqueName() == "rag_type") {
                                alert("Please save or cancel the changes");
                            }
                            args.set_cancel(true);
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "REPORTINGPERIODS") {
                        if ($find("<%= rgRepPeriods.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRepPeriods.ClientID %>").get_masterTableView()) == true) {
                            if (args.get_columnUniqueName() == "rag_type") {
                                alert("Please save or cancel the changes");
                            }
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rgRepPeriods.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgRepPeriods.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                if (args.get_columnUniqueName() == "rag_type") {
                                    alert("Please save or cancel the changes");
                                }
                                args.set_cancel(true);
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "SPECIFIC") {
                        if ($find("<%= rgSpecific.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgSpecific.ClientID %>").get_masterTableView()) == true) {
                            if (args.get_columnUniqueName() == "rag_type") {
                                alert("Please save or cancel the changes");
                            }
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rgSpecific.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgSpecific.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                if (args.get_columnUniqueName() == "rag_type") {
                                    alert("Please save or cancel the changes");
                                }
                                args.set_cancel(true);
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "RISKPOOL") {
                        if ($find("<%= rgRiskPool.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRiskPool.ClientID %>").get_masterTableView()) == true) {
                            if (args.get_columnUniqueName() == "rag_type") {
                                alert("Please save or cancel the changes");
                            }
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rgRiskPool.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgRiskPool.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                if (args.get_columnUniqueName() == "rag_type") {
                                    alert("Please save or cancel the changes");
                                }
                                args.set_cancel(true);
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "TIERS") {
                        if ($find("<%= rgTiers.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTiers.ClientID %>").get_masterTableView()) == true) {
                            if (args.get_columnUniqueName() == "rag_type") {
                                alert("Please save or cancel the changes");
                            }
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rgTiers.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgTiers.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                if (args.get_columnUniqueName() == "RAG_TYPE") {
                                    alert("Please save or cancel the changes");
                                }
                                args.set_cancel(true);
                            }
                        }
                    }
                }

                function rgReinsAgreement_OnBatchEditOpened(sender, args) {
                    if (args.get_row().id.split("__")[1] <= -1) {
                        if (args.get_columnUniqueName() == "rag_type") {
                            if ($telerik.findControl(args.get_row(), "rcbType").get_value() == "") {
                                $telerik.findControl(args.get_row(), "rcbType").findItemByValue("SPEC").select();
                            }
                        }
                        if (args.get_columnUniqueName() == "attach_point_calc_method") {
                            if ($telerik.findControl(args.get_row(), "rcbAttachPntCalc").get_value() == "") {
                                $telerik.findControl(args.get_row(), "rcbAttachPntCalc").findItemByValue("HEADCOUNT").select();
                            }
                        }
                    }
                    if (args.get_columnUniqueName() == "try_id") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgReinsAgreement_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "try_id") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgReinsAgreement_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "description" || args.get_columnUniqueName() == "name" || args.get_columnUniqueName() == "effective_date" || args.get_columnUniqueName() == "termination_date" || args.get_columnUniqueName() == "incurred_effective_date" || args.get_columnUniqueName() == "incurred_term_date" || args.get_columnUniqueName() == "paid_effective_date" || args.get_columnUniqueName() == "paid_term_date" || args.get_columnUniqueName() == "attach_point_calc_method" || args.get_columnUniqueName() == "try_id") {
                            var dataItem = args.get_row().control;
                            var rag_id = dataItem.getDataKeyValue("rag_id");
                            var OldTryId = dataItem.getDataKeyValue("try_id");
                            var OldIncEffDate = "";
                            var OldIncTermDate = "";
                            var OldPaidEffDate = "";
                            var OldPaidTermDate = "";
                            var OldAttPntCalcMethod = dataItem.getDataKeyValue("attach_point_calc_method");

                            if (dataItem.getDataKeyValue("incurred_effective_date") != null)
                                OldIncEffDate = new Date(dataItem.getDataKeyValue("incurred_effective_date")).format("MM-dd-yyyy");

                            if (dataItem.getDataKeyValue("incurred_term_date") != null)
                                OldIncTermDate = new Date(dataItem.getDataKeyValue("incurred_term_date")).format("MM-dd-yyyy");

                            if (dataItem.getDataKeyValue("paid_effective_date") != null)
                                OldPaidEffDate = new Date(dataItem.getDataKeyValue("paid_effective_date")).format("MM-dd-yyyy");

                            if (dataItem.getDataKeyValue("paid_term_date") != null)
                                OldPaidTermDate = new Date(dataItem.getDataKeyValue("paid_term_date")).format("MM-dd-yyyy");

                            if (args.get_columnUniqueName() == "try_id") {
                                var NewTryId = args.get_editorValue().toUpperCase();
                                var NewIncEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "incurred_effective_date"));
                                var NewIncTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "incurred_term_date"));
                                var NewPaidEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "paid_effective_date"));
                                var NewPaidTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "paid_term_date"));
                                var NewAttPntCalcMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "attach_point_calc_method"));
                            }

                            if (args.get_columnUniqueName() == "incurred_effective_date") {
                                var NewTryId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "try_id"));
                                var NewIncEffDate = args.get_editorValue().toUpperCase();
                                var NewIncTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "incurred_term_date"));
                                var NewPaidEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "paid_effective_date"));
                                var NewPaidTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "paid_term_date"));
                                var NewAttPntCalcMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "attach_point_calc_method"));
                            }

                            if (args.get_columnUniqueName() == "incurred_term_date") {
                                var NewTryId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "try_id"));
                                var NewIncEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "incurred_effective_date"));
                                var NewIncTermDate = args.get_editorValue().toUpperCase();
                                var NewPaidEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "paid_effective_date"));
                                var NewPaidTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "paid_term_date"));
                                var NewAttPntCalcMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "attach_point_calc_method"));
                            }

                            if (args.get_columnUniqueName() == "paid_effective_date") {
                                var NewTryId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "try_id"));
                                var NewIncEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "incurred_effective_date"));
                                var NewIncTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "incurred_term_date"));
                                var NewPaidEffDate = args.get_editorValue().toUpperCase();
                                var NewPaidTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "paid_term_date"));
                                var NewAttPntCalcMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "attach_point_calc_method"));
                            }

                            if (args.get_columnUniqueName() == "paid_term_date") {
                                var NewTryId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "try_id"));
                                var NewIncEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "incurred_effective_date"));
                                var NewIncTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "incurred_term_date"));
                                var NewPaidEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "paid_effective_date"));
                                var NewPaidTermDate = args.get_editorValue().toUpperCase();
                                var NewAttPntCalcMethod = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "attach_point_calc_method"));
                            }

                            if (args.get_columnUniqueName() == "attach_point_calc_method") {
                                var NewTryId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "try_id"));
                                var NewIncEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "incurred_effective_date"));
                                var NewIncTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "incurred_term_date"));
                                var NewPaidEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "paid_effective_date"));
                                var NewPaidTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "paid_term_date"));
                                var NewAttPntCalcMethod = args.get_editorValue().toUpperCase();
                            }

                            var rlbReinsAggreement = $find("<%= rlbReinsAggreement.ClientID %>");
                            var matchItem = rlbReinsAggreement.findItemByValue(rag_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(NewTryId + "|" + NewIncEffDate + "|" + NewIncTermDate + "|" + NewPaidEffDate + "|" + NewPaidTermDate + "|" + NewAttPntCalcMethod);
                                item.set_value(rag_id);
                                rlbReinsAggreement.trackChanges();
                                rlbReinsAggreement.get_items().add(item);
                                rlbReinsAggreement.commitChanges();
                            }
                            else {
                                if (NewTryId != OldTryId || NewIncEffDate != OldIncEffDate || NewIncTermDate != OldIncTermDate || NewPaidEffDate != OldPaidEffDate || NewPaidTermDate != OldPaidTermDate || NewAttPntCalcMethod != OldAttPntCalcMethod) {
                                    matchItem.set_text(NewTryId + "|" + NewIncEffDate + "|" + NewIncTermDate + "|" + NewPaidEffDate + "|" + NewPaidTermDate + "|" + NewAttPntCalcMethod);
                                }
                                else {
                                    rlbReinsAggreement.trackChanges();
                                    rlbReinsAggreement.get_items().remove(matchItem);
                                    rlbReinsAggreement.commitChanges();
                                }
                            }
                        }
                    }
                }

                function EmptyChildGrid(sender) {
                    var masterTableView = sender.get_masterTableView();
                    var GridHasChanges = sender.get_batchEditingManager().hasChanges(sender.get_masterTableView());

                    if (sender.get_id() == "rgPlanTypes" || sender.get_id() == "rgBenefitExcls" || sender.get_id() == "rgAggregate" || sender.get_id() == "rgAttachmentPoints" || sender.get_id() == "rgRepPeriods" || sender.get_id() == "rgSpecific" || sender.get_id() == "rgRiskPool" || sender.get_id() == "rgTiers")
                        masterTableView.set_virtualItemCount(0);

                    if (GridHasChanges == true)
                        ClearBatchEditingChanges(sender, "");

                    if (masterTableView.get_dataItems().length > 0) {
                        if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0)
                            DeleteNegativeIndexItem(sender);
                    }

                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgRadGrid_OnGridCreated(sender, '');
                }

                function AddReinsAgg_Click() {
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    var rtsReinsAgreement = $find("<%= rtsReinsAgreement.ClientID %>");
                    var lnkReinsAggShowFilter = $telerik.findElement($find("<%= rgReinsAgreement.ClientID %>").get_element(), "lnkReinsAggShowFilter");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select a Group");
                        return false;
                    }
                    else if (lnkReinsAggShowFilter.innerHTML == "Hide Filter") {
                        alert("Please Hide Filter");
                        return false;
                    }
                    else {
                        if (rtsReinsAgreement.get_selectedTab().get_value() == "PLANTYPES") {
                            if ($find("<%= rgPlanTypes.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanTypes.ClientID %>").get_masterTableView())) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else if ($find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                                else {
                                    EmptyChildGrid($find("<%= rgPlanTypes.ClientID %>"));
                                }
                            }
                            else {
                                EmptyChildGrid($find("<%= rgPlanTypes.ClientID %>"));
                            }
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "BENEFITEXCLS") {
                            if ($find("<%= rgBenefitExcls.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView())) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else if ($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                                else {
                                    EmptyChildGrid($find("<%= rgBenefitExcls.ClientID %>"));
                                }
                            }
                            else {
                                EmptyChildGrid($find("<%= rgBenefitExcls.ClientID %>"));
                            }
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "AGGREGATE") {
                            if ($find("<%= rgAggregate.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAggregate.ClientID %>").get_masterTableView())) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else if ($find("<%= rgAggregate.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgAggregate.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                                else {
                                    EmptyChildGrid($find("<%= rgAggregate.ClientID %>"));
                                }
                            }
                            else {
                                EmptyChildGrid($find("<%= rgAggregate.ClientID %>"));
                            }
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "ATTACHMENTPOINTS") {
                            if ($find("<%= rgAttachmentPoints.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachmentPoints.ClientID %>").get_masterTableView())) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else {
                                EmptyChildGrid($find("<%= rgAttachmentPoints.ClientID %>"));
                            }
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "REPORTINGPERIODS") {
                            if ($find("<%= rgRepPeriods.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRepPeriods.ClientID %>").get_masterTableView())) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else if ($find("<%= rgRepPeriods.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgRepPeriods.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                                else {
                                    EmptyChildGrid($find("<%= rgRepPeriods.ClientID %>"));
                                }
                            }
                            else {
                                EmptyChildGrid($find("<%= rgRepPeriods.ClientID %>"));
                            }
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "SPECIFIC") {
                            if ($find("<%= rgSpecific.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgSpecific.ClientID %>").get_masterTableView())) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else if ($find("<%= rgSpecific.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgSpecific.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                                else {
                                    EmptyChildGrid($find("<%= rgSpecific.ClientID %>"));
                                }
                            }
                            else {
                                EmptyChildGrid($find("<%= rgSpecific.ClientID %>"));
                            }
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "RISKPOOL") {
                            if ($find("<%= rgRiskPool.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRiskPool.ClientID %>").get_masterTableView())) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else if ($find("<%= rgRiskPool.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgRiskPool.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                                else {
                                    EmptyChildGrid($find("<%= rgRiskPool.ClientID %>"));
                                }
                            }
                            else {
                                EmptyChildGrid($find("<%= rgRiskPool.ClientID %>"));
                            }
                        }
                        else if (rtsReinsAgreement.get_selectedTab().get_value() == "TIERS") {
                            if ($find("<%= rgTiers.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTiers.ClientID %>").get_masterTableView())) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else if ($find("<%= rgTiers.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                if ($find("<%= rgTiers.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                                else {
                                    EmptyChildGrid($find("<%= rgTiers.ClientID %>"));
                                }
                            }
                            else {
                                EmptyChildGrid($find("<%= rgTiers.ClientID %>"));
                            }
                        }
                        rgReinsAgreement.get_batchEditingManager().addNewRecord(rgReinsAgreement.get_masterTableView());
                        rgReinsAgreement.ClientSettings.AllowRowSelect = false;
                        rgReinsAgreement.ClientSettings.EnablePostBackOnRowClick = false;
                        return false;
                    }
                }

                function ibReinsAggSaveChanges_OnClientClick(sender) {
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }

                    if (!rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView())) {
                        alert("No Changes to save");
                        return false;
                    }
                    else {
                        if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                            FormReinsAggXML();
                            PageMethods.InsUpdDelReinsAgg("<reins_agg>" + ReinsAggXML + "</reins_agg>", InsUpdDelReinsAggSuccess, InsUpdDelReinsAggFailure);
                        }
                    }
                    return false;
                }

                function InsUpdDelReinsAggSuccess(result) {
                    if (result.split("|")[0].toString() == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgReinsAgreement.ClientID %>"), $find("<%= rlbReinsAggreement.ClientID %>"));
                        BindReinsAgreementGrid();
                    }
                    else {
                        alert(result.split("|")[0].toString());
                    }
                }

                function InsUpdDelReinsAggFailure(result) {
                    alert(result.get_message());
                }

                function ibReinsAggCancelChanges_OnClientClick(sender) {
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView())) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "PLANTYPES") {
                        if ($find("<%= rgPlanTypes.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgPlanTypes.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "BENEFITEXCLS") {
                        if ($find("<%= rgBenefitExcls.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgBenefitExcls.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "AGGREGATE") {
                        if ($find("<%= rgAggregate.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAggregate.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgAggregate.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgAggregate.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "ATTACHMENTPOINTS") {
                        if ($find("<%= rgAttachmentPoints.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachmentPoints.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "REPORTINGPERIODS") {
                        if ($find("<%= rgRepPeriods.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRepPeriods.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgRepPeriods.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgRepPeriods.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "SPECIFIC") {
                        if ($find("<%= rgSpecific.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgSpecific.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgSpecific.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgSpecific.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "RISKPOOL") {
                        if ($find("<%= rgRiskPool.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgRiskPool.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgRiskPool.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgRiskPool.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                    }
                    else if ($find("<%= rtsReinsAgreement.ClientID %>").get_selectedTab().get_value() == "TIERS") {
                        if ($find("<%= rgTiers.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTiers.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if ($find("<%= rgTiers.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgTiers.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                    }
                    ClearBatchEditingChanges($find("<%= rgReinsAgreement.ClientID %>"), $find("<%= rlbReinsAggreement.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgReinsAgreement.ClientID %>"));
                    BindReinsAgreementGrid();
                    return false;
                }

                function ClearBatchEditingChanges(sender, listBox) {
                    listBox.get_items().clear();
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
                                sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                            }
                        }
                    }
                }

                function FormReinsAggXML() {
                    ReinsAggXML = "";
                    // Update Items
                    var rlbReinsAggreement = $find("<%= rlbReinsAggreement.ClientID %>");
                    var listBoxItemCnt = rlbReinsAggreement.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCnt; listItemIndex++) {
                        var item = rlbReinsAggreement.getItem(listItemIndex);
                        AppendReinsAggXML(item.get_value(), document.getElementById("<%= hfGroupId.ClientID %>").value, item.get_text().split("|")[0], "", item.get_text().split("|")[1], item.get_text().split("|")[2], item.get_text().split("|")[3], item.get_text().split("|")[4], item.get_text().split("|")[5], 'UPDATE');
                    }
                    // Insert Items
                    var masterTableView = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView();
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var try_id, rag_type, incurred_effective_date, incurred_term_date, paid_effective_date, paid_term_date, attach_point_calc_method;
                            var try_id_cell, rag_type_cell, incurred_effective_date_cell, incurred_term_date_cell, paid_effective_date_cell, paid_term_date_cell, attach_point_calc_method_cell;
                            try_id_cell = dataItem.get_cell("try_id");
                            try_id = rgReinsAgreement.get_batchEditingManager().getCellValue(try_id_cell);
                            rag_type_cell = dataItem.get_cell("rag_type");
                            rag_type = rgReinsAgreement.get_batchEditingManager().getCellValue(rag_type_cell);
                            incurred_effective_date_cell = dataItem.get_cell("incurred_effective_date");
                            incurred_effective_date = rgReinsAgreement.get_batchEditingManager().getCellValue(incurred_effective_date_cell);
                            incurred_term_date_cell = dataItem.get_cell("incurred_term_date");
                            incurred_term_date = rgReinsAgreement.get_batchEditingManager().getCellValue(incurred_term_date_cell);
                            paid_effective_date_cell = dataItem.get_cell("paid_effective_date");
                            paid_effective_date = rgReinsAgreement.get_batchEditingManager().getCellValue(paid_effective_date_cell);
                            paid_term_date_cell = dataItem.get_cell("paid_term_date");
                            paid_term_date = rgReinsAgreement.get_batchEditingManager().getCellValue(paid_term_date_cell);
                            attach_point_calc_method_cell = dataItem.get_cell("attach_point_calc_method");
                            attach_point_calc_method = rgReinsAgreement.get_batchEditingManager().getCellValue(attach_point_calc_method_cell);

                            AppendReinsAggXML("", document.getElementById("<%= hfGroupId.ClientID %>").value, try_id, rag_type, incurred_effective_date, incurred_term_date, paid_effective_date, paid_term_date, attach_point_calc_method, 'INSERT');
                        }
                        else
                            break;
                    }
                }

                function AppendReinsAggXML(rag_id, grp_id, try_id, rag_type, incurred_effective_date, incurred_term_date, paid_effective_date, paid_term_date, attach_point_calc_method, mode) {
                    if (incurred_effective_date != "")
                        incurred_effective_date = new Date(incurred_effective_date).format("dd-MMM-yyyy");
                    if (incurred_term_date != "")
                        incurred_term_date = new Date(incurred_term_date).format("dd-MMM-yyyy");
                    if (paid_effective_date != "")
                        paid_effective_date = new Date(paid_effective_date).format("dd-MMM-yyyy");
                    if (paid_term_date != "")
                        paid_term_date = new Date(paid_term_date).format("dd-MMM-yyyy");

                    if (rag_type == "Specific")
                        rag_type = "SPEC";
                    else if (rag_type == "Aggregate")
                        rag_type = "AGG";
                    else if (rag_type == "Risk Pool")
                        rag_type = "RISK";

                    ReinsAggXML = ReinsAggXML + "<reins_agg_dtl><reins_mode>" + mode + "</reins_mode>";
                    ReinsAggXML = ReinsAggXML + "<rag_id>" + rag_id + "</rag_id>";
                    ReinsAggXML = ReinsAggXML + "<grp_id>" + grp_id + "</grp_id>";
                    ReinsAggXML = ReinsAggXML + "<try_id>" + try_id + "</try_id>";
                    ReinsAggXML = ReinsAggXML + "<rag_type>" + rag_type + "</rag_type>";
                    ReinsAggXML = ReinsAggXML + "<inc_eff_date>" + incurred_effective_date + "</inc_eff_date>";
                    ReinsAggXML = ReinsAggXML + "<inc_term_date>" + incurred_term_date + "</inc_term_date>";
                    ReinsAggXML = ReinsAggXML + "<paid_eff_date>" + paid_effective_date + "</paid_eff_date>";
                    ReinsAggXML = ReinsAggXML + "<paid_term_date>" + paid_term_date + "</paid_term_date>";
                    ReinsAggXML = ReinsAggXML + "<att_pnt_calc_method>" + attach_point_calc_method + "</att_pnt_calc_method></reins_agg_dtl>";
                }

                function DeleteReinsAggRecord(sender) {
                    var rag_id = sender.getAttribute("rag_id");
                    var rag_type = sender.getAttribute("rag_type");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (confirm("Are you sure you want to delete the Reinsurance Agreement - " + rag_type + "?")) {
                        if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == false) {
                            ReinsAggXML = "";
                            AppendReinsAggXML(rag_id, '', '', '', '', '', '', '', '', 'DELETE');
                            PageMethods.InsUpdDelReinsAgg("<reins_agg>" + ReinsAggXML + "</reins_agg>", InsUpdDelReinsAggSuccess, InsUpdDelReinsAggFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function lnkReinsAggClearFilter_OnClientClick(sender) {
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select a Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        CheckInsUpdChanges();
                    }
                    ClearReinsAgreementFilter();
                    return false;
                }

                function lnkReinsAggShowFilter_OnClientClick(sender) {
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select a Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        CheckInsUpdChanges();
                    }
                    if (sender.innerHTML == "Show Filter") {
                        rgReinsAgreement.get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement(rgReinsAgreement.get_element(), "lnkReinsAggClearFilter").style.display = "";
                        rgRadGrid_OnGridCreated(rgReinsAgreement, '');
                    }
                    else {
                        rgReinsAgreement.get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement(rgReinsAgreement.get_element(), "lnkReinsAggClearFilter").style.display = "none";
                        ClearReinsAgreementFilter();
                    }
                    return false;
                }

                function imgReinsAggRefresh_OnClientClick(sender) {
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select a Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        CheckInsUpdChanges();
                    }
                    BindReinsAgreementGrid();
                    return false;
                }

                function ClearReinsAgreementFilter() {
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID%>");
                    var filterReinsAggRow = $telerik.$(rgReinsAgreement.get_element()).find(".rgFilterRow");
                    rgReinsAgreement.get_masterTableView().get_filterExpressions().clear();

                    $telerik.findControl(document, "rcbType").set_text("All");
                    $telerik.findControl(filterReinsAggRow[0], "rdpfilIncEffDate").clear();
                    $telerik.findControl(filterReinsAggRow[0], "rdpfilIncTermDate").clear();
                    $telerik.findControl(filterReinsAggRow[0], "rdpfilPaidEffDate").clear();
                    $telerik.findControl(filterReinsAggRow[0], "rdpfilPaidTermDate").clear();
                    $telerik.findElement(filterReinsAggRow[0], "description").value = "";
                    $telerik.findControl(filterReinsAggRow[0], "rdpfilReinsEffDate").clear();
                    $telerik.findControl(filterReinsAggRow[0], "rdpfilReinsTermDate").clear();
                    $telerik.findElement(filterReinsAggRow[0], "name").value = "";
                    $telerik.findControl(document, "rcbAttachPntCalc").set_text("All");

                    BindReinsAgreementGrid();
                }

                function rcbTreatyDesc_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbTreatyDesc_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "" && sender.get_text() == "") {
                        document.getElementById(sender.get_element().id.replace("description_rcbTreatyDesc", "name_lblCarrierName")).innerHTML = "";
                        document.getElementById(sender.get_element().id.replace("description_rcbTreatyDesc", "effective_date_lblEffDate")).innerHTML = "";
                        document.getElementById(sender.get_element().id.replace("description_rcbTreatyDesc", "termination_date_lblTermDate")).innerHTML = "";
                        $find(sender.get_id().replace("description_rcbTreatyDesc", "try_id_rtbTryID")).set_value("");
                    }
                    else {
                        if (sender.get_value() != "") {
                            if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                                document.getElementById(sender.get_element().id.replace("description_rcbTreatyDesc", "name_lblCarrierName")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("name");
                                document.getElementById(sender.get_element().id.replace("description_rcbTreatyDesc", "effective_date_lblEffDate")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("effective_date");
                                document.getElementById(sender.get_element().id.replace("description_rcbTreatyDesc", "termination_date_lblTermDate")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("termination_date");
                                $find(sender.get_id().replace("description_rcbTreatyDesc", "try_id_rtbTryID")).set_value(sender.get_value());
                            }
                        }
                    }
                }

                // ---- Reinsurance Agreement Grid End ---- //

                // ---- Plan Types Tab Start ---- //

                function BindEmptyPlanTypesGrid() {
                    var rgPlanTypes = $find("<%= rgPlanTypes.ClientID %>").get_masterTableView();
                    rgPlanTypes.clearSelectedItems();
                    rgPlanTypes.set_virtualItemCount(0);
                    rgPlanTypes.set_dataSource(new Array());
                    rgPlanTypes.dataBind();
                    rgRadGrid_OnGridCreated($find("<%= rgPlanTypes.ClientID %>"), '');
                }

                function BindPlanTypesGrid() {
                    if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                        $find("<%= ralpReinsuranceAgreement.ClientID %>").show("<%= tblReinsuranceAgreement.ClientID %>");
                        var rgPlanTypes = $find("<%= rgPlanTypes.ClientID %>");
                        rgPlanTypes.get_masterTableView().clearSelectedItems();
                        DeleteNegativeIndexItem(rgPlanTypes);
                        var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                        var filterExpressions = rgPlanTypes.get_masterTableView().get_filterExpressions();

                        PageMethods.GetPlanTypes(rag_id, rgPlanTypes.get_masterTableView().get_sortExpressions().toString(), filterExpressions.toList(), GetBindPlanTypeSuccess, GetBindPlanTypeFailure);
                    }
                }

                function GetBindPlanTypeSuccess(result) {
                    var rgPlanTypes = $find("<%= rgPlanTypes.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            document.getElementById("<%= hfRowCount.ClientID %>").value = result[0].RowCount;
                            rgPlanTypes.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgPlanTypes.get_masterTableView().set_dataSource(result);
                            rgPlanTypes.get_masterTableView().dataBind();
                            rgRadGrid_OnGridCreated(rgPlanTypes, '');
                            rgPlanTypes.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyPlanTypesGrid();
                    }
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                }

                function GetBindPlanTypeFailure(result) {
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                    alert(result.get_message());
                }

                function rgPlanTypes_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        var rgPlanTypes = $find("<%= rgPlanTypes.ClientID %>");
                        var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select Group");
                            return false;
                        }
                        else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                            alert("Please add records in Reinsurance Agreement");
                            return false;
                        }
                        else if (rgPlanTypes.get_batchEditingManager().hasChanges(rgPlanTypes.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgPlanTypes.get_masterTableView().get_dataItems().length > 0) {
                            if (rgPlanTypes.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        BindPlanTypesGrid();
                        return false;
                    }
                }

                function rgPlanTypes_OnBatchEditOpening(sender, args) {
                    var NewRecLength = $find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_dataItems().length;
                    var TotRec = NewRecLength - document.getElementById("<%= hfRowCount.ClientID %>").value;
                    if (args.get_row().id.split("__")[1] >= 0) {
                        if (args.get_columnUniqueName() == "pln_typ_code") {
                            $find("<%= rgPlanTypes.ClientID %>").clearSelectedItems();
                            $find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_dataItems()[parseInt(args.get_row().control.get_itemIndexHierarchical()) + parseInt(TotRec)].set_selected(true);
                        }
                    }
                    if (window.event != null) {
                        if (window.event.which != undefined) {
                            if (window.event.which == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        } else {
                            if (window.event.button == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        }
                    }
                    if (args.get_columnUniqueName() == "pln_typ_code") {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                        }
                    }
                }

                function rgPlanTypes_OnBatchEditOpened(sender, args) {
                    if (args.get_columnUniqueName() == "pln_typ_id") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgPlanTypes_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "pln_typ_id") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgPlanTypes_OnRowDataBound(sender, args) {
                    var lblPTDescription = args.get_item().findElement("lblPTDescription");

                    if (args.get_item().get_dataItem().description != null)
                        lblPTDescription.innerHTML = args.get_dataItem()["description"];
                    else
                        lblPTDescription.innerHTML = "";

                    if (args.get_item().findElement("DeletePlanTypes") != null) {
                        args.get_item().findElement("DeletePlanTypes").setAttribute("rpt_id", args.get_dataItem()["rpt_id"]);
                        args.get_item().findElement("DeletePlanTypes").setAttribute("pln_typ_code", args.get_dataItem()["pln_typ_code"]);
                        args.get_item().findElement("DeletePlanTypes").setAttribute("onclick", "javascript:return DeletePlanTypesRecord(this);");
                    }
                }

                function rgPlanTypes_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "pln_typ_id") {
                            var dataItem = args.get_row().control;
                            var rpt_id = dataItem.getDataKeyValue("rpt_id");
                            var OldPlnTypId = dataItem.getDataKeyValue("pln_typ_id");
                            var NewPlnTypId = args.get_editorValue().toUpperCase();

                            var rlbPlanTypes = $find("<%= rlbPlanTypes.ClientID %>");
                            var matchItem = rlbPlanTypes.findItemByValue(rpt_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(NewPlnTypId)
                                item.set_value(rpt_id);
                                rlbPlanTypes.trackChanges();
                                rlbPlanTypes.get_items().add(item);
                                rlbPlanTypes.commitChanges();
                            }
                            else {
                                if (NewPlnTypId != OldPlnTypId) {
                                    matchItem.set_text(NewPlnTypId);
                                }
                                else {
                                    rlbPlanTypes.trackChanges();
                                    rlbPlanTypes.get_items().remove(matchItem);
                                    rlbPlanTypes.commitChanges();
                                }
                            }
                        }
                    }
                }

                function FormPlanTypesXML() {
                    PlanTypesXML = "";
                    //Update Items
                    var rlbPlanTypes = $find("<%= rlbPlanTypes.ClientID %>");
                    var listBoxItemCnt = rlbPlanTypes.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCnt; listItemIndex++) {
                        var item = rlbPlanTypes.getItem(listItemIndex);
                        AppendPlanTypesXML(item.get_value(), item.get_text().split("|")[0], 'UPDATE');
                    }
                    //Insert Items
                    var masterTableView = $find("<%= rgPlanTypes.ClientID %>").get_masterTableView();
                    var rgPlanTypes = $find("<%= rgPlanTypes.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var pln_typ_id;
                            var pln_typ_id_cell;
                            pln_typ_id_cell = dataItem.get_cell("pln_typ_id");
                            pln_typ_id = rgPlanTypes.get_batchEditingManager().getCellValue(pln_typ_id_cell);

                            AppendPlanTypesXML("", pln_typ_id, 'INSERT');
                        }
                        else
                            break;
                    }
                }

                function AppendPlanTypesXML(rpt_id, pln_typ_id, mode) {
                    PlanTypesXML = PlanTypesXML + "<REINS_PLAN_TYPES><RPT_ID>" + rpt_id + "</RPT_ID>";
                    PlanTypesXML = PlanTypesXML + "<PLN_TYP_ID>" + pln_typ_id + "</PLN_TYP_ID>";
                    PlanTypesXML = PlanTypesXML + "<MODE>" + mode + "</MODE></REINS_PLAN_TYPES>";
                }

                function DeletePlanTypesRecord(sender) {
                    var rpt_id = sender.getAttribute("rpt_id");
                    var pln_typ_code = sender.getAttribute("pln_typ_code");
                    var rgPlanTypes = $find("<%= rgPlanTypes.ClientID %>");
                    if (confirm("Are you sure you want to delete the Plan Type - " + pln_typ_code + "?")) {
                        if (rgPlanTypes.get_batchEditingManager().hasChanges(rgPlanTypes.get_masterTableView()) == false) {
                            PlanTypesXML = "";
                            AppendPlanTypesXML(rpt_id, '', 'DELETE');
                            PageMethods.InsUpdDelPlanTypes("", "<REINS_AGREEMENT>" + PlanTypesXML + "</REINS_AGREEMENT>", InsUpdDelPlanTypesSuccess, InsUpdDelPlanTypesFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function AddPlanType_Click() {
                    var rgPlanTypes = $find("<%= rgPlanTypes.ClientID %>");
                    var lnkPlanShowFilter = $telerik.findElement($find("<%= rgPlanTypes.ClientID %>").get_element(), "lnkPlanShowFilter");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (lnkPlanShowFilter.innerHTML == "Hide Filter") {
                        alert("Please Hide Filter");
                        return false;
                    }
                    else {
                        rgPlanTypes.get_batchEditingManager().addNewRecord(rgPlanTypes.get_masterTableView());
                        return false;
                    }
                }

                function ibPlanTypeSaveChanges_OnClientClick(sender) {
                    var rgPlanTypes = $find("<%= rgPlanTypes.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (!rgPlanTypes.get_batchEditingManager().hasChanges(rgPlanTypes.get_masterTableView())) {
                        alert("No Changes to save");
                        return false;
                    }
                    else {
                        if (rgPlanTypes.get_batchEditingManager().hasChanges(rgPlanTypes.get_masterTableView()) == true) {
                            FormPlanTypesXML();
                            var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                            PageMethods.InsUpdDelPlanTypes(rag_id, "<REINS_AGREEMENT>" + PlanTypesXML + "</REINS_AGREEMENT>", InsUpdDelPlanTypesSuccess, InsUpdDelPlanTypesFailure);
                        }
                    }
                    return false;
                }

                function InsUpdDelPlanTypesSuccess(result) {
                    if (result.split("|")[0].toString() == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgPlanTypes.ClientID %>"), $find("<%= rlbPlanTypes.ClientID %>"));
                        BindPlanTypesGrid();
                    }
                    else {
                        alert(result.split("|")[0].toString());
                    }
                }

                function InsUpdDelPlanTypesFailure(result) {
                    alert(result.get_message());
                }

                function ibPlanTypeCancelChanges_OnClientClick(sender) {
                    var rgPlanTypes = $find("<%= rgPlanTypes.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgPlanTypes.get_batchEditingManager().hasChanges(rgPlanTypes.get_masterTableView())) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    ClearBatchEditingChanges($find("<%= rgPlanTypes.ClientID %>"), $find("<%= rlbPlanTypes.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgPlanTypes.ClientID %>"));
                    BindPlanTypesGrid();
                    return false;
                }

                function lnkPlanTypesClearFilter_OnClientClick(sender) {
                    var rgPlanTypes = $find("<%= rgPlanTypes.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgPlanTypes.get_batchEditingManager().hasChanges(rgPlanTypes.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    ClearPlanTypesGrid();
                    return false;
                }

                function ClearPlanTypesGrid() {
                    var rgPlanTypes = $find("<%= rgPlanTypes.ClientID%>");
                    var filterPlanTypRow = $telerik.$(rgPlanTypes.get_element()).find(".rgFilterRow");
                    rgPlanTypes.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterPlanTypRow[0], "pln_typ_code").value = "";
                    $telerik.findElement(filterPlanTypRow[0], "description").value = "";

                    BindPlanTypesGrid();
                }

                function lnkPlanTypesShowFilter_OnClientClick(sender) {
                    var rgPlanTypes = $find("<%= rgPlanTypes.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgPlanTypes.get_batchEditingManager().hasChanges(rgPlanTypes.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgPlanTypes.get_masterTableView().get_dataItems().length > 0) {
                        if (rgPlanTypes.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgPlanTypes.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgPlanTypes.ClientID%>").get_element(), "lnkPlanClearFilter").style.display = "";
                        rgRadGrid_OnGridCreated($find("<%= rgPlanTypes.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgPlanTypes.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPlanTypes.ClientID%>").get_element(), "lnkPlanClearFilter").style.display = "none";
                        ClearPlanTypesGrid();
                    }
                    return false;
                }

                function imgPlanTypeRefresh_OnClientClick(sender) {
                    var rgPlanTypes = $find("<%= rgPlanTypes.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgPlanTypes.get_batchEditingManager().hasChanges(rgPlanTypes.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgPlanTypes.get_masterTableView().get_dataItems().length > 0) {
                        if (rgPlanTypes.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    BindPlanTypesGrid();
                    return false;
                }

                function rcbPTCode_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGroupId.ClientID %>").value;
                }

                function rcbPTCode_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "" && sender.get_text() == "") {
                        document.getElementById(sender.get_id().replace("pln_typ_code_rcbPTCode", "description_lblPTDescription")).innerHTML = "";
                        $find(sender.get_id().replace("pln_typ_code_rcbPTCode", "pln_typ_id_rtbPlnTypId")).set_value("");
                    }
                    else {
                        if (sender.get_value() != "") {
                            if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                                document.getElementById(sender.get_id().replace("pln_typ_code_rcbPTCode", "description_lblPTDescription")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("description");
                                $find(sender.get_id().replace("pln_typ_code_rcbPTCode", "pln_typ_id_rtbPlnTypId")).set_value(sender.get_value());
                            }
                        }
                    }
                }

                // ---- Plan Types Tab End ---- //  

                // ---- Benefit Excls Tab Start ---- //

                function BindEmptyBenefitExclsGrid() {
                    var rgBenefitExcls = $find("<%= rgBenefitExcls.ClientID %>").get_masterTableView();
                    rgBenefitExcls.clearSelectedItems();
                    rgBenefitExcls.set_virtualItemCount(0);
                    rgBenefitExcls.set_dataSource(new Array());
                    rgBenefitExcls.dataBind();
                    rgRadGrid_OnGridCreated($find("<%= rgBenefitExcls.ClientID %>"), '');
                }

                function BindBenefitExclsGrid() {
                    if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                        $find("<%= ralpReinsuranceAgreement.ClientID %>").show("<%= tblReinsuranceAgreement.ClientID %>");
                        var rgBenefitExcls = $find("<%= rgBenefitExcls.ClientID %>");
                        rgBenefitExcls.get_masterTableView().clearSelectedItems();
                        DeleteNegativeIndexItem(rgBenefitExcls);
                        var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                        var filterExpressions = rgBenefitExcls.get_masterTableView().get_filterExpressions();

                        PageMethods.GetBenefitExcls(rag_id, rgBenefitExcls.get_masterTableView().get_sortExpressions().toString(), filterExpressions.toList(), GetBindBenefitExclsSuccess, GetBindBenefitExclsFailure);
                    }
                }

                function GetBindBenefitExclsSuccess(result) {
                    var rgBenefitExcls = $find("<%= rgBenefitExcls.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            document.getElementById("<%= hfRowCount.ClientID %>").value = result[0].RowCount;
                            rgBenefitExcls.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgBenefitExcls.get_masterTableView().set_dataSource(result);
                            rgBenefitExcls.get_masterTableView().dataBind();
                            rgRadGrid_OnGridCreated(rgBenefitExcls, '');
                            rgBenefitExcls.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyBenefitExclsGrid();
                    }
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                }

                function GetBindBenefitExclsFailure(result) {
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                    alert(result.get_message());
                }

                function rgBenefitExcls_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        var rgBenefitExcls = $find("<%= rgBenefitExcls.ClientID %>");
                        var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select Group");
                            return false;
                        }
                        else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                            alert("Please add records in Reinsurance Agreement");
                            return false;
                        }
                        else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgBenefitExcls.get_batchEditingManager().hasChanges(rgBenefitExcls.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgBenefitExcls.get_masterTableView().get_dataItems().length > 0) {
                            if (rgBenefitExcls.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        BindBenefitExclsGrid();
                        return false;
                    }
                }

                function rgBenefitExcls_OnRowDataBound(sender, args) {
                    var lblBenDescription = args.get_item().findElement("lblBenDescription");

                    if (args.get_item().get_dataItem().description != null)
                        lblBenDescription.innerHTML = args.get_dataItem()["description"];
                    else
                        lblBenDescription.innerHTML = "";

                    if (args.get_item().findElement("DeleteBenefitExcls") != null) {
                        args.get_item().findElement("DeleteBenefitExcls").setAttribute("rbe_id", args.get_dataItem()["rbe_id"]);
                        args.get_item().findElement("DeleteBenefitExcls").setAttribute("ben_code", args.get_dataItem()["ben_code"]);
                        args.get_item().findElement("DeleteBenefitExcls").setAttribute("onclick", "javascript:return DeleteBenefitExclsRecord(this);");
                    }
                }

                function rgBenefitExcls_OnBatchEditOpening(sender, args) {
                    var NewRecLength = $find("<%= rgBenefitExcls.ClientID %>").get_masterTableView().get_dataItems().length;
                    var TotRec = NewRecLength - document.getElementById("<%= hfRowCount.ClientID %>").value;
                    if (args.get_row().id.split("__")[1] >= 0) {
                        if (args.get_columnUniqueName() == "ben_code") {
                            $find("<%= rgBenefitExcls.ClientID %>").clearSelectedItems();
                            $find("<%= rgBenefitExcls.ClientID %>").get_masterTableView().get_dataItems()[parseInt(args.get_row().control.get_itemIndexHierarchical()) + parseInt(TotRec)].set_selected(true);
                        }
                    }
                    if (window.event != null) {
                        if (window.event.which != undefined) {
                            if (window.event.which == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        } else {
                            if (window.event.button == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        }
                    }

                    if (args.get_columnUniqueName() == "ben_code") {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                        }
                    }
                }

                function rgBenefitExcls_OnBatchEditOpened(sender, args) {
                    if (args.get_columnUniqueName() == "ben_id") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgBenefitExcls_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "ben_id") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgBenefitExcls_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "ben_id") {
                            var dataItem = args.get_row().control;
                            var rbe_id = dataItem.getDataKeyValue("rbe_id");
                            var OldBenId = dataItem.getDataKeyValue("ben_id");
                            var NewBenId = args.get_editorValue().toUpperCase();

                            var rlbBenefitExcls = $find("<%= rlbBenefitExcls.ClientID %>");
                            var matchItem = rlbBenefitExcls.findItemByValue(rbe_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(NewBenId)
                                item.set_value(rbe_id);
                                rlbBenefitExcls.trackChanges();
                                rlbBenefitExcls.get_items().add(item);
                                rlbBenefitExcls.commitChanges();
                            }
                            else {
                                if (NewBenId != OldBenId) {
                                    matchItem.set_text(NewBenId);
                                }
                                else {
                                    rlbBenefitExcls.trackChanges();
                                    rlbBenefitExcls.get_items().remove(matchItem);
                                    rlbBenefitExcls.commitChanges();
                                }
                            }
                        }
                    }
                }

                function FormBenefitExclsXML() {
                    BenExclsXML = "";
                    //Update Items
                    var rlbBenefitExcls = $find("<%= rlbBenefitExcls.ClientID %>");
                    var listBoxItemCnt = rlbBenefitExcls.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCnt; listItemIndex++) {
                        var item = rlbBenefitExcls.getItem(listItemIndex);
                        AppendBenefitExclsXML(item.get_value(), item.get_text().split("|")[0], 'UPDATE');
                    }
                    //Insert Items
                    var masterTableView = $find("<%= rgBenefitExcls.ClientID %>").get_masterTableView();
                    var rgBenefitExcls = $find("<%= rgBenefitExcls.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var ben_id;
                            var ben_id_cell;
                            ben_id_cell = dataItem.get_cell("ben_id");
                            ben_id = rgBenefitExcls.get_batchEditingManager().getCellValue(ben_id_cell);

                            AppendBenefitExclsXML("", ben_id, 'INSERT');
                        }
                        else
                            break;
                    }
                }

                function AppendBenefitExclsXML(rbe_id, ben_id, mode) {
                    BenExclsXML = BenExclsXML + "<REINS_BEN_EXCL><RBE_ID>" + rbe_id + "</RBE_ID>";
                    BenExclsXML = BenExclsXML + "<BEN_ID>" + ben_id + "</BEN_ID>";
                    BenExclsXML = BenExclsXML + "<MODE>" + mode + "</MODE></REINS_BEN_EXCL>";
                }

                function DeleteBenefitExclsRecord(sender) {
                    var rbe_id = sender.getAttribute("rbe_id");
                    var ben_code = sender.getAttribute("ben_code");
                    var rgBenefitExcls = $find("<%= rgBenefitExcls.ClientID %>");
                    if (confirm("Are you sure you want to delete the Benefit Code - " + ben_code + "?")) {
                        if (rgBenefitExcls.get_batchEditingManager().hasChanges(rgBenefitExcls.get_masterTableView()) == false) {
                            BenExclsXML = "";
                            AppendBenefitExclsXML(rbe_id, '', 'DELETE');
                            PageMethods.InsUpdDelBenefitExcls("", "<REINS_BENEFITS>" + BenExclsXML + "</REINS_BENEFITS>", InsUpdDelBenExclSuccess, InsUpdDelBenExclFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function AddBenefitRecord_Click() {
                    var rgBenefitExcls = $find("<%= rgBenefitExcls.ClientID %>");
                    var lnkBenefitShowFilter = $telerik.findElement($find("<%= rgBenefitExcls.ClientID %>").get_element(), "lnkBenefitShowFilter");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (lnkBenefitShowFilter.innerHTML == "Hide Filter") {
                        alert("Please Hide Filter");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else {
                        rgBenefitExcls.get_batchEditingManager().addNewRecord(rgBenefitExcls.get_masterTableView());
                        return false;
                    }
                }

                function ibBenefitSaveChanges_OnClientClick(sender) {
                    var rgBenefitExcls = $find("<%= rgBenefitExcls.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (!rgBenefitExcls.get_batchEditingManager().hasChanges(rgBenefitExcls.get_masterTableView())) {
                        alert("No Changes to save");
                        return false;
                    }
                    else {
                        if (rgBenefitExcls.get_batchEditingManager().hasChanges(rgBenefitExcls.get_masterTableView()) == true) {
                            FormBenefitExclsXML();
                            var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                            PageMethods.InsUpdDelBenefitExcls(rag_id, "<REINS_BENEFITS>" + BenExclsXML + "</REINS_BENEFITS>", InsUpdDelBenExclSuccess, InsUpdDelBenExclFailure);
                        }
                    }
                    return false;
                }

                function InsUpdDelBenExclSuccess(result) {
                    if (result.split("|")[0].toString() == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgBenefitExcls.ClientID %>"), $find("<%= rlbBenefitExcls.ClientID %>"));
                        BindBenefitExclsGrid();
                    }
                    else {
                        alert(result.split("|")[0].toString());
                    }
                }

                function InsUpdDelBenExclFailure(result) {
                    alert(result.get_message());
                }

                function ibBenefitCancelChanges_OnClientClick(sender) {
                    var rgBenefitExcls = $find("<%= rgBenefitExcls.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgBenefitExcls.get_batchEditingManager().hasChanges(rgBenefitExcls.get_masterTableView())) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    ClearBatchEditingChanges($find("<%= rgBenefitExcls.ClientID %>"), $find("<%= rlbBenefitExcls.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgBenefitExcls.ClientID %>"));
                    BindBenefitExclsGrid();
                    return false;
                }

                function lnkBenefitClearFilter_OnClientClick(sender) {
                    var rgBenefitExcls = $find("<%= rgBenefitExcls.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgBenefitExcls.get_batchEditingManager().hasChanges(rgBenefitExcls.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    ClearBenefitExclsFilter();
                    return false;
                }

                function ClearBenefitExclsFilter() {
                    var rgBenefitExcls = $find("<%= rgBenefitExcls.ClientID%>");
                    var filterBenefitRow = $telerik.$(rgBenefitExcls.get_element()).find(".rgFilterRow");
                    rgBenefitExcls.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterBenefitRow[0], "ben_code").value = "";
                    $telerik.findElement(filterBenefitRow[0], "description").value = "";

                    BindBenefitExclsGrid();
                }

                function lnkBenefitShowFilter_OnClientClick(sender) {
                    var rgBenefitExcls = $find("<%= rgBenefitExcls.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgBenefitExcls.get_batchEditingManager().hasChanges(rgBenefitExcls.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgBenefitExcls.get_masterTableView().get_dataItems().length > 0) {
                        if (rgBenefitExcls.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgBenefitExcls.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgBenefitExcls.ClientID%>").get_element(), "lnkBenefitClearFilter").style.display = "";
                        rgRadGrid_OnGridCreated($find("<%= rgBenefitExcls.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgBenefitExcls.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgBenefitExcls.ClientID%>").get_element(), "lnkBenefitClearFilter").style.display = "none";
                        ClearBenefitExclsFilter();
                    }
                    return false;
                }

                function imgBenefitRefresh_OnClientClick(sender) {
                    var rgBenefitExcls = $find("<%= rgBenefitExcls.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgBenefitExcls.get_batchEditingManager().hasChanges(rgBenefitExcls.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgBenefitExcls.get_masterTableView().get_dataItems().length > 0) {
                        if (rgBenefitExcls.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    BindBenefitExclsGrid();
                    return false;
                }

                function rcbBenefitCode_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbBenefitCode_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "" && sender.get_text() == "") {
                        document.getElementById(sender.get_element().id.replace("ben_code_rcbBenefitCode", "description_lblBenDescription")).innerHTML = "";
                        $find(sender.get_id().replace("ben_code_rcbBenefitCode", "ben_id_rtbBenId")).set_value("");
                    }
                    else {
                        if (sender.get_value() != "") {
                            if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                                document.getElementById(sender.get_element().id.replace("ben_code_rcbBenefitCode", "description_lblBenDescription")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("description");
                                $find(sender.get_id().replace("ben_code_rcbBenefitCode", "ben_id_rtbBenId")).set_value(sender.get_value());
                            }
                        }
                    }
                }

                // ---- Benefit Excls Tab End ---- //

                // ---- Aggregate Tab Start ---- //

                function BindEmptyAggregateGrid() {
                    var rgAggregate = $find("<%= rgAggregate.ClientID %>").get_masterTableView();
                    rgAggregate.clearSelectedItems();
                    rgAggregate.set_virtualItemCount(0);
                    rgAggregate.set_dataSource(new Array());
                    rgAggregate.dataBind();
                    rgRadGrid_OnGridCreated($find("<%= rgAggregate.ClientID %>"), '');
                }

                function BindAggregateGrid() {
                    if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                        $find("<%= ralpReinsuranceAgreement.ClientID %>").show("<%= tblReinsuranceAgreement.ClientID %>");
                        var rgAggregate = $find("<%= rgAggregate.ClientID %>");
                        rgAggregate.get_masterTableView().clearSelectedItems();
                        DeleteNegativeIndexItem(rgAggregate);
                        var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                        var filterExpressions = rgAggregate.get_masterTableView().get_filterExpressions();

                        PageMethods.GetAggregate(document.getElementById("<%= hfGroupId.ClientID %>").value, rag_id, rgAggregate.get_masterTableView().get_sortExpressions().toString(), filterExpressions.toList(), GetBindAggregateSuccess, GetBindAggregateFailure);
                    }
                }

                function GetBindAggregateSuccess(result) {
                    var rgAggregate = $find("<%= rgAggregate.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            document.getElementById("<%= hfRowCount.ClientID %>").value = result[0].RowCount;
                            rgAggregate.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgAggregate.get_masterTableView().set_dataSource(result);
                            rgAggregate.get_masterTableView().dataBind();
                            rgRadGrid_OnGridCreated(rgAggregate, '');
                            rgAggregate.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyAggregateGrid();
                    }
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                }

                function GetBindAggregateFailure(result) {
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                    alert(result.get_message());
                }

                function rgAggregate_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        var rgAggregate = $find("<%= rgAggregate.ClientID %>");
                        var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select Group");
                            return false;
                        }
                        else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                            alert("Please add records in Reinsurance Agreement");
                            return false;
                        }
                        else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgAggregate.get_batchEditingManager().hasChanges(rgAggregate.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgAggregate.get_masterTableView().get_dataItems().length > 0) {
                            if (rgAggregate.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        BindAggregateGrid();
                        return false;
                    }
                }

                function rgAggregate_OnRowDataBound(sender, args) {
                    var lblAggMinAttachPoint = args.get_item().findElement("lblAggMinAttachPoint");
                    var lblAggRepDescription = args.get_item().findElement("lblAggRepDescription");
                    var cbAccFlag = args.get_item().findElement("cbAccFlag");
                    var cbTerminalFlag = args.get_item().findElement("cbTerminalFlag");

                    if (args.get_item().get_dataItem().minimum_attachment_point_pct != null)
                        lblAggMinAttachPoint.innerHTML = args.get_dataItem()["minimum_attachment_point_pct"];
                    else
                        lblAggMinAttachPoint.innerHTML = "";

                    if (args.get_item().get_dataItem().description != null)
                        lblAggRepDescription.innerHTML = args.get_dataItem()["description"];
                    else
                        lblAggRepDescription.innerHTML = "";

                    if (cbAccFlag != null) {
                        if (args.get_dataItem()["accommodation_flag"] == "N")
                            cbAccFlag.checked = false;
                        else
                            cbAccFlag.checked = true;
                    }

                    if (cbTerminalFlag != null) {
                        if (args.get_dataItem()["terminal_liability_flag"] == "N")
                            cbTerminalFlag.checked = false;
                        else
                            cbTerminalFlag.checked = true;
                    }

                    if (args.get_item().findElement("DeleteAggregate") != null) {
                        args.get_item().findElement("DeleteAggregate").setAttribute("rcv_id", args.get_dataItem()["rcv_id"]);
                        args.get_item().findElement("DeleteAggregate").setAttribute("rep_loc_code", args.get_dataItem()["rep_loc_code"]);
                        args.get_item().findElement("DeleteAggregate").setAttribute("onclick", "javascript:return DeleteAggregateRecord(this);");
                    }
                }

                function rgAggregate_OnBatchEditOpening(sender, args) {
                    var NewRecLength = $find("<%= rgAggregate.ClientID %>").get_masterTableView().get_dataItems().length;
                    var TotRec = NewRecLength - document.getElementById("<%= hfRowCount.ClientID %>").value;
                    if (args.get_row().id.split("__")[1] >= 0) {
                        if (args.get_columnUniqueName() == "minimum_attachment_point_pct") {
                            $find("<%= rgAggregate.ClientID %>").clearSelectedItems();
                            $find("<%= rgAggregate.ClientID %>").get_masterTableView().get_dataItems()[parseInt(args.get_row().control.get_itemIndexHierarchical()) + parseInt(TotRec)].set_selected(true);
                        }
                    }
                    if (window.event != null) {
                        if (window.event.which != undefined) {
                            if (window.event.which == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        } else {
                            if (window.event.button == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        }
                    }

                    if ($find("<%= rgReinsAgreement.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView()) == true) {
                        if (args.get_columnUniqueName() == "minimum_attachment_point_pct") {
                            alert("Please save or cancel the changes");
                        }
                        args.set_cancel(true);
                    }

                    else if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            if (args.get_columnUniqueName() == "minimum_attachment_point_pct") {
                                alert("Please save or cancel the changes");
                            }
                            args.set_cancel(true);
                        }
                    }
                }

                function rgAggregate_OnBatchEditOpened(sender, args) {
                    if (args.get_row().id.split("__")[1] <= -1) {
                        if (args.get_columnUniqueName() == "minimum_attachment_point_pct") {
                            var rntbMinAttach = $telerik.findControl(args.get_cell(), "rntbMinAttach");
                            if (rntbMinAttach.get_value() == "") {
                                rntbMinAttach.set_value("90.000");
                            }
                        }
                        if (args.get_columnUniqueName() == "maximum_benefit") {
                            var rntbMaxBenefit = $telerik.findControl(args.get_cell(), "rntbMaxBenefit");
                            if (rntbMaxBenefit.get_value() == "") {
                                rntbMaxBenefit.set_value("9999999999.99");
                            }
                        }
                        if (args.get_columnUniqueName() == "reporting_threshold_percent") {
                            var rntbRepThreshold = $telerik.findControl(args.get_cell(), "rntbRepThreshold");
                            if (rntbRepThreshold.get_value() == "") {
                                rntbRepThreshold.set_value("50.000");
                            }
                        }
                        if (args.get_columnUniqueName() == "accommodation_flag" || args.get_columnUniqueName() == "terminal_liability_flag") {
                            if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                                var element = document.createElement("input");
                                element.setAttribute("type", "checkbox");
                                element.setAttribute("disabled", "true");
                                element.style.textAlign = "center";
                                args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                                args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                            }
                        }
                    }
                    if (args.get_columnUniqueName() == "rep_loc_id") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgAggregate_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "rep_loc_id") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgAggregate_OnBatchEditClosing(sender, args) {
                    if (ProcessFlag == "Y") {
                        args.set_cancel(true);
                    }
                }

                function rgAggregate_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "rep_loc_id" || args.get_columnUniqueName() == "minimum_attachment_point_pct" || args.get_columnUniqueName() == "maximum_benefit" || args.get_columnUniqueName() == "reporting_threshold_percent" || args.get_columnUniqueName() == "accommodation_flag" || args.get_columnUniqueName() == "terminal_liability_flag") {
                            var dataItem = args.get_row().control;
                            var rcv_id = dataItem.getDataKeyValue("rcv_id");
                            var OldRepLocId = dataItem.getDataKeyValue("rep_loc_id");
                            var OldMinAttchPnt = dataItem.getDataKeyValue("minimum_attachment_point_pct");
                            var OldMaximumBenefit = dataItem.getDataKeyValue("maximum_benefit");
                            var OldRepThreshlsdPercnt = dataItem.getDataKeyValue("reporting_threshold_percent");
                            var OldAccFlag = dataItem.getDataKeyValue("accommodation_flag");
                            var OldTermLiabilityFlag = dataItem.getDataKeyValue("terminal_liability_flag");

                            if (args.get_columnUniqueName() == "rep_loc_id") {
                                var NewRepLocId = args.get_editorValue().toUpperCase();
                                var NewMinAttchPnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "minimum_attachment_point_pct"));
                                var NewMaximumBenefit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "maximum_benefit"));
                                var NewRepThreshlsdPercnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "reporting_threshold_percent"));

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "accommodation_flag")) == true)
                                    var NewAccFlag = "Y";
                                else
                                    var NewAccFlag = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "terminal_liability_flag")) == true)
                                    var NewTermLiabilityFlag = "Y";
                                else
                                    var NewTermLiabilityFlag = "N";
                            }

                            if (args.get_columnUniqueName() == "minimum_attachment_point_pct") {
                                var NewRepLocId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "rep_loc_id"));
                                var NewMinAttchPnt = args.get_editorValue().toUpperCase();
                                var NewMaximumBenefit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "maximum_benefit"));
                                var NewRepThreshlsdPercnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "reporting_threshold_percent"));

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "accommodation_flag")) == true)
                                    var NewAccFlag = "Y";
                                else
                                    var NewAccFlag = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "terminal_liability_flag")) == true)
                                    var NewTermLiabilityFlag = "Y";
                                else
                                    var NewTermLiabilityFlag = "N";
                            }

                            if (args.get_columnUniqueName() == "maximum_benefit") {
                                var NewRepLocId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "rep_loc_id"));
                                var NewMinAttchPnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "minimum_attachment_point_pct"));
                                var NewMaximumBenefit = args.get_editorValue().toUpperCase();
                                var NewRepThreshlsdPercnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "reporting_threshold_percent"));

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "accommodation_flag")) == true)
                                    var NewAccFlag = "Y";
                                else
                                    var NewAccFlag = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "terminal_liability_flag")) == true)
                                    var NewTermLiabilityFlag = "Y";
                                else
                                    var NewTermLiabilityFlag = "N";
                            }

                            if (args.get_columnUniqueName() == "reporting_threshold_percent") {
                                var NewRepLocId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "rep_loc_id"));
                                var NewMinAttchPnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "minimum_attachment_point_pct"));
                                var NewMaximumBenefit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "maximum_benefit"));
                                var NewRepThreshlsdPercnt = args.get_editorValue().toUpperCase();

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "accommodation_flag")) == true)
                                    var NewAccFlag = "Y";
                                else
                                    var NewAccFlag = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "terminal_liability_flag")) == true)
                                    var NewTermLiabilityFlag = "Y";
                                else
                                    var NewTermLiabilityFlag = "N";
                            }

                            if (args.get_columnUniqueName() == "accommodation_flag") {
                                var NewRepLocId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "rep_loc_id"));
                                var NewMinAttchPnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "minimum_attachment_point_pct"));
                                var NewMaximumBenefit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "maximum_benefit"));
                                var NewRepThreshlsdPercnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "reporting_threshold_percent"));

                                if (args.get_editorValue() == true)
                                    var NewAccFlag = "Y";
                                else
                                    var NewAccFlag = "N";

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "terminal_liability_flag")) == true)
                                    var NewTermLiabilityFlag = "Y";
                                else
                                    var NewTermLiabilityFlag = "N";
                            }

                            if (args.get_columnUniqueName() == "terminal_liability_flag") {
                                var NewRepLocId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "rep_loc_id"));
                                var NewMinAttchPnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "minimum_attachment_point_pct"));
                                var NewMaximumBenefit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "maximum_benefit"));
                                var NewRepThreshlsdPercnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "reporting_threshold_percent"));

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "accommodation_flag")) == true)
                                    var NewAccFlag = "Y";
                                else
                                    var NewAccFlag = "N";

                                if (args.get_editorValue() == true)
                                    var NewTermLiabilityFlag = "Y";
                                else
                                    var NewTermLiabilityFlag = "N";
                            }

                            var rlbAggregate = $find("<%= rlbAggregate.ClientID  %>");
                            var matchItem = rlbAggregate.findItemByValue(rcv_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(NewRepLocId + "|" + NewMinAttchPnt + "|" + NewMaximumBenefit + "|" + NewRepThreshlsdPercnt + "|" + NewAccFlag + "|" + NewTermLiabilityFlag)
                                item.set_value(rcv_id);
                                rlbAggregate.trackChanges();
                                rlbAggregate.get_items().add(item);
                                rlbAggregate.commitChanges();
                            }
                            else {
                                if (NewRepLocId != OldRepLocId || NewMinAttchPnt != OldMinAttchPnt || NewMaximumBenefit != OldMaximumBenefit || NewRepThreshlsdPercnt != OldRepThreshlsdPercnt || NewAccFlag != OldAccFlag || NewTermLiabilityFlag != OldTermLiabilityFlag) {
                                    matchItem.set_text(NewRepLocId + "|" + NewMinAttchPnt + "|" + NewMaximumBenefit + "|" + NewRepThreshlsdPercnt + "|" + NewAccFlag + "|" + NewTermLiabilityFlag)
                                }
                                else {
                                    rlbAggregate.trackChanges();
                                    rlbAggregate.get_items().remove(matchItem);
                                    rlbAggregate.commitChanges();
                                }
                            }
                        }
                    }
                }

                function FormAggregateXML() {
                    AggregateXML = "";
                    //Update Items
                    var rlbAggregate = $find("<%= rlbAggregate.ClientID %>");
                    var listBoxItemCnt = rlbAggregate.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCnt; listItemIndex++) {
                        var item = rlbAggregate.getItem(listItemIndex);
                        AppendAggregateXML(item.get_value(), item.get_text().split("|")[2].replace(",", '').replace(",", '').replace(",", ''), item.get_text().split("|")[3], item.get_text().split("|")[1], item.get_text().split("|")[4], item.get_text().split("|")[5], item.get_text().split("|")[0], 'UPDATE');
                    }
                    //Insert Items
                    var masterTableView = $find("<%= rgAggregate.ClientID %>").get_masterTableView();
                    var rgAggregate = $find("<%= rgAggregate.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var rep_loc_id, minimum_attachment_point_pct, maximum_benefit, reporting_threshold_percent, accommodation_flag, terminal_liability_flag;
                            var rep_loc_id_cell, minimum_attachment_point_pct_cell, maximum_benefit_cell, reporting_threshold_percent_cell, accommodation_flag_cell, terminal_liability_flag_cell;
                            rep_loc_id_cell = dataItem.get_cell("rep_loc_id");
                            rep_loc_id = rgAggregate.get_batchEditingManager().getCellValue(rep_loc_id_cell);
                            minimum_attachment_point_pct_cell = dataItem.get_cell("minimum_attachment_point_pct");
                            minimum_attachment_point_pct = rgAggregate.get_batchEditingManager().getCellValue(minimum_attachment_point_pct_cell);
                            maximum_benefit_cell = dataItem.get_cell("maximum_benefit");
                            maximum_benefit = rgAggregate.get_batchEditingManager().getCellValue(maximum_benefit_cell).replace(",", '').replace(",", '').replace(",", '');
                            reporting_threshold_percent_cell = dataItem.get_cell("reporting_threshold_percent");
                            reporting_threshold_percent = rgAggregate.get_batchEditingManager().getCellValue(reporting_threshold_percent_cell);
                            accommodation_flag_cell = dataItem.get_cell("accommodation_flag");
                            if (rgAggregate.get_batchEditingManager().getCellValue(accommodation_flag_cell) == true)
                                accommodation_flag = "Y";
                            else
                                accommodation_flag = "N";

                            terminal_liability_flag_cell = dataItem.get_cell("terminal_liability_flag");
                            if (rgAggregate.get_batchEditingManager().getCellValue(terminal_liability_flag_cell) == true)
                                terminal_liability_flag = "Y";
                            else
                                terminal_liability_flag = "N";

                            AppendAggregateXML("", maximum_benefit, reporting_threshold_percent, minimum_attachment_point_pct, accommodation_flag, terminal_liability_flag, rep_loc_id, 'INSERT');
                        }
                        else
                            break;
                    }
                }

                function AppendAggregateXML(rcv_id, maximum_benefit, rep_threshold_percent, minimum_attach_pct, accm_flag, term_liability_flag, rep_loc_id, mode) {
                    AggregateXML = AggregateXML + "<REINS_CVG_AGG><RCV_ID>" + rcv_id + "</RCV_ID>";
                    AggregateXML = AggregateXML + "<MAXIMUM_BENEFIT>" + maximum_benefit + "</MAXIMUM_BENEFIT>";
                    AggregateXML = AggregateXML + "<REPORT_THRESH_PERC>" + rep_threshold_percent + "</REPORT_THRESH_PERC>";
                    AggregateXML = AggregateXML + "<MINI_ATTACHMT_PCT>" + minimum_attach_pct + "</MINI_ATTACHMT_PCT>";
                    AggregateXML = AggregateXML + "<ACCOMM_FLAG>" + accm_flag + "</ACCOMM_FLAG>";
                    AggregateXML = AggregateXML + "<TERM_LIABILITY_FLAG>" + term_liability_flag + "</TERM_LIABILITY_FLAG>";
                    AggregateXML = AggregateXML + "<REP_LOC_ID>" + rep_loc_id + "</REP_LOC_ID>";
                    AggregateXML = AggregateXML + "<MODE>" + mode + "</MODE></REINS_CVG_AGG>";
                }

                function DeleteAggregateRecord(sender) {
                    var rcv_id = sender.getAttribute("rcv_id");
                    var rep_loc_code = sender.getAttribute("rep_loc_code");
                    var rgAggregate = $find("<%= rgAggregate.ClientID %>");
                    if (confirm("Are you sure you want to delete the Aggregate Location - " + rep_loc_code + "?")) {
                        if (rgAggregate.get_batchEditingManager().hasChanges(rgAggregate.get_masterTableView()) == false) {
                            AggregateXML = "";
                            AppendAggregateXML(rcv_id, '', '', '', '', '', '', 'DELETE');
                            PageMethods.InsUpdDelAggregate("", "<REINS_COVERAGES>" + AggregateXML + "</REINS_COVERAGES>", InsUpDelAggregateSuccess, InsUpDelAggregateFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function AddAggregateRecord_Click() {
                    var rgAggregate = $find("<%= rgAggregate.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    var lnkAggregateShowFilter = $telerik.findElement($find("<%= rgAggregate.ClientID %>").get_element(), "lnkAggregateShowFilter");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (lnkAggregateShowFilter.innerHTML == "Hide Filter") {
                        alert("Please Hide Filter");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else {
                            rgAggregate.get_batchEditingManager().addNewRecord(rgAggregate.get_masterTableView());
                            return false;
                        }
                    }
                }

                function ibAggregateSaveChanges_OnClientClick(sender) {
                    var rgAggregate = $find("<%= rgAggregate.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (!rgAggregate.get_batchEditingManager().hasChanges(rgAggregate.get_masterTableView())) {
                        alert("No Changes to save");
                        return false;
                    }
                    else if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        var rcv_type = "AGG";
                        var ragType = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_type_value");
                        if (rgAggregate.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            if (rcv_type != ragType) {
                                alert("Error : The Reinsurance agreement type does not match the data being entered.");
                                return false;
                            }
                            else {
                                if (rgAggregate.get_batchEditingManager().hasChanges(rgAggregate.get_masterTableView())) {
                                    var RepLocIDList = new Array(), l_RepLocID;
                                    var dataItemCount = rgAggregate.get_masterTableView().get_dataItems().length;
                                    for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                                        if (rgAggregate.get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0) {
                                            if ($telerik.findControl(rgAggregate.get_masterTableView().getCellByColumnUniqueName(rgAggregate.get_masterTableView().get_dataItems()[itemIndex], "rep_loc_id"), "rtbRepLocID") != null)
                                                l_RepLocID = $telerik.findControl(rgAggregate.get_masterTableView().getCellByColumnUniqueName(rgAggregate.get_masterTableView().get_dataItems()[itemIndex], "rep_loc_id"), "rtbRepLocID").get_value();
                                            else
                                                l_RepLocID = rgAggregate.get_masterTableView().getCellByColumnUniqueName(rgAggregate.get_masterTableView().get_dataItems()[itemIndex], "rep_loc_id").innerText;
                                            RepLocIDList.push(l_RepLocID);
                                        }
                                        else {
                                            if ($telerik.findControl(rgAggregate.get_masterTableView().getCellByColumnUniqueName(rgAggregate.get_masterTableView().get_dataItems()[itemIndex], "rep_loc_id"), "rtbRepLocID") != null)
                                                l_RepLocID = $telerik.findControl(rgAggregate.get_masterTableView().getCellByColumnUniqueName(rgAggregate.get_masterTableView().get_dataItems()[itemIndex], "rep_loc_id"), "rtbRepLocID").get_value();
                                            else
                                                l_RepLocID = rgAggregate.get_masterTableView().getCellByColumnUniqueName(rgAggregate.get_masterTableView().get_dataItems()[itemIndex], "rep_loc_id").innerText;
                                            RepLocIDList.push(l_RepLocID);
                                        }
                                    }
                                    RepLocIDList.sort();  // sort the array.                        
                                    var listCount = RepLocIDList.length;
                                    for (arrayIndex = 0; arrayIndex < listCount - 1; arrayIndex++) {
                                        if (parseInt(RepLocIDList[arrayIndex]) == parseInt(RepLocIDList[arrayIndex + 1])) {
                                            alert("Row exists already with same Rep_Loc_ID Id,Rag Id");
                                            return false;
                                        }
                                    }
                                }
                            }
                        }
                        if (rgAggregate.get_batchEditingManager().hasChanges(rgAggregate.get_masterTableView()) == true) {
                            FormAggregateXML();
                            var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                            PageMethods.InsUpdDelAggregate(rag_id, "<REINS_COVERAGES>" + AggregateXML + "</REINS_COVERAGES>", InsUpDelAggregateSuccess, InsUpDelAggregateFailure);
                            return false;
                        }
                    }
                }

                function InsUpDelAggregateSuccess(result) {
                    if (result.split("|")[0].toString() == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgAggregate.ClientID %>"), $find("<%= rlbAggregate.ClientID %>"));
                        BindAggregateGrid();
                    }
                    else {
                        alert(result.split("|")[0].toString());
                    }
                }

                function InsUpDelAggregateFailure(result) {
                    alert(result.get_message());
                }

                function ibAggregateCancelChanges_OnClientClick(sender) {
                    var rgAggregate = $find("<%= rgAggregate.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgAggregate.get_batchEditingManager().hasChanges(rgAggregate.get_masterTableView())) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    ClearBatchEditingChanges($find("<%= rgAggregate.ClientID %>"), $find("<%= rlbAggregate.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgAggregate.ClientID %>"));
                    BindAggregateGrid();
                    return false;
                }

                function lnkAggregateClearFilter_OnClientClick(sender) {
                    var rgAggregate = $find("<%= rgAggregate.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgAggregate.get_batchEditingManager().hasChanges(rgAggregate.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    ClearAggregateFilter();
                    return false;
                }

                function ClearAggregateFilter() {
                    var rgAggregate = $find("<%= rgAggregate.ClientID%>");
                    var filterAggRow = $telerik.$(rgAggregate.get_element()).find(".rgFilterRow");
                    rgAggregate.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterAggRow[0], "minimum_attachment_point_pct").value = "";
                    $telerik.findElement(filterAggRow[0], "rep_loc_code").value = "";
                    $telerik.findElement(filterAggRow[0], "description").value = "";
                    $telerik.findElement(filterAggRow[0], "maximum_benefit").value = "";
                    $telerik.findElement(filterAggRow[0], "reporting_threshold_percent").value = "";
                    $telerik.findControl(document, "rcbAggAccomodation").set_text("All");
                    $telerik.findControl(document, "rcbTerminalLiability").set_text("All");

                    BindAggregateGrid();
                }

                function lnkAggregateShowFilter_OnClientClick(sender) {
                    var rgAggregate = $find("<%= rgAggregate.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgAggregate.get_batchEditingManager().hasChanges(rgAggregate.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgAggregate.get_masterTableView().get_dataItems().length > 0) {
                        if (rgAggregate.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgAggregate.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgAggregate.ClientID%>").get_element(), "lnkAggregateClearFilter").style.display = "";
                        rgRadGrid_OnGridCreated($find("<%= rgAggregate.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgAggregate.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgAggregate.ClientID%>").get_element(), "lnkAggregateClearFilter").style.display = "none";
                        ClearAggregateFilter();
                    }
                    return false;
                }

                function imgAggregateRefresh_OnClientClick(sender) {
                    var rgAggregate = $find("<%= rgAggregate.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgAggregate.get_batchEditingManager().hasChanges(rgAggregate.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgAggregate.get_masterTableView().get_dataItems().length > 0) {
                        if (rgAggregate.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    BindAggregateGrid();
                    return false;
                }

                function rcbRepLocation_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGroupId.ClientID %>").value;
                }

                function rcbRepLocation_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "" && sender.get_text() == "") {
                        $find(sender.get_id().replace("rep_loc_code_rcbRepLocation", "rep_loc_id_rtbRepLocID")).set_value("");
                        document.getElementById(sender.get_element().id.replace("rep_loc_code_rcbRepLocation", "description_lblAggRepDescription")).innerHTML = "";
                    }
                    else {
                        if (sender.get_value() != "") {
                            if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                                $find(sender.get_id().replace("rep_loc_code_rcbRepLocation", "rep_loc_id_rtbRepLocID")).set_value(sender.get_value());
                                document.getElementById(sender.get_element().id.replace("rep_loc_code_rcbRepLocation", "description_lblAggRepDescription")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("description");

                                var RagID = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                                var RcvID = "";
                                if ($find("<%= rgAggregate.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() == 0) {
                                    if ($find("<%= rgAggregate.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rcv_id") != null) {
                                        RcvID = $find("<%= rgAggregate.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rcv_id");
                                    }
                                }
                                ProcessFlag = "Y";
                                PageMethods.ValInsUniqueKey(RagID, sender.get_value(), RcvID, function GetUniqueKeySuccess(retval) {
                                    if (retval > 0) {
                                        sender.focus;
                                        ProcessFlag = "N";
                                        alert("Row exists already with same Rep_Loc_ID Id,Rag Id");
                                        sender.get_items().clear();
                                        sender.clearSelection();
                                        document.getElementById(sender.get_element().id.replace("rep_loc_code_rcbRepLocation", "description_lblAggRepDescription")).innerHTML = "";
                                        return false;
                                    }
                                    else {
                                        sender.get_items().clear();
                                        ProcessFlag = "N";
                                    }
                                },
                                function GetUniqueKeyFailure(result) {
                                    alert(result.get_message());
                                    return false;
                                });
                            }
                        }
                    }
                }

                // ---- Aggregate Tab End ---- //

                // ---- Attachment Points Tab Start ---- //

                function BindEmptyAttachPointsGrid() {
                    var rgAttachmentPoints = $find("<%= rgAttachmentPoints.ClientID %>").get_masterTableView();
                    rgAttachmentPoints.clearSelectedItems();
                    rgAttachmentPoints.set_virtualItemCount(0);
                    rgAttachmentPoints.set_dataSource(new Array());
                    rgAttachmentPoints.dataBind();
                    rgRadGrid_OnGridCreated($find("<%= rgAttachmentPoints.ClientID %>"), '');
                }

                function BindAttachPointsGrid() {
                    if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                        $find("<%= ralpReinsuranceAgreement.ClientID %>").show("<%= tblReinsuranceAgreement.ClientID %>");
                        var rgAttachmentPoints = $find("<%= rgAttachmentPoints.ClientID %>");
                        rgAttachmentPoints.get_masterTableView().clearSelectedItems();
                        DeleteNegativeIndexItem(rgAttachmentPoints);
                        var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                        var filterExpressions = rgAttachmentPoints.get_masterTableView().get_filterExpressions();

                        PageMethods.GetAttachmentPoints(rgAttachmentPoints.get_masterTableView().get_currentPageIndex(), rgAttachmentPoints.get_masterTableView().get_pageSize(), document.getElementById("<%= hfGroupId.ClientID %>").value, rag_id, rgAttachmentPoints.get_masterTableView().get_sortExpressions().toString(), filterExpressions.toList(), GetBindAttachPointSuccess, GetBindAttachPointFailure);
                    }
                }

                function GetBindAttachPointSuccess(result) {
                    var rgAttachmentPoints = $find("<%= rgAttachmentPoints.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            document.getElementById("<%= hfRowCount.ClientID %>").value = result[0].RowCount;
                            rgAttachmentPoints.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgAttachmentPoints.get_masterTableView().set_dataSource(result);
                            rgAttachmentPoints.get_masterTableView().dataBind();
                            rgRadGrid_OnGridCreated(rgAttachmentPoints, '');
                            rgAttachmentPoints.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyAttachPointsGrid();
                    }
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                }

                function GetBindAttachPointFailure(result) {
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                    alert(result.get_message());
                }

                function rgAttachmentPoints_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        var rgAttachmentPoints = $find("<%= rgAttachmentPoints.ClientID %>");
                        var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select Group");
                            args.set_cancel(true);
                        }
                        else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                            alert("Please add records in Reinsurance Agreement");
                            args.set_cancel(true);
                        }
                        else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else if (rgAttachmentPoints.get_batchEditingManager().hasChanges(rgAttachmentPoints.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else {
                            BindAttachPointsGrid();
                        }
                    }
                }

                function rgAttachmentPoints_OnBatchEditOpening(sender, args) {
                    var NewRecLength = $find("<%= rgAttachmentPoints.ClientID %>").get_masterTableView().get_dataItems().length;
                    var TotRec = NewRecLength - document.getElementById("<%= hfRowCount.ClientID %>").value;
                    if (args.get_row().id.split("__")[1] >= 0) {
                        if (args.get_columnUniqueName() == "rep_loc_code") {
                            $find("<%= rgAttachmentPoints.ClientID %>").clearSelectedItems();
                            $find("<%= rgAttachmentPoints.ClientID %>").get_masterTableView().get_dataItems()[parseInt(args.get_row().control.get_itemIndexHierarchical()) + parseInt(TotRec)].set_selected(true);
                        }
                    }
                    if (window.event != null) {
                        if (window.event.which != undefined) {
                            if (window.event.which == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        } else {
                            if (window.event.button == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        }
                    }

                    if (args.get_columnUniqueName() == "amount") {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems()[0].length > 0) {
                            if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                        }
                    }
                }

                function rgAttachmentPoints_OnBatchEditOpened(sender, args) {
                    if (args.get_columnUniqueName() == "rep_loc_code") {
                        var lblLocation = $telerik.findElement(args.get_cell(), "lblLocation");
                        if (lblLocation.innerHTML == "") {
                            lblLocation.innerHTML = repLocation;
                        }
                        repLocation = "";
                    }
                    if (args.get_columnUniqueName() == "pln_typ_code") {
                        var lblPlanType = $telerik.findElement(args.get_cell(), "lblPlanType");
                        if (lblPlanType.innerHTML == "") {
                            lblPlanType.innerHTML = plnType;
                        }
                        plnType = "";
                    }
                    if (args.get_columnUniqueName() == "pln_num") {
                        var lblPlanNum = $telerik.findElement(args.get_cell(), "lblPlanNum");
                        if (lblPlanNum.innerHTML == "") {
                            lblPlanNum.innerHTML = plnNum;
                        }
                        plnNum = "";
                    }
                    if (args.get_columnUniqueName() == "cvg_typ_code") {
                        var lblCov = $telerik.findElement(args.get_cell(), "lblCov");
                        if (lblCov.innerHTML == "") {
                            lblCov.innerHTML = cov;
                        }
                        cov = "";
                    }
                    if (args.get_columnUniqueName() == "rep_loc_desc") {
                        var lblRepLocDesc = $telerik.findElement(args.get_cell(), "lblRepLocDesc");
                        if (lblRepLocDesc.innerHTML == "") {
                            lblRepLocDesc.innerHTML = repLocDescrition;
                        }
                        repLocDescrition = "";
                    }
                    if (args.get_columnUniqueName() == "plan_desc") {
                        var lblPlanDesc = $telerik.findElement(args.get_cell(), "lblPlanDesc");
                        if (lblPlanDesc.innerHTML == "") {
                            lblPlanDesc.innerHTML = planDescription;
                        }
                        planDescription = "";
                    }
                    if (args.get_columnUniqueName() == "effective_date") {
                        var lblPlanEff = $telerik.findElement(args.get_cell(), "lblPlanEff");
                        if (lblPlanEff.innerHTML == "") {
                            lblPlanEff.innerHTML = new Date(planEff).format("MM-dd-yyyy");
                        }
                        planEff = "";
                    }
                    if (args.get_columnUniqueName() == "termination_date") {
                        var lblPlanTerm = $telerik.findElement(args.get_cell(), "lblPlanTerm");
                        if (lblPlanTerm.innerHTML == "") {
                            lblPlanTerm.innerHTML = new Date(planTerm).format("MM-dd-yyyy");
                        }
                        planTerm = "";
                    }
                    if (args.get_columnUniqueName() == "cvg_typ_desc") {
                        var lblCovDesc = $telerik.findElement(args.get_cell(), "lblCovDesc");
                        if (lblCovDesc.innerHTML == "") {
                            lblCovDesc.innerHTML = covDescription;
                        }
                        covDescription = "";
                    }
                    if (args.get_columnUniqueName() == "rep_loc_id") {
                        var lblRepLocID = $telerik.findElement(args.get_cell(), "lblRepLocID");
                        if (lblRepLocID.innerHTML == "") {
                            lblRepLocID.innerHTML = repLocID;
                        }
                        repLocID = "";
                    }
                    if (args.get_columnUniqueName() == "pln_cvg_id") {
                        var lblPlnCvgID = $telerik.findElement(args.get_cell(), "lblPlnCvgID");
                        if (lblPlnCvgID.innerHTML == "") {
                            lblPlnCvgID.innerHTML = plnCvgID;
                        }
                        plnCvgID = "";
                    }
                    if (args.get_row().id.split("__")[1] <= -1) {
                        if (args.get_columnUniqueName() == "amount") {
                            var rntbAttachPoint = $telerik.findControl(args.get_cell(), "rntbAttachPoint");
                            if (rntbAttachPoint.get_value() == "") {
                                rntbAttachPoint.set_value("0.00");
                            }
                        }
                    }
                    if (args.get_columnUniqueName() == "pln_cvg_id") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgAttachmentPoints_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "pln_cvg_id") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgAttachmentPoints_OnRowDataBound(sender, args) {
                    if (args.get_item().findElement("DeleteAttachPoints") != null) {
                        args.get_item().findElement("DeleteAttachPoints").setAttribute("rap_id", args.get_dataItem()["rap_id"]);
                        args.get_item().findElement("DeleteAttachPoints").setAttribute("rep_loc_code", args.get_dataItem()["rep_loc_code"]);
                        args.get_item().findElement("DeleteAttachPoints").setAttribute("onclick", "javascript:return DeleteAttachPointsRecord(this);");
                    }
                }

                function rgAttachmentPoints_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "amount") {
                            var dataItem = args.get_row().control;
                            var rap_id = dataItem.getDataKeyValue("rap_id");
                            var OldAmount = dataItem.getDataKeyValue("amount");
                            var NewAmount = args.get_editorValue().toUpperCase();

                            var rlbAttachPoints = $find("<%= rlbAttachPoints.ClientID  %>");
                            var matchItem = rlbAttachPoints.findItemByValue(rap_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(NewAmount)
                                item.set_value(rap_id);
                                rlbAttachPoints.trackChanges();
                                rlbAttachPoints.get_items().add(item);
                                rlbAttachPoints.commitChanges();
                            }
                            else {
                                if (NewAmount != OldAmount) {
                                    matchItem.set_text(NewAmount)
                                }
                                else {
                                    rlbAttachPoints.trackChanges();
                                    rlbAttachPoints.get_items().remove(matchItem);
                                    rlbAttachPoints.commitChanges();
                                }
                            }
                        }
                    }
                }

                function FormAttachPointXML() {
                    AttachPointXML = "";
                    //Update Items
                    var rlbAttachPoints = $find("<%= rlbAttachPoints.ClientID %>");
                    var listBoxItemCnt = rlbAttachPoints.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCnt; listItemIndex++) {
                        var item = rlbAttachPoints.getItem(listItemIndex);
                        AppendAttachPoints(item.get_value(), item.get_text().split("|")[0].replace(",", '').replace(",", '').replace(",", ''), '', '', 'UPDATE');
                    }
                    //Insert Items
                    var masterTableView = $find("<%= rgAttachmentPoints.ClientID %>").get_masterTableView();
                    var rgAttachmentPoints = $find("<%= rgAttachmentPoints.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var amount, rep_loc_id, pln_cvg_id;
                            var amount_cell, rep_loc_id_cell, pln_cvg_id_cell;
                            amount_cell = dataItem.get_cell("amount");
                            amount = rgAttachmentPoints.get_batchEditingManager().getCellValue(amount_cell).replace(",", '').replace(",", '').replace(",", '');
                            rep_loc_id_cell = dataItem.get_cell("rep_loc_id");
                            rep_loc_id = rgAttachmentPoints.get_batchEditingManager().getCellValue(rep_loc_id_cell);
                            pln_cvg_id_cell = dataItem.get_cell("pln_cvg_id");
                            pln_cvg_id = rgAttachmentPoints.get_batchEditingManager().getCellValue(pln_cvg_id_cell);

                            AppendAttachPoints("", amount, rep_loc_id, pln_cvg_id, 'INSERT');
                        }
                        else
                            break;
                    }
                }

                function AppendAttachPoints(rap_id, amount, rep_loc_id, pln_cvg_id, mode) {
                    AttachPointXML = AttachPointXML + "<REINS_ATTACH_PNT><RAP_ID>" + rap_id + "</RAP_ID>";
                    AttachPointXML = AttachPointXML + "<AMOUNT>" + amount + "</AMOUNT>";
                    AttachPointXML = AttachPointXML + "<REP_LOC_ID>" + rep_loc_id + "</REP_LOC_ID>";
                    AttachPointXML = AttachPointXML + "<PLN_CVG_ID>" + pln_cvg_id + "</PLN_CVG_ID>";
                    AttachPointXML = AttachPointXML + "<ATT_MODE>" + mode + "</ATT_MODE></REINS_ATTACH_PNT>";
                }

                function DeleteAttachPointsRecord(sender) {
                    var rap_id = sender.getAttribute("rap_id");
                    var rep_loc_code = sender.getAttribute("rep_loc_code");
                    var rgAttachmentPoints = $find("<%= rgAttachmentPoints.ClientID %>");
                    if (confirm("Are you sure you want to delete the Attachment Point - " + rep_loc_code + "?")) {
                        if (rgAttachmentPoints.get_batchEditingManager().hasChanges(rgAttachmentPoints.get_masterTableView()) == false) {
                            AttachPointXML = "";
                            AppendAttachPoints(rap_id, '', '', '', 'DELETE');
                            PageMethods.InsUpdDelAttachPoints("", "<REINS_ATTACHMT_POINTS>" + AttachPointXML + "</REINS_ATTACHMT_POINTS>", InsUpDelAttchPntSuccess, InsUpDelAttchPntFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function AddAttachPoint_Click() {
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    var lnkAttachShowHideFilter = $telerik.findElement($find("<%= rgAttachmentPoints.ClientID %>").get_element(), "lnkAttachShowHideFilter");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (lnkAttachShowHideFilter.innerHTML == "Hide Filter") {
                        alert("Please Hide Filter");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if ($find("<%= rgAttachmentPoints.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAttachmentPoints.ClientID %>").get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    $find("<%= rwAttachmentPoints.ClientID %>").show();
                    rgRWAttachPoints_OnGridCreated($find("<%= rgRWAttachPoints.ClientID %>"), '');
                    $find("<%= rwAttachmentPoints.ClientID %>").set_height(document.getElementById("<%= tblCTRWAttachmentPoints.ClientID %>").clientHeight + 100);
                    BindRWAttachPointsGrid();
                    $find("<%= rgRWAttachPoints.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgRWAttachPoints.ClientID %>").get_element(), "lnkRwAttchClearFilter").style.display = "none";
                    return false;
                }

                function ibAttchPointSaveChanges_OnClientClick(sender, args) {
                    var rgAttachmentPoints = $find("<%= rgAttachmentPoints.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (!rgAttachmentPoints.get_batchEditingManager().hasChanges(rgAttachmentPoints.get_masterTableView())) {
                        alert("No Changes to save");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        var rcv_type = "AGG";
                        var ragType = rgReinsAgreement.get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_type_value");
                        if (rgAttachmentPoints.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            if (rcv_type != ragType) {
                                alert("Error : The Reinsurance agreement type does not match the data being entered.");
                                return false;
                            }
                        }
                        if (rgAttachmentPoints.get_batchEditingManager().hasChanges(rgAttachmentPoints.get_masterTableView()) == true) {
                            FormAttachPointXML();
                            var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                            PageMethods.InsUpdDelAttachPoints(rag_id, "<REINS_ATTACHMT_POINTS>" + AttachPointXML + "</REINS_ATTACHMT_POINTS>", InsUpDelAttchPntSuccess, InsUpDelAttchPntFailure);
                        }
                    }
                    return false;
                }

                function InsUpDelAttchPntSuccess(result) {
                    if (result.split("|")[0].toString() == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgAttachmentPoints.ClientID %>"), $find("<%= rlbAttachPoints.ClientID %>"));
                        BindAttachPointsGrid();
                    }
                    else {
                        alert(result.split("|")[0].toString());
                    }
                }

                function InsUpDelAttchPntFailure(result) {
                    alert(result.get_message());
                }

                function ibAttchPointCancelChanges_OnClientClick(sender, args) {
                    var rgAttachmentPoints = $find("<%= rgAttachmentPoints.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgAttachmentPoints.get_batchEditingManager().hasChanges(rgAttachmentPoints.get_masterTableView())) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    ClearBatchEditingChanges($find("<%= rgAttachmentPoints.ClientID %>"), $find("<%= rlbAttachPoints.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgAttachmentPoints.ClientID %>"));
                    BindAttachPointsGrid();
                    return false;
                }

                function lnkAttchPointClearFilter_OnClientClick(sender) {
                    var rgAttachmentPoints = $find("<%= rgAttachmentPoints.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgAttachmentPoints.get_batchEditingManager().hasChanges(rgAttachmentPoints.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    ClearAttachPointFilter();
                    return false;
                }

                function ClearAttachPointFilter() {
                    var rgAttachmentPoints = $find("<%= rgAttachmentPoints.ClientID%>");
                    var filterAttachRow = $telerik.$(rgAttachmentPoints.get_element()).find(".rgFilterRow");
                    rgAttachmentPoints.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterAttachRow[0], "rep_loc_code").value = "";
                    $telerik.findElement(filterAttachRow[0], "pln_typ_code").value = "";
                    $telerik.findElement(filterAttachRow[0], "pln_num").value = "";
                    $telerik.findElement(filterAttachRow[0], "cvg_typ_code").value = "";
                    $telerik.findElement(filterAttachRow[0], "amount").value = "";
                    $telerik.findElement(filterAttachRow[0], "rep_loc_desc").value = "";
                    $telerik.findElement(filterAttachRow[0], "plan_desc").value = "";
                    $telerik.findControl(filterAttachRow[0], "rdpfilPlanEffDate").clear();
                    $telerik.findControl(filterAttachRow[0], "rdpfilPlanTermDate").clear();
                    $telerik.findElement(filterAttachRow[0], "cvg_typ_desc").value = "";

                    BindAttachPointsGrid();
                }

                function lnkAttchPointShowFilter_OnClientClick(sender) {
                    var rgAttachmentPoints = $find("<%= rgAttachmentPoints.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgAttachmentPoints.get_batchEditingManager().hasChanges(rgAttachmentPoints.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgAttachmentPoints.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgAttachmentPoints.ClientID%>").get_element(), "lnkAttachClearFilter").style.display = "";
                        rgRadGrid_OnGridCreated($find("<%= rgAttachmentPoints.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgAttachmentPoints.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgAttachmentPoints.ClientID%>").get_element(), "lnkAttachClearFilter").style.display = "none";
                        ClearAttachPointFilter();
                    }
                    return false;
                }

                function imgAttchPointRefresh_OnClientClick(sender) {
                    var rgAttachmentPoints = $find("<%= rgAttachmentPoints.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgAttachmentPoints.get_batchEditingManager().hasChanges(rgAttachmentPoints.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    BindAttachPointsGrid();
                    return false;
                }

                // ---- Attachment Points Tab End ---- //

                // ---- Reporting Periods Tab Start ---- //

                function BindEmptyRepPeriodsGrid() {
                    var rgRepPeriods = $find("<%= rgRepPeriods.ClientID %>").get_masterTableView();
                    rgRepPeriods.clearSelectedItems();
                    rgRepPeriods.set_virtualItemCount(0);
                    rgRepPeriods.set_dataSource(new Array());
                    rgRepPeriods.dataBind();
                    rgRadGrid_OnGridCreated($find("<%= rgRepPeriods.ClientID %>"), '');
                }

                function BindRepPeriodsGrid() {
                    if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                        $find("<%= ralpReinsuranceAgreement.ClientID %>").show("<%= tblReinsuranceAgreement.ClientID %>");
                        var rgRepPeriods = $find("<%= rgRepPeriods.ClientID %>");
                        rgRepPeriods.get_masterTableView().clearSelectedItems();
                        DeleteNegativeIndexItem(rgRepPeriods);
                        var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                        var filterExpressions = rgRepPeriods.get_masterTableView().get_filterExpressions();

                        PageMethods.GetReportingPeriods(rag_id, rgRepPeriods.get_masterTableView().get_sortExpressions().toString(), filterExpressions.toList(), GetBindRepPeriodsSuccess, GetBindRepPeriodsFailure);
                    }
                }

                function GetBindRepPeriodsSuccess(result) {
                    var rgRepPeriods = $find("<%= rgRepPeriods.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            document.getElementById("<%= hfRowCount.ClientID %>").value = result[0].RowCount;
                            rgRepPeriods.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgRepPeriods.get_masterTableView().set_dataSource(result);
                            rgRepPeriods.get_masterTableView().dataBind();
                            rgRadGrid_OnGridCreated(rgRepPeriods, '');
                            rgRepPeriods.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyRepPeriodsGrid();
                    }
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                }

                function GetBindRepPeriodsFailure(result) {
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                    alert(result.get_message());
                }

                function rgRepPeriods_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        var rgRepPeriods = $find("<%= rgRepPeriods.ClientID %>");
                        var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select Group");
                            return false;
                        }
                        else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                            alert("Please add records in Reinsurance Agreement");
                            return false;
                        }
                        else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgRepPeriods.get_batchEditingManager().hasChanges(rgRepPeriods.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgRepPeriods.get_masterTableView().get_dataItems().length > 0) {
                            if (rgRepPeriods.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        BindRepPeriodsGrid();
                        return false;
                    }
                }

                function rgRepPeriods_OnBatchEditOpening(sender, args) {
                    var NewRecLength = $find("<%= rgRepPeriods.ClientID %>").get_masterTableView().get_dataItems().length;
                    var TotRec = NewRecLength - document.getElementById("<%= hfRowCount.ClientID %>").value;
                    if (args.get_row().id.split("__")[1] >= 0) {
                        if (args.get_columnUniqueName() == "display_order") {
                            $find("<%= rgRepPeriods.ClientID %>").clearSelectedItems();
                            $find("<%= rgRepPeriods.ClientID %>").get_masterTableView().get_dataItems()[parseInt(args.get_row().control.get_itemIndexHierarchical()) + parseInt(TotRec)].set_selected(true);
                        }
                    }
                    if (window.event != null) {
                        if (window.event.which != undefined) {
                            if (window.event.which == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        } else {
                            if (window.event.button == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        }
                    }

                    if ($find("<%= rgReinsAgreement.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView()) == true) {
                        if (args.get_columnUniqueName() == "display_order") {
                            alert("Please save or cancel the changes");
                        }
                        args.set_cancel(true);
                    }

                    else if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            if (args.get_columnUniqueName() == "display_order") {
                                alert("Please save or cancel the changes");
                            }
                            args.set_cancel(true);
                        }
                    }
                }

                function rgRepPeriods_OnBatchEditOpened(sender, args) {
                    if (args.get_columnUniqueName() == "description") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgRepPeriods_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "description") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgRepPeriods_OnRowDataBound(sender, args) {
                    if (args.get_item().findElement("DeleteRepPeriods") != null) {
                        args.get_item().findElement("DeleteRepPeriods").setAttribute("rrp_id", args.get_dataItem()["rrp_id"]);
                        args.get_item().findElement("DeleteRepPeriods").setAttribute("display_order", args.get_dataItem()["display_order"]);
                        args.get_item().findElement("DeleteRepPeriods").setAttribute("onclick", "javascript:return DeleteRepPeriodsRecord(this);");
                    }
                }

                function rgRepPeriods_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "display_order" || args.get_columnUniqueName() == "start_date" || args.get_columnUniqueName() == "end_date" || args.get_columnUniqueName() == "description") {
                            var dataItem = args.get_row().control;
                            var rrp_id = dataItem.getDataKeyValue("rrp_id");
                            var OldDispOrder = dataItem.getDataKeyValue("display_order");
                            var OldStartDate = "";
                            var OldEndDate = "";
                            var OldDescription = dataItem.getDataKeyValue("description");

                            if (dataItem.getDataKeyValue("start_date") != null)
                                OldStartDate = new Date(dataItem.getDataKeyValue("start_date")).format("MM-dd-yyyy");

                            if (dataItem.getDataKeyValue("end_date") != null)
                                OldEndDate = new Date(dataItem.getDataKeyValue("end_date")).format("MM-dd-yyyy");

                            if (args.get_columnUniqueName() == "display_order") {
                                var NewDispOrder = args.get_editorValue().toUpperCase();
                                var NewStartDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "start_date"));
                                var NewEndDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "end_date"));
                                var NewDescription = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "description"));
                            }

                            if (args.get_columnUniqueName() == "start_date") {
                                var NewDispOrder = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "display_order"));
                                var NewStartDate = args.get_editorValue().toUpperCase();
                                var NewEndDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "end_date"));
                                var NewDescription = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "description"));
                            }

                            if (args.get_columnUniqueName() == "end_date") {
                                var NewDispOrder = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "display_order"));
                                var NewStartDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "start_date"));
                                var NewEndDate = args.get_editorValue().toUpperCase();
                                var NewDescription = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "description"));
                            }

                            if (args.get_columnUniqueName() == "description") {
                                var NewDispOrder = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "display_order"));
                                var NewStartDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "start_date"));
                                var NewEndDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "end_date"));
                                var NewDescription = args.get_editorValue();
                            }

                            var rlbRepPeriods = $find("<%= rlbRepPeriods.ClientID %>");
                            var matchItem = rlbRepPeriods.findItemByValue(rrp_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(NewDispOrder + "|" + NewStartDate + "|" + NewEndDate + "|" + NewDescription);
                                item.set_value(rrp_id);
                                rlbRepPeriods.trackChanges();
                                rlbRepPeriods.get_items().add(item);
                                rlbRepPeriods.commitChanges();
                            }
                            else {
                                if (NewDispOrder != OldDispOrder || NewStartDate != OldDispOrder || NewEndDate != OldEndDate || NewDescription != OldDescription) {
                                    matchItem.set_text(NewDispOrder + "|" + NewStartDate + "|" + NewEndDate + "|" + NewDescription);
                                }
                                else {
                                    rlbRepPeriods.trackChanges();
                                    rlbRepPeriods.get_items().remove(matchItem);
                                    rlbRepPeriods.commitChanges();
                                }
                            }
                        }
                    }
                }

                function FormRepPeriodsXML() {
                    RepPeriodsXML = "";
                    var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                    //Update Items
                    var rlbRepPeriods = $find("<%= rlbRepPeriods.ClientID %>");
                    var listBoxItemCnt = rlbRepPeriods.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCnt; listItemIndex++) {
                        var item = rlbRepPeriods.getItem(listItemIndex);
                        AppendRepPeriodsXML(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[2], item.get_text().split("|")[3], 'UPDATE');
                    }
                    //Insert Items
                    var masterTableView = $find("<%= rgRepPeriods.ClientID %>").get_masterTableView();
                    var rgRepPeriods = $find("<%= rgRepPeriods.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var display_order, start_date, end_date, description;
                            var display_order_cell, start_date_cell, end_date_cell, description_cell;
                            display_order_cell = dataItem.get_cell("display_order");
                            display_order = rgRepPeriods.get_batchEditingManager().getCellValue(display_order_cell);
                            start_date_cell = dataItem.get_cell("start_date");
                            start_date = rgRepPeriods.get_batchEditingManager().getCellValue(start_date_cell);
                            end_date_cell = dataItem.get_cell("end_date");
                            end_date = rgRepPeriods.get_batchEditingManager().getCellValue(end_date_cell);
                            description_cell = dataItem.get_cell("description");
                            description = rgRepPeriods.get_batchEditingManager().getCellValue(description_cell).replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });

                            AppendRepPeriodsXML("", display_order, start_date, end_date, description, 'INSERT');
                        }
                        else
                            break;
                    }
                }

                function AppendRepPeriodsXML(rrp_id, display_order, start_date, end_date, description, mode) {
                    if (start_date != "")
                        start_date = new Date(start_date).format("dd-MMM-yyyy");
                    if (end_date != "")
                        end_date = new Date(end_date).format("dd-MMM-yyyy");
                    RepPeriodsXML = RepPeriodsXML + "<REINS_REP_PERIOD><RRP_ID>" + rrp_id + "</RRP_ID>";
                    RepPeriodsXML = RepPeriodsXML + "<DISPLAY_ORDER>" + display_order + "</DISPLAY_ORDER>";
                    RepPeriodsXML = RepPeriodsXML + "<START_DATE>" + start_date + "</START_DATE>";
                    RepPeriodsXML = RepPeriodsXML + "<END_DATE>" + end_date + "</END_DATE>";
                    RepPeriodsXML = RepPeriodsXML + "<DESCRIPTION>" + description + "</DESCRIPTION>";
                    RepPeriodsXML = RepPeriodsXML + "<OPMODE>" + mode + "</OPMODE></REINS_REP_PERIOD>";
                }

                function DeleteRepPeriodsRecord(sender) {
                    var rrp_id = sender.getAttribute("rrp_id");
                    var display_order = sender.getAttribute("display_order");
                    var rgRepPeriods = $find("<%= rgRepPeriods.ClientID %>");
                    if (confirm("Are you sure you want to delete the Reporting Period - " + display_order + "?")) {
                        if (rgRepPeriods.get_batchEditingManager().hasChanges(rgRepPeriods.get_masterTableView()) == false) {
                            RepPeriodsXML = "";
                            AppendRepPeriodsXML(rrp_id, '', '', '', '', 'DELETE');
                            PageMethods.InsUpdDelRepPeriods("", "<REINS_AGREE_REP_PERIOD>" + RepPeriodsXML + "</REINS_AGREE_REP_PERIOD>", InsUpdDelRepPeriodsSuccess, InsUpdDelRepPeriodsFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function AddRepPeriodRecord_Click() {
                    var rgRepPeriods = $find("<%= rgRepPeriods.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else {
                            rgRepPeriods.get_batchEditingManager().addNewRecord(rgRepPeriods.get_masterTableView());
                            return false;
                        }
                    }
                }

                function ibRepPeriodSaveChanges_OnClientClick(sender) {
                    var rgRepPeriods = $find("<%= rgRepPeriods.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (!rgRepPeriods.get_batchEditingManager().hasChanges(rgRepPeriods.get_masterTableView())) {
                        alert("No Changes to save");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        var rcv_type = "AGG";
                        var ragType = rgReinsAgreement.get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_type_value");
                        if (rgRepPeriods.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            if (rcv_type != ragType) {
                                alert("Error : The Reinsurance agreement type does not match the data being entered.");
                                return false;
                            }
                        }
                        if (rgRepPeriods.get_batchEditingManager().hasChanges(rgRepPeriods.get_masterTableView()) == true) {
                            FormRepPeriodsXML();
                            var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                            PageMethods.InsUpdDelRepPeriods(rag_id, "<REINS_AGREE_REP_PERIOD>" + RepPeriodsXML + "</REINS_AGREE_REP_PERIOD>", InsUpdDelRepPeriodsSuccess, InsUpdDelRepPeriodsFailure);
                        }
                        return false;
                    }
                }

                function InsUpdDelRepPeriodsSuccess(result) {
                    if (result.split("|")[0].toString() == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgRepPeriods.ClientID %>"), $find("<%= rlbRepPeriods.ClientID %>"));
                        BindRepPeriodsGrid();
                    }
                    else {
                        alert(result.split("|")[0].toString());
                    }
                }

                function InsUpdDelRepPeriodsFailure(result) {
                    alert(result.get_message());
                }

                function ibRepPeriodCancelChanges_OnClientClick(sender) {
                    var rgRepPeriods = $find("<%= rgRepPeriods.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgRepPeriods.get_batchEditingManager().hasChanges(rgRepPeriods.get_masterTableView())) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    ClearBatchEditingChanges($find("<%= rgRepPeriods.ClientID %>"), $find("<%= rlbRepPeriods.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgRepPeriods.ClientID %>"));
                    BindRepPeriodsGrid();
                    return false;
                }

                function lnkRepPeriodClearFilter_OnClientClick(sender) {
                    var rgRepPeriods = $find("<%= rgRepPeriods.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgRepPeriods.get_batchEditingManager().hasChanges(rgRepPeriods.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    ClearRepPeriodsFilter();
                    return false;
                }

                function ClearRepPeriodsFilter() {
                    var rgRepPeriods = $find("<%= rgRepPeriods.ClientID%>");
                    var filterRepRow = $telerik.$(rgRepPeriods.get_element()).find(".rgFilterRow");
                    rgRepPeriods.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRepRow[0], "display_order").value = "";
                    $telerik.findControl(filterRepRow[0], "rdpfilStartDate").clear();
                    $telerik.findControl(filterRepRow[0], "rdpfilEndDate").clear();
                    $telerik.findElement(filterRepRow[0], "description").value = "";

                    BindRepPeriodsGrid();
                }

                function lnkRepPeriodShowFilter_OnClientClick(sender) {
                    var rgRepPeriods = $find("<%= rgRepPeriods.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgRepPeriods.get_batchEditingManager().hasChanges(rgRepPeriods.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgRepPeriods.get_masterTableView().get_dataItems().length > 0) {
                        if (rgRepPeriods.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgRepPeriods.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgRepPeriods.ClientID%>").get_element(), "lnkRPeriodsClearFilter").style.display = "";
                        rgRadGrid_OnGridCreated($find("<%= rgRepPeriods.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgRepPeriods.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgRepPeriods.ClientID%>").get_element(), "lnkRPeriodsClearFilter").style.display = "none";
                        ClearRepPeriodsFilter();
                    }
                    return false;
                }

                function imgRepPeriodRefresh_OnClientClick(sender) {
                    var rgRepPeriods = $find("<%= rgRepPeriods.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgRepPeriods.get_batchEditingManager().hasChanges(rgRepPeriods.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgRepPeriods.get_masterTableView().get_dataItems().length > 0) {
                        if (rgRepPeriods.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    BindRepPeriodsGrid();
                    return false;
                }

                // ---- Reporting Periods Tab End ---- //

                // ---- Specific Tab Start ---- //

                function BindEmptySpecificGrid() {
                    var rgSpecific = $find("<%= rgSpecific.ClientID %>").get_masterTableView();
                    rgSpecific.clearSelectedItems();
                    rgSpecific.set_virtualItemCount(0);
                    rgSpecific.set_dataSource(new Array());
                    rgSpecific.dataBind();
                    rgRadGrid_OnGridCreated($find("<%= rgSpecific.ClientID %>"), '');
                }

                function BindSpecificGrid() {
                    if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                        $find("<%= ralpReinsuranceAgreement.ClientID %>").show("<%= tblReinsuranceAgreement.ClientID %>");
                        var rgSpecific = $find("<%= rgSpecific.ClientID %>");
                        rgSpecific.get_masterTableView().clearSelectedItems();
                        DeleteNegativeIndexItem(rgSpecific);
                        var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                        var filterExpressions = rgSpecific.get_masterTableView().get_filterExpressions();

                        PageMethods.GetSpecific(rag_id, rgSpecific.get_masterTableView().get_sortExpressions().toString(), filterExpressions.toList(), GetBindSpecificSuccess, GetBindSpecificFailure);
                    }
                }

                function GetBindSpecificSuccess(result) {
                    var rgSpecific = $find("<%= rgSpecific.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            document.getElementById("<%= hfRowCount.ClientID %>").value = result[0].RowCount;
                            rgSpecific.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgSpecific.get_masterTableView().set_dataSource(result);
                            rgSpecific.get_masterTableView().dataBind();
                            rgRadGrid_OnGridCreated(rgSpecific, '');
                            rgSpecific.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptySpecificGrid();
                    }
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                }

                function GetBindSpecificFailure(result) {
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                    alert(result.get_message());
                }

                function rgSpecific_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        var rgSpecific = $find("<%= rgSpecific.ClientID %>");
                        var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select Group");
                            return false;
                        }
                        else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                            alert("Please add records in Reinsurance Agreement");
                            return false;
                        }
                        else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgSpecific.get_batchEditingManager().hasChanges(rgSpecific.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgSpecific.get_masterTableView().get_dataItems().length > 0) {
                            if (rgSpecific.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        BindSpecificGrid();
                        return false;
                    }
                }

                function rgSpecific_OnRowDataBound(sender, args) {
                    var lblSpecificLimit = args.get_item().findElement("lblSpecificLimit");
                    var lblSpecLocation = args.get_item().findElement("lblSpecLocation");
                    var lblSpecDescription = args.get_item().findElement("lblSpecDescription");
                    var lblPtySSN = args.get_item().findElement("lblPtySSN");
                    var lblSpecMemberID = args.get_item().findElement("lblSpecMemberID");
                    var lblSpecPtyName = args.get_item().findElement("lblSpecPtyName");
                    var lblAggSpecLimit = args.get_item().findElement("lblAggSpecLimit");

                    if (args.get_item().get_dataItem().specific_limit != null)
                        lblSpecificLimit.innerHTML = args.get_dataItem()["specific_limit"];
                    else
                        lblSpecificLimit.innerHTML = "";

                    if (args.get_item().get_dataItem().rep_loc_code != null)
                        lblSpecLocation.innerHTML = args.get_dataItem()["rep_loc_code"];
                    else
                        lblSpecLocation.innerHTML = "";

                    if (args.get_item().get_dataItem().description != null)
                        lblSpecDescription.innerHTML = args.get_dataItem()["description"];
                    else
                        lblSpecDescription.innerHTML = "";

                    if (args.get_item().get_dataItem().fid_ssn != null)
                        lblPtySSN.innerHTML = args.get_dataItem()["fid_ssn"];
                    else
                        lblPtySSN.innerHTML = "";

                    if (args.get_item().get_dataItem().member_id != null)
                        lblSpecMemberID.innerHTML = args.get_dataItem()["member_id"];
                    else
                        lblSpecMemberID.innerHTML = "";

                    if (args.get_item().get_dataItem().pty_full_name != null)
                        lblSpecPtyName.innerHTML = args.get_dataItem()["pty_full_name"];
                    else
                        lblSpecPtyName.innerHTML = "";

                    if (args.get_item().get_dataItem().aggregate_specific_limit != null)
                        lblAggSpecLimit.innerHTML = args.get_dataItem()["aggregate_specific_limit"];
                    else
                        lblAggSpecLimit.innerHTML = "";

                    if (args.get_item().findElement("DeleteSpecific") != null) {
                        args.get_item().findElement("DeleteSpecific").setAttribute("rcv_id", args.get_dataItem()["rcv_id"]);
                        args.get_item().findElement("DeleteSpecific").setAttribute("reporting_threshold_percent", args.get_dataItem()["reporting_threshold_percent"]);
                        args.get_item().findElement("DeleteSpecific").setAttribute("onclick", "javascript:return DeleteSpecificRecord(this);");
                    }
                }

                function rgSpecific_OnBatchEditOpening(sender, args) {
                    var NewRecLength = $find("<%= rgSpecific.ClientID %>").get_masterTableView().get_dataItems().length;
                    var TotRec = NewRecLength - document.getElementById("<%= hfRowCount.ClientID %>").value;
                    if (args.get_row().id.split("__")[1] >= 0) {
                        if (args.get_columnUniqueName() == "specific_limit") {
                            $find("<%= rgSpecific.ClientID %>").clearSelectedItems();
                            $find("<%= rgSpecific.ClientID %>").get_masterTableView().get_dataItems()[parseInt(args.get_row().control.get_itemIndexHierarchical()) + parseInt(TotRec)].set_selected(true);
                        }
                    }
                    if (window.event != null) {
                        if (window.event.which != undefined) {
                            if (window.event.which == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        } else {
                            if (window.event.button == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        }
                    }

                    if ($find("<%= rgReinsAgreement.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView()) == true) {
                        if (args.get_columnUniqueName() == "specific_limit") {
                            alert("Please save or cancel the changes");
                        }
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            if (args.get_columnUniqueName() == "specific_limit") {
                                alert("Please save or cancel the changes");
                            }
                            args.set_cancel(true);
                        }
                    }
                }

                function rgSpecific_OnBatchEditOpened(sender, args) {
                    if (args.get_row().id.split("__")[1] <= -1) {
                        if (args.get_columnUniqueName() == "specific_limit") {
                            var rntbLimit = $telerik.findControl(args.get_cell(), "rntbLimit");
                            if (rntbLimit.get_value() == "") {
                                rntbLimit.set_value("0.00");
                            }
                        }
                        if (args.get_columnUniqueName() == "reporting_threshold_percent") {
                            var rntbRepTherPercent = $telerik.findControl(args.get_cell(), "rntbRepTherPercent");
                            if (rntbRepTherPercent.get_value() == "") {
                                rntbRepTherPercent.set_value("50.000");
                            }
                        }
                        if (args.get_columnUniqueName() == "aggregate_specific_limit") {
                            var rntbAggSpecLimit = $telerik.findControl(args.get_cell(), "rntbAggSpecLimit");
                            if (rntbAggSpecLimit.get_value() == "") {
                                rntbAggSpecLimit.set_value("0.00");
                            }
                        }
                        if (args.get_columnUniqueName() == "maximum_benefit") {
                            var rntbMaximumBenefit = $telerik.findControl(args.get_cell(), "rntbMaximumBenefit");
                            if (rntbMaximumBenefit.get_value() == "") {
                                rntbMaximumBenefit.set_value("9999999999.99");
                            }
                        }
                    }
                    if (args.get_columnUniqueName() == "pty_id") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgSpecific_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "pty_id") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgSpecific_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "rep_loc_id" || args.get_columnUniqueName() == "pty_id" || args.get_columnUniqueName() == "specific_limit" || args.get_columnUniqueName() == "reporting_threshold_percent" || args.get_columnUniqueName() == "aggregate_specific_limit" || args.get_columnUniqueName() == "maximum_benefit") {
                            var dataItem = args.get_row().control;
                            var rcv_id = dataItem.getDataKeyValue("rcv_id");
                            var OldRepLocId = "";
                            var OldPtyId = "";
                            var OldSpecLimit = dataItem.getDataKeyValue("specific_limit");
                            var OldRepThreshldPerc = dataItem.getDataKeyValue("reporting_threshold_percent");
                            var OldAggSpecLimit = dataItem.getDataKeyValue("aggregate_specific_limit");
                            var OldMaxBenefit = dataItem.getDataKeyValue("maximum_benefit");

                            if (dataItem.getDataKeyValue("rep_loc_id") != null)
                                OldRepLocId = dataItem.getDataKeyValue("rep_loc_id");

                            if (dataItem.getDataKeyValue("pty_id") != null)
                                OldPtyId = dataItem.getDataKeyValue("pty_id");

                            if (args.get_columnUniqueName() == "rep_loc_id") {
                                var NewRepLocId = args.get_editorValue().toUpperCase();
                                var NewPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "pty_id"));
                                var NewSpecLimit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "specific_limit"));
                                var NewRepThreshldPerc = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "reporting_threshold_percent"));
                                var NewAggSpecLimit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "aggregate_specific_limit"));
                                var NewMaxBenefit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "maximum_benefit"));
                            }

                            if (args.get_columnUniqueName() == "pty_id") {
                                var NewRepLocId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "rep_loc_id"));
                                var NewPtyId = args.get_editorValue().toUpperCase();
                                var NewSpecLimit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "specific_limit"));
                                var NewRepThreshldPerc = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "reporting_threshold_percent"));
                                var NewAggSpecLimit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "aggregate_specific_limit"));
                                var NewMaxBenefit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "maximum_benefit"));
                            }

                            if (args.get_columnUniqueName() == "specific_limit") {
                                var NewRepLocId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "rep_loc_id"));
                                var NewPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "pty_id"));
                                var NewSpecLimit = args.get_editorValue().toUpperCase();
                                var NewRepThreshldPerc = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "reporting_threshold_percent"));
                                var NewAggSpecLimit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "aggregate_specific_limit"));
                                var NewMaxBenefit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "maximum_benefit"));
                            }

                            if (args.get_columnUniqueName() == "reporting_threshold_percent") {
                                var NewRepLocId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "rep_loc_id"));
                                var NewPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "pty_id"));
                                var NewSpecLimit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "specific_limit"));
                                var NewRepThreshldPerc = args.get_editorValue().toUpperCase();
                                var NewAggSpecLimit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "aggregate_specific_limit"));
                                var NewMaxBenefit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "maximum_benefit"));
                            }

                            if (args.get_columnUniqueName() == "aggregate_specific_limit") {
                                var NewRepLocId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "rep_loc_id"));
                                var NewPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "pty_id"));
                                var NewSpecLimit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "specific_limit"));
                                var NewRepThreshldPerc = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "reporting_threshold_percent"));
                                var NewAggSpecLimit = args.get_editorValue().toUpperCase();
                                var NewMaxBenefit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "maximum_benefit"));
                            }

                            if (args.get_columnUniqueName() == "maximum_benefit") {
                                var NewRepLocId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "rep_loc_id"));
                                var NewPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "pty_id"));
                                var NewSpecLimit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "specific_limit"));
                                var NewRepThreshldPerc = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "reporting_threshold_percent"));
                                var NewAggSpecLimit = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "aggregate_specific_limit"));
                                var NewMaxBenefit = args.get_editorValue().toUpperCase();
                            }

                            if (NewRepLocId == "null")
                                NewRepLocId = "";

                            if (NewPtyId == "null")
                                NewPtyId = "";

                            var rlbSpecific = $find("<%= rlbSpecific.ClientID  %>");
                            var matchItem = rlbSpecific.findItemByValue(rcv_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(NewRepLocId + "|" + NewPtyId + "|" + NewSpecLimit + "|" + NewRepThreshldPerc + "|" + NewAggSpecLimit + "|" + NewMaxBenefit)
                                item.set_value(rcv_id);
                                rlbSpecific.trackChanges();
                                rlbSpecific.get_items().add(item);
                                rlbSpecific.commitChanges();
                            }
                            else {
                                if (NewRepLocId != OldRepLocId || NewPtyId != OldPtyId || NewSpecLimit != OldSpecLimit || NewRepThreshldPerc != OldRepThreshldPerc || NewAggSpecLimit != OldAggSpecLimit || NewMaxBenefit != OldMaxBenefit) {
                                    matchItem.set_text(NewRepLocId + "|" + NewPtyId + "|" + NewSpecLimit + "|" + NewRepThreshldPerc + "|" + NewAggSpecLimit + "|" + NewMaxBenefit)
                                }
                                else {
                                    rlbSpecific.trackChanges();
                                    rlbSpecific.get_items().remove(matchItem);
                                    rlbSpecific.commitChanges();
                                }
                            }
                        }
                    }
                }

                function FormSpecificXML() {
                    SpecificXML = "";
                    //Update Items
                    var rlbSpecific = $find("<%= rlbSpecific.ClientID %>");
                    var listBoxItemCnt = rlbSpecific.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCnt; listItemIndex++) {
                        var item = rlbSpecific.getItem(listItemIndex);
                        AppendSpecificXML(item.get_value(), item.get_text().split("|")[2].replace(",", '').replace(",", '').replace(",", ''), item.get_text().split("|")[3], item.get_text().split("|")[4], item.get_text().split("|")[5].replace(",", '').replace(",", '').replace(",", ''), item.get_text().split("|")[1], item.get_text().split("|")[0], 'UPDATE');
                    }
                    //Insert Items
                    var masterTableView = $find("<%= rgSpecific.ClientID %>").get_masterTableView();
                    var rgSpecific = $find("<%= rgSpecific.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var specific_limit, reporting_threshold_percent, aggregate_specific_limit, maximum_benefit, pty_id, rep_loc_id;
                            var specific_limit_cell, reporting_threshold_percent_cell, aggregate_specific_limit_cell, maximum_benefit_cell, pty_id_cell, rep_loc_id_cell;
                            specific_limit_cell = dataItem.get_cell("specific_limit");
                            specific_limit = rgSpecific.get_batchEditingManager().getCellValue(specific_limit_cell).replace(",", '').replace(",", '').replace(",", '');
                            reporting_threshold_percent_cell = dataItem.get_cell("reporting_threshold_percent");
                            reporting_threshold_percent = rgSpecific.get_batchEditingManager().getCellValue(reporting_threshold_percent_cell);
                            aggregate_specific_limit_cell = dataItem.get_cell("aggregate_specific_limit");
                            aggregate_specific_limit = rgSpecific.get_batchEditingManager().getCellValue(aggregate_specific_limit_cell);
                            maximum_benefit_cell = dataItem.get_cell("maximum_benefit");
                            maximum_benefit = rgSpecific.get_batchEditingManager().getCellValue(maximum_benefit_cell).replace(",", '').replace(",", '').replace(",", '');
                            pty_id_cell = dataItem.get_cell("pty_id");
                            pty_id = rgSpecific.get_batchEditingManager().getCellValue(pty_id_cell);
                            rep_loc_id_cell = dataItem.get_cell("rep_loc_id");
                            rep_loc_id = rgSpecific.get_batchEditingManager().getCellValue(rep_loc_id_cell);

                            AppendSpecificXML("", specific_limit, reporting_threshold_percent, aggregate_specific_limit, maximum_benefit, pty_id, rep_loc_id, 'INSERT');
                        }
                        else
                            break;
                    }
                }

                function AppendSpecificXML(rcv_id, specific_limit, reporting_threshold_perc, agg_specific_limit, maximum_benefit, pty_id, rep_loc_id, mode) {
                    SpecificXML = SpecificXML + "<REINS_CVG_SPEC><RCV_ID>" + rcv_id + "</RCV_ID>";
                    SpecificXML = SpecificXML + "<SPECIFIC_LMT>" + specific_limit + "</SPECIFIC_LMT>";
                    SpecificXML = SpecificXML + "<REPORT_THRESH>" + reporting_threshold_perc + "</REPORT_THRESH>";
                    SpecificXML = SpecificXML + "<AGG_SPECIFIC_LMT>" + agg_specific_limit + "</AGG_SPECIFIC_LMT>";
                    SpecificXML = SpecificXML + "<MAXIMUM_BEN>" + maximum_benefit + "</MAXIMUM_BEN>";
                    SpecificXML = SpecificXML + "<PTY_ID>" + pty_id + "</PTY_ID>";
                    SpecificXML = SpecificXML + "<REP_LOC_ID>" + rep_loc_id + "</REP_LOC_ID>";
                    SpecificXML = SpecificXML + "<CVG_MODE>" + mode + "</CVG_MODE></REINS_CVG_SPEC>";
                }

                function DeleteSpecificRecord(sender) {
                    var rcv_id = sender.getAttribute("rcv_id");
                    var reporting_threshold_percent = sender.getAttribute("reporting_threshold_percent");
                    var rgSpecific = $find("<%= rgSpecific.ClientID %>");
                    if (confirm("Are you sure you want to delete the Specific - " + reporting_threshold_percent + "?")) {
                        if (rgSpecific.get_batchEditingManager().hasChanges(rgSpecific.get_masterTableView()) == false) {
                            SpecificXML = "";
                            AppendSpecificXML(rcv_id, '', '', '', '', '', '', 'DELETE');
                            PageMethods.InsUpdDelSpecific("", "<REINS_COVERAGES>" + SpecificXML + "</REINS_COVERAGES>", InsUpDelSpecificSuccess, InsUpDelSpecificFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function AddSpecificRecordButton_Click() {
                    var rgSpecific = $find("<%= rgSpecific.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    var lnkSpecificShowFilter = $telerik.findElement($find("<%= rgSpecific.ClientID %>").get_element(), "lnkSpecificShowFilter");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (lnkSpecificShowFilter.innerHTML == "Hide Filter") {
                        alert("Please Hide Filter");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else {
                            rgSpecific.get_batchEditingManager().addNewRecord(rgSpecific.get_masterTableView());
                            return false;
                        }
                    }
                }

                function ibSpecificSaveChanges_OnClientClick(sender) {
                    var rgSpecific = $find("<%= rgSpecific.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (!rgSpecific.get_batchEditingManager().hasChanges(rgSpecific.get_masterTableView())) {
                        alert("No Changes to save");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        var rcv_type = "SPEC";
                        var ragType = rgReinsAgreement.get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_type_value");
                        if (rgSpecific.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            if (rcv_type != ragType) {
                                alert("Error : The Reinsurance agreement type does not match the data being entered.");
                                return false;
                            }
                        }
                        if (rgSpecific.get_batchEditingManager().hasChanges(rgSpecific.get_masterTableView()) == true) {
                            FormSpecificXML();
                            var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                            PageMethods.InsUpdDelSpecific(rag_id, "<REINS_COVERAGES>" + SpecificXML + "</REINS_COVERAGES>", InsUpDelSpecificSuccess, InsUpDelSpecificFailure);
                            return false;
                        }
                    }
                    return false;
                }

                function InsUpDelSpecificSuccess(result) {
                    if (result.split("|")[0].toString() == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgSpecific.ClientID %>"), $find("<%= rlbSpecific.ClientID %>"));
                        BindSpecificGrid();
                    }
                    else {
                        alert(result.split("|")[0].toString());
                    }
                }

                function InsUpDelSpecificFailure(result) {
                    alert(result.get_message());
                }

                function ibSpecificCancelChanges_OnClientClick(sender) {
                    var rgSpecific = $find("<%= rgSpecific.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgSpecific.get_batchEditingManager().hasChanges(rgSpecific.get_masterTableView())) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    ClearBatchEditingChanges($find("<%= rgSpecific.ClientID %>"), $find("<%= rlbSpecific.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgSpecific.ClientID %>"));
                    BindSpecificGrid();
                    return false;
                }

                function lnkSpecificClearFilter_OnClientClick(sender) {
                    var rgSpecific = $find("<%= rgSpecific.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgSpecific.get_batchEditingManager().hasChanges(rgSpecific.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    ClearSpecificFilter();
                    return false;
                }

                function ClearSpecificFilter() {
                    var rgSpecific = $find("<%= rgSpecific.ClientID%>");
                    var filterSpecRow = $telerik.$(rgSpecific.get_element()).find(".rgFilterRow");
                    rgSpecific.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterSpecRow[0], "specific_limit").value = "";
                    $telerik.findElement(filterSpecRow[0], "reporting_threshold_percent").value = "";
                    $telerik.findElement(filterSpecRow[0], "rep_loc_code").value = "";
                    $telerik.findElement(filterSpecRow[0], "description").value = "";
                    $telerik.findElement(filterSpecRow[0], "fid_ssn").value = "";
                    $telerik.findElement(filterSpecRow[0], "member_id").value = "";
                    $telerik.findElement(filterSpecRow[0], "pty_full_name").value = "";
                    $telerik.findElement(filterSpecRow[0], "aggregate_specific_limit").value = "";
                    $telerik.findElement(filterSpecRow[0], "maximum_benefit").value = "";

                    BindSpecificGrid();
                }

                function lnkSpecificShowFilter_OnClientClick(sender) {
                    var rgSpecific = $find("<%= rgSpecific.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgSpecific.get_batchEditingManager().hasChanges(rgSpecific.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgSpecific.get_masterTableView().get_dataItems().length > 0) {
                        if (rgSpecific.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgSpecific.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgSpecific.ClientID%>").get_element(), "lnkSpecificClearFilter").style.display = "";
                        rgRadGrid_OnGridCreated($find("<%= rgSpecific.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgSpecific.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgSpecific.ClientID%>").get_element(), "lnkSpecificClearFilter").style.display = "none";
                        ClearSpecificFilter();
                    }
                    return false;
                }

                function imgSpecificRefresh_OnClientClick(sender) {
                    var rgSpecific = $find("<%= rgSpecific.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgSpecific.get_batchEditingManager().hasChanges(rgSpecific.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgSpecific.get_masterTableView().get_dataItems().length > 0) {
                        if (rgSpecific.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    BindSpecificGrid();
                    return false;
                }

                function rcbSpecLocation_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGroupId.ClientID %>").value;
                }

                function rcbSpecLocation_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "" && sender.get_text() == "") {
                        $find(sender.get_id().replace("rep_loc_code_rcbSpecLocation", "rep_loc_id_rtbSpecRepLocID")).set_value("");
                        document.getElementById(sender.get_element().id.replace("rep_loc_code_rcbSpecLocation", "description_lblSpecDescription")).innerHTML = "";
                    }
                    else {
                        if (sender.get_value() != "") {
                            if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                                $find(sender.get_id().replace("rep_loc_code_rcbSpecLocation", "rep_loc_id_rtbSpecRepLocID")).set_value(sender.get_value());
                                document.getElementById(sender.get_element().id.replace("rep_loc_code_rcbSpecLocation", "description_lblSpecDescription")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("description");
                            }
                        }
                    }
                }

                function rcbPtySSN_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGroupId.ClientID %>").value;
                }

                function rcbPtySSN_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "" && sender.get_text() == "") {
                        $find(sender.get_id().replace("fid_ssn_rcbPtySSN", "pty_id_rtbSpecPtyID")).set_value("");
                        document.getElementById(sender.get_element().id.replace("fid_ssn_rcbPtySSN", "pty_full_name_lblSpecPtyName")).innerHTML = "";
                        document.getElementById(sender.get_element().id.replace("fid_ssn_rcbPtySSN", "member_id_lblSpecMemberID")).innerHTML = "";
                    }
                    else {
                        if (sender.get_value() != "") {
                            if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                                $find(sender.get_id().replace("fid_ssn_rcbPtySSN", "pty_id_rtbSpecPtyID")).set_value(sender.get_value());
                                document.getElementById(sender.get_element().id.replace("fid_ssn_rcbPtySSN", "pty_full_name_lblSpecPtyName")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("mergeName");
                                document.getElementById(sender.get_element().id.replace("fid_ssn_rcbPtySSN", "member_id_lblSpecMemberID")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("member_id");
                            }
                        }
                    }
                }

                // ---- Specific Tab End ---- //     

                // ---- Risk Pool Tab Start ---- //

                function BindEmptyRiskPoolGrid() {
                    var rgRiskPool = $find("<%= rgRiskPool.ClientID %>").get_masterTableView();
                    rgRiskPool.clearSelectedItems();
                    rgRiskPool.set_virtualItemCount(0);
                    rgRiskPool.set_dataSource(new Array());
                    rgRiskPool.dataBind();
                    rgRadGrid_OnGridCreated($find("<%= rgRiskPool.ClientID %>"), '');
                }

                function BindRiskPoolGrid() {
                    if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                        $find("<%= ralpReinsuranceAgreement.ClientID %>").show("<%= tblReinsuranceAgreement.ClientID %>");
                        var rgRiskPool = $find("<%= rgRiskPool.ClientID %>");
                        rgRiskPool.get_masterTableView().clearSelectedItems();
                        DeleteNegativeIndexItem(rgRiskPool);
                        var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                        var filterExpressions = rgRiskPool.get_masterTableView().get_filterExpressions();

                        PageMethods.GetRiskPool(rag_id, rgRiskPool.get_masterTableView().get_sortExpressions().toString(), filterExpressions.toList(), GetBindRiskPoolSuccess, GetBindRiskPoolFailure);
                    }
                }

                function GetBindRiskPoolSuccess(result) {
                    var rgRiskPool = $find("<%= rgRiskPool.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            document.getElementById("<%= hfRowCount.ClientID %>").value = result[0].RowCount;
                            rgRiskPool.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgRiskPool.get_masterTableView().set_dataSource(result);
                            rgRiskPool.get_masterTableView().dataBind();
                            rgRadGrid_OnGridCreated(rgRiskPool, '');
                            rgRiskPool.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyRiskPoolGrid();
                    }
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                }

                function GetBindRiskPoolFailure(result) {
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                    alert(result.get_message());
                }

                function rgRiskPool_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        var rgRiskPool = $find("<%= rgRiskPool.ClientID %>");
                        var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select Group");
                            return false;
                        }
                        else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                            alert("Please add records in Reinsurance Agreement");
                            return false;
                        }
                        else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgRiskPool.get_batchEditingManager().hasChanges(rgRiskPool.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgRiskPool.get_masterTableView().get_dataItems().length > 0) {
                            if (rgRiskPool.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        BindRiskPoolGrid();
                        return false;
                    }
                }

                function rgRiskPool_OnRowDataBound(sender, args) {
                    var lblRiskTermDate = args.get_item().findElement("lblRiskTermDate");
                    var lblRiskMemberID = args.get_item().findElement("lblRiskMemberID");

                    if (args.get_item().get_dataItem().term_date != null)
                        lblRiskTermDate.innerHTML = args.get_dataItem()["term_date"];
                    else
                        lblRiskTermDate.innerHTML = "";

                    if (args.get_item().get_dataItem().member_id != null)
                        lblRiskMemberID.innerHTML = args.get_dataItem()["member_id"];
                    else
                        lblRiskMemberID.innerHTML = "";

                    if (args.get_item().findElement("DeleteRiskPool") != null) {
                        args.get_item().findElement("DeleteRiskPool").setAttribute("rcv_id", args.get_dataItem()["rcv_id"]);
                        args.get_item().findElement("DeleteRiskPool").setAttribute("fid_ssn", args.get_dataItem()["fid_ssn"]);
                        args.get_item().findElement("DeleteRiskPool").setAttribute("onclick", "javascript:return DeleteRiskPoolRecord(this);");
                    }
                }

                function rgRiskPool_OnBatchEditOpening(sender, args) {
                    var NewRecLength = $find("<%= rgRiskPool.ClientID %>").get_masterTableView().get_dataItems().length;
                    var TotRec = NewRecLength - document.getElementById("<%= hfRowCount.ClientID %>").value;
                    if (args.get_row().id.split("__")[1] >= 0) {
                        if (args.get_columnUniqueName() == "fid_ssn") {
                            $find("<%= rgRiskPool.ClientID %>").clearSelectedItems();
                            $find("<%= rgRiskPool.ClientID %>").get_masterTableView().get_dataItems()[parseInt(args.get_row().control.get_itemIndexHierarchical()) + parseInt(TotRec)].set_selected(true);
                        }
                    }
                    if (window.event != null) {
                        if (window.event.which != undefined) {
                            if (window.event.which == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        } else {
                            if (window.event.button == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        }
                    }

                    if ($find("<%= rgReinsAgreement.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView()) == true) {
                        if (args.get_columnUniqueName() == "fid_ssn") {
                            alert("Please save or cancel the changes");
                        }
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            if (args.get_columnUniqueName() == "fid_ssn") {
                                alert("Please save or cancel the changes");
                            }
                            args.set_cancel(true);
                        }
                    }
                }

                function rgRiskPool_OnBatchEditOpened(sender, args) {
                    if (args.get_columnUniqueName() == "pty_id") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgRiskPool_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "pty_id") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgRiskPool_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "pty_id" || args.get_columnUniqueName() == "effective_date" || args.get_columnUniqueName() == "term_date" || args.get_columnUniqueName() == "premium_amount") {
                            var dataItem = args.get_row().control;
                            var rcv_id = dataItem.getDataKeyValue("rcv_id");
                            var OldPtyId = dataItem.getDataKeyValue("pty_id");
                            var OldEffDate = "";
                            var OldTermDate = "";
                            var OldPremiumAmnt = dataItem.getDataKeyValue("premium_amount");

                            if (dataItem.getDataKeyValue("effective_date") != null)
                                OldEffDate = new Date(dataItem.getDataKeyValue("effective_date")).format("MM-dd-yyyy");

                            if (dataItem.getDataKeyValue("term_date") != null)
                                OldTermDate = new Date(dataItem.getDataKeyValue("term_date")).format("MM-dd-yyyy");

                            if (args.get_columnUniqueName() == "pty_id") {
                                var NewPtyId = args.get_editorValue().toUpperCase();
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "effective_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "term_date"));
                                var NewPremiumAmnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "premium_amount"));
                            }

                            if (args.get_columnUniqueName() == "effective_date") {
                                var NewPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "pty_id"));
                                var NewEffDate = args.get_editorValue().toUpperCase();
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "term_date"));
                                var NewPremiumAmnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "premium_amount"));
                            }

                            if (args.get_columnUniqueName() == "term_date") {
                                var NewPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "pty_id"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "effective_date"));
                                var NewTermDate = args.get_editorValue().toUpperCase();
                                var NewPremiumAmnt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "premium_amount"));
                            }

                            if (args.get_columnUniqueName() == "premium_amount") {
                                var NewPtyId = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "pty_id"));
                                var NewEffDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "effective_date"));
                                var NewTermDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "term_date"));
                                var NewPremiumAmnt = args.get_editorValue().toUpperCase();
                            }

                            var rlbRiskPool = $find("<%= rlbRiskPool.ClientID  %>");
                            var matchItem = rlbRiskPool.findItemByValue(rcv_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(NewPtyId + "|" + NewEffDate + "|" + NewTermDate + "|" + NewPremiumAmnt)
                                item.set_value(rcv_id);
                                rlbRiskPool.trackChanges();
                                rlbRiskPool.get_items().add(item);
                                rlbRiskPool.commitChanges();
                            }
                            else {
                                if (NewPtyId != OldPtyId || NewEffDate != OldEffDate || NewTermDate != OldTermDate || NewPremiumAmnt != OldPremiumAmnt) {
                                    matchItem.set_text(NewPtyId + "|" + NewEffDate + "|" + NewTermDate + "|" + NewPremiumAmnt)
                                }
                                else {
                                    rlbRiskPool.trackChanges();
                                    rlbRiskPool.get_items().remove(matchItem);
                                    rlbRiskPool.commitChanges();
                                }
                            }
                        }
                    }
                }

                function FormRiskPoolXML() {
                    RiskPoolXML = "";
                    //Update Items
                    var rlbRiskPool = $find("<%= rlbRiskPool.ClientID %>");
                    var listBoxItemCnt = rlbRiskPool.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCnt; listItemIndex++) {
                        var item = rlbRiskPool.getItem(listItemIndex);
                        AppendRiskPoolXML(item.get_value(), item.get_text().split("|")[1], item.get_text().split("|")[0], item.get_text().split("|")[2], item.get_text().split("|")[3].replace(",", ''), 'UPDATE');
                    }
                    //Insert Items
                    var masterTableView = $find("<%= rgRiskPool.ClientID %>").get_masterTableView();
                    var rgRiskPool = $find("<%= rgRiskPool.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var effective_date, pty_id, term_date, premium_amount;
                            var effective_date_cell, pty_id_cell, term_date_cell, premium_amount_cell;
                            effective_date_cell = dataItem.get_cell("effective_date");
                            effective_date = rgRiskPool.get_batchEditingManager().getCellValue(effective_date_cell);
                            pty_id_cell = dataItem.get_cell("pty_id");
                            pty_id = rgRiskPool.get_batchEditingManager().getCellValue(pty_id_cell);
                            term_date_cell = dataItem.get_cell("term_date");
                            term_date = rgRiskPool.get_batchEditingManager().getCellValue(term_date_cell);
                            premium_amount_cell = dataItem.get_cell("premium_amount");
                            premium_amount = rgRiskPool.get_batchEditingManager().getCellValue(premium_amount_cell).replace(",", '');

                            AppendRiskPoolXML("", effective_date, pty_id, term_date, premium_amount, 'INSERT');
                        }
                        else
                            break;
                    }
                }

                function AppendRiskPoolXML(rcv_id, effective_date, pty_id, term_date, premium_amount, mode) {
                    if (effective_date != "")
                        effective_date = new Date(effective_date).format("dd-MMM-yyyy");
                    if (term_date != "")
                        term_date = new Date(term_date).format("dd-MMM-yyyy");

                    RiskPoolXML = RiskPoolXML + "<REINS_CVG_RISK><RCV_ID>" + rcv_id + "</RCV_ID>";
                    RiskPoolXML = RiskPoolXML + "<EFFECTIVE_DATE>" + effective_date + "</EFFECTIVE_DATE>";
                    RiskPoolXML = RiskPoolXML + "<PTY_ID>" + pty_id + "</PTY_ID>";
                    RiskPoolXML = RiskPoolXML + "<TERM_DATE>" + term_date + "</TERM_DATE>";
                    RiskPoolXML = RiskPoolXML + "<PREMIUM_AMOUNT>" + premium_amount + "</PREMIUM_AMOUNT>";
                    RiskPoolXML = RiskPoolXML + "<RISK_MODE>" + mode + "</RISK_MODE></REINS_CVG_RISK>";
                }

                function DeleteRiskPoolRecord(sender) {
                    var rcv_id = sender.getAttribute("rcv_id");
                    var fid_ssn = sender.getAttribute("fid_ssn");
                    var rgRiskPool = $find("<%= rgRiskPool.ClientID %>");
                    if (confirm("Are you sure you want to delete the SSN - " + fid_ssn + "?")) {
                        if (rgRiskPool.get_batchEditingManager().hasChanges(rgRiskPool.get_masterTableView()) == false) {
                            RiskPoolXML = "";
                            AppendRiskPoolXML(rcv_id, '', '', '', '', 'DELETE');
                            PageMethods.InsUpdDelRiskPool("", "<REINS_COVG>" + RiskPoolXML + "</REINS_COVG>", InsUpDelRiskPoolSuccess, InsUpDelRiskPoolFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function AddRiskPoolRecord_Click() {
                    var rgRiskPool = $find("<%= rgRiskPool.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    var lnkRPoolShowFilter = $telerik.findElement($find("<%= rgRiskPool.ClientID %>").get_element(), "lnkRPoolShowFilter");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (lnkRPoolShowFilter.innerHTML == "Hide Filter") {
                        alert("Please Hide Filter");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else {
                            rgRiskPool.get_batchEditingManager().addNewRecord(rgRiskPool.get_masterTableView());
                            return false;
                        }
                    }
                }

                function ibRiskPoolSaveChanges_OnClientClick(sender) {
                    var rgRiskPool = $find("<%= rgRiskPool.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (!rgRiskPool.get_batchEditingManager().hasChanges(rgRiskPool.get_masterTableView())) {
                        alert("No Changes to save");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        var rcv_type = "RISK";
                        var ragType = rgReinsAgreement.get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_type_value");
                        if (rgRiskPool.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            if (rcv_type != ragType) {
                                alert("Error : The Reinsurance agreement type does not match the data being entered.");
                                return false;
                            }
                        }
                        if (rgRiskPool.get_batchEditingManager().hasChanges(rgRiskPool.get_masterTableView()) == true) {
                            FormRiskPoolXML();
                            var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                            PageMethods.InsUpdDelRiskPool(rag_id, "<REINS_COVG>" + RiskPoolXML + "</REINS_COVG>", InsUpDelRiskPoolSuccess, InsUpDelRiskPoolFailure);
                            return false;
                        }
                    }
                    return false;
                }

                function InsUpDelRiskPoolSuccess(result) {
                    if (result.split("|")[0].toString() == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgRiskPool.ClientID %>"), $find("<%= rlbRiskPool.ClientID %>"));
                        BindRiskPoolGrid();
                    }
                    else {
                        alert(result.split("|")[0].toString());
                    }
                }

                function InsUpDelRiskPoolFailure(result) {
                    alert(result.get_message());
                }

                function ibRiskPoolCancelChanges_OnClientClick(sender) {
                    var rgRiskPool = $find("<%= rgRiskPool.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgRiskPool.get_batchEditingManager().hasChanges(rgRiskPool.get_masterTableView())) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    ClearBatchEditingChanges($find("<%= rgRiskPool.ClientID %>"), $find("<%= rlbRiskPool.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgRiskPool.ClientID %>"));
                    BindRiskPoolGrid();
                    return false;
                }

                function lnkRiskPoolClearFilter_OnClientClick(sender) {
                    var rgRiskPool = $find("<%= rgRiskPool.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgRiskPool.get_batchEditingManager().hasChanges(rgRiskPool.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    ClearRiskPoolFilter();
                    return false;
                }

                function ClearRiskPoolFilter() {
                    var rgRiskPool = $find("<%= rgRiskPool.ClientID%>");
                    var filterRiskRow = $telerik.$(rgRiskPool.get_element()).find(".rgFilterRow");
                    rgRiskPool.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRiskRow[0], "fid_ssn").value = "";
                    $telerik.findElement(filterRiskRow[0], "member_id").value = "";
                    $telerik.findElement(filterRiskRow[0], "pty_full_name").value = "";
                    $telerik.findControl(filterRiskRow[0], "rdpfilEffDate").clear();
                    $telerik.findControl(filterRiskRow[0], "rdpfilTermDate").clear();
                    $telerik.findElement(filterRiskRow[0], "premium_amount").value = "";

                    BindRiskPoolGrid();
                }

                function lnkRiskPoolShowFilter_OnClientClick(sender) {
                    var rgRiskPool = $find("<%= rgRiskPool.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgRiskPool.get_batchEditingManager().hasChanges(rgRiskPool.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgRiskPool.get_masterTableView().get_dataItems().length > 0) {
                        if (rgRiskPool.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgRiskPool.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgRiskPool.ClientID%>").get_element(), "lnkRPoolClearFilter").style.display = "";
                        rgRadGrid_OnGridCreated($find("<%= rgRiskPool.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgRiskPool.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgRiskPool.ClientID%>").get_element(), "lnkRPoolClearFilter").style.display = "none";
                        ClearRiskPoolFilter();
                    }
                    return false;
                }

                function imgRiskPoolRefresh_OnClientClick(sender) {
                    var rgRiskPool = $find("<%= rgRiskPool.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgRiskPool.get_batchEditingManager().hasChanges(rgRiskPool.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgRiskPool.get_masterTableView().get_dataItems().length > 0) {
                        if (rgRiskPool.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    BindRiskPoolGrid();
                    return false;
                }

                function rcbSSN_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGroupId.ClientID %>").value;
                }

                function rcbSSN_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "" && sender.get_text() == "") {
                        $find(sender.get_id().replace("fid_ssn_rcbSSN", "pty_id_rtbRiskPtyID")).set_value("");
                        document.getElementById(sender.get_element().id.replace("fid_ssn_rcbSSN", "pty_full_name_lblPtyName")).innerHTML = "";
                        document.getElementById(sender.get_element().id.replace("fid_ssn_rcbSSN", "member_id_lblRiskMemberID")).innerHTML = "";
                    }
                    else {
                        if (sender.get_value() != "") {
                            if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                                $find(sender.get_id().replace("fid_ssn_rcbSSN", "pty_id_rtbRiskPtyID")).set_value(sender.get_value());
                                document.getElementById(sender.get_element().id.replace("fid_ssn_rcbSSN", "pty_full_name_lblPtyName")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("mergeName");
                                document.getElementById(sender.get_element().id.replace("fid_ssn_rcbSSN", "member_id_lblRiskMemberID")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("member_id");
                            }
                        }
                    }
                }

                // ---- Risk Pool Tab End ---- //

                // ---- Tiers Tab Start ---- //

                function BindEmptyTiersGrid() {
                    var rgTiers = $find("<%= rgTiers.ClientID %>").get_masterTableView();
                    rgTiers.clearSelectedItems();
                    rgTiers.set_virtualItemCount(0);
                    rgTiers.set_dataSource(new Array());
                    rgTiers.dataBind();
                    rgRadGrid_OnGridCreated($find("<%= rgTiers.ClientID %>"), '');
                }

                function BindTiersGrid() {
                    if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                        $find("<%= ralpReinsuranceAgreement.ClientID %>").show("<%= tblReinsuranceAgreement.ClientID %>");
                        var rgTiers = $find("<%= rgTiers.ClientID %>");
                        rgTiers.get_masterTableView().clearSelectedItems();
                        DeleteNegativeIndexItem(rgTiers);
                        var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                        var filterExpressions = rgTiers.get_masterTableView().get_filterExpressions();

                        PageMethods.GetTiers(rag_id, rgTiers.get_masterTableView().get_sortExpressions().toString(), filterExpressions.toList(), GetBindTiersSuccess, GetBindTiersFailure);
                    }
                }

                function GetBindTiersSuccess(result) {
                    var rgTiers = $find("<%= rgTiers.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            document.getElementById("<%= hfRowCount.ClientID %>").value = result[0].RowCount;
                            rgTiers.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgTiers.get_masterTableView().set_dataSource(result);
                            rgTiers.get_masterTableView().dataBind();
                            rgRadGrid_OnGridCreated(rgTiers, '');
                            rgTiers.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyTiersGrid();
                    }
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                }

                function GetBindTiersFailure(result) {
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                    alert(result.get_message());
                }

                function rgTiers_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                        var rgTiers = $find("<%= rgTiers.ClientID %>");
                        var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select Group");
                            return false;
                        }
                        else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                            alert("Please add records in Reinsurance Agreement");
                            return false;
                        }
                        else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgTiers.get_batchEditingManager().hasChanges(rgTiers.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else if (rgTiers.get_masterTableView().get_dataItems().length > 0) {
                            if (rgTiers.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        BindTiersGrid();
                        return false;
                    }
                }

                function rgTiers_OnBatchEditOpening(sender, args) {
                    var NewRecLength = $find("<%= rgTiers.ClientID %>").get_masterTableView().get_dataItems().length;
                    var TotRec = NewRecLength - document.getElementById("<%= hfRowCount.ClientID %>").value;
                    if (args.get_row().id.split("__")[1] >= 0) {
                        if (args.get_columnUniqueName() == "rt_num") {
                            $find("<%= rgTiers.ClientID %>").clearSelectedItems();
                            $find("<%= rgTiers.ClientID %>").get_masterTableView().get_dataItems()[parseInt(args.get_row().control.get_itemIndexHierarchical()) + parseInt(TotRec)].set_selected(true);
                        }
                    }
                    if (window.event != null) {
                        if (window.event.which != undefined) {
                            if (window.event.which == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        } else {
                            if (window.event.button == 1 && args.get_row().id.split("__")[1] >= 0)
                                args.set_cancel(true);
                        }
                    }

                    if ($find("<%= rgReinsAgreement.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView()) == true) {
                        if (args.get_columnUniqueName() == "rt_num") {
                            alert("Please save or cancel the changes");
                        }
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            if (args.get_columnUniqueName() == "rt_num") {
                                alert("Please save or cancel the changes");
                            }
                            args.set_cancel(true);
                        }
                    }
                }

                function rgTiers_OnBatchEditOpened(sender, args) {
                    if (args.get_row().id.split("__")[1] <= -1) {
                        if (args.get_columnUniqueName() == "low_amount") {
                            var rntbLowAmount = $telerik.findControl(args.get_cell(), "rntbLowAmount");
                            if (rntbLowAmount.get_value() == "") {
                                rntbLowAmount.set_value("0.00");
                            }
                        }
                        if (args.get_columnUniqueName() == "high_amount") {
                            var rntbHighAmount = $telerik.findControl(args.get_cell(), "rntbHighAmount");
                            if (rntbHighAmount.get_value() == "") {
                                rntbHighAmount.set_value("0.00");
                            }
                        }
                    }
                    if (args.get_columnUniqueName() == "coverage_percent") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgTiers_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "coverage_percent") {
                        rgRadGrid_OnGridCreated(sender, '');
                    }
                }

                function rgTiers_OnRowDataBound(sender, args) {
                    if (args.get_item().findElement("DeleteTiers") != null) {
                        args.get_item().findElement("DeleteTiers").setAttribute("rt_id", args.get_dataItem()["rt_id"]);
                        args.get_item().findElement("DeleteTiers").setAttribute("rt_num", args.get_dataItem()["rt_num"]);
                        args.get_item().findElement("DeleteTiers").setAttribute("onclick", "javascript:return DeleteTiersRecord(this);");
                    }
                }

                function rgTiers_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "rt_num" || args.get_columnUniqueName() == "low_amount" || args.get_columnUniqueName() == "high_amount" || args.get_columnUniqueName() == "coverage_percent") {
                            var dataItem = args.get_row().control;
                            var rt_id = dataItem.getDataKeyValue("rt_id");
                            var OldRtNum = dataItem.getDataKeyValue("rt_num");
                            var OldLowAmount = dataItem.getDataKeyValue("low_amount");
                            var OldHighAmount = dataItem.getDataKeyValue("high_amount");
                            var OldCoveragePercent = dataItem.getDataKeyValue("coverage_percent");

                            if (args.get_columnUniqueName() == "rt_num") {
                                var NewRtNum = args.get_editorValue().toUpperCase();
                                var NewLowAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "low_amount"));
                                var NewHighAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "high_amount"));
                                var NewCoveragePercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "coverage_percent"));
                            }

                            if (args.get_columnUniqueName() == "low_amount") {
                                var NewRtNum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "rt_num"));
                                var NewLowAmount = args.get_editorValue().toUpperCase();
                                var NewHighAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "high_amount"));
                                var NewCoveragePercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "coverage_percent"));
                            }

                            if (args.get_columnUniqueName() == "high_amount") {
                                var NewRtNum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "rt_num"));
                                var NewLowAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "low_amount"));
                                var NewHighAmount = args.get_editorValue().toUpperCase();
                                var NewCoveragePercent = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "coverage_percent"));
                            }

                            if (args.get_columnUniqueName() == "coverage_percent") {
                                var NewRtNum = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "rt_num"));
                                var NewLowAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "low_amount"));
                                var NewHighAmount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "high_amount"));
                                var NewCoveragePercent = args.get_editorValue().toUpperCase();
                            }

                            var rlbTiers = $find("<%= rlbTiers.ClientID %>");
                            var matchItem = rlbTiers.findItemByValue(rt_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(NewRtNum + "|" + NewLowAmount + "|" + NewHighAmount + "|" + NewCoveragePercent);
                                item.set_value(rt_id);
                                rlbTiers.trackChanges();
                                rlbTiers.get_items().add(item);
                                rlbTiers.commitChanges();
                            }
                            else {
                                if (NewRtNum != OldRtNum || NewLowAmount != OldLowAmount || NewHighAmount != OldHighAmount || NewCoveragePercent != OldCoveragePercent) {
                                    matchItem.set_text(NewRtNum + "|" + NewLowAmount + "|" + NewHighAmount + "|" + NewCoveragePercent);
                                }
                                else {
                                    rlbTiers.trackChanges();
                                    rlbTiers.get_items().remove(matchItem);
                                    rlbTiers.commitChanges();
                                }
                            }
                        }
                    }
                }

                function FormTiersXML() {
                    TiersXML = "";
                    //Update Items
                    var rlbTiers = $find("<%= rlbTiers.ClientID %>");
                    var listBoxItemCnt = rlbTiers.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCnt; listItemIndex++) {
                        var item = rlbTiers.getItem(listItemIndex);
                        AppendTiersXML(item.get_value(), item.get_text().split("|")[1].replace(",", '').replace(",", ''), item.get_text().split("|")[2].replace(",", '').replace(",", ''), item.get_text().split("|")[3], item.get_text().split("|")[0], 'UPDATE');
                    }
                    //Insert Items
                    var masterTableView = $find("<%= rgTiers.ClientID %>").get_masterTableView();
                    var rgTiers = $find("<%= rgTiers.ClientID %>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var low_amount, high_amount, coverage_percent, rt_num;
                            var low_amount_cell, high_amount_cell, coverage_percent_cell, rt_num_cell;
                            low_amount_cell = dataItem.get_cell("low_amount");
                            low_amount = rgTiers.get_batchEditingManager().getCellValue(low_amount_cell).replace(",", '').replace(",", '');
                            high_amount_cell = dataItem.get_cell("high_amount");
                            high_amount = rgTiers.get_batchEditingManager().getCellValue(high_amount_cell).replace(",", '').replace(",", '');
                            coverage_percent_cell = dataItem.get_cell("coverage_percent");
                            coverage_percent = rgTiers.get_batchEditingManager().getCellValue(coverage_percent_cell);
                            rt_num_cell = dataItem.get_cell("rt_num");
                            rt_num = rgTiers.get_batchEditingManager().getCellValue(rt_num_cell);

                            AppendTiersXML("", low_amount, high_amount, coverage_percent, rt_num, 'INSERT');
                        }
                        else
                            break;
                    }
                }

                function AppendTiersXML(rt_id, low_amount, high_amount, coverage_percent, rt_num, mode) {
                    TiersXML = TiersXML + "<REINS_TIERS><RT_ID>" + rt_id + "</RT_ID>";
                    TiersXML = TiersXML + "<LOW_AMOUNT>" + low_amount + "</LOW_AMOUNT>";
                    TiersXML = TiersXML + "<HIGH_AMOUNT>" + high_amount + "</HIGH_AMOUNT>";
                    TiersXML = TiersXML + "<COVERAGE_PERCENT>" + coverage_percent + "</COVERAGE_PERCENT>";
                    TiersXML = TiersXML + "<RT_NUM>" + rt_num + "</RT_NUM>";
                    TiersXML = TiersXML + "<TIER_MODE>" + mode + "</TIER_MODE></REINS_TIERS>";
                }

                function DeleteTiersRecord(sender) {
                    var rt_id = sender.getAttribute("rt_id");
                    var rt_num = sender.getAttribute("rt_num");
                    var rgTiers = $find("<%= rgTiers.ClientID %>");
                    if (confirm("Are you sure you want to delete the Tier - " + rt_num + "?")) {
                        if (rgTiers.get_batchEditingManager().hasChanges(rgTiers.get_masterTableView()) == false) {
                            TiersXML = "";
                            AppendTiersXML(rt_id, '', '', '', '', 'DELETE');
                            PageMethods.InsUpdDelTiers("", "<REINS_AGREE_TIERS>" + TiersXML + "</REINS_AGREE_TIERS>", InsUpdDelTiersSuccess, InsUpdDelTiersFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function AddTiersNewRecordButton_Click() {
                    var rgTiers = $find("<%= rgTiers.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    var lnkTiersShowFilter = $telerik.findElement($find("<%= rgTiers.ClientID %>").get_element(), "lnkTiersShowFilter");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (lnkTiersShowFilter.innerHTML == "Hide Filter") {
                        alert("Please Hide Filter");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else {
                        rgTiers.get_batchEditingManager().addNewRecord(rgTiers.get_masterTableView());
                        return false;
                    }
                }

                function ibTiersSaveChanges_OnClientClick(sender) {
                    var rgTiers = $find("<%= rgTiers.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (!rgTiers.get_batchEditingManager().hasChanges(rgTiers.get_masterTableView())) {
                        alert("No Changes to save");
                        return false;
                    }
                    else {
                        if (rgTiers.get_batchEditingManager().hasChanges(rgTiers.get_masterTableView()) == true) {
                            FormTiersXML();
                            var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                            PageMethods.InsUpdDelTiers(rag_id, "<REINS_AGREE_TIERS>" + TiersXML + "</REINS_AGREE_TIERS>", InsUpdDelTiersSuccess, InsUpdDelTiersFailure);
                        }
                    }
                    return false;
                }

                function InsUpdDelTiersSuccess(result) {
                    if (result.split("|")[0].toString() == "SUCCESS") {
                        ClearBatchEditingChanges($find("<%= rgTiers.ClientID %>"), $find("<%= rlbTiers.ClientID %>"));
                        BindTiersGrid();
                    }
                    else {
                        alert(result.split("|")[0].toString());
                    }
                }

                function InsUpdDelTiersFailure(result) {
                    alert(result.get_message());
                }

                function ibTiersCancelChanges_OnClientClick(sender) {
                    var rgTiers = $find("<%= rgTiers.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgTiers.get_batchEditingManager().hasChanges(rgTiers.get_masterTableView())) {
                        if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            return false;
                        }
                    }
                    ClearBatchEditingChanges($find("<%= rgTiers.ClientID %>"), $find("<%= rlbTiers.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgTiers.ClientID %>"));
                    BindTiersGrid();
                    return false;
                }

                function lnkTiersClearFilter_OnClientClick(sender) {
                    var rgTiers = $find("<%= rgTiers.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgTiers.get_batchEditingManager().hasChanges(rgTiers.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length > 0) {
                        if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    ClearTiersFilter();
                    return false;
                }

                function ClearTiersFilter() {
                    var rgTiers = $find("<%= rgTiers.ClientID%>");
                    var filterTiersRow = $telerik.$(rgTiers.get_element()).find(".rgFilterRow");
                    rgTiers.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterTiersRow[0], "rt_num").value = "";
                    $telerik.findElement(filterTiersRow[0], "low_amount").value = "";
                    $telerik.findElement(filterTiersRow[0], "high_amount").value = "";
                    $telerik.findElement(filterTiersRow[0], "coverage_percent").value = "";

                    BindTiersGrid();
                }

                function lnkTiersShowFilter_OnClientClick(sender) {
                    var rgTiers = $find("<%= rgTiers.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgTiers.get_batchEditingManager().hasChanges(rgTiers.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgTiers.get_masterTableView().get_dataItems().length > 0) {
                        if (rgTiers.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgTiers.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgTiers.ClientID%>").get_element(), "lnkTiersClearFilter").style.display = "";
                        rgRadGrid_OnGridCreated($find("<%= rgTiers.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgTiers.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgTiers.ClientID%>").get_element(), "lnkTiersClearFilter").style.display = "none";
                        ClearTiersFilter();
                    }
                    return false;
                }

                function imgTiersRefresh_OnClientClick(sender) {
                    var rgTiers = $find("<%= rgTiers.ClientID %>");
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems().length == 0) {
                        alert("Please add records in Reinsurance Agreement");
                        return false;
                    }
                    else if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgTiers.get_batchEditingManager().hasChanges(rgTiers.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else if (rgTiers.get_masterTableView().get_dataItems().length > 0) {
                        if (rgTiers.get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    BindTiersGrid();
                    return false;
                }

                // ---- Tiers Tab End ---- //

                // ---- Rad Window Attachment Points Start ---- //

                function BindEmptyRWAttachPointsGrid() {
                    var rgRWAttachPoints = $find("<%= rgRWAttachPoints.ClientID %>").get_masterTableView();
                    rgRWAttachPoints.clearSelectedItems();
                    rgRWAttachPoints.set_virtualItemCount(0);
                    rgRWAttachPoints.set_dataSource(new Array());
                    rgRWAttachPoints.dataBind();
                    rgRWAttachPoints_OnGridCreated($find("<%= rgRWAttachPoints.ClientID %>"), '');
                }

                function BindRWAttachPointsGrid() {
                    if ($find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems(0).length != 0) {
                        $find("<%= ralpReinsuranceAgreement.ClientID %>").show("<%= tblReinsuranceAgreement.ClientID %>");
                        var rgRWAttachPoints = $find("<%= rgRWAttachPoints.ClientID %>");
                        rgRWAttachPoints.get_masterTableView().clearSelectedItems();
                        var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                        var filterExpressions = rgRWAttachPoints.get_masterTableView().get_filterExpressions();

                        PageMethods.GetRWAttachmentPoints(rgRWAttachPoints.get_masterTableView().get_currentPageIndex(), rgRWAttachPoints.get_masterTableView().get_pageSize(), rag_id, rgRWAttachPoints.get_masterTableView().get_sortExpressions().toString(), filterExpressions.toList(), GetBindRWAttachPointSuccess, GetBindRWAttachPointFailure);
                    }
                }

                function GetBindRWAttachPointSuccess(result) {
                    var rgRWAttachPoints = $find("<%= rgRWAttachPoints.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgRWAttachPoints.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgRWAttachPoints.get_masterTableView().set_dataSource(result);
                            rgRWAttachPoints.get_masterTableView().dataBind();
                            rgRWAttachPoints_OnGridCreated(rgRWAttachPoints, '');
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyRWAttachPointsGrid();
                    }
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                }

                function GetBindRWAttachPointFailure(result) {
                    $find("<%= ralpReinsuranceAgreement.ClientID %>").hide("<%= tblReinsuranceAgreement.ClientID %>");
                    alert(result.get_message());
                }

                function rgRWAttachPoints_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (270 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = 270 + "px";
                            sender.GridHeaderDiv.style.marginRight = "17px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgRWAttachPoints_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindRWAttachPointsGrid();
                    }
                }

                function lnkRwAttchClearFilter_OnClientClick(sender) {
                    ClearRWAttachPointFilter();
                    return false;
                }

                function lnkRwAttchShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgRWAttachPoints.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgRWAttachPoints.ClientID%>").get_element(), "lnkRwAttchClearFilter").style.display = "";
                        rgRWAttachPoints_OnGridCreated($find("<%= rgRWAttachPoints.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgRWAttachPoints.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgRWAttachPoints.ClientID%>").get_element(), "lnkRwAttchClearFilter").style.display = "none";
                        ClearRWAttachPointFilter();
                    }
                    return false;
                }

                function ClearRWAttachPointFilter() {
                    var rgRWAttachPoints = $find("<%= rgRWAttachPoints.ClientID%>");
                    var filterRWAttachRow = $telerik.$(rgRWAttachPoints.get_element()).find(".rgFilterRow");
                    rgRWAttachPoints.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRWAttachRow[0], "rep_loc_code").value = "";
                    $telerik.findElement(filterRWAttachRow[0], "pln_typ_code").value = "";
                    $telerik.findElement(filterRWAttachRow[0], "pln_num").value = "";
                    $telerik.findElement(filterRWAttachRow[0], "cvg_typ_code").value = "";
                    $telerik.findElement(filterRWAttachRow[0], "rep_loc_desc").value = "";
                    $telerik.findElement(filterRWAttachRow[0], "plan_desc").value = "";
                    $telerik.findElement(filterRWAttachRow[0], "effective_date").value = "";
                    $telerik.findElement(filterRWAttachRow[0], "termination_date").value = "";
                    $telerik.findElement(filterRWAttachRow[0], "cvg_typ_desc").value = "";

                    BindRWAttachPointsGrid();
                }

                function imgRWAtPntRefresh_OnClientClick(sender) {
                    if ($find("<%= rgRWAttachPoints.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        BindRWAttachPointsGrid();
                    }
                    return false;
                }

                function rbOK_OnClientClicking(sender, args) {
                    if ($find("<%= rgRWAttachPoints.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select atleast one record");
                        args.set_cancel(true);
                    }
                    else {
                        for (var i = 0; i < $find("<%= rgRWAttachPoints.ClientID %>").get_masterTableView().get_selectedItems().length; i++) {
                            repLocID = $find("<%= rgRWAttachPoints.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("rep_loc_id");
                            plnCvgID = $find("<%= rgRWAttachPoints.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("pln_cvg_id");
                            repLocation = $find("<%= rgRWAttachPoints.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("rep_loc_code");
                            plnType = $find("<%= rgRWAttachPoints.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("pln_typ_code");
                            plnNum = $find("<%= rgRWAttachPoints.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("pln_num");
                            cov = $find("<%= rgRWAttachPoints.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("cvg_typ_code");
                            repLocDescrition = $find("<%= rgRWAttachPoints.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("rep_loc_desc");
                            planDescription = $find("<%= rgRWAttachPoints.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("plan_desc");
                            planEff = $find("<%= rgRWAttachPoints.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("effective_date");
                            planTerm = $find("<%= rgRWAttachPoints.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("termination_date");
                            covDescription = $find("<%= rgRWAttachPoints.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("cvg_typ_desc");
                            $find("<%= rgRWAttachPoints.ClientID %>").get_masterTableView().get_selectedItems()[i].get_itemIndexHierarchical();
                            $find("<%= rgAttachmentPoints.ClientID %>").get_batchEditingManager().addNewRecord($find("<%= rgAttachmentPoints.ClientID %>").get_masterTableView());
                        }
                        $find("<%= rwAttachmentPoints.ClientID%>").close();
                        rgRadGrid_OnGridCreated($find("<%= rgAttachmentPoints.ClientID %>"), '');
                    }
                }

                function rbRWCancel_OnClientClicked(sender, args) {
                    $find("<%= rwAttachmentPoints.ClientID%>").close();
                }

                // ---- Rad Window Attachment Points End ---- //

                // ---- Copy Button Start ---- //

                function rbCopy_OnClientClicking(sender, args) {
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Changes must be saved before copying is allowed.");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_selectedItems().length == 0) {
                        alert("Reinsurance Agreement must be queried before attempting to copy.");
                        return false;
                    }
                    CheckInsUpdChanges();
                    $find("<%= rwCopyReinsAgg.ClientID %>").show();
                    $find("<%= rntbMonths.ClientID %>").set_value("12");
                }

                function rbCopyOK_OnClientClicking(sender, args) {
                    var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                    var months = $find("<%= rntbMonths.ClientID %>").get_value();
                    PageMethods.CopyReinsAgg(rag_id, months, GetCopyReinsAggSuccess, GetCopyReinsAggFailure);
                    return false;
                }

                function GetCopyReinsAggSuccess(result) {
                    if (result == "SUCCESS") {
                        $find("<%= rwCopyReinsAgg.ClientID %>").close();
                        BindReinsAgreementGrid();
                    }
                    else {
                        alert(result);
                    }
                }

                function GetCopyReinsAggFailure(result) {
                    alert(result.get_message());
                }

                function rbCopyCancel_OnClientClicked(sender, args) {
                    $find("<%= rwCopyReinsAgg.ClientID %>").close();
                }

                // ---- Copy Button End ---- //

                // ---- Build Reporting Periods Button Start ---- //

                function rbBuildRepPeriods_OnClientClicking(sender, args) {
                    var rgReinsAgreement = $find("<%= rgReinsAgreement.ClientID %>");
                    if (rgReinsAgreement.get_batchEditingManager().hasChanges(rgReinsAgreement.get_masterTableView()) == true) {
                        alert("Changes must be saved before this is allowed.");
                        return false;
                    }
                    else if (rgReinsAgreement.get_masterTableView().get_selectedItems().length == 0) {
                        alert("Reinsurance Agreement must be queried before this is allowed.");
                        return false;
                    }
                    CheckInsUpdChanges();
                    var rag_id = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                    var paid_effective_date = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("paid_effective_date");
                    var paid_term_date = $find("<%= rgReinsAgreement.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("paid_term_date");
                    PageMethods.BuilRepPeriods(rag_id, paid_effective_date, paid_term_date, GetCopyBuilRepPeriodsSuccess, GetCopyBuilRepPeriodsFailure);
                    return false;
                }

                function GetCopyBuilRepPeriodsSuccess(result) {
                    if (result == "SUCCESS") {
                        alert('Building Reporting Periods Successfully Completed');
                        BindRepPeriodsGrid();
                    }
                    else {
                        alert(result);
                    }
                }

                function GetCopyBuilRepPeriodsFailure(result) {
                    alert(result.get_message());
                }

                // ---- Build Reporting Periods Button End ---- //     

            </script>
        </telerik:RadScriptBlock>
        <table id="tblReinsuranceAgreement" runat="server" width="100%">
            <tr>
                <td>
                    <table id="tblGroups" runat="server">
                        <tr>
                            <td>
                                <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Groups" OnClientClick="return rbFind_OnClientClicked(this);" />
                            </td>
                            <td>
                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                            </td>
                            <td>
                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td>
                                <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="320px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblReinsAgreement" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgReinsAgreement" runat="server" GridLines="None" AllowFilteringByColumn="true"
                                    AllowSorting="true" Width="100%" PagerStyle-AlwaysVisible="true" AllowPaging="true"
                                    PageSize="100">
                                    <ValidationSettings ValidationGroup="vgReins" />
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgRadGrid_OnGridCreated" OnCommand="rgReinsAgreement_OnCommand"
                                            OnBatchEditClosed="rgReinsAgreement_OnBatchEditClosed" OnRowDataBound="rgReinsAgreement_OnRowDataBound"
                                            OnRowSelecting="rgReinsAgreement_OnRowSelecting" OnBatchEditOpened="rgReinsAgreement_OnBatchEditOpened"
                                            OnBatchEditOpening="rgReinsAgreement_OnBatchEditOpening" OnRowSelected="rgReinsAgreement_OnRowSelected"
                                            OnBatchEditCellValueChanged="rgReinsAgreement_OnBatchEditCellValueChanged" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" EditMode="Batch"
                                        AllowMultiColumnSorting="true" DataKeyNames="rag_id, rag_type, rag_type_value, paid_effective_date, paid_term_date"
                                        ClientDataKeyNames="rag_id, rag_type, rag_type_value, paid_effective_date, paid_term_date">
                                        <BatchEditingSettings EditType="Row" OpenEditingEvent="MouseUp" />
                                        <NoRecordsTemplate>
                                            <div style="text-align: center">
                                                No records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table id="tblCommandtemplate" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            CommandName="InitInsert" ToolTip="Add Reinsurance Agreement" OnClientClick="return AddReinsAgg_Click(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap; width: 80px">
                                                        <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Reinsurance Agreement"
                                                            OnClientClick="return AddReinsAgg_Click(this);" ForeColor="White" CommandName="InitInsert"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 20px; white-space: nowrap;">
                                                        <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                            ToolTip="Save changes" OnClientClick="return ibReinsAggSaveChanges_OnClientClick(this)" />
                                                    </td>
                                                    <td style="width: 75px; white-space: nowrap;">
                                                        <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibReinsAggSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 20px; white-space: nowrap;">
                                                        <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                            ToolTip="Cancel changes" OnClientClick="return ibReinsAggCancelChanges_OnClientClick(this)" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibReinsAggCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap;" align="right" width="90px">
                                                        <asp:LinkButton ID="lnkReinsAggClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                                            OnClientClick="return lnkReinsAggClearFilter_OnClientClick(this)" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap;" align="right" width="65px">
                                                        <asp:LinkButton ID="lnkReinsAggShowFilter" runat="server" Text="Show Filter" ForeColor="White"
                                                            OnClientClick="return lnkReinsAggShowFilter_OnClientClick(this)" CommandName="ShowFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgReinsAggRefresh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn HeaderText="Type" DataField="rag_type" AutoPostBackOnFilter="True"
                                                DataType="System.String" FilterControlAltText="Filter rag_type column" SortExpression="rag_type"
                                                UniqueName="rag_type">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbType" runat="server" Width="90%" MarkFirstMatch="true"
                                                        OnClientSelectedIndexChanged="rcbType_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                        HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                        SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("rag_type").CurrentFilterValue %>'>
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Specific" Value="SPEC" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Aggregate" Value="AGG" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Risk Pool" Value="RISK" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbType" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbType_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("rag_type", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("rag_type", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <InsertItemTemplate>
                                                    <telerik:RadComboBox ID="rcbType" runat="server" Width="120px" MarkFirstMatch="true"
                                                        Filter="StartsWith" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                        OnClientKeyPressing="OnClientKeyPressing" TabIndex="1">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="Specific" Value="SPEC" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Aggregate" Value="AGG" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Risk Pool" Value="RISK" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblType" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= rag_type #
                                                </ClientItemTemplate>
                                                <ItemStyle Wrap="false" Width="150px" VerticalAlign="Top" HorizontalAlign="Left" />
                                                <HeaderStyle Width="150px" VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center"
                                                    Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Treaty Description" FilterControlAltText="Filter description column"
                                                UniqueName="description" FilterControlWidth="80%" AutoPostBackOnFilter="True"
                                                CurrentFilterFunction="StartsWith" DataField="description" SortExpression="description"
                                                DataType="System.String">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbTreatyDesc" runat="server" MarkFirstMatch="true" EnableLoadOnDemand="true"
                                                        AutoPostBack="false" OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                        HighlightTemplatedItems="true" Width="200px" DataValueField="try_id" TabIndex="2"
                                                        DropDownWidth="700px" DataTextField="description" AppendDataBoundItems="true"
                                                        OnClientItemsRequesting="rcbTreatyDesc_OnClientItemsRequesting" OnClientDropDownOpening="RadComboBox_OnClientDropDownOpening"
                                                        OnClientItemsRequested="RadComboBox_OnClientItemsRequested" OnClientDropDownClosed="rcbTreatyDesc_OnClientDropDownClosed">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" valign="top" style="width: 250px;">
                                                                        <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                    <td align="left" valign="top" style="width: 250px;">
                                                                        <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                                    </td>
                                                                    <td align="left" valign="top" style="width: 80px;">
                                                                        <asp:Label ID="lblHdrEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                        <asp:Label ID="lblHdrTermDate" runat="server" Text="Term Date"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" valign="top" style="width: 250px;">
                                                                     #= Attributes.description #
                                                                    </td>
                                                                    <td align="left" valign="top" style="width: 250px;">
                                                                     #= Attributes.name #
                                                                    </td>
                                                                    <td align="left" valign="top" style="width: 80px;">
                                                                     #= Attributes.effective_date #
                                                                    </td>
                                                                    <td align="left" valign="top">
                                                                     #= Attributes.termination_date #
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="ReinsuranceAgreement.aspx" Method="BindTreatyDesc">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblTryDesc" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Width="300px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                    Font-Bold="true" />
                                                <ItemStyle Width="300px" VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Eff Date" DataField="effective_date" FilterControlAltText="Filter effective_date column"
                                                SortExpression="effective_date" UniqueName="effective_date" AutoPostBackOnFilter="true"
                                                CurrentFilterFunction="EqualTo" FilterControlWidth="80%" DataType="System.DateTime">
                                                <FilterTemplate>
                                                    <telerik:RadDatePicker ID="rdpfilReinsEffDate" runat="server" Width="110px" DateInput-DateFormat="MM-dd-yyyy"
                                                        DatePopupButton-Visible="false">
                                                        <DateInput ID="diFilReinsEffDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                            ClientEvents-OnBlur="rdpfilReinsEffDate_OnBlur">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <script type="text/javascript">
                                                        function rdpfilReinsEffDate_OnBlur(sender, args) {
                                                            if (sender.get_value() != "") {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                tableView.filter("effective_date", date, "EqualTo");
                                                            }
                                                            else {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                var date = sender.get_selectedDate();
                                                                tableView.filter("effective_date", date, "NoFilter");
                                                            }
                                                        }
                                                    </script>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="true"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Term Date" DataField="termination_date" FilterControlAltText="Filter termination_date column"
                                                SortExpression="termination_date" UniqueName="termination_date" AutoPostBackOnFilter="True"
                                                CurrentFilterFunction="EqualTo" FilterControlWidth="80%" DataType="System.DateTime">
                                                <FilterTemplate>
                                                    <telerik:RadDatePicker ID="rdpfilReinsTermDate" runat="server" Width="110px" DateInput-DateFormat="MM-dd-yyyy"
                                                        DatePopupButton-Visible="false">
                                                        <DateInput ID="diFilReinsTermDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                            ClientEvents-OnBlur="rdpfilReinsTermDate_OnBlur">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <script type="text/javascript">
                                                        function rdpfilReinsTermDate_OnBlur(sender, args) {
                                                            if (sender.get_value() != "") {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                tableView.filter("termination_date", date, "EqualTo");
                                                            }
                                                            else {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                var date = sender.get_selectedDate();
                                                                tableView.filter("termination_date", date, "NoFilter");
                                                            }
                                                        }
                                                    </script>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="true"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Carrier Name" DataField="name" DataType="System.String"
                                                FilterControlAltText="Filter name column" SortExpression="name" UniqueName="name"
                                                AutoPostBackOnFilter="True" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblCarrierName" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCarrierName" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px"
                                                    Wrap="False" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                            </telerik:GridTemplateColumn>                                            
                                            <telerik:GridTemplateColumn HeaderText="Incurred Eff" DataField="incurred_effective_date"
                                                CurrentFilterFunction="EqualTo" FilterControlAltText="Filter incurred_effective_date column"
                                                SortExpression="incurred_effective_date" UniqueName="incurred_effective_date"
                                                AutoPostBackOnFilter="True" FilterControlWidth="80%" DataType="System.DateTime">
                                                <FilterTemplate>
                                                    <telerik:RadDatePicker ID="rdpfilIncEffDate" runat="server" Width="110px" DateInput-DateFormat="MM-dd-yyyy"
                                                        DatePopupButton-Visible="false">
                                                        <DateInput ID="diFilIncEffDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                            ClientEvents-OnBlur="rdpfilIncEffDate_OnBlur">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <script type="text/javascript">
                                                        function rdpfilIncEffDate_OnBlur(sender, args) {
                                                            if (sender.get_value() != "") {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                tableView.filter("incurred_effective_date", date, "EqualTo");
                                                            }
                                                            else {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                var date = sender.get_selectedDate();
                                                                tableView.filter("incurred_effective_date", date, "NoFilter");
                                                            }
                                                        }
                                                    </script>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpIncurredEff" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                        Width="100px">
                                                        <DateInput ID="diIncurredEff" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="3">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblIncEff" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvIncurredEff" runat="server" ControlToValidate="rdpIncurredEff"
                                                        ErrorMessage="Please select Incurred Eff" ForeColor="Red" Display="Dynamic" ValidationGroup="vgReins"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= incurred_effective_date #
                                                </ClientItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px"
                                                    Wrap="False" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Incurred Term" DataField="incurred_term_date"
                                                CurrentFilterFunction="EqualTo" FilterControlAltText="Filter incurred_term_date column"
                                                SortExpression="incurred_term_date" UniqueName="incurred_term_date" AutoPostBackOnFilter="True"
                                                FilterControlWidth="80%" DataType="System.DateTime">
                                                <FilterTemplate>
                                                    <telerik:RadDatePicker ID="rdpfilIncTermDate" runat="server" Width="110px" DateInput-DateFormat="MM-dd-yyyy"
                                                        DatePopupButton-Visible="false">
                                                        <DateInput ID="diFilIncTermDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                            ClientEvents-OnBlur="rdpfilIncTermDate_OnBlur">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <script type="text/javascript">
                                                        function rdpfilIncTermDate_OnBlur(sender, args) {
                                                            if (sender.get_value() != "") {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                tableView.filter("incurred_term_date", date, "EqualTo");
                                                            }
                                                            else {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                var date = sender.get_selectedDate();
                                                                tableView.filter("incurred_term_date", date, "NoFilter");
                                                            }
                                                        }
                                                    </script>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpIncurredTerm" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                        Width="100px">
                                                        <DateInput ID="diIncurredTerm" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="4">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblIncTerm" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvIncurredTerm" runat="server" ControlToValidate="rdpIncurredTerm"
                                                        ErrorMessage="Please select Incurred Term" ForeColor="Red" Display="Dynamic"
                                                        ValidationGroup="vgReins"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= incurred_term_date #
                                                </ClientItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px"
                                                    Wrap="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Paid Eff" DataField="paid_effective_date"
                                                CurrentFilterFunction="EqualTo" FilterControlAltText="Filter paid_effective_date column"
                                                SortExpression="paid_effective_date" UniqueName="paid_effective_date" AutoPostBackOnFilter="True"
                                                FilterControlWidth="80%" DataType="System.DateTime">
                                                <FilterTemplate>
                                                    <telerik:RadDatePicker ID="rdpfilPaidEffDate" runat="server" Width="110px" DateInput-DateFormat="MM-dd-yyyy"
                                                        DatePopupButton-Visible="false">
                                                        <DateInput ID="diFilPaidEffDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                            ClientEvents-OnBlur="rdpfilPaidEffDate_OnBlur">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <script type="text/javascript">
                                                        function rdpfilPaidEffDate_OnBlur(sender, args) {
                                                            if (sender.get_value() != "") {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                tableView.filter("paid_effective_date", date, "EqualTo");
                                                            }
                                                            else {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                var date = sender.get_selectedDate();
                                                                tableView.filter("paid_effective_date", date, "NoFilter");
                                                            }
                                                        }
                                                    </script>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpPaidEff" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                        Width="100px">
                                                        <DateInput ID="diPaidEff" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="5">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblPaEff" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvPaidEff" runat="server" ControlToValidate="rdpPaidEff"
                                                        ErrorMessage="Please select Paid Eff" ForeColor="Red" Display="Dynamic" ValidationGroup="vgReins">
                                                    </asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                               #= paid_effective_date #
                                                </ClientItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px"
                                                    Wrap="False" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Paid Term" DataField="paid_term_date" FilterControlAltText="Filter paid_term_date column"
                                                SortExpression="paid_term_date" UniqueName="paid_term_date" AutoPostBackOnFilter="True"
                                                CurrentFilterFunction="EqualTo" FilterControlWidth="80px" DataType="System.DateTime">
                                                <FilterTemplate>
                                                    <telerik:RadDatePicker ID="rdpfilPaidTermDate" runat="server" Width="110px" DateInput-DateFormat="MM-dd-yyyy"
                                                        DatePopupButton-Visible="false">
                                                        <DateInput ID="diFilPaidTermDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                            ClientEvents-OnBlur="rdpfilPaidTermDate_OnBlur">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <script type="text/javascript">
                                                        function rdpfilPaidTermDate_OnBlur(sender, args) {
                                                            if (sender.get_value() != "") {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                tableView.filter("paid_term_date", date, "EqualTo");
                                                            }
                                                            else {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                var date = sender.get_selectedDate();
                                                                tableView.filter("paid_term_date", date, "NoFilter");
                                                            }
                                                        }
                                                    </script>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpPaidTerm" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                        Width="100px">
                                                        <DateInput ID="diPaidTerm" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="6">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblPaTerm" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvPaidTerm" runat="server" ControlToValidate="rdpPaidTerm"
                                                        ErrorMessage="Please select Paid Term" ForeColor="Red" Display="Dynamic" ValidationGroup="vgReins">
                                                    </asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= paid_term_date #
                                                </ClientItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px"
                                                    Wrap="False" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Attach Point Calc Method" FilterControlAltText="Filter attach_point_calc_method column"
                                                UniqueName="attach_point_calc_method" AutoPostBackOnFilter="True" DataField="attach_point_calc_method"
                                                DataType="System.String" SortExpression="attach_point_calc_method">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbAttachPntCalc" runat="server" Width="90%" MarkFirstMatch="true"
                                                        Filter="StartsWith" OnClientSelectedIndexChanged="rcbAttachPntCalc_OnClientSelectedIndexChanged"
                                                        OnClientKeyPressing="OnClientKeyPressing" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("attach_point_calc_method").CurrentFilterValue %>'>
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="HEADCOUNT" Value="HEADCOUNT" />
                                                            <telerik:RadComboBoxItem runat="server" Text="BILLING" Value="BILLING" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbAttachPntCalc" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbAttachPntCalc_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("attach_point_calc_method", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("attach_point_calc_method", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbAttachPntCalc" runat="server" Width="90%" MarkFirstMatch="true"
                                                        Filter="StartsWith" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                        OnClientKeyPressing="OnClientKeyPressing" TabIndex="7">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="HEADCOUNT" Value="HEADCOUNT" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="BILLING" Value="BILLING" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= attach_point_calc_method #
                                                </ClientItemTemplate>
                                                <ItemStyle Wrap="false" Width="160px" VerticalAlign="Top" HorizontalAlign="Left" />
                                                <HeaderStyle Width="160px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                    Font-Bold="true" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="try_id" HeaderText="TryId" SortExpression="try_id"
                                                UniqueName="try_id">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbTryID" runat="server" Width="50px">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                    #= try_id#
                                                </ClientItemTemplate>
                                                <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center"></HeaderStyle>
                                                <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteReinsuranceAgreement">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <telerik:RadListBox ID="rlbReinsAggreement" runat="server" Style="display: none;">
                                </telerik:RadListBox>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadButton ID="rbCopy" runat="server" Text="Copy" ToolTip="Enter value for copy"
                                    AutoPostBack="false" OnClientClicking="rbCopy_OnClientClicking" Width="140px">
                                </telerik:RadButton>
                            </td>
                            <td>
                                <telerik:RadButton ID="rbBuildRepPeriods" runat="server" Text="Build Reporting Periods"
                                    OnClientClicking="rbBuildRepPeriods_OnClientClicking" AutoPostBack="false" Width="140px"
                                    ToolTip="Build Reporting Periods based upon Paid date range.">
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
                                <telerik:RadTabStrip ID="rtsReinsAgreement" runat="server" MultiPageID="rmpReinsAgreement"
                                    SelectedIndex="0" OnClientTabSelecting="rtsReinsAgreement_OnClientTabSelecting"
                                    OnClientTabSelected="rtsReinsAgreement_OnClientTabSelected">
                                    <Tabs>
                                        <telerik:RadTab Text="Plan Types" runat="server" PageViewID="rpvPlanTypes" Value="PLANTYPES"
                                            Selected="true">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Benefit Excls" runat="server" PageViewID="rpvBenefitExcls"
                                            Value="BENEFITEXCLS">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Aggregate" runat="server" PageViewID="rpvAggregate" Value="AGGREGATE">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Attachment Points" runat="server" PageViewID="rpvAttachmentPoints"
                                            Value="ATTACHMENTPOINTS">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Reporting Periods" runat="server" PageViewID="rpvReportingPeriods"
                                            Value="REPORTINGPERIODS">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Specific" runat="server" PageViewID="rpvSpecific" Value="SPECIFIC">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Risk Pool" runat="server" PageViewID="rpvRiskPool" Value="RISKPOOL">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Tiers" runat="server" PageViewID="rpvTiers" Value="TIERS">
                                        </telerik:RadTab>
                                    </Tabs>
                                </telerik:RadTabStrip>
                                <telerik:RadMultiPage ID="rmpReinsAgreement" runat="server" SelectedIndex="0" Width="100%">
                                    <telerik:RadPageView ID="rpvPlanTypes" runat="server" Width="100%">
                                        <table id="tblPlanTypes" runat="server">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgPlanTypes" runat="server" GridLines="None" AllowFilteringByColumn="true"
                                                        Width="750px" AllowSorting="true" PageSize="100">
                                                        <ValidationSettings ValidationGroup="vgPlans" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="rgRadGrid_OnGridCreated" OnCommand="rgPlanTypes_OnCommand"
                                                                OnBatchEditOpened="rgPlanTypes_OnBatchEditOpened" OnRowDataBound="rgPlanTypes_OnRowDataBound"
                                                                OnBatchEditOpening="rgPlanTypes_OnBatchEditOpening" OnBatchEditClosed="rgPlanTypes_OnBatchEditClosed"
                                                                OnBatchEditCellValueChanged="rgPlanTypes_OnBatchEditCellValueChanged" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="false" EditMode="Batch" CommandItemDisplay="Top"
                                                            AllowMultiColumnSorting="true" DataKeyNames="rpt_id" ClientDataKeyNames="rpt_id, pln_typ_id">
                                                            <NoRecordsTemplate>
                                                                <div style="text-align: center">
                                                                    No records to display
                                                                </div>
                                                            </NoRecordsTemplate>
                                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="MouseUp" />
                                                            <CommandItemTemplate>
                                                                <table id="tblCmndtemplate" runat="server" width="100%">
                                                                    <tr>
                                                                        <td width="20px">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Plan Type" CommandName="InitInsert" OnClientClick="return AddPlanType_Click(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap">
                                                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Plan Type" ForeColor="White"
                                                                                CommandName="InitInsert" OnClientClick="return AddPlanType_Click(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                                                ToolTip="Save changes" OnClientClick="return ibPlanTypeSaveChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="width: 75px; white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibPlanTypeSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                                ToolTip="Cancel changes" OnClientClick="return ibPlanTypeCancelChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibPlanTypeCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right" width="88%">
                                                                            <asp:LinkButton ID="lnkPlanClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                                                                OnClientClick="return lnkPlanTypesClearFilter_OnClientClick(this)" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right" width="80%">
                                                                            <asp:LinkButton ID="lnkPlanShowFilter" runat="server" Text="Show Filter" ForeColor="White"
                                                                                OnClientClick="return lnkPlanTypesShowFilter_OnClientClick(this)" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="95%" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgPlanTypeRefresh_OnClientClick(this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridTemplateColumn HeaderText="Code" FilterControlAltText="Filter pln_typ_code column"
                                                                    UniqueName="pln_typ_code" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="StartsWith" DataType="System.String" DataField="pln_typ_code"
                                                                    SortExpression="pln_typ_code">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbPTCode" runat="server" MarkFirstMatch="true" TabIndex="11"
                                                                            EnableLoadOnDemand="true" OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                                            HighlightTemplatedItems="true" Width="200px" DropDownWidth="400px" DataTextField="pln_typ_code"
                                                                            DataValueField="pln_typ_id" AppendDataBoundItems="true" OnClientItemsRequesting="rcbPTCode_OnClientItemsRequesting"
                                                                            OnClientDropDownOpening="RadComboBox_OnClientDropDownOpening" OnClientItemsRequested="RadComboBox_OnClientItemsRequested"
                                                                            OnClientDropDownClosed="rcbPTCode_OnClientDropDownClosed">
                                                                            <HeaderTemplate>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td align="left" valign="top" style="width: 150px;">
                                                                                            <asp:Label ID="lblHdrPlnCode" runat="server" Text="Code"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" valign="top">
                                                                                            <asp:Label ID="lblHdrPlnDesc" runat="server" Text="Description"></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </HeaderTemplate>
                                                                            <ClientItemTemplate>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td align="left" valign="top" style="width: 150px;">
                                                                                            #= Attributes.pln_typ_code #
                                                                                        </td>
                                                                                        <td align="left" valign="top">
                                                                                            #= Attributes.description #
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </ClientItemTemplate>
                                                                            <WebServiceSettings Path="ReinsuranceAgreement.aspx" Method="BindPlanCode">
                                                                            </WebServiceSettings>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblRFVCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvPlanCode" runat="server" ControlToValidate="rcbPTCode"
                                                                            ErrorMessage="Please select Code" ForeColor="Red" Display="Dynamic" ValidationGroup="vgPlans"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= pln_typ_code #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false"
                                                                        Font-Bold="true" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Description" DataField="description" DataType="System.String"
                                                                    FilterControlAltText="Filter description column" SortExpression="description"
                                                                    CurrentFilterFunction="StartsWith" UniqueName="description" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="90%">
                                                                    <EditItemTemplate>
                                                                        <asp:Label ID="lblPTDescription" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblPTDescription" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="pln_typ_id" HeaderText="PlnTypID" SortExpression="pln_typ_id"
                                                                    UniqueName="pln_typ_id">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbPlnTypId" runat="server" Width="50px">
                                                                        </telerik:RadTextBox>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= pln_typ_id#
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center"></HeaderStyle>
                                                                    <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeletePlanTypes">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <telerik:RadListBox ID="rlbPlanTypes" runat="server" Style="display: none;">
                                                    </telerik:RadListBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvBenefitExcls" runat="server" Width="100%">
                                        <table id="tblBenefitExcls" runat="server">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgBenefitExcls" runat="server" GridLines="None" AllowFilteringByColumn="true"
                                                        Width="750px" AllowSorting="true" PageSize="100">
                                                        <ValidationSettings ValidationGroup="vgBenefit" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="rgRadGrid_OnGridCreated" OnCommand="rgBenefitExcls_OnCommand"
                                                                OnBatchEditOpened="rgBenefitExcls_OnBatchEditOpened" OnBatchEditClosed="rgBenefitExcls_OnBatchEditClosed"
                                                                OnBatchEditOpening="rgBenefitExcls_OnBatchEditOpening" OnRowDataBound="rgBenefitExcls_OnRowDataBound"
                                                                OnBatchEditCellValueChanged="rgBenefitExcls_OnBatchEditCellValueChanged" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="false" EditMode="Batch" CommandItemDisplay="Top"
                                                            AllowMultiColumnSorting="true" DataKeyNames="rbe_id" ClientDataKeyNames="rbe_id, ben_id">
                                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="MouseUp" />
                                                            <NoRecordsTemplate>
                                                                <div style="text-align: center">
                                                                    No records to display
                                                                </div>
                                                            </NoRecordsTemplate>
                                                            <CommandItemTemplate>
                                                                <table id="tblCmndtemplate" runat="server" width="100%">
                                                                    <tr>
                                                                        <td width="1%">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                CommandName="InitInsert" OnClientClick="return AddBenefitRecord_Click(this);"
                                                                                ToolTip="Add Benefit Code" />
                                                                        </td>
                                                                        <td style="white-space: nowrap; width: 5%;">
                                                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Benefit Code" ForeColor="White"
                                                                                CommandName="InitInsert" OnClientClick="return AddBenefitRecord_Click(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                                                ToolTip="Save changes" OnClientClick="return ibBenefitSaveChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="width: 75px; white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibBenefitSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                                ToolTip="Cancel changes" OnClientClick="return ibBenefitCancelChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibBenefitCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right" width="88%">
                                                                            <asp:LinkButton ID="lnkBenefitClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                                                                OnClientClick="return lnkBenefitClearFilter_OnClientClick(this)" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right" width="80%">
                                                                            <asp:LinkButton ID="lnkBenefitShowFilter" runat="server" Text="Show Filter" ForeColor="White"
                                                                                OnClientClick="return lnkBenefitShowFilter_OnClientClick(this)" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="95%" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgBenefitRefresh_OnClientClick(this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridTemplateColumn HeaderText="Benefit Code" FilterControlAltText="Filter ben_code column"
                                                                    UniqueName="ben_code" FilterControlWidth="80%" AutoPostBackOnFilter="true" DataField="ben_code"
                                                                    CurrentFilterFunction="StartsWith" SortExpression="ben_code" DataType="System.String">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbBenefitCode" runat="server" MarkFirstMatch="true" EnableLoadOnDemand="true"
                                                                            OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                                            HighlightTemplatedItems="true" Width="200px" TabIndex="21" DataValueField="ben_id"
                                                                            DropDownWidth="400px" DataTextField="ben_code" AppendDataBoundItems="true" OnClientItemsRequesting="rcbBenefitCode_OnClientItemsRequesting"
                                                                            OnClientItemsRequested="RadComboBox_OnClientItemsRequested" OnClientDropDownClosed="rcbBenefitCode_OnClientDropDownClosed"
                                                                            OnClientDropDownOpening="RadComboBox_OnClientDropDownOpening">
                                                                            <HeaderTemplate>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td align="left" valign="top" style="width: 150px;">
                                                                                            <asp:Label ID="lblHdrBenCode" runat="server" Text="Code"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" valign="top">
                                                                                            <asp:Label ID="lblHdrBenDesc" runat="server" Text="Description"></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </HeaderTemplate>
                                                                            <ClientItemTemplate>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td align="left" valign="top" style="width: 150px;">
                                                                                            #= Attributes.ben_code #
                                                                                        </td>
                                                                                        <td align="left" valign="top">
                                                                                            #= Attributes.description #
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </ClientItemTemplate>
                                                                            <WebServiceSettings Path="ReinsuranceAgreement.aspx" Method="BindBenefitCode">
                                                                            </WebServiceSettings>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblRFVBenCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvBenCode" runat="server" ControlToValidate="rcbBenefitCode"
                                                                            ErrorMessage="Please select Benefit Code" ForeColor="Red" Display="Dynamic" ValidationGroup="vgBenefit"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= ben_code #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Description" DataField="description" FilterControlAltText="Filter description column"
                                                                    SortExpression="description" UniqueName="description" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="StartsWith" DataType="System.String" FilterControlWidth="90%">
                                                                    <EditItemTemplate>
                                                                        <asp:Label ID="lblBenDescription" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblBenDescription" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="ben_id" HeaderText="BenID" SortExpression="ben_id"
                                                                    UniqueName="ben_id">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbBenId" runat="server" Width="50px">
                                                                        </telerik:RadTextBox>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= ben_id#
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center"></HeaderStyle>
                                                                    <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteBenefitExcls">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <telerik:RadListBox ID="rlbBenefitExcls" runat="server" Style="display: none;">
                                                    </telerik:RadListBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvAggregate" runat="server" Width="100%">
                                        <table id="tblAggregate" runat="server" width="100%" style="table-layout: fixed">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgAggregate" runat="server" GridLines="None" AllowFilteringByColumn="true"
                                                        Width="100%" AllowSorting="true" PageSize="100">
                                                        <GroupingSettings CaseSensitive="false" />
                                                        <ValidationSettings ValidationGroup="vgAggregate" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="rgRadGrid_OnGridCreated" OnCommand="rgAggregate_OnCommand"
                                                                OnBatchEditClosed="rgAggregate_OnBatchEditClosed" OnBatchEditCellValueChanged="rgAggregate_OnBatchEditCellValueChanged"
                                                                OnBatchEditOpened="rgAggregate_OnBatchEditOpened" OnBatchEditOpening="rgAggregate_OnBatchEditOpening"
                                                                OnBatchEditClosing="rgAggregate_OnBatchEditClosing" OnRowDataBound="rgAggregate_OnRowDataBound" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="100px" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="false" EditMode="Batch" CommandItemDisplay="Top"
                                                            DataKeyNames="rcv_id" ClientDataKeyNames="rcv_id, rag_id, rep_loc_id, rcv_type, minimum_attachment_point_pct, rep_loc_code, maximum_benefit, reporting_threshold_percent, accommodation_flag, terminal_liability_flag"
                                                            AllowMultiColumnSorting="true">
                                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="MouseUp" />
                                                            <NoRecordsTemplate>
                                                                <div style="text-align: center">
                                                                    No records to display
                                                                </div>
                                                            </NoRecordsTemplate>
                                                            <CommandItemTemplate>
                                                                <table id="tblCmndtemplate" runat="server" width="100%">
                                                                    <tr>
                                                                        <td width="20px">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                CommandName="InitInsert" OnClientClick="return AddAggregateRecord_Click(this);"
                                                                                ToolTip="Add Aggregate" />
                                                                        </td>
                                                                        <td style="white-space: nowrap; width: 80px;">
                                                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Aggregate" ForeColor="White"
                                                                                CommandName="InitInsert" OnClientClick="return AddAggregateRecord_Click(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                                                ToolTip="Save changes" OnClientClick="return ibAggregateSaveChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="width: 75px; white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibAggregateSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                                ToolTip="Cancel changes" OnClientClick="return ibAggregateCancelChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibAggregateCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right" width="90px">
                                                                            <asp:LinkButton ID="lnkAggregateClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                                                                OnClientClick="return lnkAggregateClearFilter_OnClientClick(this)" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right" width="65px">
                                                                            <asp:LinkButton ID="lnkAggregateShowFilter" runat="server" Text="Show Filter" ForeColor="White"
                                                                                OnClientClick="return lnkAggregateShowFilter_OnClientClick(this)" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgAggregateRefresh_OnClientClick(this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridTemplateColumn HeaderText="Min Attach Pt %" DataField="minimum_attachment_point_pct"
                                                                    DataType="System.Decimal" FilterControlAltText="Filter minimum_attachment_point_pct column"
                                                                    CurrentFilterFunction="EqualTo" SortExpression="minimum_attachment_point_pct"
                                                                    UniqueName="minimum_attachment_point_pct" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbMinAttach" runat="server" TabIndex="31" NumberFormat-DecimalDigits="3"
                                                                            NumberFormat-GroupSeparator="" Width="90%" IncrementSettings-InterceptArrowKeys="false"
                                                                            IncrementSettings-InterceptMouseWheel="false" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:RangeValidator ID="rvMinAttach" runat="server" MinimumValue="-999.999" MaximumValue="999.999"
                                                                            Display="Dynamic" ControlToValidate="rntbMinAttach" ValidationGroup="vgAggregate"
                                                                            ForeColor="Red" Type="Double" Text="<br/>Field must be of form 999.999">
                                                                        </asp:RangeValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblAggMinAttachPoint" runat="server" SkinID="NoBold">
                                                                        </asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="true" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Location" FilterControlAltText="Filter rep_loc_code column"
                                                                    UniqueName="rep_loc_code" FilterControlWidth="90%" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="StartsWith" DataField="rep_loc_code" SortExpression="rep_loc_code"
                                                                    DataType="System.String">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbRepLocation" runat="server" EnableLoadOnDemand="true"
                                                                            AutoPostBack="false" OnClientKeyPressing="OnClientKeyPressing" TabIndex="32"
                                                                            MarkFirstMatch="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                                            DataValueField="rep_loc_id" Width="180px" DropDownWidth="650px" DataTextField="rep_loc_code"
                                                                            AppendDataBoundItems="true" OnClientItemsRequesting="rcbRepLocation_OnClientItemsRequesting"
                                                                            OnClientItemsRequested="RadComboBox_OnClientItemsRequested" OnClientDropDownClosed="rcbRepLocation_OnClientDropDownClosed"
                                                                            OnClientDropDownOpening="RadComboBox_OnClientDropDownOpening">
                                                                            <HeaderTemplate>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td align="left" valign="top" style="width: 150px;">
                                                                                            <asp:Label ID="lblHdrRepCode" runat="server" Text="Location"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" valign="top" style="width: 200px;">
                                                                                            <asp:Label ID="lblHdrRepDesc" runat="server" Text="Description"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" valign="top" style="width: 150px;">
                                                                                            <asp:Label ID="lblHdrGrpNum" runat="server" Text="Group"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" valign="top">
                                                                                            <asp:Label ID="lblHdrGrpName" runat="server" Text="Name"></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </HeaderTemplate>
                                                                            <ClientItemTemplate>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td align="left" valign="top" style="width: 150px;">
                                                                                            #= Attributes.rep_loc_code #
                                                                                        </td>
                                                                                        <td align="left" valign="top" style="width: 200px;">
                                                                                            #= Attributes.description #
                                                                                        </td>
                                                                                        <td align="left" valign="top" style="width: 150px;">
                                                                                            #= Attributes.grp_num #
                                                                                        </td>
                                                                                        <td align="left" valign="top">
                                                                                            #= Attributes.name #
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </ClientItemTemplate>
                                                                            <WebServiceSettings Path="ReinsuranceAgreement.aspx" Method="BindAggRepLoc">
                                                                            </WebServiceSettings>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblRFVRepLocAggCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvAggLocation" runat="server" ControlToValidate="rcbRepLocation"
                                                                            ErrorMessage="Please select Location" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAggregate"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= rep_loc_code #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Description" DataField="description" FilterControlAltText="Filter description column"
                                                                    SortExpression="description" UniqueName="description" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="StartsWith" DataType="System.String" FilterControlWidth="80%">
                                                                    <EditItemTemplate>
                                                                        <asp:Label ID="lblAggRepDescription" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblAggRepDescription" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Max Benefit" DataField="maximum_benefit"
                                                                    DataType="System.Decimal" FilterControlAltText="Filter maximum_benefit column"
                                                                    CurrentFilterFunction="EqualTo" SortExpression="maximum_benefit" UniqueName="maximum_benefit"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbMaxBenefit" runat="server" TabIndex="33" Type="Number"
                                                                            NumberFormat-DecimalDigits="2" NumberFormat-GroupSeparator="" IncrementSettings-InterceptArrowKeys="false"
                                                                            IncrementSettings-InterceptMouseWheel="false" Width="85%" Style="text-align: right;"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblrfvMaxBenefit" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvMaxBenefitt" runat="server" ControlToValidate="rntbMaxBenefit"
                                                                            ErrorMessage="Please enter Max Benefit" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAggregate"></asp:RequiredFieldValidator>
                                                                        <asp:RangeValidator ID="rvMaxBenefit" runat="server" MinimumValue="-9999999999.99"
                                                                            MaximumValue="9999999999.99" Display="Dynamic" ControlToValidate="rntbMaxBenefit"
                                                                            ValidationGroup="vgAggregate" ForeColor="Red" Type="Currency" Text="Must be in range -9999999999.99 to 9999999999.99">
                                                                        </asp:RangeValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= maximum_benefit #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" Wrap="true" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Reporting Threshold %" DataField="reporting_threshold_percent"
                                                                    DataType="System.Decimal" FilterControlAltText="Filter reporting_threshold_percent column"
                                                                    CurrentFilterFunction="EqualTo" SortExpression="reporting_threshold_percent"
                                                                    UniqueName="reporting_threshold_percent" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbRepThreshold" runat="server" TabIndex="34" NumberFormat-DecimalDigits="3"
                                                                            NumberFormat-GroupSeparator="" Width="90%" IncrementSettings-InterceptArrowKeys="false"
                                                                            IncrementSettings-InterceptMouseWheel="false" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblRfvRepThreshold" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRepThreshold" runat="server" ControlToValidate="rntbRepThreshold"
                                                                            ErrorMessage="Please enter Reporting Threshold %" ForeColor="Red" Display="Dynamic"
                                                                            ValidationGroup="vgAggregate"></asp:RequiredFieldValidator>
                                                                        <asp:RangeValidator ID="rvRepThreshold" runat="server" MinimumValue="-999.999" MaximumValue="999.999"
                                                                            Display="Dynamic" ControlToValidate="rntbRepThreshold" ValidationGroup="vgAggregate"
                                                                            ForeColor="Red" Type="Double" Text="<br/>Field must be of form 999.999">
                                                                        </asp:RangeValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= reporting_threshold_percent #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="true" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Agg Accomodation?" DataField="accommodation_flag"
                                                                    FilterControlAltText="Filter accommodation_flag column" SortExpression="accommodation_flag"
                                                                    UniqueName="accommodation_flag">
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbAggAccomodation" runat="server" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                                                            MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("accommodation_flag").CurrentFilterValue %>'
                                                                            Width="80%" OnClientSelectedIndexChanged="rcbAggAccomodation_OnClientSelectedIndexChanged"
                                                                            ChangeTextOnKeyBoardNavigation="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbAggAccomodation" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbAggAccomodation_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() != "All")
                                                                                        tableView.filter("accommodation_flag", args.get_item().get_value(), "EqualTo");
                                                                                    else
                                                                                        tableView.filter("accommodation_flag", args.get_item().get_value(), "NoFilter");
                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <asp:CheckBox ID="cbAccFlag" runat="server" TabIndex="35" CssClass="SmallCheckbox" />
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbAccFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Terminal Liability?" DataField="terminal_liability_flag"
                                                                    FilterControlAltText="Filter terminal_liability_flag column" SortExpression="terminal_liability_flag"
                                                                    UniqueName="terminal_liability_flag">
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbTerminalLiability" runat="server" Filter="StartsWith"
                                                                            OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("terminal_liability_flag").CurrentFilterValue %>'
                                                                            Width="80%" OnClientSelectedIndexChanged="rcbTerminalLiability_OnClientSelectedIndexChanged"
                                                                            ChangeTextOnKeyBoardNavigation="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbTerminalLiability" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbTerminalLiability_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() != "All")
                                                                                        tableView.filter("terminal_liability_flag", args.get_item().get_value(), "EqualTo");
                                                                                    else
                                                                                        tableView.filter("terminal_liability_flag", args.get_item().get_value(), "NoFilter");
                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <asp:CheckBox ID="cbTerminalFlag" runat="server" TabIndex="36" CssClass="SmallCheckbox" />
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="cbTerminalFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="rep_loc_id" HeaderText="RepLocId" SortExpression="rep_loc_id"
                                                                    UniqueName="rep_loc_id">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbRepLocID" runat="server" Width="50px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                                                        </telerik:RadTextBox>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= rep_loc_id #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center"></HeaderStyle>
                                                                    <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteAggregate">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <telerik:RadListBox ID="rlbAggregate" runat="server" Style="display: none">
                                                    </telerik:RadListBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvAttachmentPoints" runat="server" Width="100%">
                                        <table id="tblAttachmentPoints" runat="server" width="100%" style="table-layout: fixed">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgAttachmentPoints" runat="server" Width="100%" AllowFilteringByColumn="true"
                                                        AllowPaging="true" PageSize="100" AllowSorting="true" AllowAutomaticDeletes="true">
                                                        <GroupingSettings CaseSensitive="false" />
                                                        <ValidationSettings ValidationGroup="vgAttachPoints" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                            <ClientEvents OnGridCreated="rgRadGrid_OnGridCreated" OnCommand="rgAttachmentPoints_OnCommand"
                                                                OnBatchEditCellValueChanged="rgAttachmentPoints_OnBatchEditCellValueChanged"
                                                                OnBatchEditClosed="rgAttachmentPoints_OnBatchEditClosed" OnRowDataBound="rgAttachmentPoints_OnRowDataBound"
                                                                OnBatchEditOpened="rgAttachmentPoints_OnBatchEditOpened" OnBatchEditOpening="rgAttachmentPoints_OnBatchEditOpening" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" EditMode="Batch"
                                                            AllowMultiColumnSorting="true" DataKeyNames="rap_id" ClientDataKeyNames="rap_id,amount">
                                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="MouseUp" />
                                                            <CommandItemTemplate>
                                                                <table width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Attachment Point" OnClientClick="return AddAttachPoint_Click(this)" />
                                                                        </td>
                                                                        <td style="white-space: nowrap; width: 80px;">
                                                                            <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Attachment Point" OnClientClick="return AddAttachPoint_Click(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                                                ToolTip="Save changes" OnClientClick="return ibAttchPointSaveChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="white-space: nowrap; width: 75px;">
                                                                            <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibAttchPointSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                                ToolTip="Cancel changes" OnClientClick="return ibAttchPointCancelChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibAttchPointCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="90px" style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkAttachClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkAttchPointClearFilter_OnClientClick(this)"
                                                                                CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="65px" style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkAttachShowHideFilter" runat="server" Text="Show Filter" OnClientClick="return lnkAttchPointShowFilter_OnClientClick(this)"
                                                                                CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                OnClientClick="return imgAttchPointRefresh_OnClientClick(this);" Width="18px"
                                                                                Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <NoRecordsTemplate>
                                                                <div style="text-align: center">
                                                                    No records to display
                                                                </div>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridTemplateColumn HeaderText="Location" FilterControlWidth="65%" AutoPostBackOnFilter="true"
                                                                    DataField="rep_loc_code" FilterControlAltText="Filter rep_loc_code column" SortExpression="rep_loc_code"
                                                                    UniqueName="rep_loc_code" CurrentFilterFunction="StartsWith">
                                                                    <InsertItemTemplate>
                                                                        <asp:Label ID="lblLocation" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </InsertItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= rep_loc_code #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="120px"
                                                                        Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Width="120px" HorizontalAlign="Left" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Plan Type" FilterControlWidth="65%" AutoPostBackOnFilter="true"
                                                                    DataField="pln_typ_code" FilterControlAltText="Filter pln_typ_code column" SortExpression="pln_typ_code"
                                                                    UniqueName="pln_typ_code" CurrentFilterFunction="StartsWith">
                                                                    <InsertItemTemplate>
                                                                        <asp:Label ID="lblPlanType" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </InsertItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= pln_typ_code #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="120px"
                                                                        Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Width="120px" HorizontalAlign="Left" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Plan Num" FilterControlWidth="65%" AutoPostBackOnFilter="true"
                                                                    DataField="pln_num" FilterControlAltText="Filter pln_num column" SortExpression="pln_num"
                                                                    UniqueName="pln_num" CurrentFilterFunction="StartsWith">
                                                                    <InsertItemTemplate>
                                                                        <asp:Label ID="lblPlanNum" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </InsertItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= pln_num #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="120px"
                                                                        Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Width="120px" HorizontalAlign="Left" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Cov" FilterControlWidth="65%" AutoPostBackOnFilter="true"
                                                                    DataField="cvg_typ_code" FilterControlAltText="Filter cvg_typ_code column" SortExpression="cvg_typ_code"
                                                                    UniqueName="cvg_typ_code" CurrentFilterFunction="StartsWith">
                                                                    <InsertItemTemplate>
                                                                        <asp:Label ID="lblCov" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </InsertItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= cvg_typ_code #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="120px"
                                                                        Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Width="120px" HorizontalAlign="Left" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Attach Point" FilterControlWidth="65%" AutoPostBackOnFilter="true"
                                                                    DataField="amount" FilterControlAltText="Filter amount column" SortExpression="amount"
                                                                    CurrentFilterFunction="EqualTo" UniqueName="amount">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbAttachPoint" NumberFormat-DecimalDigits="2" runat="server"
                                                                            IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                                            MaxLength="10" EnabledStyle-HorizontalAlign="Right" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblRfvAttachPoint" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvAttachPoint" runat="server" ControlToValidate="rntbAttachPoint"
                                                                            ValidationGroup="vgAttachPoints" Display="Dynamic" ErrorMessage="Please enter Attach Point"
                                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                                        <asp:RangeValidator ID="rvAmount" runat="server" MinimumValue="-999999.99" MaximumValue="999999.99"
                                                                            Display="Dynamic" ControlToValidate="rntbAttachPoint" ValidationGroup="vgAttachPoints"
                                                                            ForeColor="Red" Type="Double" Text="Field must be of form 999999.99">
                                                                        </asp:RangeValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= amount #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="140px"
                                                                        Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Width="140px" HorizontalAlign="Right" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Location Description" FilterControlWidth="80%"
                                                                    AutoPostBackOnFilter="true" DataField="rep_loc_desc" FilterControlAltText="Filter rep_loc_desc column"
                                                                    SortExpression="rep_loc_desc" UniqueName="rep_loc_desc" CurrentFilterFunction="StartsWith">
                                                                    <InsertItemTemplate>
                                                                        <asp:Label ID="lblRepLocDesc" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </InsertItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= rep_loc_desc #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="250px"
                                                                        Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Width="250px" HorizontalAlign="Left" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Plan Description" FilterControlWidth="80%"
                                                                    AutoPostBackOnFilter="true" DataField="plan_desc" FilterControlAltText="Filter plan_desc column"
                                                                    SortExpression="plan_desc" UniqueName="plan_desc" CurrentFilterFunction="StartsWith">
                                                                    <InsertItemTemplate>
                                                                        <asp:Label ID="lblPlanDesc" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </InsertItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= plan_desc #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="250px"
                                                                        Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Width="250px" HorizontalAlign="Left" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Plan Eff" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                                    DataField="effective_date" FilterControlAltText="Filter effective_date column"
                                                                    CurrentFilterFunction="EqualTo" DataType="System.DateTime" SortExpression="effective_date"
                                                                    UniqueName="effective_date">
                                                                    <FilterTemplate>
                                                                        <telerik:RadDatePicker ID="rdpfilPlanEffDate" runat="server" Width="110px" DateInput-DateFormat="MM-dd-yyyy"
                                                                            DatePopupButton-Visible="false">
                                                                            <DateInput ID="diFilPlanEffDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                                                ClientEvents-OnBlur="rdpfilPlanEffDate_OnBlur">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <script type="text/javascript">
                                                                            function rdpfilPlanEffDate_OnBlur(sender, args) {
                                                                                if (sender.get_value() != "") {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                                    tableView.filter("effective_date", date, "EqualTo");
                                                                                }
                                                                                else {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    var date = sender.get_selectedDate();
                                                                                    tableView.filter("effective_date", date, "NoFilter");
                                                                                }
                                                                            }
                                                                        </script>
                                                                    </FilterTemplate>
                                                                    <InsertItemTemplate>
                                                                        <asp:Label ID="lblPlanEff" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </InsertItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= effective_date #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="110px"
                                                                        Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Width="110px" HorizontalAlign="Center" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Plan Term" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                                    DataField="termination_date" FilterControlAltText="Filter termination_date column"
                                                                    CurrentFilterFunction="EqualTo" DataType="System.DateTime" SortExpression="termination_date"
                                                                    UniqueName="termination_date">
                                                                    <FilterTemplate>
                                                                        <telerik:RadDatePicker ID="rdpfilPlanTermDate" runat="server" Width="110px" DateInput-DateFormat="MM-dd-yyyy"
                                                                            DatePopupButton-Visible="false">
                                                                            <DateInput ID="diFilPlanTermDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                                                ClientEvents-OnBlur="rdpfilPlanTermDate_OnBlur">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <script type="text/javascript">
                                                                            function rdpfilPlanTermDate_OnBlur(sender, args) {
                                                                                if (sender.get_value() != "") {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                                    tableView.filter("termination_date", date, "EqualTo");
                                                                                }
                                                                                else {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    var date = sender.get_selectedDate();
                                                                                    tableView.filter("termination_date", date, "NoFilter");
                                                                                }
                                                                            }
                                                                        </script>
                                                                    </FilterTemplate>
                                                                    <InsertItemTemplate>
                                                                        <asp:Label ID="lblPlanTerm" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </InsertItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= termination_date #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="110px"
                                                                        Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Width="110px" HorizontalAlign="Center" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Cov Description" FilterControlWidth="90%"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" DataField="cvg_typ_desc"
                                                                    FilterControlAltText="Filter cvg_typ_desc column" SortExpression="cvg_typ_desc"
                                                                    UniqueName="cvg_typ_desc">
                                                                    <InsertItemTemplate>
                                                                        <asp:Label ID="lblCovDesc" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </InsertItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= cvg_typ_desc #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="300px"
                                                                        Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Width="300px" HorizontalAlign="Left" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn FilterControlWidth="0%" DataField="rep_loc_id" FilterControlAltText="Filter rep_loc_id column"
                                                                    SortExpression="rep_loc_id" UniqueName="rep_loc_id">
                                                                    <InsertItemTemplate>
                                                                        <asp:Label ID="lblRepLocID" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </InsertItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= rep_loc_id #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Width="0px" HorizontalAlign="Left" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn FilterControlWidth="0%" DataField="pln_cvg_id" FilterControlAltText="Filter pln_cvg_id column"
                                                                    SortExpression="pln_cvg_id" UniqueName="pln_cvg_id">
                                                                    <InsertItemTemplate>
                                                                        <asp:Label ID="lblPlnCvgID" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </InsertItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= pln_cvg_id #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Width="0px" HorizontalAlign="Left" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteAttachPoints">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <telerik:RadListBox ID="rlbAttachPoints" runat="server" Style="display: none">
                                                    </telerik:RadListBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvReportingPeriods" runat="server" Width="100%">
                                        <table id="tblRepPeriods" runat="server" width="100%">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgRepPeriods" runat="server" AllowFilteringByColumn="true" AllowSorting="true"
                                                        Width="850px" PageSize="100">
                                                        <GroupingSettings CaseSensitive="false" />
                                                        <ValidationSettings ValidationGroup="vgRepPeriods" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="rgRadGrid_OnGridCreated" OnCommand="rgRepPeriods_OnCommand"
                                                                OnBatchEditClosed="rgRepPeriods_OnBatchEditClosed" OnBatchEditOpened="rgRepPeriods_OnBatchEditOpened"
                                                                OnBatchEditOpening="rgRepPeriods_OnBatchEditOpening" OnRowDataBound="rgRepPeriods_OnRowDataBound"
                                                                OnBatchEditCellValueChanged="rgRepPeriods_OnBatchEditCellValueChanged" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="false" EditMode="Batch" CommandItemDisplay="Top"
                                                            DataKeyNames="rrp_id" ClientDataKeyNames="rrp_id, display_order, start_date, end_date, description"
                                                            AllowMultiColumnSorting="true">
                                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="MouseUp" />
                                                            <CommandItemTemplate>
                                                                <table id="tblCmndtemplate" runat="server" width="100%">
                                                                    <tr>
                                                                        <td width="1%">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                CommandName="InitInsert" ToolTip="Add Reporting Period" OnClientClick="return AddRepPeriodRecord_Click(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap; width: 5%;">
                                                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Reporting Period"
                                                                                ForeColor="White" CommandName="InitInsert" OnClientClick="return AddRepPeriodRecord_Click(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                                                ToolTip="Save changes" OnClientClick="return ibRepPeriodSaveChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="width: 75px; white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibRepPeriodSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                                ToolTip="Cancel changes" OnClientClick="return ibRepPeriodCancelChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibRepPeriodCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right" width="88%">
                                                                            <asp:LinkButton ID="lnkRPeriodsClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                                                                OnClientClick="return lnkRepPeriodClearFilter_OnClientClick(this)" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right" width="80%">
                                                                            <asp:LinkButton ID="lnkRPeriodsShowFilter" runat="server" Text="Show Filter" ForeColor="White"
                                                                                OnClientClick="return lnkRepPeriodShowFilter_OnClientClick(this)" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="95%" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRepPeriodRefresh_OnClientClick(this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <NoRecordsTemplate>
                                                                <div style="text-align: center">
                                                                    No records to display
                                                                </div>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridTemplateColumn DataField="display_order" FilterControlAltText="Filter display_order column"
                                                                    HeaderText="Display Order" SortExpression="display_order" UniqueName="display_order"
                                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="85%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbDisplayOrder" runat="server" TabIndex="61" NumberFormat-GroupSeparator=""
                                                                            NumberFormat-DecimalDigits="0" Width="80%" IncrementSettings-InterceptArrowKeys="false"
                                                                            IncrementSettings-InterceptMouseWheel="false" Style="text-align: right;" MaxLength="10"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" EnabledStyle-HorizontalAlign="Right">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblRFVDisplay" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvDisplay" runat="server" ControlToValidate="rntbDisplayOrder"
                                                                            ErrorMessage="Please enter Display Order" ForeColor="Red" Display="Dynamic" ValidationGroup="vgRepPeriods">
                                                                        </asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= display_order #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Start Date" DataField="start_date" FilterControlAltText="Filter start_date column"
                                                                    SortExpression="start_date" UniqueName="start_date" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="EqualTo" DataType="System.DateTime" FilterControlWidth="85%">
                                                                    <FilterTemplate>
                                                                        <telerik:RadDatePicker ID="rdpfilStartDate" runat="server" Width="110px" DateInput-DateFormat="MM-dd-yyyy"
                                                                            DatePopupButton-Visible="false">
                                                                            <DateInput ID="diFilStartDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                                                ClientEvents-OnBlur="rdpfilStartDate_OnBlur">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <script type="text/javascript">
                                                                            function rdpfilStartDate_OnBlur(sender, args) {
                                                                                if (sender.get_value() != "") {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                                    tableView.filter("start_date", date, "EqualTo");
                                                                                }
                                                                                else {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    var date = sender.get_selectedDate();
                                                                                    tableView.filter("start_date", date, "NoFilter");
                                                                                }
                                                                            }
                                                                        </script>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <telerik:RadDatePicker ID="rdpStartDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                            Width="85%">
                                                                            <DateInput ID="diStart" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                TabIndex="62">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <asp:Label ID="lblrfvStrt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvStartDate" runat="server" ControlToValidate="rdpStartDate"
                                                                            ErrorMessage="Please select Start Date" ForeColor="Red" Display="Dynamic" ValidationGroup="vgRepPeriods">
                                                                        </asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= start_date #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="End Date" DataField="end_date" FilterControlAltText="Filter end_date column"
                                                                    SortExpression="end_date" UniqueName="end_date" AutoPostBackOnFilter="true" DataType="System.DateTime"
                                                                    CurrentFilterFunction="EqualTo" FilterControlWidth="85%">
                                                                    <FilterTemplate>
                                                                        <telerik:RadDatePicker ID="rdpfilEndDate" runat="server" Width="110px" DateInput-DateFormat="MM-dd-yyyy"
                                                                            DatePopupButton-Visible="false">
                                                                            <DateInput ID="diFilEndDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                                                ClientEvents-OnBlur="rdpfilEndDate_OnBlur">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <script type="text/javascript">
                                                                            function rdpfilEndDate_OnBlur(sender, args) {
                                                                                if (sender.get_value() != "") {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                                    tableView.filter("end_date", date, "EqualTo");
                                                                                }
                                                                                else {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    var date = sender.get_selectedDate();
                                                                                    tableView.filter("end_date", date, "NoFilter");
                                                                                }
                                                                            }
                                                                        </script>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <telerik:RadDatePicker ID="rdpEndDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                            Width="85%">
                                                                            <DateInput ID="diPaidTerm" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                TabIndex="63">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <asp:Label ID="lblrfvEndDt" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvEndDate" runat="server" ControlToValidate="rdpEndDate"
                                                                            ErrorMessage="Please select End Date" ForeColor="Red" Display="Dynamic" ValidationGroup="vgRepPeriods">
                                                                        </asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= end_date #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="description" FilterControlAltText="Filter description column"
                                                                    HeaderText="Description" SortExpression="description" UniqueName="description"
                                                                    CurrentFilterFunction="StartsWith" DataType="System.String" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="85%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbRepDescription" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                            Width="90%" TabIndex="64" MaxLength="30">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblRepDescription" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRepDescription" runat="server" ControlToValidate="rtbRepDescription"
                                                                            ErrorMessage="Please enter Description" ForeColor="Red" Display="Dynamic" ValidationGroup="vgRepPeriods">
                                                                        </asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= description #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="180px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteRepPeriods">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <telerik:RadListBox ID="rlbRepPeriods" runat="server" Style="display: none">
                                                    </telerik:RadListBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvSpecific" runat="server" Width="100%">
                                        <table id="tblSpecific" runat="server" width="100%" style="table-layout: fixed">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgSpecific" runat="server" GridLines="None" Width="100%" AllowFilteringByColumn="true"
                                                        AllowSorting="true" PageSize="100">
                                                        <GroupingSettings CaseSensitive="false" />
                                                        <ValidationSettings ValidationGroup="vgSpecific" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="rgRadGrid_OnGridCreated" OnCommand="rgSpecific_OnCommand"
                                                                OnRowDataBound="rgSpecific_OnRowDataBound" OnBatchEditOpened="rgSpecific_OnBatchEditOpened"
                                                                OnBatchEditClosed="rgSpecific_OnBatchEditClosed" OnBatchEditOpening="rgSpecific_OnBatchEditOpening"
                                                                OnBatchEditCellValueChanged="rgSpecific_OnBatchEditCellValueChanged" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="3" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="false" DataKeyNames="rcv_id" EditMode="Batch"
                                                            CommandItemDisplay="Top" ClientDataKeyNames="rcv_id, rcv_type, pty_id, rep_loc_id, specific_limit, reporting_threshold_percent,aggregate_specific_limit,maximum_benefit"
                                                            AllowMultiColumnSorting="true">
                                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="MouseUp" />
                                                            <CommandItemTemplate>
                                                                <table id="tblCmndtemplate" runat="server" width="100%">
                                                                    <tr>
                                                                        <td width="20px">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                CommandName="InitInsert" ToolTip="Add Specific" OnClientClick="return AddSpecificRecordButton_Click(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap; width: 80px;">
                                                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Specific" ForeColor="White"
                                                                                CommandName="InitInsert" OnClientClick="return AddSpecificRecordButton_Click(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                                                ToolTip="Save changes" OnClientClick="return ibSpecificSaveChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="width: 75px; white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibSpecificSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                                ToolTip="Cancel changes" OnClientClick="return ibSpecificCancelChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibSpecificCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right" width="90px">
                                                                            <asp:LinkButton ID="lnkSpecificClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                                                                OnClientClick="return lnkSpecificClearFilter_OnClientClick(this)" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right" width="65px">
                                                                            <asp:LinkButton ID="lnkSpecificShowFilter" runat="server" Text="Show Filter" ForeColor="White"
                                                                                OnClientClick="return lnkSpecificShowFilter_OnClientClick(this)" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgSpecificRefresh_OnClientClick(this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <NoRecordsTemplate>
                                                                <div style="text-align: center">
                                                                    No records to display
                                                                </div>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridTemplateColumn DataField="specific_limit" DataType="System.Decimal"
                                                                    CurrentFilterFunction="EqualTo" FilterControlAltText="Filter specific_limit column"
                                                                    HeaderText="Limit" SortExpression="specific_limit" UniqueName="specific_limit"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbLimit" runat="server" IncrementSettings-InterceptArrowKeys="false"
                                                                            IncrementSettings-InterceptMouseWheel="false" TabIndex="71" NumberFormat-GroupSeparator=""
                                                                            NumberFormat-DecimalDigits="2" Width="90%" Style="text-align: right;" MaxLength="14"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:RangeValidator ID="rvSpecifiCLimit" runat="server" MinimumValue="-9999999999.99"
                                                                            MaximumValue="9999999999.99" Display="Dynamic" ControlToValidate="rntbLimit"
                                                                            ValidationGroup="vgSpecific" ForeColor="Red" Type="Currency" Text="<br/>Must be in range -9999999999.99 to 9999999999.99">
                                                                        </asp:RangeValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblSpecificLimit" runat="server" SkinID="NoBold">
                                                                        </asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="140px" Wrap="true" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="reporting_threshold_percent" DataType="System.Decimal"
                                                                    FilterControlAltText="Filter reporting_threshold_percent column" HeaderText="Reporting Threshold %"
                                                                    SortExpression="reporting_threshold_percent" UniqueName="reporting_threshold_percent"
                                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbRepTherPercent" runat="server" TabIndex="72" NumberFormat-DecimalDigits="3"
                                                                            Width="85%" IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                                            Style="text-align: right;" MaxLength="9" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblRFVRepTherPercent" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRepTherPercent" runat="server" ControlToValidate="rntbRepTherPercent"
                                                                            ErrorMessage="Please enter Reporting Threshold %" ForeColor="Red" Display="Dynamic"
                                                                            ValidationGroup="vgSpecific"></asp:RequiredFieldValidator>
                                                                        <asp:RangeValidator ID="rvRepTherPercent" runat="server" MinimumValue="-999.999"
                                                                            MaximumValue="999.999" Display="Dynamic" ControlToValidate="rntbRepTherPercent"
                                                                            ValidationGroup="vgSpecific" ForeColor="Red" Type="Double" Text="Field must be of form 999.999">
                                                                        </asp:RangeValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= reporting_threshold_percent #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="true" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Location" FilterControlAltText="Filter rep_loc_code column"
                                                                    UniqueName="rep_loc_code" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="StartsWith" DataField="rep_loc_code" SortExpression="rep_loc_code"
                                                                    DataType="System.String">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbSpecLocation" runat="server" MarkFirstMatch="true" EnableLoadOnDemand="true"
                                                                            OnClientKeyPressing="OnClientKeyPressing" TabIndex="73" ChangeTextOnKeyBoardNavigation="true"
                                                                            HighlightTemplatedItems="true" DataValueField="rep_loc_id" Width="90%" DropDownWidth="680px"
                                                                            DataTextField="rep_loc_code" AppendDataBoundItems="true" OnClientItemsRequesting="rcbSpecLocation_OnClientItemsRequesting"
                                                                            OnClientItemsRequested="RadComboBox_OnClientItemsRequested" OnClientDropDownClosed="rcbSpecLocation_OnClientDropDownClosed"
                                                                            OnClientDropDownOpening="RadComboBox_OnClientDropDownOpening">
                                                                            <HeaderTemplate>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td align="left" valign="top" style="width: 100px;">
                                                                                            <asp:Label ID="lblHdrGrpNum" runat="server" Text="Group"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" valign="top" style="width: 200px;">
                                                                                            <asp:Label ID="lblHdrGrpName" runat="server" Text="Name"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" valign="top" style="width: 130px;">
                                                                                            <asp:Label ID="lblHdrRepCode" runat="server" Text="Location"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" valign="top">
                                                                                            <asp:Label ID="lblHdrRepDesc" runat="server" Text="Description"></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </HeaderTemplate>
                                                                            <ClientItemTemplate>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td align="left" valign="top" style="width: 100px;">
                                                                                        #= Attributes.grp_num #
                                                                                        </td>
                                                                                        <td align="left" valign="top" style="width: 200px;">
                                                                                        #= Attributes.name #
                                                                                        </td>
                                                                                        <td align="left" valign="top" style="width: 130px;">
                                                                                        #= Attributes.rep_loc_code #
                                                                                        </td>
                                                                                        <td align="left" valign="top">
                                                                                        #= Attributes.description #
                                                                                        </td>                                                                            
                                                                                    </tr>
                                                                                </table>
                                                                            </ClientItemTemplate>
                                                                            <WebServiceSettings Path="ReinsuranceAgreement.aspx" Method="BindSpecRepLoc">
                                                                            </WebServiceSettings>
                                                                        </telerik:RadComboBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblSpecLocation" runat="server" SkinID="NoBold">
                                                                        </asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Description" DataField="description" FilterControlAltText="Filter description column"
                                                                    SortExpression="description" UniqueName="description" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="StartsWith" DataType="System.String" FilterControlWidth="80%">
                                                                    <EditItemTemplate>
                                                                        <asp:Label ID="lblSpecDescription" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblSpecDescription" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="220px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="220px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Lasered Pty SSN" FilterControlAltText="Filter fid_ssn column"
                                                                    UniqueName="fid_ssn" FilterControlWidth="80%" AutoPostBackOnFilter="true" DataType="System.String"
                                                                    CurrentFilterFunction="StartsWith" SortExpression="fid_ssn" DataField="fid_ssn">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbPtySSN" runat="server" EnableLoadOnDemand="true" DataValueField="pty_id"
                                                                            HighlightTemplatedItems="true" DropDownWidth="600px" Width="90%" TabIndex="74"
                                                                            MarkFirstMatch="true" AppendDataBoundItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                                            OnClientKeyPressing="OnClientKeyPressing" OnClientDropDownClosed="rcbPtySSN_OnClientDropDownClosed"
                                                                            DataTextField="fid_ssn" OnClientDropDownOpening="RadComboBox_OnClientDropDownOpening"
                                                                            OnClientItemsRequesting="rcbPtySSN_OnClientItemsRequesting" OnClientItemsRequested="RadComboBox_OnClientItemsRequested">
                                                                            <HeaderTemplate>
                                                                                <table style="table-layout: fixed">
                                                                                    <tr>
                                                                                        <td align="left" valign="top" style="width: 100px;">
                                                                                            <asp:Label ID="lblHdrSSN" runat="server" Text="SSN"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" valign="top" style="width: 100px">
                                                                                            <asp:Label ID="lblHdrSpecMemberID" runat="server" Text="Member ID"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" valign="top" style="width: 100px;">
                                                                                            <asp:Label ID="lblHdrPartyNum" runat="server" Text="Party Num"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" valign="top" style="width: 150px;">
                                                                                            <asp:Label ID="lblHdrFirstName" runat="server" Text="First Name"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" valign="top">
                                                                                            <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </HeaderTemplate>
                                                                            <ClientItemTemplate>
                                                                                <table>
                                                                                   <tr>
                                                                                      <td align="left" valign="top" style="width: 100px; ">
                                                                                        #= Attributes.fid_ssn #
                                                                                      </td>
                                                                                      <td align="left" valign="top" style="width: 100px; ">
                                                                                        #= Attributes.member_id #
                                                                                      </td>
                                                                                      <td  align="left" valign="top" style="width: 100px; " >
                                                                                        #= Attributes.pty_num #     
                                                                                      </td>
                                                                                      <td align="left" valign="top" style="width: 150px; " >
                                                                                        #= Attributes.first_name #     
                                                                                      </td>
                                                                                      <td align="left" valign="top" >
                                                                                        #= Attributes.name #     
                                                                                      </td>
                                                                                  </tr>
                                                                                </table>
                                                                            </ClientItemTemplate>
                                                                            <WebServiceSettings Path="ReinsuranceAgreement.aspx" Method="BindRiskPoolSSN">
                                                                            </WebServiceSettings>
                                                                        </telerik:RadComboBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblPtySSN" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="220px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="220px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Member ID" DataField="member_id" FilterControlAltText="Filter member_id column"
                                                                    SortExpression="member_id" UniqueName="member_id" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="StartsWith" DataType="System.String" FilterControlWidth="80%">
                                                                    <EditItemTemplate>
                                                                        <asp:Label ID="lblSpecMemberID" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblSpecMemberID" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Name" DataField="pty_full_name" FilterControlAltText="Filter pty_full_name column"
                                                                    SortExpression="pty_full_name" UniqueName="pty_full_name" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="StartsWith" DataType="System.String" FilterControlWidth="80%">
                                                                    <EditItemTemplate>
                                                                        <asp:Label ID="lblSpecPtyName" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblSpecPtyName" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="aggregate_specific_limit" DataType="System.Decimal"
                                                                    CurrentFilterFunction="EqualTo" FilterControlAltText="Filter aggregate_specific_limit column"
                                                                    HeaderText="Agg Spec Limit" SortExpression="aggregate_specific_limit" UniqueName="aggregate_specific_limit"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbAggSpecLimit" runat="server" TabIndex="75" NumberFormat-GroupSeparator=""
                                                                            NumberFormat-DecimalDigits="2" Width="90%" IncrementSettings-InterceptArrowKeys="false"
                                                                            IncrementSettings-InterceptMouseWheel="false" Style="text-align: right;" MaxLength="14"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:RangeValidator ID="rvAggSpecLimit" runat="server" MinimumValue="-9999999999.99"
                                                                            MaximumValue="9999999999.99" Display="Dynamic" ControlToValidate="rntbAggSpecLimit"
                                                                            ValidationGroup="vgSpecific" ForeColor="Red" Type="Currency" Text="Must be in range -9999999999.99 to 9999999999.99">
                                                                        </asp:RangeValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblAggSpecLimit" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="140px" Wrap="true" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="maximum_benefit" DataType="System.Decimal"
                                                                    FilterControlAltText="Filter maximum_benefit column" HeaderText="Max Benefit"
                                                                    CurrentFilterFunction="EqualTo" SortExpression="maximum_benefit" UniqueName="maximum_benefit"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbMaximumBenefit" runat="server" TabIndex="76" NumberFormat-DecimalDigits="2"
                                                                            Width="90%" IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                                            Style="text-align: right;" MaxLength="14" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblRFVMaximumBenefit" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvMaximumBenefit" runat="server" ControlToValidate="rntbMaximumBenefit"
                                                                            ErrorMessage="Please Enter Max Benefit" ForeColor="Red" Display="Dynamic" ValidationGroup="vgSpecific"></asp:RequiredFieldValidator>
                                                                        <asp:RangeValidator ID="rvMaximumBenefit" runat="server" MinimumValue="-9999999999.99"
                                                                            MaximumValue="9999999999.99" Display="Dynamic" ControlToValidate="rntbMaximumBenefit"
                                                                            ValidationGroup="vgSpecific" ForeColor="Red" Type="Currency" Text="Must be in range -9999999999.99 to 9999999999.99">
                                                                        </asp:RangeValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= maximum_benefit #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="140px" Wrap="true" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="rep_loc_id" HeaderText="SpecRepLocId" SortExpression="rep_loc_id"
                                                                    UniqueName="rep_loc_id">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbSpecRepLocID" runat="server" Width="50px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                                                        </telerik:RadTextBox>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= rep_loc_id #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center"></HeaderStyle>
                                                                    <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="pty_id" HeaderText="SpecPtyId" SortExpression="pty_id"
                                                                    UniqueName="pty_id">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbSpecPtyID" runat="server" Width="50px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                                                        </telerik:RadTextBox>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= pty_id #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center"></HeaderStyle>
                                                                    <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteSpecific">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <telerik:RadListBox ID="rlbSpecific" runat="server" Style="display: none">
                                                    </telerik:RadListBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvRiskPool" runat="server" Width="100%">
                                        <table id="tblRiskPool" runat="server" width="100%">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgRiskPool" runat="server" AllowFilteringByColumn="true" Width="95%"
                                                        AllowSorting="true" PageSize="100">
                                                        <GroupingSettings CaseSensitive="false" />
                                                        <ValidationSettings ValidationGroup="vgRisk" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="rgRadGrid_OnGridCreated" OnCommand="rgRiskPool_OnCommand"
                                                                OnBatchEditClosed="rgRiskPool_OnBatchEditClosed" OnBatchEditOpened="rgRiskPool_OnBatchEditOpened"
                                                                OnBatchEditCellValueChanged="rgRiskPool_OnBatchEditCellValueChanged" OnBatchEditOpening="rgRiskPool_OnBatchEditOpening"
                                                                OnRowDataBound="rgRiskPool_OnRowDataBound" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="false" EditMode="Batch" CommandItemDisplay="Top"
                                                            AllowMultiColumnSorting="true" DataKeyNames="rcv_id" ClientDataKeyNames="rcv_id, rcv_type, pty_id, effective_date, term_date, premium_amount">
                                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="MouseUp" />
                                                            <CommandItemTemplate>
                                                                <table id="tblCmndtemplate" runat="server" width="100%">
                                                                    <tr>
                                                                        <td width="1%">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                CommandName="InitInsert" ToolTip="Add Risk Pool" OnClientClick="return AddRiskPoolRecord_Click(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap; width: 5%;">
                                                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Risk Pool" ForeColor="White"
                                                                                CommandName="InitInsert" OnClientClick="return AddRiskPoolRecord_Click(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                                                ToolTip="Save changes" OnClientClick="return ibRiskPoolSaveChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="width: 75px; white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibRiskPoolSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                                ToolTip="Cancel changes" OnClientClick="return ibRiskPoolCancelChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibRiskPoolCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right" width="88%">
                                                                            <asp:LinkButton ID="lnkRPoolClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                                                                OnClientClick="return lnkRiskPoolClearFilter_OnClientClick(this)" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right" width="80%">
                                                                            <asp:LinkButton ID="lnkRPoolShowFilter" runat="server" Text="Show Filter" ForeColor="White"
                                                                                OnClientClick="return lnkRiskPoolShowFilter_OnClientClick(this)" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="95%" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRiskPoolRefresh_OnClientClick(this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <NoRecordsTemplate>
                                                                <div style="text-align: center">
                                                                    No records to display
                                                                </div>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridTemplateColumn HeaderText="SSN" FilterControlAltText="Filter fid_ssn column"
                                                                    CurrentFilterFunction="StartsWith" UniqueName="fid_ssn" FilterControlWidth="80%"
                                                                    AutoPostBackOnFilter="true" DataType="System.String" DataField="fid_ssn" SortExpression="fid_ssn">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbSSN" runat="server" EnableLoadOnDemand="true" DataValueField="pty_id"
                                                                            DropDownWidth="650px" Width="80%" TabIndex="81" MarkFirstMatch="true" DataTextField="fid_ssn"
                                                                            HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" OnClientDropDownOpening="RadComboBox_OnClientDropDownOpening"
                                                                            OnClientKeyPressing="OnClientKeyPressing" AppendDataBoundItems="true" OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting"
                                                                            OnClientItemsRequested="RadComboBox_OnClientItemsRequested" OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed">
                                                                            <HeaderTemplate>
                                                                                <table style="table-layout: fixed">
                                                                                    <tr>
                                                                                        <td align="left" valign="top" style="width: 100px;">
                                                                                            <asp:Label ID="lblHdrRiskSSN" runat="server" Text="SSN"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" valign="top" style="width: 100px;">
                                                                                            <asp:Label ID="lblHdrRiskMemberID" runat="server" Text="Member ID"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" valign="top" style="width: 170px;">
                                                                                            <asp:Label ID="lblHdrPartyNum" runat="server" Text="Party Num"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" valign="top" style="width: 150px;">
                                                                                            <asp:Label ID="lblHdrFirstName" runat="server" Text="First Name"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left" valign="top">
                                                                                            <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </HeaderTemplate>
                                                                            <ClientItemTemplate>
                                                                                <table>
                                                                                   <tr>
                                                                                      <td align="left" valign="top" style="width: 100px; ">
                                                                                        #= Attributes.fid_ssn #
                                                                                      </td>
                                                                                      <td align="left" valign="top" style="width: 100px; ">
                                                                                        #= Attributes.member_id #
                                                                                      </td>
                                                                                      <td  align="left" valign="top" style="width: 170px; " >
                                                                                        #= Attributes.pty_num #     
                                                                                      </td>
                                                                                      <td align="left" valign="top" style="width: 150px; " >
                                                                                        #= Attributes.first_name #     
                                                                                      </td>
                                                                                      <td align="left" valign="top" >
                                                                                        #= Attributes.name #     
                                                                                      </td>
                                                                                  </tr>
                                                                                </table>
                                                                            </ClientItemTemplate>
                                                                            <WebServiceSettings Path="ReinsuranceAgreement.aspx" Method="BindRiskPoolSSN">
                                                                            </WebServiceSettings>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblrfvRiskSSN" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvRiskSSN" runat="server" ControlToValidate="rcbSSN"
                                                                            ErrorMessage="Please select SSN" ForeColor="Red" Display="Dynamic" ValidationGroup="vgRisk">
                                                                        </asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= fid_ssn #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="180px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Member ID" DataField="member_id" FilterControlAltText="Filter member_id column"
                                                                    SortExpression="member_id" UniqueName="member_id" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="StartsWith" DataType="System.String" FilterControlWidth="80%">
                                                                    <EditItemTemplate>
                                                                        <asp:Label ID="lblRiskMemberID" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRiskMemberID" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Name" DataField="pty_full_name" FilterControlAltText="Filter pty_full_name column"
                                                                    SortExpression="pty_full_name" UniqueName="pty_full_name" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="StartsWith" DataType="System.String" FilterControlWidth="80%">
                                                                    <EditItemTemplate>
                                                                        <asp:Label ID="lblPtyName" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= pty_full_name #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Eff Date" DataField="effective_date" FilterControlAltText="Filter effective_date column"
                                                                    SortExpression="effective_date" UniqueName="effective_date" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="EqualTo" DataType="System.DateTime" FilterControlWidth="80%">
                                                                    <FilterTemplate>
                                                                        <telerik:RadDatePicker ID="rdpfilEffDate" runat="server" Width="110px" DateInput-DateFormat="MM-dd-yyyy"
                                                                            DatePopupButton-Visible="false">
                                                                            <DateInput ID="diFilEffDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                                                ClientEvents-OnBlur="rdpfilEffDate_OnBlur">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <script type="text/javascript">
                                                                            function rdpfilEffDate_OnBlur(sender, args) {
                                                                                if (sender.get_value() != "") {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                                    tableView.filter("effective_date", date, "EqualTo");
                                                                                }
                                                                                else {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    var date = sender.get_selectedDate();
                                                                                    tableView.filter("effective_date", date, "NoFilter");
                                                                                }
                                                                            }
                                                                        </script>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <telerik:RadDatePicker ID="rdpEffDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                            Width="90%">
                                                                            <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                TabIndex="82">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <asp:Label ID="lblEfDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpEffDate"
                                                                            ErrorMessage="Please select Eff Date" ForeColor="Red" Display="Dynamic" ValidationGroup="vgRisk">
                                                                        </asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= effective_date #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Term Date" DataField="term_date" FilterControlAltText="Filter term_date column"
                                                                    SortExpression="term_date" UniqueName="term_date" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="EqualTo" DataType="System.DateTime" FilterControlWidth="80%">
                                                                    <FilterTemplate>
                                                                        <telerik:RadDatePicker ID="rdpfilTermDate" runat="server" Width="110px" DateInput-DateFormat="MM-dd-yyyy"
                                                                            DatePopupButton-Visible="false">
                                                                            <DateInput ID="diFilTermDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                                                ClientEvents-OnBlur="rdpfilTermDate_OnBlur">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                        <script type="text/javascript">
                                                                            function rdpfilTermDate_OnBlur(sender, args) {
                                                                                if (sender.get_value() != "") {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                                    tableView.filter("term_date", date, "EqualTo");
                                                                                }
                                                                                else {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    var date = sender.get_selectedDate();
                                                                                    tableView.filter("term_date", date, "NoFilter");
                                                                                }
                                                                            }
                                                                        </script>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <telerik:RadDatePicker ID="rdpTermDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                            Width="90%">
                                                                            <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                TabIndex="83">
                                                                            </DateInput>
                                                                        </telerik:RadDatePicker>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRiskTermDate" runat="server" SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                                        Wrap="False" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Monthly Premium" DataField="premium_amount"
                                                                    CurrentFilterFunction="EqualTo" FilterControlAltText="Filter premium_amount column"
                                                                    SortExpression="premium_amount" UniqueName="premium_amount" AutoPostBackOnFilter="True"
                                                                    FilterControlWidth="75%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbMnthlyPremium" runat="server" TabIndex="84" NumberFormat-DecimalDigits="2"
                                                                            Width="80%" IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                                            Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="12">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblrfvMnthlyPremium" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvMnthlyPremium" runat="server" ControlToValidate="rntbMnthlyPremium"
                                                                            ErrorMessage="Please enter Monthly Premium" ForeColor="Red" Display="Dynamic"
                                                                            ValidationGroup="vgRisk">
                                                                        </asp:RequiredFieldValidator>
                                                                        <asp:RangeValidator ID="rvMonthlyPremium" runat="server" MinimumValue="-999999.99"
                                                                            MaximumValue="999999.99" Display="Dynamic" ControlToValidate="rntbMnthlyPremium"
                                                                            ValidationGroup="vgRisk" ForeColor="Red" Type="Currency" Text="Field must be of form 999999.99">
                                                                        </asp:RangeValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= premium_amount #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="true" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="pty_id" HeaderText="SpecPtyId" SortExpression="pty_id"
                                                                    UniqueName="pty_id">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbRiskPtyID" runat="server" Width="50px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                                                        </telerik:RadTextBox>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= pty_id #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle Width="0px" VerticalAlign="Top" HorizontalAlign="Center"></HeaderStyle>
                                                                    <ItemStyle HorizontalAlign="Center" Width="0px" VerticalAlign="Top" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteRiskPool">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <telerik:RadListBox ID="rlbRiskPool" runat="server" Style="display: none">
                                                    </telerik:RadListBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvTiers" runat="server" Width="100%">
                                        <table id="tblTiers" runat="server" width="100%">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgTiers" runat="server" GridLines="None" AllowFilteringByColumn="true"
                                                        Width="800px" AllowSorting="true" PageSize="100">
                                                        <GroupingSettings CaseSensitive="false" />
                                                        <ValidationSettings ValidationGroup="vgTier" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="rgRadGrid_OnGridCreated" OnCommand="rgTiers_OnCommand"
                                                                OnBatchEditClosed="rgTiers_OnBatchEditClosed" OnRowDataBound="rgTiers_OnRowDataBound"
                                                                OnBatchEditCellValueChanged="rgTiers_OnBatchEditCellValueChanged" OnBatchEditOpened="rgTiers_OnBatchEditOpened"
                                                                OnBatchEditOpening="rgTiers_OnBatchEditOpening" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="false" EditMode="Batch" CommandItemDisplay="Top"
                                                            DataKeyNames="rt_id" ClientDataKeyNames="rt_id, rt_num, low_amount, high_amount, coverage_percent"
                                                            AllowMultiColumnSorting="true">
                                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="MouseUp" />
                                                            <CommandItemTemplate>
                                                                <table id="tblCmndtemplate" runat="server" width="100%">
                                                                    <tr>
                                                                        <td width="1%">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                CommandName="InitInsert" OnClientClick="return AddTiersNewRecordButton_Click(this);"
                                                                                ToolTip="Add Tier" />
                                                                        </td>
                                                                        <td style="white-space: nowrap; width: 5%;">
                                                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Tier" ForeColor="White"
                                                                                CommandName="InitInsert" OnClientClick="return AddTiersNewRecordButton_Click(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Save.gif"
                                                                                ToolTip="Save changes" OnClientClick="return ibTiersSaveChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="width: 75px; white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibTiersSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="width: 20px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                                ToolTip="Cancel changes" OnClientClick="return ibTiersCancelChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibTiersCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right" width="88%">
                                                                            <asp:LinkButton ID="lnkTiersClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                                                                OnClientClick="return lnkTiersClearFilter_OnClientClick(this)" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right" width="80%">
                                                                            <asp:LinkButton ID="lnkTiersShowFilter" runat="server" Text="Show Filter" ForeColor="White"
                                                                                OnClientClick="return lnkTiersShowFilter_OnClientClick(this)" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="95%" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgTiersRefresh_OnClientClick(this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <NoRecordsTemplate>
                                                                <div style="text-align: center">
                                                                    No records to display
                                                                </div>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridTemplateColumn HeaderText="Tier" DataField="rt_num" FilterControlAltText="Filter rt_num column"
                                                                    SortExpression="rt_num" UniqueName="rt_num" AutoPostBackOnFilter="True" FilterControlWidth="70%"
                                                                    CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbTier" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                            ToolTip="Unique lable within Reinsurance Agreement" Width="85%" TabIndex="91"
                                                                            MaxLength="4">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblRFVTier" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvTier" runat="server" ControlToValidate="rtbTier"
                                                                            ErrorMessage="Please enter Tier" ForeColor="Red" Display="Dynamic" ValidationGroup="vgTier"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= rt_num #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Low Amount" DataField="low_amount" FilterControlAltText="Filter low_amount column"
                                                                    SortExpression="low_amount" UniqueName="low_amount" AutoPostBackOnFilter="True"
                                                                    CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbLowAmount" runat="server" TabIndex="92" NumberFormat-DecimalDigits="2"
                                                                            Width="85%" IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                                            Style="text-align: right;" MaxLength="14" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblRFVLowAmount" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvLowAmount" runat="server" ControlToValidate="rntbLowAmount"
                                                                            ErrorMessage="Please enter Low Amount" ForeColor="Red" Display="Dynamic" ValidationGroup="vgTier"></asp:RequiredFieldValidator>
                                                                        <asp:RangeValidator ID="rvLowAmount" runat="server" MinimumValue="-99999999.99" MaximumValue="99999999.99"
                                                                            Display="Dynamic" ControlToValidate="rntbLowAmount" ValidationGroup="vgTier"
                                                                            ForeColor="Red" Type="Currency" Text="Field must be of form 99999999.99">
                                                                        </asp:RangeValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= low_amount #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="High Amount" DataField="high_amount" FilterControlAltText="Filter high_amount column"
                                                                    SortExpression="high_amount" UniqueName="high_amount" AutoPostBackOnFilter="True"
                                                                    CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbHighAmount" runat="server" TabIndex="93" NumberFormat-DecimalDigits="2"
                                                                            Width="85%" IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                                            Style="text-align: right;" MaxLength="14" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblRFVHighAmount" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvHighAmount" runat="server" ControlToValidate="rntbHighAmount"
                                                                            ErrorMessage="Please enter High Amount" ForeColor="Red" Display="Dynamic" ValidationGroup="vgTier"></asp:RequiredFieldValidator>
                                                                        <asp:RangeValidator ID="rvHighAmount" runat="server" MinimumValue="-99999999.99"
                                                                            MaximumValue="99999999.99" Display="Dynamic" ControlToValidate="rntbHighAmount"
                                                                            ValidationGroup="vgTier" ForeColor="Red" Type="Currency" Text="Field must be of form 99999999.99">
                                                                        </asp:RangeValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= high_amount #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn HeaderText="Coverage %" DataField="coverage_percent"
                                                                    CurrentFilterFunction="EqualTo" FilterControlAltText="Filter coverage_percent column"
                                                                    SortExpression="coverage_percent" UniqueName="coverage_percent" AutoPostBackOnFilter="True"
                                                                    FilterControlWidth="70%">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbCoverage" runat="server" TabIndex="94" NumberFormat-DecimalDigits="3"
                                                                            Width="85%" ToolTip="If the total claims paid for a person is between Low and High, then pay this percentage of the claim."
                                                                            IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                                            Style="text-align: right;" MaxLength="9" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblRFVCoverage" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                        <br />
                                                                        <asp:RequiredFieldValidator ID="rfvCoverage" runat="server" ControlToValidate="rntbCoverage"
                                                                            ErrorMessage="Please enter Coverage%" ForeColor="Red" Display="Dynamic" ValidationGroup="vgTier"></asp:RequiredFieldValidator>
                                                                        <asp:RangeValidator ID="rvCoverage" runat="server" MinimumValue="-999.999" MaximumValue="999.999"
                                                                            Display="Dynamic" ControlToValidate="rntbCoverage" ValidationGroup="vgTier" ForeColor="Red"
                                                                            Type="Double" Text="Field must be of form 999.999">
                                                                        </asp:RangeValidator>
                                                                    </EditItemTemplate>
                                                                    <ClientItemTemplate>
                                                                        #= coverage_percent #
                                                                    </ClientItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteTiers">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <telerik:RadListBox ID="rlbTiers" runat="server" Style="display: none">
                                                    </telerik:RadListBox>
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
            <tr>
                <td>
                    <asp:HiddenField ID="hfGroupId" runat="server" />
                    <asp:HiddenField ID="hfRowCount" runat="server" />
                </td>
            </tr>
        </table>
        <table id="tblRWAttchmentPoints" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwAttachmentPoints" runat="server" Behaviors="Move, Close, Resize"
                        Modal="true" Title="Choose Reporting Locations/Plans/Coverages" KeepInScreenBounds="true"
                        VisibleStatusbar="false" Width="950px" Height="450px">
                        <ContentTemplate>
                            <table id="tblCTRWAttachmentPoints" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <table id="tblAttach" runat="server" width="100%" style="table-layout: fixed">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgRWAttachPoints" runat="server" Width="100%" AllowFilteringByColumn="true"
                                                        PagerStyle-AlwaysVisible="true" AllowMultiRowSelection="true" AllowPaging="true"
                                                        AllowSorting="true" PageSize="50">
                                                        <GroupingSettings CaseSensitive="false" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                                            <ClientEvents OnGridCreated="rgRWAttachPoints_OnGridCreated" OnCommand="rgRWAttachPoints_OnCommand" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                            DataKeyNames="rep_loc_id" ClientDataKeyNames="rep_loc_code,pln_typ_code,pln_num,cvg_typ_code,rep_loc_desc,plan_desc,effective_date,termination_date,cvg_typ_desc,rep_loc_id,pln_cvg_id">
                                                            <CommandItemTemplate>
                                                                <table id="tblCmdItmTemplate" runat="server" width="100%">
                                                                    <tr>
                                                                        <td align="right" style="white-space: nowrap; width: 95%;">
                                                                            <asp:LinkButton ID="lnkRwAttchClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                OnClientClick="return lnkRwAttchClearFilter_OnClientClick(this)">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 80%;">
                                                                            <asp:LinkButton ID="lnkRwAttchShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                OnClientClick="return lnkRwAttchShowFilter_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="95%" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRWAtPntRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRWAtPntRefresh_OnClientClick(this);" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <NoRecordsTemplate>
                                                                <div style="text-align: center">
                                                                    No records to display
                                                                </div>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridClientSelectColumn>
                                                                    <HeaderStyle Width="40px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                                    <ItemStyle Width="40px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                                </telerik:GridClientSelectColumn>
                                                                <telerik:GridBoundColumn HeaderText="Location" DataField="rep_loc_code" FilterControlAltText="Filter rep_loc_code column"
                                                                    FilterControlWidth="70%" SortExpression="rep_loc_code" UniqueName="rep_loc_code"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Plan Type" DataField="pln_typ_code" FilterControlAltText="Filter pln_typ_code column"
                                                                    FilterControlWidth="70%" SortExpression="pln_typ_code" UniqueName="pln_typ_code"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Plan Num" DataField="pln_num" FilterControlAltText="Filter pln_num column"
                                                                    FilterControlWidth="70%" SortExpression="pln_num" UniqueName="pln_num" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="StartsWith">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Cov" DataField="cvg_typ_code" FilterControlAltText="Filter cvg_typ_code column"
                                                                    FilterControlWidth="70%" SortExpression="cvg_typ_code" UniqueName="cvg_typ_code"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Location Description" DataField="rep_loc_desc"
                                                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter rep_loc_desc column"
                                                                    FilterControlWidth="70%" SortExpression="rep_loc_desc" UniqueName="rep_loc_desc"
                                                                    AutoPostBackOnFilter="true">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Plan Description" DataField="plan_desc" FilterControlAltText="Filter plan_desc column"
                                                                    FilterControlWidth="70%" SortExpression="plan_desc" UniqueName="plan_desc" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="StartsWith">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Plan Eff" DataField="effective_date" FilterControlAltText="Filter effective_date column"
                                                                    DataType="System.DateTime" FilterControlWidth="70%" SortExpression="effective_date"
                                                                    CurrentFilterFunction="EqualTo" UniqueName="effective_date" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Plan Term" DataField="termination_date" FilterControlAltText="Filter termination_date column"
                                                                    DataType="System.DateTime" FilterControlWidth="70%" SortExpression="termination_date"
                                                                    CurrentFilterFunction="EqualTo" UniqueName="termination_date" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="Cov Description" DataField="cvg_typ_desc" FilterControlAltText="Filter cvg_typ_desc column"
                                                                    FilterControlWidth="70%" SortExpression="cvg_typ_desc" UniqueName="cvg_typ_desc"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left"
                                                                    HeaderStyle-Font-Bold="true" DataField="rep_loc_id" HeaderStyle-Width="0px" FilterControlWidth="0px"
                                                                    ItemStyle-Width="0px" AutoPostBackOnFilter="true">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn HeaderText="" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left"
                                                                    HeaderStyle-Font-Bold="true" DataField="pln_cvg_id" HeaderStyle-Width="0px" FilterControlWidth="0px"
                                                                    ItemStyle-Width="0px" AutoPostBackOnFilter="true">
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td colspan="3" style="padding-left: 400px">
                                                    <telerik:RadButton ID="rbOK" runat="server" Text="OK" OnClientClicking="rbOK_OnClientClicking"
                                                        Width="80px" ToolTip="Closes the LOV window, and returns the selected record(s) into the current block in the calling window"
                                                        AutoPostBack="false">
                                                    </telerik:RadButton>
                                                </td>
                                                <td>
                                                    <telerik:RadButton ID="rbRWCancel" runat="server" Text="Cancel" OnClientClicked="rbRWCancel_OnClientClicked"
                                                        Width="80px" AutoPostBack="false" ToolTip="Closes the LOV window, without returning any selected records into the calling window">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <table id="tblCopy" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwCopyReinsAgg" runat="server" Modal="true" VisibleStatusbar="false"
                        Title="Copy Reinsurance Agreement" KeepInScreenBounds="true" Behaviors="Move, Close"
                        Width="300px" Height="150px">
                        <ContentTemplate>
                            <table id="tblCopyReinsAgg" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lblMonths" runat="server" Text="Months to Add "></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbMonths" runat="server" Width="80px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" EnabledStyle-HorizontalAlign="Right"
                                                        IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                        TabIndex="101">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblRfvMonths" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvMonths" runat="server" ControlToValidate="rntbMonths"
                                                        ValidationGroup="vgMonths" Display="Dynamic" ErrorMessage="Please enter Months to Add"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td>
                                                    <telerik:RadButton ID="rbCopyOK" runat="server" Text="OK" ValidationGroup="vgMonths"
                                                        TabIndex="102" ToolTip="Enter value for OK" Width="70px" AutoPostBack="false"
                                                        OnClientClicking="rbCopyOK_OnClientClicking">
                                                    </telerik:RadButton>
                                                </td>
                                                <td>
                                                    <telerik:RadButton ID="rbCopyCancel" runat="server" Text="Cancel" OnClientClicked="rbCopyCancel_OnClientClicked"
                                                        AutoPostBack="false" ToolTip="Enter value for Cancel" TabIndex="103" Width="70px">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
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
